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
    inline float4 rotation_quaternion(const std::array<float, 3>& half_angles) {
        float x = half_angles[0], y = half_angles[1], z = half_angles[2];
        float sx = std::sin(x), cx = std::cos(x), sy = std::sin(y), cy = std::cos(y), sz = std::sin(z), cz = std::cos(z);
        float w  = ((cx * cy - sx * 0.f) - 0.f * sy) - 0.f * 0.f;
        float qx = ((0.f * cx + cy * sx) - 0.f * 0.f) + sy * 0.f;
        float qy = ((cx * sy + sx * 0.f) + cy * 0.f) - 0.f * 0.f;
        float qz = (cx * 0.f - sx * sy) + 0.f * 0.f + cy * 0.f;
        return make_float4(((qx * cz + 0.f * w) - sz * qy) + 0.f * qz, (sz * qx + 0.f * w + cz * qy) - 0.f * qz, (sz * w - 0.f * qx) + 0.f * qy + cz * qz, ((w * cz - 0.f * qx) - 0.f * qy) - qz * sz);
    }
    inline std::array<float, 16> compose_transform(float3 scale, float3 position, float4 rotation) {
        float xx = rotation.x * rotation.x, yy = rotation.y * rotation.y, zz = rotation.z * rotation.z;
        float xy = rotation.x * rotation.y, xz = rotation.x * rotation.z, yz = rotation.y * rotation.z;
        float wx = rotation.w * rotation.x, wy = rotation.w * rotation.y, wz = rotation.w * rotation.z;
        return {(1.f - 2.f * (yy + zz)) * scale.x, 2.f * (xy + wz) * scale.x, 2.f * (xz - wy) * scale.x, 0, 2.f * (xy - wz) * scale.y, (1.f - 2.f * (xx + zz)) * scale.y, 2.f * (yz + wx) * scale.y, 0, 2.f * (xz + wy) * scale.z, 2.f * (yz - wx) * scale.z, (1.f - 2.f * (xx + yy)) * scale.z, 0, position.x, position.y, position.z, 1};
    }
    inline std::array<float, 16> multiply_transform(const std::array<float, 16>& a, const std::array<float, 16>& b) {
        std::array<float, 16> result;
        for (int column = 0; column < 4; ++column)
            for (int row = 0; row < 4; ++row) result[column * 4 + row] = (a[row] * b[column * 4] + a[8 + row] * b[column * 4 + 2]) + (a[4 + row] * b[column * 4 + 1] + a[12 + row] * b[column * 4 + 3]);
        return result;
    }
    inline std::array<float, 16> inverse_transpose(const std::array<float, 16>& matrix) {
        std::array<float, 16> result{matrix[5] * matrix[10] - matrix[6] * matrix[9], matrix[6] * matrix[8] - matrix[4] * matrix[10], matrix[4] * matrix[9] - matrix[5] * matrix[8], 0, matrix[9] * matrix[2] - matrix[10] * matrix[1], matrix[10] * matrix[0] - matrix[8] * matrix[2], matrix[8] * matrix[1] - matrix[9] * matrix[0], 0, matrix[1] * matrix[6] - matrix[2] * matrix[5], matrix[2] * matrix[4] - matrix[0] * matrix[6], matrix[0] * matrix[5] - matrix[1] * matrix[4], 0, 0, 0, 0, 1};
        float reciprocal = 1.f / ((matrix[0] * result[0] + matrix[4] * result[4]) + matrix[8] * result[8]);
        for (int column = 0; column < 3; ++column) {
            result[column * 4 + 3] = -((matrix[12] * result[column * 4] + matrix[13] * result[column * 4 + 1]) + matrix[14] * result[column * 4 + 2]);
            for (int row = 0; row < 4; ++row) result[column * 4 + row] *= reciprocal;
        }
        return result;
    }
    inline float4 quaternion_product(float4 a, float4 b) {
        return make_float4(((a.x * b.w + a.w * b.x) - a.z * b.y) + a.y * b.z, (a.y * b.w + a.z * b.x + a.w * b.y) - a.x * b.z, (a.z * b.w - a.y * b.x) + a.x * b.y + a.w * b.z, ((a.w * b.w - a.x * b.x) - a.y * b.y) - a.z * b.z);
    }
    inline float3 rotate_position(float3 position, float4 rotation) {
        float x = position.z * (rotation.y + rotation.y) - position.y * (rotation.z + rotation.z);
        float y = position.x * (rotation.z + rotation.z) - position.z * (rotation.x + rotation.x);
        float z = position.y * (rotation.x + rotation.x) - position.x * (rotation.y + rotation.y);
        return make_float3((rotation.y * z - rotation.z * y) + (x * rotation.w + position.x), (rotation.z * x - rotation.x * z) + (y * rotation.w + position.y), (rotation.x * y - rotation.y * x) + (z * rotation.w + position.z));
    }
}
#endif
