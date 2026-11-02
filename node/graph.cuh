#ifndef PYRO_NODE_GRAPH_CUH
#define PYRO_NODE_GRAPH_CUH
#include "curve.cuh"
#include "gradient.cuh"
#include "modulation.cuh"
#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <string>
#include <string_view>
#include <variant>
#include <vector>
namespace node {
    enum struct Kind { shape, modifier, blend, emitter, collider, force_point, simulation, output, constant, oscillator, math, time_shift, camera, light, shading, scene, render, force_line, force_noise, force_vector_field, force_toroidal, shape_noise, shape_transform, shape_burst, force_vorticles, cycle, combine, adsr, import_geometry, emitter_particles, color_constant, color_gradient, color_selector, midi, shape_particles };
    enum struct Port { shapes, first, second, forces, emitters, colliders, simulation, camera, lights, shading, scene, third, control };
    enum struct Payload { shape, emitter, collider, force, simulation, signal, camera, light, shading, scene, render, control, particles, color, gradient };
    enum struct Change { simulation, rendering, reset };
    using Value = std::variant<bool, int, unsigned int, float, double, std::array<float, 2>, std::array<float, 3>, std::array<float, 4>, std::array<int, 4>, std::array<double, 3>, std::array<double, 2>, std::string, std::array<bool, 3>, std::array<double, 4>>;
    struct Parameter {
        std::string key;
        Value value;
        std::vector<Curve> automation;
        bool exposed{};
        std::array<double, 2> bounds{};
        double exponent{1};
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
    struct Definition {
        Kind kind;
        std::string_view name;
        std::string_view category;
        std::vector<OutputDefinition> outputs;
        std::vector<PortDefinition> inputs;
    };
    struct GeometryAsset;
    struct Node {
        std::uint64_t id{};
        Kind kind{};
        std::string name;
        bool enabled{true};
        std::array<float, 2> position{};
        std::vector<Parameter> parameters;
        std::array<int, 3> data_size{};
        std::shared_ptr<const std::vector<std::byte>> data{std::make_shared<const std::vector<std::byte>>()};
        std::string asset_path;
        std::vector<Curve> curves;
        std::vector<GradientStop> gradient;
        std::vector<OutputDefinition> outputs;
        std::shared_ptr<const GeometryAsset> geometry;
        std::array<std::vector<std::uint64_t>, 4> mask_meshes;
        std::array<std::vector<std::uint64_t>, 4> mask_bones;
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
    };
    struct Connection {
        std::size_t source{};
        std::size_t target{};
        Port port{};
        std::size_t parameter{};
        bool is_parameter{};
        std::size_t output{};
    };
    struct Plan {
        std::vector<std::size_t> order;
        std::vector<Connection> connections;
        std::vector<bool> simulation_nodes;
        std::size_t simulation{};
        std::uint64_t topology_revision{};
        bool animated_simulation{};
        bool animated_rendering{};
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
    struct MidiInput {
        std::array<std::array<unsigned char, 128>, 16> notes{};
        std::array<std::array<unsigned char, 128>, 16> controllers{};
        void apply(unsigned char status, unsigned char first, unsigned char second);
    };
    struct MidiState {
        std::uint64_t id{};
        std::array<double, 3> levels{};
    };
    struct Evaluation {
        std::vector<std::vector<Value>> parameters;
        std::vector<std::vector<Value>> authored_parameters;
        std::vector<std::uint64_t> node_ids;
        RandomState random;
        std::vector<SignalSample> signals;
        std::vector<EnvelopeState> envelopes;
        MidiInput midi_input;
        std::vector<MidiState> midi;
        std::vector<TransformState> transforms;
        double asset_time{};
    };
    struct Domain {
        std::array<unsigned int, 3> size{192, 384, 256};
        int pressure_levels{4};
        int upscale{1};
        double timestep{1.0 / 60.0};
        int warmup_steps{180};
        double voxel_size{.5};
        std::array<double, 3> minimum{-48, -96, 0};
        bool operator==(const Domain& other) const {
            return size == other.size && pressure_levels == other.pressure_levels && upscale == other.upscale && warmup_steps == other.warmup_steps && voxel_size == other.voxel_size;
        }
    };
    struct Appearance {
        bool colored_smoke{};
        std::array<float, 3> target{0, 0, 1};
        float yaw{.22f};
        float pitch{.13f};
        float lens{.325f};
        float distance{3.6f};
        bool auto_frame{true};
        std::array<float, 4> sun{-.5f, -.45f, .73f, 1};
        std::array<float, 4> optics{18, 10, .085f, .45f};
        std::array<float, 4> background{.010f, .012f, .017f, 1.3f};
    };
    inline constexpr std::array<std::array<double, 8>, 4> projection_presets{{{1, 1, 24, 4, 2, 120, 170, 180}, {1, 2, 28, 8, 3, 120, 170, 180}, {1, 3, 32, 16, 4, 120, 170, 180}, {1, 4, 36, 32, 4, 120, 170, 180}}};
    inline constexpr std::array<std::string_view, 8> projection_parameters{"pressure.projection_iterations", "pressure.multigrid_cycles", "pressure.solve_iterations", "pressure.sor_iterations", "pressure.correction_iterations", "pressure.smooth_weight", "pressure.solve_weight", "pressure.sor_weight"};
    enum struct Widget { number, toggle, choice, color, boundaries };
    struct ParameterLayout {
        std::string_view label;
        std::string_view group;
        std::string_view options;
        std::string_view unit;
        double display_scale{1};
        Widget widget{Widget::number};
    };
    ParameterLayout parameter_layout(const Node& item, std::string_view key);
    std::span<const Definition> definitions();
    const Definition& definition(Kind kind);
    std::vector<Parameter> default_parameters(Kind kind);
    Parameter& parameter(Node& item, std::string_view key);
    const Parameter& parameter(const Node& item, std::string_view key);
    std::array<double, 4> components(const Value& value);
    Value from_components(const Value& original, const std::array<double, 4>& values);
    std::size_t node_index(const Graph& graph, std::uint64_t id);
    Change parameter_change(Kind kind, std::string_view key);
    void touch(Graph& graph, Change change);
    Node& add(Graph& graph, Kind kind);
    void erase(Graph& graph, std::span<const std::uint64_t> ids);
    void connect(Graph& graph, Link link);
    void disconnect(Graph& graph, std::size_t index);
    void apply_projection_preset(Graph& graph, std::uint64_t id, int preset);
    Plan compile(const Graph& graph);
    void evaluate_combustion(const Node& item, std::span<Value> values);
    void evaluate(const Graph& graph, const Plan& plan, double time, Evaluation& result, bool advance_state = false);
    void sample_parameter(const Graph& graph, const Plan& plan, std::size_t index, std::size_t field, double time, Evaluation& result);
    Domain describe_domain(const Graph& graph, const Plan& plan, const Evaluation& values);
    Appearance describe_appearance(const Graph& graph, const Plan& plan, const Evaluation& values);
}
#endif
