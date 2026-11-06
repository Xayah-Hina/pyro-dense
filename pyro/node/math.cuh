/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-05
 */

#ifndef PYRO_NODE_MATH_CUH
#define PYRO_NODE_MATH_CUH
#include <array>
#include <cmath>
#include <cuda_runtime.h>
namespace node {
    double logarithm(double input);
    double arctangent(double input);
    double arctangent(double y, double x);
    double arcsine(double input);
    double arccosine(double input);
    inline float4 rotation_quaternion(const std::array<double, 3>& half_angles) {
        double x = half_angles[0], y = half_angles[1], z = half_angles[2];
        double sx = std::sin(x), cx = std::cos(x), sy = std::sin(y), cy = std::cos(y), sz = std::sin(z), cz = std::cos(z);
        double w  = ((cx * cy - sx * 0.0) - 0.0 * sy) - 0.0 * 0.0;
        double qx = ((0.0 * cx + cy * sx) - 0.0 * 0.0) + sy * 0.0;
        double qy = ((cx * sy + sx * 0.0) + cy * 0.0) - 0.0 * 0.0;
        double qz = (cx * 0.0 - sx * sy) + 0.0 * 0.0 + cy * 0.0;
        return make_float4(static_cast<float>(((qx * cz + 0.0 * w) - sz * qy) + 0.0 * qz), static_cast<float>((sz * qx + 0.0 * w + cz * qy) - 0.0 * qz), static_cast<float>((sz * w - 0.0 * qx) + 0.0 * qy + cz * qz), static_cast<float>(((w * cz - 0.0 * qx) - 0.0 * qy) - qz * sz));
    }
    inline float4 quaternion_product(float4 a, float4 b) { return make_float4(((a.x * b.w + a.w * b.x) - a.z * b.y) + a.y * b.z, (a.y * b.w + a.z * b.x + a.w * b.y) - a.x * b.z, (a.z * b.w - a.y * b.x) + a.x * b.y + a.w * b.z, ((a.w * b.w - a.x * b.x) - a.y * b.y) - a.z * b.z); }
    inline float3 rotate_position(float3 position, float4 rotation) {
        float x = position.z * (rotation.y + rotation.y) - position.y * (rotation.z + rotation.z);
        float y = position.x * (rotation.z + rotation.z) - position.z * (rotation.x + rotation.x);
        float z = position.y * (rotation.x + rotation.x) - position.x * (rotation.y + rotation.y);
        return make_float3((rotation.y * z - rotation.z * y) + (x * rotation.w + position.x), (rotation.z * x - rotation.x * z) + (y * rotation.w + position.y), (rotation.x * y - rotation.y * x) + (z * rotation.w + position.z));
    }
}
#endif
