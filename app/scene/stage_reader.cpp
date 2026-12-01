/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-12-01
 */

module;
#include "scene.hpp"
#include <pxr/usd/usd/stage.h>
#include <pxr/base/gf/camera.h>
#include <pxr/base/gf/frustum.h>
#include <pxr/base/gf/rotation.h>
#include <pxr/usd/usd/primRange.h>
#include <pxr/usd/usd/relationship.h>
#include <pxr/usd/usdGeom/camera.h>
#include <pxr/usd/usdGeom/capsule.h>
#include <pxr/usd/usdGeom/cone.h>
#include <pxr/usd/usdGeom/cube.h>
#include <pxr/usd/usdGeom/cylinder.h>
#include <pxr/usd/usdGeom/metrics.h>
#include <pxr/usd/usdGeom/mesh.h>
#include <pxr/usd/usdGeom/sphere.h>
#include <pxr/usd/usdGeom/xformCache.h>
#include <pxr/usd/usdLux/blackbody.h>
#include <pxr/usd/usdLux/distantLight.h>
#include <pxr/usd/usdLux/sphereLight.h>
#include <pxr/usd/usdLux/domeLight.h>
#include <pxr/usd/usdLux/shapingAPI.h>
#include <pxr/usd/usdShade/materialBindingAPI.h>
#include <pxr/usd/usdPhysics/collisionAPI.h>
#include <pxr/usd/usdPhysics/rigidBodyAPI.h>
#include <pxr/usd/usdRender/settings.h>
module scene.stage_reader;
import std;
import scene.document;

namespace scene {
    static std::array<double, 3> components(const auto& v) { return {v[0], v[1], v[2]}; }

    StageReader::StageReader(const Document& document)
        : stage(document.stage),
          time(stage->GetStartTimeCode()),
          basis(1), transforms(time) {
        if (pxr::UsdGeomGetStageUpAxis(stage) == pxr::UsdGeomTokens->y) basis.SetRotate(pxr::GfRotation(pxr::GfVec3d::XAxis(), 90));
        basis *= pxr::GfMatrix4d().SetScale(pxr::UsdGeomGetStageMetersPerUnit(stage));
        for (const auto& prim : stage->Traverse(pxr::UsdTraverseInstanceProxies())) {
            if (prim.HasAPI<pxr::UsdLuxLightAPI>()) lights.push_back(prim);
            if (prim.HasAttribute(pxr::TfToken("pyro:resolution"))) {
                if (domain_prim) throw std::runtime_error("The solver supports one Pyro domain per stage");
                domain_prim = prim;
            } else if (!prim.HasAPI<pxr::UsdPhysicsCollisionAPI>() && !prim.HasRelationship(pxr::TfToken("pyro:sourceGeometry")) &&
                       prim.GetAuthoredPropertiesInNamespace("pyro:emitter").empty() && prim.GetAuthoredPropertiesInNamespace("pyro:particle").empty()) continue;
            simulation_objects.push_back(prim);
        }
    }

    void StageReader::set_time(double seconds) {
        time = pxr::UsdTimeCode(stage->GetStartTimeCode() + seconds * stage->GetTimeCodesPerSecond());
        transforms.SetTime(time);
    }

    std::optional<Scene> StageReader::read_simulation() {
        varying = false;
        Scene result{};
        if (!domain_prim) return std::nullopt;
        std::map<pxr::SdfPath, std::size_t> shape_indices;
        auto bind_shape = [&](const pxr::UsdPrim& prim) {
            auto [entry, inserted] = shape_indices.try_emplace(prim.GetPath(), result.shapes.size());
            if (inserted) result.shapes.push_back(read_shape(prim));
            return entry->second;
        };

        // ============================================================================
        // Resolve Shared Field Objects and Geometry Masks
        // ============================================================================
        std::map<pxr::SdfPath, std::size_t> force_indices;
        auto bind_forces = [&](const pxr::UsdPrim& owner) {
            std::vector<std::size_t> bindings;
            for (const auto& prim : targets(owner, "pyro:forces")) {
                auto [entry, inserted] = force_indices.try_emplace(prim.GetPath(), result.forces.size());
                if (setting(prim, "pyro:field:enabled", true)) bindings.push_back(entry->second);
                if (!inserted) continue;
                auto& force = result.forces.emplace_back();
                const auto world = world_transform(prim);
                const double scale = world.GetRow3(0).GetLength();
                pxr::GfMatrix4d rotation(1);
                for (int axis = 0; axis < 3; ++axis) rotation.SetRow3(axis, world.GetRow3(axis) / scale);
                if (!pxr::GfIsClose(rotation.GetDeterminant(), 1.0, 1e-7) || !pxr::GfIsClose(rotation * rotation.GetTranspose(), pxr::GfMatrix4d(1), 1e-7)) throw std::runtime_error("Pyro field requires a uniformly scaled rotation: " + prim.GetPath().GetString());
                const auto quat = rotation.ExtractRotationQuat().GetNormalized();
                const auto& v = quat.GetImaginary();
                force.position = components(world.ExtractTranslation());
                force.rotation = {v[0], v[1], v[2], quat.GetReal()};
                for (const auto& shape : targets(prim, "pyro:maskGeometry")) force.mask.push_back(bind_shape(shape));
                force.smoke_weight = setting(prim, "pyro:field:smokeWeight", 0.0);
                force.constant_weight = setting(prim, "pyro:field:constantWeight", 1.0);
                const auto smoke_range = setting(prim, "pyro:field:smokeRange", pxr::GfVec2d(0, std::numeric_limits<double>::infinity()));
                const auto temperature_range = setting(prim, "pyro:field:temperatureRange", pxr::GfVec2d(0, std::numeric_limits<double>::infinity()));
                force.smoke_range = {smoke_range[0], smoke_range[1]};
                force.temperature_range = {temperature_range[0], temperature_range[1]};
                const double strength = setting(prim, "pyro:field:intensity", 1.0);
                const auto type = static_value<pxr::TfToken>(prim.GetAttribute(pxr::TfToken("pyro:field:type")));
                if (type == "axial") {
                    force.field = AxialForce{strength * scale * setting(prim, "pyro:field:push", 0.0), strength * scale * setting(prim, "pyro:field:twist", 0.0), strength * scale * setting(prim, "pyro:field:radial", 0.0), scale * setting(prim, "pyro:field:falloffDistance", 0.0), setting(prim, "pyro:field:falloffExponent", 1.0),
                        setting(prim, "pyro:field:chaos", 0.0), scale * setting(prim, "pyro:field:chaosScale", 1.0), setting(prim, "pyro:field:chaosRate", 0.0), setting(prim, "pyro:field:chaosSeed", 0)};
                } else if (type == "noise") {
                    force.field = NoiseForce{strength * scale * setting(prim, "pyro:field:amplitude", 1.0), scale * setting(prim, "pyro:field:wavelength", 1.0), setting(prim, "pyro:field:animationRate", 0.0), setting(prim, "pyro:field:seed", 0), setting(prim, "pyro:field:octaves", 1)};
                } else if (type == "vorticles") {
                    const auto diameter = setting(prim, "pyro:field:diameter", pxr::GfVec2d(1)) * scale;
                    const auto speed = setting(prim, "pyro:field:speed", pxr::GfVec2d(1)) * strength;
                    const auto life = setting(prim, "pyro:field:lifetime", pxr::GfVec2d(1));
                    force.field = VorticleField{setting(prim, "pyro:field:count", 50), setting(prim, "pyro:field:seed", 0),
                        {diameter[0], diameter[1]}, {speed[0], speed[1]}, {life[0], life[1]}, setting(prim, "pyro:field:advection", .5), setting(prim, "pyro:field:damping", .5)};
                } else throw std::runtime_error("Unsupported Pyro field type: " + type.GetString());
            }
            return bindings;
        };
        for (const auto& prim : simulation_objects) {
            auto attr       = [&](const char* name) { return prim.GetAttribute(pxr::TfToken(name)); };
            auto resolution = attr("pyro:resolution");

            // ============================================================================
            // Axis-Aligned Simulation Domain
            // ============================================================================
            if (resolution) {
                for (auto parent = prim; !parent.IsPseudoRoot(); parent = parent.GetParent()) {
                    if (transforms.TransformMightBeTimeVarying(parent)) throw std::runtime_error("Animated simulation domain: " + parent.GetPath().GetString());
                    if (transforms.GetResetXformStack(parent)) break;
                }
                const auto transform = world_transform(prim);
                const auto origin    = transform.ExtractTranslation();
                const double scale   = transform.GetRow3(0).GetLength();
                for (int i = 0; i < 3; ++i) {
                    const auto axis = transform.GetRow3(i);
                    if (scale == 0 || !pxr::GfIsClose(axis.GetLength(), scale, 1e-7 * scale) || std::abs(pxr::GfDot(axis, transform.GetRow3((i + 1) % 3))) > 1e-7 * scale * scale) throw std::runtime_error("Pyro domain requires a uniform scale without shear: " + prim.GetPath().GetString());
                }
                auto counts       = static_value<pxr::GfVec3i>(resolution);
                auto& domain      = result.domain;
                result.frozen = setting(prim, "pyro:frozen", false);
                auto& output = result.output;
                const auto filter = setting(prim, "pyro:output:filter", pxr::TfToken("none"));
                if (filter == "smooth") output.filter = VolumeOutput::Filter::smooth;
                else if (filter == "sharpen") output.filter = VolumeOutput::Filter::sharpen;
                else if (filter == "dilate") output.filter = VolumeOutput::Filter::dilate;
                else if (filter != "none") throw std::runtime_error("Unknown volume filter: " + filter.GetString());
                output.gain = setting(prim, "pyro:output:densityGain", 1.f);
                output.cutoff = setting(prim, "pyro:output:densityCutoff", 0.f);
                output.maximum = setting(prim, "pyro:output:densityMax", 1.f);
                output.border_width = static_cast<float>(scale * setting(prim, "pyro:output:borderWidth", 0.f));
                output.mask_feather = static_cast<float>(scale * setting(prim, "pyro:output:maskFeather", 0.f));
                for (const auto& shape : targets(prim, "pyro:output:maskGeometry")) output.mask.push_back(bind_shape(shape));
                domain.forces = bind_forces(prim);
                domain.minimum    = components(origin);
                domain.voxel_size = scale * static_value<double>(attr("pyro:voxelSize"));
                domain.timestep   = static_value<double>(attr("pyro:timeStep"));
                domain.upscale    = static_value<int>(attr("pyro:upscale"));
                if (const auto backtrace = attr("pyro:advection:backtrace")) {
                    constexpr std::array<std::string_view, 3> methods{"euler", "heun", "rk4"};
                    const auto method = static_value<pxr::TfToken>(backtrace);
                    const auto it = std::ranges::find(methods, method.GetString());
                    if (it == methods.end()) throw std::runtime_error("Unknown advection backtrace method: " + method.GetString());
                    domain.backtrace_order = static_cast<int>(it - methods.begin());
                }
                if (const auto limit = attr("pyro:advection:limitScalars")) domain.limit_scalars = static_value<bool>(limit);
                domain.gravity_scale = static_value<double>(attr("pyro:gravityScale"));
                domain.buoyancy = setting(prim, "pyro:buoyancy", .4);
                domain.smoke_loss = setting(prim, "pyro:smokeLossPerSecond", .15516667);
                domain.temperature_loss = setting(prim, "pyro:temperatureLossPerSecond", .32);
                domain.vorticity = static_value<double>(attr("pyro:vorticity"));
                const auto range = static_value<pxr::GfVec2d>(attr("pyro:vorticitySmokeRange"));
                domain.vorticity_smoke_range = {range[0], range[1]};
                constexpr std::array<std::string_view, 6> faces{"xMin", "xMax", "yMin", "yMax", "zMin", "zMax"};
                std::array<bool, 6> closed{};
                if (const auto authored = attr("pyro:closedFaces")) {
                    for (const auto& face : static_value<pxr::VtTokenArray>(authored)) {
                        const auto it = std::ranges::find(faces, face.GetString());
                        if (it == faces.end()) throw std::runtime_error("Unknown closed domain face: " + face.GetString());
                        closed[it - faces.begin()] = true;
                    }
                }
                for (int i = 0; i < 3; ++i) {
                    auto axis = transform.GetRow3(i) / scale;
                    int j     = 0;
                    while (j < 3 && std::abs(axis[j]) < 1.0 - 1e-10) ++j;
                    if (j == 3) throw std::runtime_error("Pyro domain axes must align with the world grid: " + prim.GetPath().GetString());
                    domain.size[j] = static_cast<unsigned int>(counts[i]);
                    const int low = axis[j] < 0 ? 1 : 0;
                    domain.closed_faces[j][low] = closed[2 * i];
                    domain.closed_faces[j][1 - low] = closed[2 * i + 1];
                    if (axis[j] < 0) domain.minimum[j] -= counts[i] * domain.voxel_size;
                }
            }

            // ============================================================================
            // Bind Source Geometry to Volume Emitters TODO: REVIEW
            // ============================================================================
            const auto source_geometry = prim.GetRelationship(pxr::TfToken("pyro:sourceGeometry"));
            if (source_geometry || !prim.GetAuthoredPropertiesInNamespace("pyro:emitter").empty()) {
                auto& emitter = result.emitters.emplace_back();
                emitter.enabled = setting(prim, "pyro:emitter:enabled", true);
                for (const auto& target : targets(prim, "pyro:sourceGeometry")) emitter.shapes.push_back(bind_shape(target));
                if (emitter.shapes.empty()) throw std::runtime_error("Pyro emitter requires source geometry: " + prim.GetPath().GetString());
                emitter.forces = bind_forces(prim);
                if (const auto wavelength = attr("pyro:emitter:noise:wavelength")) {
                    const auto frame = world_transform(prim);
                    const double scale = frame.GetRow3(0).GetLength();
                    const auto rotation = frame.RemoveScaleShear().ExtractRotationQuat().GetNormalized();
                    const auto v = rotation.GetImaginary();
                    emitter.noise = EmissionMask{scale * value<double>(wavelength), setting(prim, "pyro:emitter:noise:gain", .5),
                        setting(prim, "pyro:emitter:noise:animationRate", 0.0), scale * setting(prim, "pyro:emitter:noise:smoothness", 0.0),
                        setting(prim, "pyro:emitter:noise:octaves", 1), setting(prim, "pyro:emitter:noise:seed", 0),
                        components(frame.ExtractTranslation()), {v[0], v[1], v[2], rotation.GetReal()}};
                }
                emitter.emission = {
                    .smoke = read_channel(prim, "smoke"),
                    .temperature = read_channel(prim, "temperature"),
                    .fuel = read_channel(prim, "fuel"),
                    .smoothness = setting(prim, "pyro:emitter:smoothness", 0.0),
                    .velocity_transfer = setting(prim, "pyro:emitter:velocityTransfer", 0.0),
                    .pulse_period = setting(prim, "pyro:emitter:pulsePeriod", 1.0),
                    .pulse_duty_cycle = setting(prim, "pyro:emitter:pulseDutyCycle", 1.0)
                };
            }

            // ============================================================================
            // Bind Particle Sources and Injection Channels
            // ============================================================================
            if (!prim.GetAuthoredPropertiesInNamespace("pyro:particle").empty()) {
                const auto shapes = targets(prim, "pyro:particle:sourceGeometry");
                if (shapes.size() != 1) throw std::runtime_error("Particle emitter requires one source geometry: " + prim.GetPath().GetString());
                const auto index = bind_shape(shapes.front());
                const auto& q = result.shapes[index].rotation;
                const auto frame = world_transform(prim);
                const auto velocity = frame.TransformDir(setting(prim, "pyro:particle:initialVelocity", pxr::GfVec3d(0)));
                const auto local = pxr::GfRotation(pxr::GfQuatd(q[3], {q[0], q[1], q[2]})).GetInverse().TransformDir(velocity);
                const auto units = pxr::UsdGeomGetStageMetersPerUnit(stage);
                const auto friction = setting(prim, "pyro:particle:frictionRange", pxr::GfVec2d(0));
                const auto mass = setting(prim, "pyro:particle:massRange", pxr::GfVec2d(1));
                result.particle_emitters.push_back({
                    .shape = index, .local_velocity = components(local),
                    .rate = setting(prim, "pyro:particle:enabled", true) ? setting(prim, "pyro:particle:rate", 60.0) : 0.0,
                    .lifetime = setting(prim, "pyro:particle:lifetime", 1.0),
                    .lifetime_variation = setting(prim, "pyro:particle:lifetimeVariation", 0.0),
                    .radius = units * setting(prim, "pyro:particle:radius", 0.1),
                    .radius_variation = units * setting(prim, "pyro:particle:radiusVariation", 0.0),
                    .gravity = units * setting(prim, "pyro:particle:gravity", 0.0),
                    .restitution = setting(prim, "pyro:particle:restitution", 0.0),
                    .restitution_variation = setting(prim, "pyro:particle:restitutionVariation", 0.0),
                    .velocity_damping = setting(prim, "pyro:particle:velocityDamping", 0.0),
                    .flow_coupling = setting(prim, "pyro:particle:flowCoupling", 0.0),
                    .friction = {friction[0], friction[1]}, .mass = {mass[0], mass[1]},
                    .ground_collision = setting(prim, "pyro:particle:groundCollision", false),
                    .smoke_rate = setting(prim, "pyro:particle:inject:smokeRate", 0.0),
                    .temperature = setting(prim, "pyro:particle:inject:temperature", 0.0),
                    .fuel_rate = setting(prim, "pyro:particle:inject:fuelRate", 0.0),
                    .light_color = components(setting(prim, "pyro:particle:light:color", pxr::GfVec3f(1))),
                    .light_gain = setting(prim, "pyro:particle:light:gain", 1.0),
                    .light_enabled = setting(prim, "pyro:particle:light:enabled", false),
                    .seed = setting(prim, "pyro:particle:seed", 0)
                });
            }

            // ============================================================================
            // USD Physics Colliders TODO: REVIEW
            // ============================================================================
            if (prim.HasAPI<pxr::UsdPhysicsCollisionAPI>()) {
                const pxr::UsdPhysicsCollisionAPI collision(prim);
                const auto shape = bind_shape(prim);
                if (!value<bool>(collision.GetCollisionEnabledAttr())) continue;
                for (auto parent = prim; !parent.IsPseudoRoot(); parent = parent.GetParent()) {
                    const pxr::UsdPhysicsRigidBodyAPI body(parent);
                    if (body && value<bool>(body.GetRigidBodyEnabledAttr()) && !value<bool>(body.GetKinematicEnabledAttr())) throw std::runtime_error("Dynamic rigid-body simulation is unsupported: " + parent.GetPath().GetString());
                }
                result.colliders.push_back(shape);
            }
        }
        simulation_animated = varying;
        return result;
    }

    const RenderSettings& StageReader::read_render_settings() {
        if (render_settings && (!render_animated || time == render_time)) return *render_settings;
        varying = false;
        RenderSettings result{};
        const auto settings = pxr::UsdRenderSettings::GetStageRenderSettings(stage);
        if (!settings) throw std::runtime_error("Rendering requires an active RenderSettings prim (renderSettingsPrimPath)");
        const auto resolution = value<pxr::GfVec2i>(settings.GetResolutionAttr());
        result.resolution     = {static_cast<unsigned int>(resolution[0]), static_cast<unsigned int>(resolution[1])};
        result.pixel_aspect   = value<float>(settings.GetPixelAspectRatioAttr());
        const auto policy     = value<pxr::TfToken>(settings.GetAspectRatioConformPolicyAttr());
        if (policy == pxr::UsdRenderTokens->expandAperture) result.aperture_policy = AperturePolicy::expand;
        else if (policy == pxr::UsdRenderTokens->cropAperture) result.aperture_policy = AperturePolicy::crop;
        else if (policy == pxr::UsdRenderTokens->adjustApertureWidth) result.aperture_policy = AperturePolicy::adjust_width;
        else if (policy == pxr::UsdRenderTokens->adjustApertureHeight) result.aperture_policy = AperturePolicy::adjust_height;
        else if (policy == pxr::UsdRenderTokens->adjustPixelAspectRatio) result.aperture_policy = AperturePolicy::adjust_pixel_aspect;
        else throw std::runtime_error("Unknown aperture conform policy: " + policy.GetString());

        // ============================================================================
        // Composed Camera and Projection
        // ============================================================================
        pxr::SdfPathVector cameras;
        settings.GetCameraRel().GetForwardedTargets(&cameras);
        if (cameras.size() != 1) throw std::runtime_error("RenderSettings requires one camera target");
        const auto camera = pxr::UsdGeomCamera::Get(stage, cameras.front());
        if (!camera) throw std::runtime_error("Invalid render camera: " + cameras.front().GetString());
        for (const auto& attr : camera.GetPrim().GetAttributes()) varying |= attr.ValueMightBeTimeVarying();
        world_transform(camera.GetPrim());
        const auto authored = camera.GetCamera(time);
        const auto frustum  = authored.GetFrustum();
        pxr::GfVec3d right, up, forward;
        frustum.ComputeViewFrame(&right, &up, &forward);
        auto& view         = result.camera;
        view.eye           = components(basis.Transform(frustum.GetPosition()));
        view.right         = components(basis.TransformDir(right).GetNormalized());
        view.up            = components(basis.TransformDir(up).GetNormalized());
        view.forward       = components(basis.TransformDir(forward).GetNormalized());
        const double meters = pxr::UsdGeomGetStageMetersPerUnit(stage);
        const auto clip = authored.GetClippingRange();
        view.clipping = {meters * clip.GetMin(), meters * clip.GetMax()};
        view.orthographic  = authored.GetProjection() == pxr::GfCamera::Orthographic;
        const double units = view.orthographic ? pxr::UsdGeomGetStageMetersPerUnit(stage) : 1.0;
        auto half          = frustum.GetWindow().GetSize() * (.5 * units);
        auto offset        = frustum.GetWindow().GetMidpoint() * units;
        view.half_aperture = {half[0], half[1]};
        view.offset        = {offset[0], offset[1]};

        // ============================================================================
        // Sky and Ground
        // ============================================================================
        const auto render = settings.GetPrim();
        result.background_color = components(setting(render, "pyro:backgroundColor", pxr::GfVec3f(.06f)));
        const auto sun = targets(render, "pyro:sky:sun");
        if (!sun.empty()) {
            if (sun.size() != 1 || !sun.front().IsA<pxr::UsdLuxDistantLight>()) throw std::runtime_error("pyro:sky:sun requires one DistantLight target");
            auto& sky = result.atmosphere.emplace();
            sky.color = components(setting(render, "pyro:sky:color", pxr::GfVec3f(.19f, .39f, 1.f)));
            sky.intensity = setting(render, "pyro:sky:intensity", .75f);
            sky.rayleigh = setting(render, "pyro:sky:rayleigh", .1f);
            sky.mie = setting(render, "pyro:sky:mie", .025f);
        }
        const auto ground_style = setting(render, "pyro:ground:style", pxr::TfToken("none"));
        if (ground_style == "grid") {
            auto& grid = result.ground_grid.emplace();
            grid.spacing = meters * setting(render, "pyro:ground:spacing", 2.f);
            grid.offset = meters * setting(render, "pyro:ground:offset", 0.f);
            grid.lit_radius = meters * setting(render, "pyro:ground:litRadius", 50000.f);
            grid.shadow = setting(render, "pyro:ground:shadow", 1.f);
        } else if (ground_style != "none") throw std::runtime_error("Unknown ground style: " + ground_style.GetString());

        // ============================================================================
        // Scene Lights and Render Settings TODO: REVIEW
        // ============================================================================
        for (const auto& prim : lights) {
            const pxr::UsdLuxLightAPI api(prim);
            const pxr::UsdGeomImageable imageable(prim);
            for (auto ancestor = prim; !ancestor.IsPseudoRoot(); ancestor = ancestor.GetParent()) {
                const pxr::UsdGeomImageable parent(ancestor);
                if (parent) varying |= parent.GetVisibilityAttr().ValueMightBeTimeVarying();
            }
            if (imageable.ComputeVisibility(time) == pxr::UsdGeomTokens->invisible) continue;
            const auto world = world_transform(prim);
            Light light{};
            if (prim.IsA<pxr::UsdLuxDistantLight>()) light.kind = Light::Kind::distant;
            else if (const pxr::UsdLuxSphereLight sphere{prim}) {
                light.kind = Light::Kind::point;
                light.radius = value<bool>(sphere.GetTreatAsPointAttr()) ? 0.0 : value<float>(sphere.GetRadiusAttr()) * world.GetRow3(0).GetLength();
                if (prim.HasAPI<pxr::UsdLuxShapingAPI>()) {
                    const pxr::UsdLuxShapingAPI shaping(prim);
                    light.kind = Light::Kind::spot;
                    light.cone_angle = value<float>(shaping.GetShapingConeAngleAttr());
                    light.softness = value<float>(shaping.GetShapingConeSoftnessAttr());
                }
            } else if (const pxr::UsdLuxDomeLight dome{prim}) {
                light.kind = Light::Kind::dome;
                varying |= dome.GetTextureFileAttr().ValueMightBeTimeVarying();
                pxr::SdfAssetPath texture;
                if (dome.GetTextureFileAttr().Get(&texture, time) && !texture.GetAssetPath().empty()) throw std::runtime_error("Textured DomeLight is unsupported: " + prim.GetPath().GetString());
            } else throw std::runtime_error("Unsupported light: " + prim.GetPath().GetString());
            const auto direction = world.TransformDir(pxr::GfVec3d::ZAxis()).GetNormalized();
            constexpr double degrees = 180.0 / std::numbers::pi;
            light.azimuth = degrees * std::atan2(direction[0], direction[1]);
            light.elevation = degrees * std::asin(std::clamp(direction[2], -1.0, 1.0));
            light.position = components(world.ExtractTranslation());
            light.intensity = value<float>(api.GetIntensityAttr()) * std::exp2(value<float>(api.GetExposureAttr()));
            auto color = value<pxr::GfVec3f>(api.GetColorAttr());
            if (value<bool>(api.GetEnableColorTemperatureAttr())) color = pxr::GfCompMult(color, pxr::UsdLuxBlackbodyTemperatureAsRgb(value<float>(api.GetColorTemperatureAttr())));
            light.color = components(color);
            light.sky_color_weight = setting(prim, "pyro:sky:colorWeight", 0.f);
            if (!sun.empty() && prim == sun.front()) result.atmosphere->sun = result.lights.size();
            result.lights.push_back(light);
        }
        result.exposure = setting(render, "pyro:exposure", 0.f);
        result.bloom = setting(render, "pyro:bloom", 0.f);
        result.step_length = setting(render, "pyro:volumeStep", .5f);
        const auto quality = setting(render, "pyro:quality", pxr::TfToken("final"));
        if (quality != "final" && quality != "preview") throw std::runtime_error("Unknown render quality: " + quality.GetString());
        result.preview = quality == "preview";

        // ============================================================================
        // Resolve the Domain Volume Material
        // ============================================================================
        const auto material = pxr::UsdShadeMaterialBindingAPI(domain_prim).ComputeBoundMaterial();
        if (material && material.GetVolumeOutput(pxr::TfToken("pyro"))) {
            const auto shader = material.ComputeVolumeSource(pxr::TfToken("pyro"));
            if (!shader || value<pxr::TfToken>(shader.GetIdAttr()) != "PyroVolume") throw std::runtime_error("Unsupported Pyro volume material: " + material.GetPath().GetString());
            const auto prim = shader.GetPrim();
            result.smoke_color = components(setting(prim, "inputs:smokeColor", pxr::GfVec3f(.72f)));
            result.extinction_color = components(setting(prim, "inputs:extinctionColor", pxr::GfVec3f(.5f)));
            result.fire_intensity = setting(prim, "inputs:fireIntensity", 0.f);
            result.shadow_scattering = setting(prim, "inputs:shadowScattering", .5f);
            result.shadow_intensity = setting(prim, "inputs:shadowIntensity", 1.f);
            result.scattering = setting(prim, "inputs:scattering", 1.f);
            auto read_ramp = [&](const std::string& prefix, ColorRamp& ramp) {
                const auto attr = prim.GetAttribute(pxr::TfToken(prefix + "Positions"));
                if (!attr) return;
                const auto positions = value<pxr::VtFloatArray>(attr);
                const auto colors = value<pxr::VtVec3fArray>(prim.GetAttribute(pxr::TfToken(prefix + "Colors")));
                ramp.positions.assign(positions.begin(), positions.end());
                for (const auto& color : colors) ramp.colors.push_back(components(color));
                const auto interpolation = setting(prim, (prefix + "Interpolation").c_str(), pxr::TfToken("linear"));
                if (interpolation != "held" && interpolation != "linear") throw std::runtime_error("Unknown color ramp interpolation: " + interpolation.GetString());
                ramp.held = interpolation == "held";
            };
            read_ramp("inputs:smokeRamp", result.smoke_ramp);
            read_ramp("inputs:fireRamp", result.fire_ramp);
        }
        render_animated = varying;
        render_time = time;
        render_settings = std::move(result);
        return *render_settings;
    }

    pxr::GfMatrix4d StageReader::world_transform(const pxr::UsdPrim& prim) {
        for (auto parent = prim; !parent.IsPseudoRoot(); parent = parent.GetParent()) {
            varying |= transforms.TransformMightBeTimeVarying(parent);
            if (transforms.GetResetXformStack(parent)) break;
        }
        return transforms.GetLocalToWorldTransform(prim) * basis;
    }

    std::vector<pxr::UsdPrim> StageReader::targets(const pxr::UsdPrim& prim, const char* name) const {
        pxr::SdfPathVector paths;
        if (const auto rel = prim.GetRelationship(pxr::TfToken(name))) {
            if (!rel.GetForwardedTargets(&paths)) throw std::runtime_error("Cannot resolve relationship: " + rel.GetPath().GetString());
        }
        std::vector<pxr::UsdPrim> objects;
        for (const auto& path : paths) {
            auto target = stage->GetPrimAtPath(path);
            if (!target || !path.IsPrimPath()) throw std::runtime_error("Invalid Pyro relationship target: " + path.GetString());
            objects.push_back(target);
        }
        return objects;
    }

    template <typename T>
    T StageReader::value(const pxr::UsdAttribute& attribute) const {
        varying |= attribute && attribute.ValueMightBeTimeVarying();
        T result;
        if (!attribute.Get(&result, time)) throw std::runtime_error("Cannot read USD attribute: " + attribute.GetPath().GetString());
        return result;
    }

    template <typename T>
    T StageReader::static_value(const pxr::UsdAttribute& attribute) const {
        if (attribute && attribute.ValueMightBeTimeVarying()) throw std::runtime_error("Animated simulation attribute is unsupported: " + attribute.GetPath().GetString());
        return value<T>(attribute);
    }

    template <typename T>
    T StageReader::setting(const pxr::UsdPrim& prim, const char* name, T initial) const {
        const auto attribute = prim.GetAttribute(pxr::TfToken(name));
        return attribute ? value<T>(attribute) : initial;
    }

    EmissionChannel StageReader::read_channel(const pxr::UsdPrim& prim, const char* name) const {
        const std::string prefix = std::string("pyro:emitter:") + name + ":";
        auto attr = [&](const char* key) { return prim.GetAttribute(pxr::TfToken(prefix + key)); };
        const auto mode_attr = attr("mode");
        if (!mode_attr) return {};
        const auto mode = static_value<pxr::TfToken>(mode_attr);
        if (mode == "off") return {};
        if (mode == "set") return {EmissionChannel::Mode::set, value<double>(attr("value")), std::numeric_limits<double>::infinity()};
        if (mode != "add") throw std::runtime_error("Unknown emission mode '" + mode.GetString() + "' on " + mode_attr.GetPath().GetString());
        const auto maximum = attr("max");
        return {EmissionChannel::Mode::add, value<double>(attr("rate")), maximum ? value<double>(maximum) : std::numeric_limits<double>::infinity()};
    }

    Shape StageReader::read_shape(const pxr::UsdPrim& prim) {
        const auto world = world_transform(prim);
        // ============================================================================
        // Resolve Primitive Dimensions in Local Space
        // ============================================================================
        Shape shape{};
        pxr::TfToken axis = pxr::UsdGeomTokens->z;
        if (const pxr::UsdGeomSphere sphere{prim}) {
            const double radius = static_value<double>(sphere.GetRadiusAttr());
            shape.geometry = Ellipsoid{{radius, radius, radius}};
        } else if (const pxr::UsdGeomCube cube{prim}) {
            const double size = static_value<double>(cube.GetSizeAttr());
            shape.geometry = Box{{size, size, size}};
        } else if (const pxr::UsdGeomMesh mesh{prim}) {
            auto& topology = meshes[prim.GetPath()];
            if (!topology) {
                if (static_value<pxr::TfToken>(mesh.GetSubdivisionSchemeAttr()) != pxr::UsdGeomTokens->none) throw std::runtime_error("Simulation mesh requires polygonal subdivisionScheme = none: " + prim.GetPath().GetString());
                topology = std::make_shared<MeshTopology>();
                for (const auto& p : static_value<pxr::VtVec3fArray>(mesh.GetPointsAttr())) topology->points.push_back({p[0], p[1], p[2]});
                const auto counts = static_value<pxr::VtIntArray>(mesh.GetFaceVertexCountsAttr());
                const auto indices = static_value<pxr::VtIntArray>(mesh.GetFaceVertexIndicesAttr());
                topology->face_counts.assign(counts.begin(), counts.end());
                topology->indices.assign(indices.begin(), indices.end());
            }
            shape.geometry = Mesh{topology};
        } else {
            auto read_axial = [&](const auto& solid, AxialShape::Kind kind) {
                axis = static_value<pxr::TfToken>(solid.GetAxisAttr());
                return AxialShape{kind, static_value<double>(solid.GetRadiusAttr()), static_value<double>(solid.GetHeightAttr())};
            };
            if (const pxr::UsdGeomCylinder cylinder{prim}) shape.geometry = read_axial(cylinder, AxialShape::Kind::cylinder);
            else if (const pxr::UsdGeomCone cone{prim}) shape.geometry = read_axial(cone, AxialShape::Kind::cone);
            else if (const pxr::UsdGeomCapsule capsule{prim}) {
                const auto solid = read_axial(capsule, AxialShape::Kind::capsule);
                if (solid.height == 0) shape.geometry = Ellipsoid{{solid.radius, solid.radius, solid.radius}};
                else shape.geometry = solid;
            } else throw std::runtime_error("Unsupported Pyro geometry: " + prim.GetPath().GetString() + " (" + prim.GetTypeName().GetString() + ")");
        }

        // ============================================================================
        // Express the Composed Transform in the Solver's Z-Axis Frame
        // Keep mesh reflections in the vertex scale and express the rigid pose as a proper rotation. TODO: REVIEW
        // ============================================================================
        int spine = 2;
        if (axis == pxr::UsdGeomTokens->x) spine = 0;
        else if (axis == pxr::UsdGeomTokens->y) spine = 1;
        else if (axis != pxr::UsdGeomTokens->z) throw std::runtime_error("Unsupported geometry axis: " + prim.GetPath().GetString());
        pxr::GfMatrix4d rotation(1);
        pxr::GfVec3d scale;
        for (int i = 0; i < 3; ++i) {
            const auto row = world.GetRow3((spine + 1 + i) % 3);
            scale[i] = row.GetLength();
            if (scale[i] == 0) throw std::runtime_error("Zero scale on Pyro geometry: " + prim.GetPath().GetString());
            rotation.SetRow3(i, row / scale[i]);
        }
        for (int i = 0; i < 3; ++i)
            if (std::abs(pxr::GfDot(rotation.GetRow3(i), rotation.GetRow3((i + 1) % 3))) > 1e-7) throw std::runtime_error("Shear on Pyro geometry: " + prim.GetPath().GetString());
        if (rotation.GetDeterminant() < 0) {
            rotation.SetRow3(0, -rotation.GetRow3(0));
            if (std::holds_alternative<Mesh>(shape.geometry)) scale[0] = -scale[0];
        }
        const auto quat = rotation.ExtractRotationQuat().GetNormalized();
        const auto& xyz = quat.GetImaginary();
        shape.rotation = {xyz[0], xyz[1], xyz[2], quat.GetReal()};
        shape.position = components(world.ExtractTranslation());

        const auto same_scale = [&](int a, int b) { return std::abs(scale[a] - scale[b]) <= 1e-7 * std::max(scale[a], scale[b]); };
        if (auto* ellipsoid = std::get_if<Ellipsoid>(&shape.geometry)) {
            if (same_scale(0, 1) && same_scale(0, 2)) scale = pxr::GfVec3d(scale[0]);
            for (int i = 0; i < 3; ++i) ellipsoid->radii[i] *= scale[i];
        } else if (auto* box = std::get_if<Box>(&shape.geometry)) {
            for (int i = 0; i < 3; ++i) box->size[i] *= scale[i];
        } else if (auto* mesh = std::get_if<Mesh>(&shape.geometry)) mesh->scale = components(scale);
        else {
            auto& solid = std::get<AxialShape>(shape.geometry);
            if (!same_scale(0, 1) || (solid.kind == AxialShape::Kind::capsule && !same_scale(0, 2))) throw std::runtime_error("Scale cannot be represented by this Pyro axial primitive: " + prim.GetPath().GetString());
            solid.radius *= scale[0];
            solid.height *= scale[2];
        }
        return shape;
    }
}
