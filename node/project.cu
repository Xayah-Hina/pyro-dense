#include "asset.cuh"
#include "project.cuh"
#include <algorithm>
#include <bit>
#include <fstream>
#include <nlohmann/json.hpp>
#include <stdexcept>
#include <type_traits>
namespace node {
    void save(const Graph& graph, const std::filesystem::path& path) {
        nlohmann::json document{{"format", "pyro-dense-node-5"}, {"output", graph.output}, {"next_id", graph.next_id}, {"nodes", nlohmann::json::array()}, {"links", nlohmann::json::array()}};
        auto encode = [](const Value& value) {
            nlohmann::json data;
            std::visit(
                [&](const auto& item) {
                    using T = std::decay_t<decltype(item)>;
                    if constexpr (std::is_same_v<T, std::string>) data = item;
                    else if constexpr (std::is_same_v<T, float>) data = std::bit_cast<std::uint32_t>(item);
                    else if constexpr (std::is_same_v<T, double>) data = std::bit_cast<std::uint64_t>(item);
                    else if constexpr (std::is_arithmetic_v<T>) data = item;
                    else {
                        data = nlohmann::json::array();
                        for (auto component : item) {
                            if constexpr (std::is_same_v<typename T::value_type, float>) data.push_back(std::bit_cast<std::uint32_t>(component));
                            else data.push_back(component);
                        }
                    }
                },
                value);
            return data;
        };
        auto encode_curve = [](const Curve& curve) {
            nlohmann::json keys = nlohmann::json::array();
            for (const auto& key : curve.keys) keys.push_back({{"position", key.position}, {"value", key.value}, {"handle_mode", key.handle_mode}, {"left", {{"interpolation", key.left.interpolation}, {"offset", key.left.offset}}}, {"right", {{"interpolation", key.right.interpolation}, {"offset", key.right.offset}}}});
            return nlohmann::json{{"name", curve.name}, {"keys", std::move(keys)}, {"repeat", curve.repeat}};
        };
        for (const auto& item : graph.nodes) {
            nlohmann::json record{{"id", item.id}, {"kind", static_cast<int>(item.kind)}, {"name", item.name}, {"enabled", item.enabled}, {"position", item.position}, {"parameters", nlohmann::json::array()}, {"data_size", item.data_size}};
            for (const auto& p : item.parameters) {
                nlohmann::json value{{"key", p.key}, {"value", encode(p.value)}, {"automation", nlohmann::json::array()}, {"exposed", p.exposed}};
                value["bounds"]            = p.bounds;
                value["exponent"]          = p.exponent;
                value["modulation_bounds"] = p.modulation_bounds;
                for (const auto& curve : p.automation) value["automation"].push_back(encode_curve(curve));
                record["parameters"].push_back(std::move(value));
            }
            auto bytes = [](const std::vector<std::byte>& data) {
                std::vector<unsigned int> result;
                result.reserve(data.size());
                for (auto value : data) result.push_back(std::to_integer<unsigned int>(value));
                return result;
            };
            record["data"]        = bytes(*item.data);
            record["asset_path"]  = item.asset_path;
            record["mask_meshes"] = item.mask_meshes;
            record["mask_bones"]  = item.mask_bones;
            record["curves"]      = nlohmann::json::array();
            record["gradient"]    = nlohmann::json::array();
            for (const auto& stop : item.gradient) record["gradient"].push_back({{"color", stop.color}, {"position", stop.position}});
            for (const auto& curve : item.curves) record["curves"].push_back(encode_curve(curve));
            document["nodes"].push_back(std::move(record));
        }
        for (const auto& link : graph.links) document["links"].push_back({{"source", link.source}, {"target", link.target}, {"port", static_cast<int>(link.port)}, {"parameter", link.parameter}, {"output", link.output}});
        std::ofstream file;
        file.exceptions(std::ios::badbit | std::ios::failbit);
        file.open(path, std::ios::binary);
        file << document.dump(2) << '\n';
    }
    Graph load(const std::filesystem::path& path) {
        std::ifstream file;
        file.exceptions(std::ios::badbit | std::ios::failbit);
        file.open(path, std::ios::binary);
        auto document = nlohmann::json::parse(file);
        if (document.at("format") != "pyro-dense-node-5") throw std::runtime_error("Unsupported project format");
        Graph result;
        result.output  = document.at("output").get<std::uint64_t>();
        result.next_id = document.at("next_id").get<std::uint64_t>();
        auto decode    = [](const nlohmann::json& value, const Value& original) -> Value {
            return std::visit(
                [&](const auto& item) -> Value {
                    using T = std::decay_t<decltype(item)>;
                    if constexpr (std::is_same_v<T, std::string>) return value.get<std::string>();
                    else if constexpr (std::is_same_v<T, float>) return std::bit_cast<float>(value.get<std::uint32_t>());
                    else if constexpr (std::is_same_v<T, double>) return std::bit_cast<double>(value.get<std::uint64_t>());
                    else if constexpr (std::is_arithmetic_v<T>) return value.get<T>();
                    else {
                        T result;
                        for (std::size_t i = 0; i < result.size(); ++i) {
                            if constexpr (std::is_same_v<typename T::value_type, float>) result[i] = std::bit_cast<float>(value.at(i).get<std::uint32_t>());
                            else result[i] = value.at(i).get<typename T::value_type>();
                        }
                        return result;
                    }
                },
                original);
        };
        auto decode_curve = [](const nlohmann::json& curve) {
            Curve entry{curve.at("name").get<std::string>(), {}, curve.at("repeat").get<int>()};
            for (const auto& key : curve.at("keys")) entry.keys.push_back({{key.at("left").at("interpolation").get<int>(), key.at("left").at("offset").get<std::array<double, 2>>()}, {key.at("right").at("interpolation").get<int>(), key.at("right").at("offset").get<std::array<double, 2>>()}, key.at("handle_mode").get<int>(), key.at("value").get<double>(), key.at("position").get<double>()});
            return entry;
        };
        for (const auto& record : document.at("nodes")) {
            Kind kind = static_cast<Kind>(record.at("kind").get<int>());
            Node item{record.at("id").get<std::uint64_t>(), kind, record.at("name").get<std::string>(), record.at("enabled").get<bool>(), record.at("position").get<std::array<float, 2>>(), default_parameters(kind)};
            item.outputs    = definition(kind).outputs;
            item.data_size  = record.at("data_size").get<std::array<int, 3>>();
            item.asset_path = record.at("asset_path").get<std::string>();
            for (const auto& curve : record.at("curves")) item.curves.push_back(decode_curve(curve));
            for (const auto& stop : record.at("gradient")) item.gradient.push_back({stop.at("color").get<std::array<double, 4>>(), stop.at("position").get<double>()});
            for (const auto& value : record.at("parameters")) {
                auto& p   = parameter(item, value.at("key").get<std::string>());
                p.value   = decode(value.at("value"), p.value);
                p.exposed = value.at("exposed").get<bool>();
                if (value.contains("bounds")) p.bounds = value.at("bounds").get<std::array<double, 2>>();
                if (value.contains("exponent")) p.exponent = value.at("exponent").get<double>();
                if (value.contains("modulation_bounds")) p.modulation_bounds = value.at("modulation_bounds").get<std::array<std::array<double, 2>, 3>>();
                for (const auto& curve : value.at("automation")) p.automation.push_back(decode_curve(curve));
            }
            auto data = std::make_shared<std::vector<std::byte>>();
            for (auto value : record.at("data")) data->push_back(static_cast<std::byte>(value.get<unsigned int>()));
            item.data = std::move(data);
            if (item.kind == Kind::import_geometry) {
                item.mask_meshes = record.at("mask_meshes").get<std::array<std::vector<std::uint64_t>, 4>>();
                item.mask_bones  = record.at("mask_bones").get<std::array<std::vector<std::uint64_t>, 4>>();
            }
            result.nodes.push_back(std::move(item));
        }
        for (const auto& item : result.nodes)
            if (item.kind == Kind::import_geometry && !item.asset_path.empty()) load_geometry(result, item.id, std::filesystem::path(item.asset_path).is_absolute() ? std::filesystem::path(item.asset_path) : path.parent_path() / item.asset_path);
        for (const auto& record : document.at("links")) result.links.push_back({record.at("source").get<std::uint64_t>(), record.at("target").get<std::uint64_t>(), static_cast<Port>(record.at("port").get<int>()), record.at("parameter").get<std::string>(), record.at("output").get<std::size_t>()});
        return result;
    }
}
