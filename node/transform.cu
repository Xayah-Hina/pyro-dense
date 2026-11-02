#include "asset.cuh"
#include "math.cuh"
#include "transform.cuh"
#include <algorithm>
#include <cmath>
#include <numbers>
namespace node {
    ImportTransform compile_import_transform(const Node& item, std::span<const Value> values) {
        auto read   = [&](std::string_view key) -> const Value& { return values[&parameter(item, key) - item.parameters.data()]; };
        auto angles = std::get<std::array<double, 3>>(read("curr_xform.rotation"));
        std::array<float, 3> half_angles;
        for (int axis = 0; axis < 3; ++axis) half_angles[axis] = static_cast<float>(angles[axis] * (std::numbers::pi / 180.0)) * .5f;
        auto rotation = rotation_quaternion(half_angles);
        float scale   = static_cast<float>(std::get<double>(read("curr_xform.scale")) * .01) * std::pow(10.f, static_cast<float>(std::get<int>(read("curr_xform.master_scale")) - 4));
        auto pivot    = std::get<std::array<double, 3>>(read("curr_xform.pivot"));
        auto position = std::get<std::array<double, 3>>(read("curr_xform.position"));
        auto offset   = rotate_position(make_float3(static_cast<float>(pivot[0]) * scale, static_cast<float>(pivot[1]) * scale, static_cast<float>(pivot[2]) * scale), rotation);
        return {make_float3(scale, scale, scale), make_float3(offset.x + static_cast<float>(position[0]), offset.y + static_cast<float>(position[1]), offset.z + static_cast<float>(position[2])), rotation};
    }
    namespace {
        std::array<double, 3> matrix_angles(const std::array<float, 16>& matrix) {
            float z    = std::atan2(matrix[1], matrix[0]);
            float y    = std::atan2(-matrix[2], std::sqrt(matrix[6] * matrix[6] + matrix[10] * matrix[10]));
            float sine = std::sin(z), cosine = std::cos(z);
            float x = std::atan2(sine * matrix[8] - cosine * matrix[9], cosine * matrix[5] - sine * matrix[4]);
            return {static_cast<double>(x) * (180.0 / std::numbers::pi), static_cast<double>(y) * (180.0 / std::numbers::pi), static_cast<double>(z) * (180.0 / std::numbers::pi)};
        }
        float4 matrix_quaternion(const std::array<float, 16>& matrix) {
            float candidates[]{matrix[0] + matrix[5] + matrix[10], (matrix[0] - matrix[5]) - matrix[10], (matrix[5] - matrix[0]) - matrix[10], (matrix[10] - matrix[0]) - matrix[5]};
            int largest = 0;
            for (int axis = 1; axis < 4; ++axis)
                if (candidates[axis] > candidates[largest]) largest = axis;
            float biggest    = std::sqrt(candidates[largest] + 1.f) * .5f;
            float multiplier = .25f / biggest;
            switch (largest) {
            case 0: return make_float4((matrix[6] - matrix[9]) * multiplier, (matrix[8] - matrix[2]) * multiplier, (matrix[1] - matrix[4]) * multiplier, biggest);
            case 1: return make_float4(biggest, (matrix[1] + matrix[4]) * multiplier, (matrix[8] + matrix[2]) * multiplier, (matrix[6] - matrix[9]) * multiplier);
            case 2: return make_float4((matrix[1] + matrix[4]) * multiplier, biggest, (matrix[6] + matrix[9]) * multiplier, (matrix[8] - matrix[2]) * multiplier);
            default: return make_float4((matrix[8] + matrix[2]) * multiplier, (matrix[6] + matrix[9]) * multiplier, biggest, (matrix[1] - matrix[4]) * multiplier);
            }
        }
    }
    Transform evaluate_transform(const Graph& graph, const Plan& plan, const Evaluation& values, std::size_t index) {
        const auto& item              = graph.nodes[index];
        auto read                     = [&](std::string_view key) -> const Value& { return values.parameters[index][&parameter(item, key) - item.parameters.data()]; };
        std::string_view position_key = item.kind == Kind::shape || item.kind == Kind::force_point || item.kind == Kind::force_line || item.kind == Kind::force_noise || item.kind == Kind::force_vector_field || item.kind == Kind::force_toroidal ? "pos" : item.kind == Kind::simulation ? "bounds_position" : "position";
        Transform result{std::get<std::array<double, 3>>(read(position_key)), {}};
        if (item.kind != Kind::force_point && item.kind != Kind::simulation) result.rotation = std::get<std::array<double, 3>>(read("rotation"));
        if (!std::get<bool>(read("parent_control"))) return result;
        auto connection = std::ranges::find_if(plan.connections, [&](const auto& edge) { return edge.target == index && !edge.is_parameter && edge.port == Port::control && graph.nodes[edge.source].enabled; });
        if (connection == plan.connections.end()) return result;
        const auto& imported        = graph.nodes[connection->source];
        const auto& imported_values = values.parameters[connection->source];
        auto transform              = compile_import_transform(imported, imported_values);
        float scale_value           = transform.scale.x;
        float3 scale                = transform.scale;
        auto rotation               = transform.rotation;
        auto position               = transform.position;
        if (connection->output >= 6) {
            auto mesh         = sample_asset_transform(*imported.geometry, imported, imported_values, connection->output - 6, values.asset_time);
            float3 mesh_scale = make_float3(std::sqrt((mesh[0] * mesh[0] + mesh[1] * mesh[1]) + mesh[2] * mesh[2]), std::sqrt((mesh[4] * mesh[4] + mesh[5] * mesh[5]) + mesh[6] * mesh[6]), std::sqrt((mesh[8] * mesh[8] + mesh[9] * mesh[9]) + mesh[10] * mesh[10]));
            for (int column = 0; column < 3; ++column)
                for (int row = 0; row < 3; ++row) mesh[column * 4 + row] /= column == 0 ? mesh_scale.x : column == 1 ? mesh_scale.y : mesh_scale.z;
            auto translation = rotate_position(make_float3(mesh[12] * scale_value, mesh[13] * scale_value, mesh[14] * scale_value), rotation);
            position         = make_float3(position.x + translation.x, position.y + translation.y, position.z + translation.z);
            rotation         = quaternion_product(rotation, matrix_quaternion(mesh));
            float length     = std::sqrt(((rotation.x * rotation.x + rotation.w * rotation.w) + rotation.y * rotation.y) + rotation.z * rotation.z);
            float reciprocal = 1.f / (length * length);
            rotation         = make_float4((rotation.x * length) * reciprocal, (rotation.y * length) * reciprocal, (rotation.z * length) * reciprocal, (rotation.w * length) * reciprocal);
            scale            = make_float3(scale.x * mesh_scale.x, scale.y * mesh_scale.y, scale.z * mesh_scale.z);
        }
        auto position_inherit = std::get<std::array<bool, 3>>(read("position_inherit"));
        auto rotation_inherit = std::get<std::array<bool, 3>>(read("rotation_inherit"));
        auto scale_inherit    = std::get<std::array<bool, 3>>(read("scale_inherit"));
        if (!position_inherit[0]) position.x = 0;
        if (!position_inherit[1]) position.y = 0;
        if (!position_inherit[2]) position.z = 0;
        if (!std::ranges::all_of(rotation_inherit, [](bool value) { return value; })) {
            auto angles = matrix_angles(compose_transform(make_float3(1, 1, 1), make_float3(0, 0, 0), rotation));
            std::array<float, 3> half_angles;
            for (int axis = 0; axis < 3; ++axis) half_angles[axis] = rotation_inherit[axis] ? static_cast<float>(angles[axis] * (std::numbers::pi / 180.0)) * .5f : 0.f;
            rotation = rotation_quaternion(half_angles);
        }
        if (!scale_inherit[0]) scale.x = 1;
        if (!scale_inherit[1]) scale.y = 1;
        if (!scale_inherit[2]) scale.z = 1;
        auto parent = compose_transform(scale, position, rotation);
        auto offset = std::get<std::array<double, 3>>(read("position_offset"));
        float x = static_cast<float>(offset[0]), y = static_cast<float>(offset[1]), z = static_cast<float>(offset[2]);
        result.position = {static_cast<double>(((parent[0] * x + parent[4] * y) + parent[8] * z) + parent[12]), static_cast<double>(((parent[1] * x + parent[5] * y) + parent[9] * z) + parent[13]), static_cast<double>(((parent[2] * x + parent[6] * y) + parent[10] * z) + parent[14])};
        auto angles     = item.kind == Kind::force_point || item.kind == Kind::simulation ? std::array<double, 3>{} : std::get<std::array<double, 3>>(read("rotation_offset"));
        std::array<float, 3> half_angles;
        for (int axis = 0; axis < 3; ++axis) half_angles[axis] = static_cast<float>(angles[axis] * (std::numbers::pi / 180.0));
        float sx = std::sin(half_angles[0]), cx = std::cos(half_angles[0]), sy = std::sin(half_angles[1]), cy = std::cos(half_angles[1]), sz = std::sin(half_angles[2]), cz = std::cos(half_angles[2]);
        std::array<float, 16> local{cy * cz, cy * sz, -sy, 0, sy * cz * sx - cx * sz, sy * sz * sx + cx * cz, sx * cy, 0, cx * cz * sy + sz * sx, cx * sz * sy - sx * cz, cx * cy, 0, 0, 0, 0, 1};
        auto combined = parent;
        for (int column = 0; column < 3; ++column)
            for (int row = 0; row < 3; ++row) combined[column * 4 + row] = (parent[row] * local[column * 4] + parent[4 + row] * local[column * 4 + 1]) + parent[8 + row] * local[column * 4 + 2];
        result.rotation = matrix_angles(combined);
        return result;
    }
}
