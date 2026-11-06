/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-05
 */

#include "burst.cuh"
#include "math.cuh"
#include <algorithm>
#include <bit>
#include <cmath>
#include <numbers>
namespace node {
    BurstConfig::BurstConfig() {
        for (int i = 0; i < 256; ++i) growth[i] = static_cast<float>(i) / 255.f;
    }
    void BurstState::append(const BurstConfig& config, double time, float fps, float voxel_size, float3 parent_position, float4 parent_rotation, std::vector<pyro::DistanceOp>& destination) {
        if (time < this->last_time) {
            this->previous_trigger = false;
            this->trigger_time     = 0;
        }
        this->last_time = time;
        if (config.trigger && !this->previous_trigger) this->trigger_time = time + 10000.0;
        this->previous_trigger = config.trigger;
        int count              = static_cast<int>(std::round(config.element_count));
        double trigger_time    = this->trigger_time - 10000.0;
        double phase, next_phase;
        std::int64_t cycle{};
        if (config.emission == 0) {
            phase      = (time - trigger_time) / config.burst_duration;
            next_phase = ((1.0 / static_cast<double>(fps) + time) - trigger_time) / config.burst_duration;
        } else {
            double duration = config.burst_duration + config.interval;
            cycle           = static_cast<std::int64_t>(std::floor(time / duration)) * 5000;
            double elapsed  = std::fmod(time, duration);
            phase           = elapsed / config.burst_duration;
            next_phase      = phase + 1.0 / static_cast<double>(fps);
        }
        std::array<double, 3> half_angles;
        for (int axis = 0; axis < 3; ++axis) half_angles[axis] = ((config.rotation[axis] * std::numbers::pi) / 180.0) * .5;
        auto rotation          = rotation_quaternion(half_angles);
        auto combined_rotation = quaternion_product(parent_rotation, rotation);
        for (int index = 0; index < count; ++index) {
            std::int64_t seed = static_cast<std::int64_t>(trigger_time * 60.0) + index * 1234ll + cycle + static_cast<std::int64_t>(config.seed) * 0x16489ll;
            std::array<float, 18> random;
            auto random_state = std::bit_cast<std::uint64_t>(seed);
            for (int i = 0; i < 18; ++i) {
                auto value     = std::bit_cast<std::int64_t>((random_state + i * 123ull) * 134775813ull + 1);
                random[i]      = static_cast<float>(std::abs(static_cast<double>(value % 0x100000000ll) * 0x1p-32));
                auto increment = static_cast<std::int64_t>(static_cast<double>(random[i]) * static_cast<double>(std::bit_cast<std::int64_t>(random_state)));
                random_state += (std::bit_cast<std::int64_t>(random_state * 9) > 1 ? 1 : 0) + std::bit_cast<std::uint64_t>(increment);
            }
            float fraction   = static_cast<float>(index) / static_cast<float>(count);
            float3 direction = make_float3((random[6] - .5f) + (random[6] - .5f), (random[7] - .5f) + (random[7] - .5f), (random[8] - .5f) + (random[8] - .5f));
            float3 extents   = make_float3(static_cast<float>(config.extents[0]), static_cast<float>(config.extents[1]), static_cast<float>(config.extents[2]));
            float3 position  = make_float3(direction.x * .5f * extents.x, direction.y * .5f * extents.y, direction.z * .5f * extents.z);
            if (config.distribution > 0) {
                float length = std::sqrt(direction.z * direction.z + (direction.y * direction.y + direction.x * direction.x));
                direction    = make_float3(direction.x / length, direction.y / length, direction.z / length);
                if (config.distribution == 1) position.x = (fraction - .5f) * extents.x;
                if (config.distribution == 2) position.y = (fraction - .5f) * extents.y;
                if (config.distribution == 3) position.z = extents.z * (fraction - .5f);
                if (config.distribution == 4 || config.distribution == 5) {
                    float radius = config.distribution == 4 ? std::pow(fraction, random[3]) : std::sqrt(fraction);
                    position     = make_float3(direction.x * .5f * extents.x * radius, radius * ((direction.y * .5f) * extents.y), radius * ((direction.z * .5f) * extents.z));
                }
            }
            float distance          = std::sqrt(position.z * position.z + (position.x * position.x + position.y * position.y));
            float maximum_extent    = static_cast<float>(std::max({config.extents[0], config.extents[1], config.extents[2]}) * .5);
            float size_distribution = 1, trigger_order = 1;
            for (int which = 0; which < 2; ++which) {
                int mode    = which == 0 ? config.size_distribution : config.trigger_order;
                float value = 1;
                switch (mode) {
                case 0: value = fraction; break;
                case 1: value = random[which == 0 ? 3 : 4]; break;
                case 2: value = distance / maximum_extent; break;
                case 3: value = distance / -maximum_extent + 1.f; break;
                case 4: value = (extents.x * .5f + position.x) / extents.x; break;
                case 5: value = 1.f - (extents.x * .5f + position.x) / extents.x; break;
                case 6: value = (extents.y * .5f + position.y) / extents.y; break;
                case 7: value = 1.f - (extents.y * .5f + position.y) / extents.y; break;
                case 8: value = (extents.z * .5f + position.z) / extents.z; break;
                case 9: value = 1.f - (extents.z * .5f + position.z) / extents.z; break;
                case 10: value = 0; break;
                }
                if (which == 0) size_distribution = std::clamp(value, 0.f, 1.f);
                else trigger_order = std::clamp(value, 0.f, .9999f);
            }
            float end            = (static_cast<float>(config.expansion_duration[1] - config.expansion_duration[0]) * random[4] + static_cast<float>(config.expansion_duration[0])) / static_cast<float>(config.burst_duration) + trigger_order;
            float current_growth = -100, next_growth = -100, active = -100;
            float current_phase = static_cast<float>(phase), future_phase = static_cast<float>(next_phase);
            if (trigger_order <= current_phase && current_phase <= end) {
                float current = current_phase - trigger_order, next = future_phase - trigger_order;
                if (config.emission != 0) {
                    current = std::fmod(current + 1.f, 1.f);
                    next    = std::fmod(next + 1.f, 1.f);
                }
                current        = std::clamp(current / (end - trigger_order), 0.f, 1.f);
                next           = std::clamp(next / (end - trigger_order), 0.f, 1.f);
                float minimum  = static_cast<float>(config.expansion_range[0]);
                float range    = static_cast<float>(config.expansion_range[1] - config.expansion_range[0]);
                current_growth = (config.growth[static_cast<int>(current * 255.f)] * range + minimum) * .01f;
                next_growth    = (range * config.growth[static_cast<int>(next * 255.f)] + minimum) * .01f;
                active         = 1;
            }
            float initial_radius = static_cast<float>(config.initial_radius[1] - config.initial_radius[0]) * size_distribution + static_cast<float>(config.initial_radius[0]);
            float radius         = current_growth * initial_radius;
            float thickness      = config.relative_thickness ? static_cast<float>(config.thickness_percent) * .01f * radius : static_cast<float>(config.thickness) * active;
            float width          = config.relative_width ? static_cast<float>(config.width_percent) * .01f * radius : active * static_cast<float>(config.width);
            position             = rotate_position(position, rotation);
            position             = make_float3(position.x + static_cast<float>(config.position[0]), position.y + static_cast<float>(config.position[1]), position.z + static_cast<float>(config.position[2]));
            position             = rotate_position(position, parent_rotation);
            position             = make_float3(parent_position.x + position.x, parent_position.y + position.y, parent_position.z + position.z);
            std::array<double, 3> shape_angles;
            for (int axis = 0; axis < 3; ++axis) {
                float centered     = (random[15 + axis] - .5f) + (random[15 + axis] - .5f);
                float angle        = (centered * std::numbers::pi_v<float>) / 180.f;
                shape_angles[axis] = (config.rotation_randomness[axis] * static_cast<double>(angle) + (config.shape_rotation[axis] * std::numbers::pi) / 180.0) * .5;
            }
            pyro::DistanceOp operation{};
            operation.rot            = quaternion_product(combined_rotation, rotation_quaternion(shape_angles));
            operation.pos            = position;
            operation.scale          = 1;
            operation.previous_rot   = operation.rot;
            operation.previous_pos   = operation.pos;
            operation.previous_scale = 1;
            operation.type           = (index == 0 ? 20 : 110) + config.shape;
            operation.params[0]      = radius;
            operation.params[1]      = thickness;
            operation.params[2]      = width;
            operation.params[4]      = voxel_size * (static_cast<float>(config.velocity_injection) * (next_growth * initial_radius - radius));
            destination.push_back(operation);
        }
    }
}
