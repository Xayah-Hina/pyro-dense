/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#ifndef PYRO_HEADLESS_PLAYBACK_TRANSFORM_CUH
#define PYRO_HEADLESS_PLAYBACK_TRANSFORM_CUH
#include "graph/evaluation.hpp"
#include <array>
#include <cmath>
#include <cuda_runtime.h>
#include <numbers>
namespace headless {
    struct Pose {
        float3 position{};
        float4 rotation{0.f, 0.f, 0.f, 1.f};

        static Pose from_transform(const node::Transform& transform) {
            const auto& p = transform.position;
            return {make_float3(static_cast<float>(p[0]), static_cast<float>(p[1]), static_cast<float>(p[2])), rotation_from_degrees(transform.rotation)};
        }

        static float4 rotation_from_degrees(std::array<double, 3> angles) {
            for (auto& angle : angles) angle = ((angle * std::numbers::pi) / 180.0) * .5;
            return rotation_from_half_angles(angles);
        }

        static float4 rotation_from_half_angles(const std::array<double, 3>& half_angles) {
            double x = half_angles[0], y = half_angles[1], z = half_angles[2];
            double sx = std::sin(x), cx = std::cos(x), sy = std::sin(y), cy = std::cos(y), sz = std::sin(z), cz = std::cos(z);
            double w  = ((cx * cy - sx * 0.0) - 0.0 * sy) - 0.0 * 0.0;
            double qx = ((0.0 * cx + cy * sx) - 0.0 * 0.0) + sy * 0.0;
            double qy = ((cx * sy + sx * 0.0) + cy * 0.0) - 0.0 * 0.0;
            double qz = (cx * 0.0 - sx * sy) + 0.0 * 0.0 + cy * 0.0;
            return {
                static_cast<float>(((qx * cz + 0.0 * w) - sz * qy) + 0.0 * qz),
                static_cast<float>((sz * qx + 0.0 * w + cz * qy) - 0.0 * qz),
                static_cast<float>((sz * w - 0.0 * qx) + 0.0 * qy + cz * qz),
                static_cast<float>(((w * cz - 0.0 * qx) - 0.0 * qy) - qz * sz),
            };
        }

        float3 apply_point(float3 point) const {
            float x     = point.z * (rotation.y + rotation.y) - point.y * (rotation.z + rotation.z);
            float y     = point.x * (rotation.z + rotation.z) - point.z * (rotation.x + rotation.x);
            float z     = point.y * (rotation.x + rotation.x) - point.x * (rotation.y + rotation.y);
            auto offset = make_float3((rotation.y * z - rotation.z * y) + (x * rotation.w + point.x), (rotation.z * x - rotation.x * z) + (y * rotation.w + point.y), (rotation.x * y - rotation.y * x) + (z * rotation.w + point.z));
            return make_float3(position.x + offset.x, position.y + offset.y, position.z + offset.z);
        }

        float4 apply_rotation(float4 local) const {
            return {
                ((rotation.x * local.w + rotation.w * local.x) - rotation.z * local.y) + rotation.y * local.z,
                (rotation.y * local.w + rotation.z * local.x + rotation.w * local.y) - rotation.x * local.z,
                (rotation.z * local.w - rotation.y * local.x) + rotation.x * local.y + rotation.w * local.z,
                ((rotation.w * local.w - rotation.x * local.x) - rotation.y * local.y) - rotation.z * local.z,
            };
        }

        Pose compose(const Pose& local) const { return {apply_point(local.position), apply_rotation(local.rotation)}; }
    };
}
#endif
