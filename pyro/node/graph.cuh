/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#ifndef PYRO_NODE_GRAPH_CUH
#define PYRO_NODE_GRAPH_CUH
#include "curve.cuh"
#include "gradient.cuh"
#include "modulation.cuh"
#include "rendering.cuh"
#include <array>
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <span>
#include <string>
#include <string_view>
#include <variant>
#include <vector>
namespace node {
    enum struct Kind { shape, modifier, blend, emitter, collider, force_point, simulation, output, constant, oscillator, math, time_shift, camera, light, shading, scene, render, force_line, force_noise, force_toroidal, shape_noise, shape_transform, shape_burst, force_vorticles, cycle, combine, adsr, emitter_particles, color_constant, color_gradient, color_selector, shape_particles, light_ambient, light_point, light_spot, skybox, ground };
    enum struct Port { shapes, first, second, forces, emitters, colliders, simulation, camera, lights, shading, scene, third, skybox, ground, smoke_color, flames_color, particles };
    enum struct Payload { shape, emitter, collider, force, simulation, signal, camera, light, shading, scene, render, particles, color, gradient, skybox, ground };
    enum struct Change { simulation, rendering, reset };
    using Value = std::variant<bool, int, unsigned int, float, double, std::array<float, 2>, std::array<float, 3>, std::array<float, 4>, std::array<int, 4>, std::array<double, 3>, std::array<double, 2>, std::string, std::array<double, 4>>;
    inline constexpr double default_parameter_exponent      = 1.0;
    inline constexpr double default_parameter_display_scale = 1.0;
    inline constexpr bool default_node_enabled              = true;

    struct Parameter {
        std::string key;
        Value value;
        std::vector<Curve> automation;
        bool exposed{};
        std::array<double, 2> bounds{};
        double exponent{default_parameter_exponent};
        unsigned int choices{};
        bool modulatable{};
        std::array<std::array<double, 2>, 3> modulation_bounds{{{0, 1}, {0, 1}, {0, 1}}};
    };
    struct PortDefinition {
        Port port;
        std::string_view name;
        Payload payload;
        bool multiple{};
        bool required{};
    };
    struct OutputDefinition {
        std::string_view name;
        Payload payload;
    };
    struct Node;
    struct Plan;
    struct ParameterLayout;
    struct Definition {
        Kind kind;
        std::string_view name;
        std::string_view category;
        std::vector<OutputDefinition> outputs;
        std::vector<PortDefinition> inputs;
        static std::span<const Definition> all();
        static const Definition& for_kind(Kind kind);
        static ParameterLayout parameter_layout(const Node& item, std::string_view key);
        static ParameterLayout curve_layout(const Node& item, std::size_t index);
        static std::vector<Parameter> default_parameters(Kind kind);
        static Change parameter_change(Kind kind, std::string_view key);
        static bool accepts_input(Kind source, std::size_t output, Kind target, Port port, std::string_view key = {});

    private:
        static std::vector<Parameter> rendering_parameters(Kind kind);
        static ParameterLayout rendering_layout(const Node& item, std::string_view key);
    };
    struct Node {
        std::uint64_t id{};
        Kind kind{};
        std::string name;
        bool enabled{default_node_enabled};
        std::vector<Parameter> parameters;
        std::vector<Curve> curves;
        std::vector<GradientStop> gradient;
        Parameter& parameter(std::string_view key);
        const Parameter& parameter(std::string_view key) const;
        void evaluate_shading(std::span<Value> values) const;
        void evaluate_combustion(std::span<Value> values) const;
    };
    struct Link {
        std::uint64_t source{};
        std::uint64_t target{};
        Port port{};
        std::string parameter;
        std::size_t output{};
    };
    struct Graph {
        std::vector<Node> nodes;
        std::vector<Link> links;
        std::uint64_t output{};
        std::uint64_t next_id{1};
        std::uint64_t topology_revision{1};
        std::uint64_t simulation_revision{1};
        std::uint64_t render_revision{1};
        std::uint64_t reset_revision{1};
        std::size_t node_index(std::uint64_t id) const;
        void touch(Change change);
        Node& add(Kind kind);
        void erase(std::span<const std::uint64_t> ids);
        void connect(Link link);
        void disconnect(std::size_t index);
        void apply_projection_preset(std::uint64_t id, int preset);
        Plan compile() const;
        void save(const std::filesystem::path& path) const;
        static Graph load(const std::filesystem::path& path);
    };
    struct Connection {
        std::size_t source;
        std::size_t target;
        Port port;
        std::size_t parameter;
        bool is_parameter;
        std::size_t output;

    private:
        friend Plan Graph::compile() const;
        Connection(std::size_t source, std::size_t target, Port port, std::size_t parameter, bool is_parameter, std::size_t output);
    };
    struct Plan {
        std::vector<std::size_t> order;
        std::vector<Connection> connections;
        std::vector<bool> simulation_nodes;
        std::size_t simulation;
        std::uint64_t topology_revision;
        bool animated_simulation;
        bool animated_rendering;

    private:
        friend Plan Graph::compile() const;
        Plan(std::vector<std::size_t>&& order, std::vector<Connection>&& connections, std::vector<bool>&& simulation_nodes, std::size_t simulation, std::uint64_t topology_revision, bool animated_simulation, bool animated_rendering);
    };
    struct SignalSample {
        std::size_t index{};
        std::array<double, 3> value{};
    };
    struct EnvelopeState {
        std::uint64_t id{};
        double level{};
        double elapsed{};
        double release_level{};
        int stage{};
        bool previous_active{};
    };
    struct Transform {
        std::array<double, 3> position{};
        std::array<double, 3> rotation{};
    };
    struct TransformState {
        std::uint64_t id{};
        Transform current;
        Transform previous;
        bool position_animated{};
        bool rotation_animated{};
    };
    struct Evaluation {
        std::vector<std::vector<Value>> parameters;
        std::vector<std::vector<Value>> authored_parameters;
        std::vector<std::uint64_t> node_ids;
        RandomState random;
        std::vector<SignalSample> signals;
        std::vector<EnvelopeState> envelopes;
        std::vector<TransformState> transforms;
        Evaluation(const Graph& graph, const Plan& plan, double time, bool advance_state);
        Transform evaluate_transform(const Graph& graph, std::size_t index) const;
        void evaluate(const Graph& graph, const Plan& plan, double time, bool advance_state = false);
        void sample_parameter(const Graph& graph, const Plan& plan, std::size_t index, std::size_t field, double time);
    };
    struct Domain {
        std::array<unsigned int, 3> size;
        int pressure_levels;
        int upscale;
        double timestep;
        double voxel_size;
        std::array<double, 3> minimum;
        explicit Domain(const Graph& graph, const Plan& plan, const Evaluation& values);
        bool operator==(const Domain& other) const { return size == other.size && pressure_levels == other.pressure_levels && upscale == other.upscale && voxel_size == other.voxel_size; }
    };
    inline constexpr std::array<std::array<double, 8>, 4> projection_presets{{{1, 1, 24, 4, 2, 120, 170, 180}, {1, 2, 28, 8, 3, 120, 170, 180}, {1, 3, 32, 16, 4, 120, 170, 180}, {1, 4, 36, 32, 4, 120, 170, 180}}};
    inline constexpr std::array<std::string_view, 8> projection_parameters{"pressure.projection_iterations", "pressure.multigrid_cycles", "pressure.solve_iterations", "pressure.sor_iterations", "pressure.correction_iterations", "pressure.smooth_weight", "pressure.solve_weight", "pressure.sor_weight"};
    enum struct Widget { number, toggle, choice, color, boundaries };
    struct ParameterLayout {
        std::string_view label;
        std::string_view group;
        std::string_view options;
        std::string_view unit;
        double display_scale{default_parameter_display_scale};
        Widget widget{Widget::number};
    };
    std::array<double, 4> components(const Value& value);
    Value from_components(const Value& original, const std::array<double, 4>& values);
}
#endif
