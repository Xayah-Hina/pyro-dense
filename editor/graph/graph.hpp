/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#ifndef PYRO_EDITOR_GRAPH_GRAPH_HPP
#define PYRO_EDITOR_GRAPH_GRAPH_HPP
#include "curve.hpp"
#include "gradient.hpp"
#include <array>
#include <cstddef>
#include <cstdint>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <variant>
#include <vector>
namespace node {
    enum struct Kind { shape, modifier, blend, emitter, collider, force_point, simulation, output, constant, oscillator, math, time_shift, camera, light, shading, scene, render, force_line, force_noise, force_toroidal, shape_noise, shape_transform, shape_burst, force_vorticles, cycle, combine, adsr, emitter_particles, color_constant, color_gradient, color_selector, shape_particles, light_ambient, light_point, light_spot, skybox, ground };
    enum struct Port { shapes, first, second, forces, emitters, colliders, simulation, camera, lights, shading, scene, third, skybox, ground, smoke_color, flames_color, particles };
    enum struct Payload { shape, emitter, collider, force, simulation, signal, camera, light, shading, scene, render, particles, color, gradient, skybox, ground };
    enum struct Change { simulation, volume, rendering, reset };
    using Value                                             = std::variant<bool, int, unsigned int, float, double, std::array<float, 2>, std::array<float, 3>, std::array<float, 4>, std::array<int, 4>, std::array<double, 3>, std::array<double, 2>, std::string, std::array<double, 4>>;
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
        static std::array<double, 4> components(const Value& value);
        static Value from_components(const Value& original, const std::array<double, 4>& values);
        double from_normalized(double normalized) const;
    };
    struct ParameterSet {
        std::vector<Parameter> defaults;
        std::unordered_map<std::string_view, std::size_t> slots;
        void add(std::string_view key, Value value);
        void append(std::span<const std::pair<std::string_view, Value>> values);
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
    struct Evaluation;
    enum struct Widget { number, toggle, choice, color, boundaries };
    struct ParameterLayout {
        std::string_view label;
        std::string_view group;
        std::string_view options;
        std::string_view unit;
        double display_scale{default_parameter_display_scale};
        Widget widget{Widget::number};
    };

    struct ParameterRange {
        double minimum;
        double maximum;
        double exponent;
        unsigned int choices;
    };
    struct ParameterSpec {
        std::string_view key;
        std::optional<ParameterRange> range;
        ParameterLayout layout{};
        std::optional<Change> impact;
    };
    struct Definition {
        Kind kind;
        std::string_view name;
        std::string_view category;
        std::span<const OutputDefinition> outputs;
        std::span<const PortDefinition> inputs;
        std::span<const ParameterSpec> fields;
        Change impact;
        void (*populate)(Kind, ParameterSet&);
        ParameterLayout (*layout)(const Node&, std::string_view, ParameterLayout);
        ParameterLayout (*curve)(const Node&, std::size_t){};
        static std::span<const Definition> all();
        static const Definition& for_kind(Kind kind);
        static ParameterLayout parameter_layout(const Node& item, std::string_view key);
        static ParameterLayout curve_layout(const Node& item, std::size_t index);
        static const ParameterSet& parameters(Kind kind);
        static Change parameter_change(Kind kind, std::string_view key);
        static bool accepts_input(Kind source, std::size_t output, Kind target, Port port, std::string_view key = {});

    private:
        static const std::span<const Definition> shapes;
        static const std::span<const Definition> particles;
        static const std::span<const Definition> sources;
        static const std::span<const Definition> forces;
        static const std::span<const Definition> simulation;
        static const std::span<const Definition> signals;
        static const std::span<const Definition> rendering;
    };
    struct Node {
        std::uint64_t id{};
        Kind kind{};
        std::string name;
        bool enabled{default_node_enabled};
        std::vector<Parameter> parameters;
        std::vector<Curve> curves;
        Gradient gradient;
        std::size_t parameter_index(std::string_view key) const;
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
    struct Connection {
        std::size_t source;
        std::size_t target;
        Port port;
        std::size_t parameter;
        bool is_parameter;
        std::size_t output;
    };
    struct Plan {
        std::vector<std::size_t> order;
        std::vector<Connection> connections;
        std::vector<std::vector<Connection>> incoming;
        std::vector<bool> simulation_nodes;
        std::size_t simulation;
        std::size_t fps_slot;
        std::size_t freeze_slot;
        std::size_t advection_offset_slot;
        std::uint64_t topology_revision;
        bool animated_simulation;
        bool animated_rendering;
    };
    struct Graph {
        std::vector<Node> nodes;
        std::vector<Link> links;
        std::uint64_t output{};
        std::uint64_t next_id{1};
        std::uint64_t topology_revision{1};
        std::uint64_t simulation_revision{1};
        std::uint64_t volume_revision{1};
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
    };
    inline constexpr std::array<std::array<double, 8>, 4> projection_presets{{{1, 1, 24, 4, 2, 120, 170, 180}, {1, 2, 28, 8, 3, 120, 170, 180}, {1, 3, 32, 16, 4, 120, 170, 180}, {1, 4, 36, 32, 4, 120, 170, 180}}};
    inline constexpr std::array<std::string_view, 8> projection_parameters{"pressure.projection_iterations", "pressure.multigrid_cycles", "pressure.solve_iterations", "pressure.sor_iterations", "pressure.correction_iterations", "pressure.smooth_weight", "pressure.solve_weight", "pressure.sor_weight"};
}
#endif
