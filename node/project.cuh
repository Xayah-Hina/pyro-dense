#ifndef PYRO_NODE_PROJECT_CUH
#define PYRO_NODE_PROJECT_CUH
#include "graph.cuh"
#include <filesystem>
namespace node {
    void save(const Graph& graph, const std::filesystem::path& path);
    Graph load(const std::filesystem::path& path);
}
#endif
