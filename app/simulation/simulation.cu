/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

#include "simulation.cuh"
#include <algorithm>
#include <bit>
#include <cuda_fp16.h>
#include <tuple>
#include <stdexcept>
#include <utility>

namespace runtime {
    Simulation::Simulation(scene::Scene description)
        : scene(std::move(description)), solver(make_solver()), volume(solver) {
        if (!scene.particle_emitters.empty()) {
            const float curves[]{1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1};
            solver.scene.curves.upload(make_int2(2, 6), curves, solver.stream);
        }
        bind_sample();
    }

    Simulation::~Simulation() { solver.synchronize(); }

    void Simulation::apply_sample(scene::Scene description) {
        volume.dirty |= description.output != scene.output || std::ranges::any_of(description.output.mask, [&](std::size_t i) {
            return description.shapes[i] != scene.shapes[i];
        });
        scene = std::move(description);
        bind_sample();
    }

    void Simulation::advance(unsigned int steps) {
        if (scene.frozen) return;
        for (unsigned int i = 0; i < steps; ++i) solver.advance();
        if (steps) volume.dirty = true;
    }

    std::vector<std::byte> Simulation::read_field(cudaSurfaceObject_t surface) const {
        cudaResourceDesc resource;
        if (auto error = cudaGetSurfaceObjectResourceDesc(&resource, surface); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        cudaChannelFormatDesc format;
        cudaExtent extent;
        if (auto error = cudaArrayGetInfo(&format, &extent, nullptr, resource.res.array.array); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        const auto pitch = extent.width * ((format.x + format.y + format.z + format.w) / 8);
        std::vector<std::byte> data(pitch * extent.height * extent.depth);
        cudaMemcpy3DParms copy{};
        copy.srcArray = resource.res.array.array;
        copy.dstPtr = make_cudaPitchedPtr(data.data(), pitch, extent.width, extent.height);
        copy.extent = extent;
        copy.kind = cudaMemcpyDeviceToHost;
        if (auto error = cudaMemcpy3DAsync(&copy, solver.stream.get()); error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        solver.stream.sync();
        return data;
    }

    std::vector<scene::ParticlePoint> Simulation::read_particles() const {
        const auto& particles = solver.particles;
        std::vector<pyro::SimulationParticle> slots(particles.spawn_cursor);
        if (slots.empty()) return {};
        const auto error = cudaMemcpyAsync(slots.data(), particles.storage.data(), slots.size() * sizeof(slots.front()), cudaMemcpyDeviceToHost, solver.stream.get());
        if (error != cudaSuccess) throw std::runtime_error(cudaGetErrorString(error));
        solver.stream.sync();
        std::vector<scene::ParticlePoint> live;
        live.reserve(slots.size());
        auto half = [](unsigned int bits) { return __half2float(__half(__half_raw{static_cast<unsigned short>(bits)})); };
        for (const auto& particle : slots) {
            if (particle.lifetime <= 0) continue;
            live.push_back({
                .position = {particle.position.x, particle.position.y, particle.position.z},
                .velocity = {half(particle.velocity_xy), half(particle.velocity_xy >> 16), half(particle.velocityz_fuel)},
                .width = 2.f * half(particle.occlusion_displaysize >> 16),
                .id = particle.id
            });
        }
        std::ranges::sort(live, {}, &scene::ParticlePoint::id);
        return live;
    }

    void Simulation::bind_sample() {
        auto& inputs = solver.scene;
        inputs.emitter_count = inputs.collider_count = 0;
        inputs.emitters = {};
        inputs.colliders = {};
        inputs.collision_shapes.clear();
        inputs.emission_shapes.clear();
        inputs.forces.clear();

        // ============================================================================
        // Sample Geometry and Noise Mask Poses
        // Geometry keeps its scene indices. Noise masks follow in volume emitter order.
        // ============================================================================
        std::vector<pyro::DistanceOp> shapes;
        shapes.reserve(scene.shapes.size() + scene.emitters.size());
        meshes.resize(scene.shapes.size());
        for (std::size_t i = 0; i < scene.shapes.size(); ++i) shapes.push_back(voxel_shape(i));
        for (const auto& emitter : scene.emitters) {
            if (!emitter.noise) continue;
            const auto& mask = *emitter.noise;
            const auto voxel = scene.domain.voxel_size;
            const auto& minimum = scene.domain.minimum;
            auto& noise = shapes.emplace_back();
            noise.type = 15;
            noise.pos = make_float3((mask.origin[0] - minimum[0]) / voxel, (mask.origin[1] - minimum[1]) / voxel, (mask.origin[2] - minimum[2]) / voxel);
            noise.rot = make_float4(mask.rotation[0], mask.rotation[1], mask.rotation[2], mask.rotation[3]);
            noise.scale = mask.wavelength / voxel;
            const unsigned int seed = (static_cast<unsigned int>(mask.seed) * 0x60b7a437u) >> 16;
            noise.params[0] = std::bit_cast<float>((static_cast<unsigned int>(mask.octaves) << 24) | seed);
            noise.params[1] = 2.f;
            noise.params[2] = mask.gain;
            noise.params[3] = 1.f;
            noise.params[5] = mask.animation_rate;
        }
        for (std::size_t i = 0; i < shapes.size(); ++i) {
            auto& current = shapes[i];
            const auto& previous = poses.empty() ? current : poses[i];
            current.previous_pos = previous.pos;
            current.previous_rot = previous.rot;
            current.previous_scale = previous.scale;
            current.is_moving = current.pos.x != previous.pos.x || current.pos.y != previous.pos.y || current.pos.z != previous.pos.z ||
                                current.rot.x != previous.rot.x || current.rot.y != previous.rot.y || current.rot.z != previous.rot.z ||
                                current.rot.w != previous.rot.w || current.scale != previous.scale;
        }

        // ============================================================================
        // Bind the Output Mask and Simulation Inputs
        // ============================================================================
        volume.masks.clear();
        for (auto index : scene.output.mask) volume.masks.push_back(shapes[index]);
        volume.filter = scene.output.filter;
        volume.gain = scene.output.gain;
        volume.cutoff = scene.output.cutoff;
        volume.maximum = scene.output.maximum;
        volume.border_width = scene.output.border_width / scene.domain.voxel_size;
        volume.mask_feather = scene.output.mask_feather / scene.domain.voxel_size;
        const auto fields = compile_fields(shapes);
        bind_volume_emitters(shapes, fields);
        bind_colliders(shapes);
        bind_particle_emitters();
        solver.scene.upload();
        poses = std::move(shapes);
    }

    pyro::Solver Simulation::make_solver() const {
        const auto& domain = scene.domain;
        pyro::Config config(static_cast<float>(domain.voxel_size));
        config.timestep                             = domain.timestep;
        config.upscale                              = domain.upscale;
        constexpr unsigned int lower_face_bits[]{4u, 16u, 1u};
        for (int axis = 0; axis < 3; ++axis)
            for (int side = 0; side < 2; ++side)
                if (domain.closed_faces[axis][side]) config.boundary_mask |= lower_face_bits[axis] << side;
        config.advection.backtrace_order = domain.backtrace_order;
        config.advection.limit_voxels = domain.limit_scalars.value_or(config.boundary_mask != 0);
        config.vorticity.vorticity                  = static_cast<float>(domain.vorticity);
        config.vorticity.vorticity_smoke_thresholds = {static_cast<float>(domain.vorticity_smoke_range[0]), static_cast<float>(domain.vorticity_smoke_range[1])};
        config.source.buoyancy = static_cast<float>(domain.buoyancy);
        config.source.smoke_dissipation_rate = static_cast<float>(std::pow(1.0 - domain.smoke_loss, domain.timestep));
        config.source.temperature_cooling = static_cast<float>(std::pow(1.0 - domain.temperature_loss, domain.timestep));
        config.source.overall_gravity               = static_cast<float>(domain.gravity_scale * domain.voxel_size);
        config.source.pressure_offset               = make_float3(-domain.minimum[0] / domain.voxel_size, -domain.minimum[1] / domain.voxel_size, -domain.minimum[2] / domain.voxel_size);

        int levels = 3;
        for (int depth = 4; depth >= 3; --depth) {
            unsigned int divisor = 1u << (depth + 3);
            if (std::ranges::any_of(domain.size, [=](unsigned int count) { return count % divisor != 0; })) continue;
            std::uint64_t coarse_voxels = 1;
            for (auto count : domain.size) coarse_voxels *= count >> depth;
            if (coarse_voxels >= 16384) {
                levels = depth + 1;
                break;
            }
        }
        return pyro::Solver(make_int3(domain.size[0], domain.size[1], domain.size[2]), levels, config);
    }

    pyro::DistanceOp Simulation::voxel_shape(std::size_t index) {
        const auto& shape = scene.shapes[index];
        const auto& domain = scene.domain;
        pyro::DistanceOp op{};
        const auto& p = shape.position;
        const auto& q = shape.rotation;
        const auto voxel = domain.voxel_size;
        op.pos = make_float3((p[0] - domain.minimum[0]) / voxel, (p[1] - domain.minimum[1]) / voxel, (p[2] - domain.minimum[2]) / voxel);
        op.rot = make_float4(q[0], q[1], q[2], q[3]);
        op.scale = 1.f;

        if (const auto* ellipsoid = std::get_if<scene::Ellipsoid>(&shape.geometry)) {
            const auto& radii = ellipsoid->radii;
            if (radii[0] == radii[1] && radii[0] == radii[2]) {
                op.type = 0;
                op.params[0] = op.params[2] = static_cast<float>(radii[0] / voxel);
            } else {
                op.type = 10;
                for (int i = 0; i < 3; ++i) op.params[i] = static_cast<float>(radii[i] / voxel);
            }
        } else if (const auto* box = std::get_if<scene::Box>(&shape.geometry)) {
            op.type = 1;
            for (int i = 0; i < 3; ++i) op.params[i] = static_cast<float>(box->size[i] / voxel);
        } else if (const auto* mesh = std::get_if<scene::Mesh>(&shape.geometry)) {
            auto& cached = meshes[index];
            if (!cached || cached->mesh != *mesh) {
                if (cached) solver.synchronize();
                cached.emplace(*mesh, solver);
            }
            op.type = 18;
            op.mesh_texture = cached->distance.linear;
            op.params[0] = cached->origin.x;
            op.params[1] = cached->origin.y;
            op.params[2] = cached->origin.z;
            op.params[3] = 1.f / cached->distance.size.x;
            op.params[4] = 1.f / cached->distance.size.y;
            op.params[5] = 1.f / cached->distance.size.z;
            op.params[6] = cached->spacing / voxel;
        } else {
            const auto& solid = std::get<scene::AxialShape>(shape.geometry);
            const float radius = static_cast<float>(solid.radius / voxel);
            const float height = static_cast<float>(solid.height / voxel);
            switch (solid.kind) {
            case scene::AxialShape::Kind::cylinder:
                op.type = 5;
                op.params[0] = radius;
                op.params[1] = .5f * height;
                break;
            case scene::AxialShape::Kind::cone:
                op.type = 8;
                op.params[0] = radius;
                op.params[2] = .5f * height;
                break;
            case scene::AxialShape::Kind::capsule:
                op.type = 3;
                op.params[0] = height;
                op.params[1] = radius;
                break;
            }
        }
        return op;
    }

    std::pair<int, int> Simulation::append_union(std::span<const pyro::DistanceOp> shapes, std::span<const std::size_t> indices) {
        auto& emission_shapes = solver.scene.emission_shapes;
        const int start = static_cast<int>(emission_shapes.size());
        for (std::size_t i = 0; i < indices.size(); ++i) {
            emission_shapes.push_back(shapes[indices[i]]);
            if (i) emission_shapes.emplace_back().type = 200;
        }
        return std::pair(start, static_cast<int>(emission_shapes.size()) - start);
    }

    std::vector<pyro::Force> Simulation::compile_fields(std::span<const pyro::DistanceOp> shapes) {
        const auto& domain = scene.domain;
        const auto voxel = domain.voxel_size;
        const auto velocity_unit = voxel * 100.0;
        std::vector<pyro::Force> fields(scene.forces.size());
        std::size_t vorticle_slot = 0;
        for (std::size_t i = 0; i < fields.size(); ++i) {
            const auto& field = scene.forces[i];
            auto& force = fields[i];
            const auto& p = field.position;
            const auto& q = field.rotation;
            force.pos = make_float3((p[0] - domain.minimum[0]) / voxel, (p[1] - domain.minimum[1]) / voxel, (p[2] - domain.minimum[2]) / voxel);
            force.rot = make_float4(q[0], q[1], q[2], q[3]);
            if (const auto* vorticles = std::get_if<scene::VorticleField>(&field.field)) {
                if (vorticle_slot == solver.vorticles.size()) solver.vorticles.emplace_back(solver.stream, solver.pool);
                auto& system = solver.vorticles[vorticle_slot++];
                system.enabled = std::ranges::find(scene.domain.forces, i) != scene.domain.forces.end();
                auto& config = system.config;
                config.count = vorticles->count;
                config.seed = vorticles->seed;
                config.min_size = vorticles->diameter[0] / voxel;
                config.max_size = vorticles->diameter[1] / voxel;
                config.min_velocity = vorticles->speed[0];
                config.max_velocity = vorticles->speed[1];
                config.min_life = vorticles->lifetime[0];
                config.max_life = vorticles->lifetime[1];
                config.advection = vorticles->advection;
                config.damping = vorticles->damping;
                config.position = force.pos;
                config.rotation = force.rot;
                continue;
            }
            std::tie(force.start_shapes, force.num_shapes) = append_union(shapes, field.mask);
            // Pack smoke and constant weights alongside the scalar thresholds. TODO: REVIEW
            auto pack_weights = [](float low, float high) {
                return __half_as_ushort(__float2half(low)) | (static_cast<unsigned int>(__half_as_ushort(__float2half(high))) << 16);
            };
            force.weighting_params[0] = pack_weights(field.smoke_weight, 0.f);
            force.weighting_params[1] = pack_weights(0.f, field.constant_weight);
            force.weighting_params[2] = pack_weights(field.smoke_range[0] * 4., field.smoke_range[1] * 4.);
            force.weighting_params[3] = pack_weights(field.temperature_range[0] * .00025, field.temperature_range[1] * .00025);
            if (const auto* axis = std::get_if<scene::AxialForce>(&field.field)) {
                force.type = 1;
                force.params[0] = axis->push / velocity_unit;
                force.params[1] = axis->twist / velocity_unit;
                force.params[2] = axis->radial / velocity_unit;
                force.params[3] = 1.f;
                force.params[5] = 1.0 / axis->exponent;
                force.chaos_params[0] = voxel / axis->chaos_scale;
                force.chaos_params[1] = axis->chaos_rate;
                force.chaos_params[2] = axis->chaos;
                force.chaos_params[3] = static_cast<float>(axis->chaos_seed);
                force.params[4] = axis->falloff_distance > 0 ? 0.f : 1.f;
                force.params[6] = axis->falloff_distance > 0 ? axis->falloff_distance / voxel : 1.f;
                force.params[8] = -1.f;
            } else {
                const auto& noise = std::get<scene::NoiseForce>(field.field);
                force.type = 2;
                force.curl_noise = 1;
                force.scale = .5 * noise.wavelength / voxel;
                force.params[0] = std::bit_cast<float>((static_cast<unsigned int>(noise.octaves) << 24) | (noise.seed & 0xffffu));
                force.params[1] = 2.f;
                force.params[2] = .5f;
                force.params[3] = noise.amplitude / velocity_unit;
                force.params[7] = noise.animation_rate;
            }
        }
        return fields;
    }

    void Simulation::bind_volume_emitters(std::span<const pyro::DistanceOp> shapes, std::span<const pyro::Force> fields) {
        auto& inputs = solver.scene;
        auto append_forces = [&](const std::vector<std::size_t>& indices) {
            const int start = static_cast<int>(inputs.forces.size());
            for (const auto index : indices)
                if (!std::holds_alternative<scene::VorticleField>(scene.forces[index].field)) inputs.forces.push_back(fields[index]);
            return std::pair(start, static_cast<int>(inputs.forces.size()) - start);
        };
        std::tie(solver.config.source.start_forces, solver.config.source.num_forces) = append_forces(scene.domain.forces);
        inputs.particle_forces = inputs.forces;

        // ============================================================================
        // Bind Volume Emitters
        // ============================================================================
        auto noise_masks = shapes.subspan(scene.shapes.size());
        for (const auto& source : scene.emitters) {
            if (inputs.emitter_count == static_cast<int>(inputs.emitters.size())) throw std::runtime_error("Solver emitter capacity exceeded");
            const auto& emission          = source.emission;
            auto& emitter                 = inputs.emitters[inputs.emitter_count++];
            auto bind_channel = [&](const scene::EmissionChannel& channel, unsigned int bit, float& rate, float& strength, float& tightness, float& maximum) {
                if (channel.mode == scene::EmissionChannel::Mode::off) return;
                emitter.channel_mask |= bit;
                maximum = static_cast<float>(channel.maximum);
                if (channel.mode == scene::EmissionChannel::Mode::add) rate = static_cast<float>(channel.value);
                else {
                    strength = static_cast<float>(channel.value);
                    tightness = 1.f;
                }
            };
            bind_channel(emission.smoke, 1u, emitter.smoke_rate, emitter.smoke_strength, emitter.smoke_tightness, emitter.smoke_max);
            bind_channel(emission.temperature, 2u, emitter.temperature_rate, emitter.temperature_strength, emitter.temperature_tightness, emitter.temperature_max);
            bind_channel(emission.fuel, 4u, emitter.fuel_rate, emitter.fuel_strength, emitter.fuel_tightness, emitter.fuel_max);
            emitter.velocity_transfer     = static_cast<float>(emission.velocity_transfer);
            emitter.emit_active           = source.enabled ? 1.f : 0.f;
            emitter.emit_pulse_cycle      = static_cast<float>(emission.pulse_period);
            emitter.emit_pulse_active     = static_cast<float>(emission.pulse_duty_cycle);
            emitter.emission_smoothness   = static_cast<float>(emission.smoothness);
            std::tie(emitter.start_shapes, emitter.num_shapes) = append_union(shapes, source.shapes);
            if (source.noise) {
                inputs.emission_shapes.push_back(noise_masks.front());
                noise_masks = noise_masks.subspan(1);
                auto& intersection = inputs.emission_shapes.emplace_back();
                intersection.type = source.noise->smoothness > 0 ? 205 : 204;
                intersection.params[0] = source.noise->smoothness / scene.domain.voxel_size;
                emitter.num_shapes += 2;
            }
            std::tie(emitter.start_forces, emitter.num_forces) = append_forces(source.forces);
        }
    }

    void Simulation::bind_colliders(std::span<const pyro::DistanceOp> shapes) {
        auto& inputs = solver.scene;
        if (!scene.colliders.empty()) solver.config.advection.limit_voxels = scene.domain.limit_scalars.value_or(true);
        for (auto index : scene.colliders) {
            if (inputs.collider_count == static_cast<int>(inputs.colliders.size())) throw std::runtime_error("Solver collider capacity exceeded");
            if (!poses.empty()) {
                const auto& previous = poses[index];
                const auto& current = shapes[index];
                if (current.type != previous.type) throw std::runtime_error("A kinematic collider must retain its rigid shape");
                for (int i = 0; i < 4; ++i)
                    if (std::abs(current.params[i] - previous.params[i]) > 1e-5f * std::max(1.f, std::abs(previous.params[i]))) throw std::runtime_error("Animated collider scale is unsupported");
            }
            auto& collider = inputs.colliders[inputs.collider_count++];
            collider.collider_active = 1.f;
            collider.velocity_transfer_volume = collider.velocity_transfer_particle = 1.f;
            collider.flags = (1u << 4) | (1u << 5);
            collider.start_shapes = static_cast<int>(inputs.collision_shapes.size());
            collider.num_shapes = 1;
            inputs.collision_shapes.push_back(shapes[index]);
        }
    }

    void Simulation::bind_particle_emitters() {
        const auto& domain = scene.domain;
        const auto voxel = domain.voxel_size;
        auto& particles = solver.particles;
        particles.enabled = !scene.particle_emitters.empty();
        if (particles.enabled) {
            particles.minimum = make_float3(domain.minimum[0], domain.minimum[1], domain.minimum[2]);
            particles.maximum = make_float3(domain.minimum[0] + domain.size[0] * voxel, domain.minimum[1] + domain.size[1] * voxel, domain.minimum[2] + domain.size[2] * voxel);
            particles.dynamics.part_simulation_connected = 1.f;
        }
        auto previous = std::move(particles.sources);
        particles.sources.clear();
        for (const auto& source : scene.particle_emitters) {
            const auto& shape = scene.shapes[source.shape];
            pyro::ParticleSpawnConfig spawn{};
            const auto& p = shape.position;
            const auto& q = shape.rotation;
            spawn.spawn_position = spawn.spawn_previous_position = spawn.spawn_penultimate_position = make_float3(p[0], p[1], p[2]);
            spawn.spawn_rotation = spawn.spawn_previous_rotation = spawn.spawn_penultimate_rotation = make_float4(q[0], q[1], q[2], q[3]);
            if (!previous.empty()) {
                const auto& last = previous[particles.sources.size()].spawn;
                spawn.spawn_previous_position = last.spawn_position;
                spawn.spawn_penultimate_position = last.spawn_previous_position;
                spawn.spawn_previous_rotation = last.spawn_rotation;
                spawn.spawn_penultimate_rotation = last.spawn_previous_rotation;
            }
            if (const auto* ellipsoid = std::get_if<scene::Ellipsoid>(&shape.geometry)) {
                spawn.emission_type = 3;
                const auto& r = ellipsoid->radii;
                spawn.emission_ellipsoid_size = make_float3(r[0], r[1], r[2]);
            } else if (const auto* box = std::get_if<scene::Box>(&shape.geometry)) {
                spawn.emission_type = 1;
                spawn.emission_box_size = make_float3(.5 * box->size[0], .5 * box->size[1], .5 * box->size[2]);
            } else if (std::holds_alternative<scene::Mesh>(shape.geometry)) {
                const auto& mesh = *meshes[source.shape];
                spawn.emission_type = 16;
                spawn.mesh_texture = mesh.distance.linear;
                spawn.mesh_cells = mesh.cells.data();
                spawn.mesh_cell_count = mesh.cell_count;
                spawn.mesh_size = mesh.distance.size;
                spawn.mesh_origin = mesh.origin;
                spawn.mesh_spacing = mesh.spacing;
            } else {
                const auto& solid = std::get<scene::AxialShape>(shape.geometry);
                switch (solid.kind) {
                case scene::AxialShape::Kind::cylinder:
                    spawn.emission_type = 5;
                    spawn.emission_cylinder_height = solid.height;
                    spawn.emission_cylinder_radius = solid.radius;
                    break;
                case scene::AxialShape::Kind::cone:
                    spawn.emission_type = 14;
                    spawn.emission_box_size = make_float3(solid.radius, 0, .5 * solid.height);
                    break;
                case scene::AxialShape::Kind::capsule:
                    spawn.emission_type = 12;
                    spawn.emission_box_size = make_float3(solid.height, solid.radius, 0);
                    break;
                }
            }
            const auto& v = source.local_velocity;
            spawn.part_initial_velocity_type = 1;
            spawn.part_min_speed = spawn.part_max_speed = make_float3(v[0], v[1], v[2]);
            spawn.part_speed_scale = 1.f;
            spawn.particles_mass = .5 * (source.mass[0] + source.mass[1]);
            spawn.particles_mass_rnd = .5 * (source.mass[1] - source.mass[0]) / spawn.particles_mass;
            spawn.particles_physics = 1. - source.flow_coupling;
            spawn.particles_size = source.radius;
            spawn.particles_size_rnd = source.radius_variation ? source.radius_variation / source.radius : 0.f;
            spawn.particles_lifetime = source.lifetime;
            spawn.particles_lifetime_rnd = source.lifetime_variation ? source.lifetime_variation / source.lifetime : 0.f;
            spawn.emitter_seed = source.seed;
            spawn.particles_bounciness_min = source.restitution - source.restitution_variation;
            spawn.particles_bounciness_max = source.restitution + source.restitution_variation;
            spawn.particles_friction_min = source.friction[0];
            spawn.particles_friction_max = source.friction[1];
            spawn.part_inject_smoke = source.smoke_rate * domain.timestep;
            spawn.part_inject_fuel = source.fuel_rate * domain.timestep;
            spawn.part_inject_temperature_min = spawn.part_inject_temperature_max = source.temperature;
            spawn.particles_initial_color = make_float4(1, 1, 1, 1);
            spawn.particles_alpha = 1.f;
            spawn.inject_components = source.smoke_rate != 0 || source.temperature != 0 || source.fuel_rate != 0;
            particles.inject |= spawn.inject_components;
            pyro::ParticleEmitter physics{};
            physics.part_gravity_intensity = source.gravity;
            physics.part_velocity_damping = source.velocity_damping;
            physics.part_ground_type = source.ground_collision ? 3 : 0;
            particles.sources.emplace_back(spawn, physics, static_cast<float>(source.rate), 0.f, true, false);
        }
    }
}
