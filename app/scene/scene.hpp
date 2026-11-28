/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-28
 */

#ifndef PYRO_SCENE_SCENE_HPP
#define PYRO_SCENE_SCENE_HPP
#include <array>
#include <cstddef>
#include <memory>
#include <optional>
#include <variant>
#include <vector>

namespace scene {
    struct Domain {
        std::array<unsigned int, 3> size;
        double voxel_size;
        std::array<double, 3> minimum;
        double timestep;
        int upscale;
        int backtrace_order{2};
        std::optional<bool> limit_scalars;
        double gravity_scale;
        double buoyancy, smoke_loss, temperature_loss;
        double vorticity;
        std::array<double, 2> vorticity_smoke_range;
        std::array<std::array<bool, 2>, 3> closed_faces{};
        std::vector<std::size_t> forces;
    };

    struct EmissionChannel {
        enum struct Mode { off, add, set };
        Mode mode{};
        double value{};
        double maximum{};
    };
    struct Emission {
        EmissionChannel smoke, temperature, fuel;
        double smoothness;
        double velocity_transfer;
        double pulse_period;
        double pulse_duty_cycle;
    };
    struct Ellipsoid {
        std::array<double, 3> radii;
        bool operator==(const Ellipsoid&) const = default;
    };
    struct Box {
        std::array<double, 3> size;
        bool operator==(const Box&) const = default;
    };
    struct AxialShape {
        enum struct Kind { cylinder, cone, capsule };
        Kind kind;
        double radius;
        double height;
        bool operator==(const AxialShape&) const = default;
    };
    struct MeshTopology {
        std::vector<std::array<float, 3>> points;
        std::vector<int> face_counts, indices;
    };
    struct Mesh {
        std::shared_ptr<const MeshTopology> topology;
        std::array<double, 3> scale;
        bool operator==(const Mesh&) const = default;
    };
    struct Shape {
        std::array<double, 3> position;
        std::array<double, 4> rotation;
        std::variant<Ellipsoid, Box, AxialShape, Mesh> geometry;
        bool operator==(const Shape&) const = default;
    };
    struct EmissionMask {
        double wavelength, gain, animation_rate, smoothness;
        int octaves, seed;
        std::array<double, 3> origin;
        std::array<double, 4> rotation;
    };
    struct VolumeEmitter {
        std::optional<EmissionMask> noise;
        bool enabled{true};
        std::vector<std::size_t> shapes;
        Emission emission;
        std::vector<std::size_t> forces;
    };
    struct AxialForce {
        double push, twist, radial, falloff_distance, exponent, chaos, chaos_scale, chaos_rate;
        int chaos_seed;
    };
    struct NoiseForce {
        double amplitude, wavelength, animation_rate;
        int seed, octaves;
    };
    struct VorticleField {
        int count, seed;
        std::array<double, 2> diameter, speed, lifetime;
        double advection, damping;
    };
    struct Force {
        double smoke_weight, constant_weight;
        std::array<double, 2> smoke_range, temperature_range;
        std::array<double, 3> position;
        std::array<double, 4> rotation;
        std::vector<std::size_t> mask;
        std::variant<AxialForce, NoiseForce, VorticleField> field;
    };
    struct ParticleEmitter {
        std::size_t shape;
        std::array<double, 3> local_velocity;
        double rate, lifetime, lifetime_variation, radius, radius_variation;
        double gravity, restitution, restitution_variation, velocity_damping, flow_coupling;
        std::array<double, 2> friction, mass;
        bool ground_collision;
        double smoke_rate, temperature, fuel_rate;
        std::array<double, 3> light_color;
        double light_gain;
        bool light_enabled;
        int seed;
    };
    struct ParticlePoint {
        std::array<float, 3> position, velocity;
        float width;
        unsigned int id;
    };
    struct VolumeOutput {
        enum struct Filter { none, smooth, sharpen, dilate };
        Filter filter{};
        float gain{1}, cutoff{}, maximum{1}, border_width{}, mask_feather{};
        std::vector<std::size_t> mask;
        bool operator==(const VolumeOutput&) const = default;
    };
    struct Scene {
        bool frozen{};
        VolumeOutput output;
        Domain domain;
        std::vector<Shape> shapes;
        std::vector<VolumeEmitter> emitters;
        std::vector<Force> forces;
        std::vector<ParticleEmitter> particle_emitters;
        std::vector<std::size_t> colliders;
    };

    struct Light {
        enum struct Kind { distant, point, spot, dome };
        Kind kind{};
        std::array<double, 3> position{};
        double radius{}, cone_angle{}, softness{};
        double azimuth;
        double elevation;
        double intensity;
        std::array<double, 3> color;
        double sky_color_weight{};
    };
    enum struct AperturePolicy { expand, crop, adjust_width, adjust_height, adjust_pixel_aspect };
    struct Camera {
        std::array<double, 3> eye, right, up, forward;
        std::array<double, 2> half_aperture, offset;
        std::array<double, 2> clipping;
        bool orthographic;
    };
    struct ColorRamp {
        std::vector<float> positions;
        std::vector<std::array<double, 3>> colors;
        bool held{};
    };
    struct Atmosphere {
        std::optional<std::size_t> sun;
        std::array<double, 3> color;
        double intensity, rayleigh, mie;
    };
    struct GroundGrid {
        double spacing, offset, lit_radius, shadow;
    };
    struct RenderSettings {
        std::array<unsigned int, 2> resolution;
        double pixel_aspect;
        AperturePolicy aperture_policy;
        Camera camera;
        std::vector<Light> lights;
        std::array<double, 3> smoke_color{.72, .72, .72};
        std::array<double, 3> extinction_color{.5, .5, .5};
        std::array<double, 3> background_color{.06, .06, .06};
        std::optional<Atmosphere> atmosphere;
        std::optional<GroundGrid> ground_grid;
        double shadow_scattering{.5};
        ColorRamp smoke_ramp, fire_ramp;
        double fire_intensity{}, scattering{1}, shadow_intensity{1};
        double exposure{}, bloom{}, step_length{.5};
        bool preview{};
    };
}
#endif
