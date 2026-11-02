#ifndef PYRO_NODE_TRANSFORM_CUH
#define PYRO_NODE_TRANSFORM_CUH
#include "graph.cuh"
#include <cuda_runtime.h>
namespace node {
    struct ImportTransform {
        float3 scale;
        float3 position;
        float4 rotation;
    };
    ImportTransform compile_import_transform(const Node& item, std::span<const Value> values);
    Transform evaluate_transform(const Graph& graph, const Plan& plan, const Evaluation& values, std::size_t index);
}
#endif
