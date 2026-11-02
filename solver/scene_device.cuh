#ifndef PYRO_SCENE_DEVICE_CUH
#define PYRO_SCENE_DEVICE_CUH
#include "shape.cuh"
namespace pyro {
    static __device__ const Matrix3 force_noise_rotation = Matrix3(0.00f, 0.80f, 0.60f, -0.80f, 0.36f, -0.48f, -0.60f, -0.48f, 0.64f);

    static __device__ __forceinline__ float distance_capped_cone_segment(float3 p, float3 a, float3 b, float ra, float rb) {
        float rba  = rb - ra;
        float baba = dot(b - a, b - a);
        float papa = dot(p - a, p - a);
        float paba = dot(p - a, b - a) / baba;
        float x    = sqrt(papa - paba * paba * baba);
        float cax  = max(0.0f, x - ((paba < 0.5f) ? ra : rb));
        float cay  = abs(paba - 0.5f) - 0.5f;
        float k    = rba * rba + baba;
        float f    = clamp((rba * (x - ra) + paba * baba) / k, 0.0f, 1.0f);
        float cbx  = x - ra - f * rba;
        float cby  = paba - f;
        float s    = (cbx < 0.0f && cay < 0.0f) ? -1.0f : 1.0f;
        return s * sqrt(min(cax * cax + cay * cay * baba, cbx * cbx + cby * cby * baba));
    }
    static __device__ __forceinline__ float trace_cone_distance(float3 p, float r, float3 pp, float pr) {
        float d_first_sphere  = signed_distance_sphere(p - pp, pr);
        float d_second_sphere = signed_distance_sphere(p, r);
        float d_rounded_cone  = distance_capped_cone_segment(p, pp, to_float3(0.0f), pr, r);

        return min(max(-d_first_sphere, d_second_sphere), max(-d_first_sphere, d_rounded_cone));
    }
    static __device__ __forceinline__ float trace_capsule_distance(float3 p, float r, float3 pp) {
        float d_first_sphere  = signed_distance_sphere(p - pp, r);
        float d_second_sphere = signed_distance_sphere(p, r);
        float d_capsule       = signed_distance_capsule(p, pp, to_float3(0.0f), r);

        return min(max(-d_first_sphere, d_second_sphere), max(-d_first_sphere, d_capsule));
    }

    static __device__ __forceinline__ float distance_particle_impacts(const Particle* particles, float3 p, int part_offset, int part_count) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            if (particles[i].impact_size <= 0.0f) continue;
            float3 part_pos = particles[i].impact_position;
            dist            = min(dist, length(part_pos - p) - particles[i].impact_size);
        }
        return dist;
    }
    static __device__ __forceinline__ float distance_particles(const Particle* particles, float3 p, int part_offset, int part_count) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos = particles[i].position;

            dist = min(dist, length(part_pos - p) - particles[i].size);
        }
        return dist;
    }
    static __device__ __forceinline__ float distance_particle_capsules(const Particle* particles, float3 p, int part_offset, int part_count, float stretching) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 relative  = p - particles[i].position;
            float3 segment   = particles[i].velocity * stretching;
            float projection = clamp(dot(-segment, relative) / dot(segment, segment), 0.f, 1.f);
            float3 nearest   = make_float3(__fmaf_rn(segment.x, projection, relative.x), __fmaf_rn(segment.y, projection, relative.y), __fmaf_rn(segment.z, projection, relative.z));
            dist             = min(dist, length(nearest) - particles[i].size);
        }

        return dist;
    }
    static __device__ __forceinline__ float distance_particles_with_velocity(const Particle* particles, float3 p, int part_offset, int part_count, float3& extra_speed) {
        float dist  = 1e9f;
        extra_speed = to_float3(0.0f);

        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos  = particles[i].position;
            float local_dist = length(part_pos - p) - particles[i].size;

            float attenuation = clamp(local_dist, 0.f, 1.f);
            float3 velocity   = (particles[i].velocity + qrot(part_pos - p, particles[i].rotational_speed)) - (part_pos - p);
            extra_speed += make_float3(__fmaf_rn(-attenuation, velocity.x, velocity.x), __fmaf_rn(-attenuation, velocity.y, velocity.y), __fmaf_rn(-attenuation, velocity.z, velocity.z));

            dist = min(dist, local_dist);
        }
        return dist;
    }
    static __device__ __forceinline__ float distance_particle_capsules_with_velocity(const Particle* particles, float3 p, int part_offset, int part_count, float3& extra_speed, float stretching) {
        float dist  = 1e9f;
        extra_speed = to_float3(0.0f);

        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos  = particles[i].position;
            float3 relative  = p - part_pos;
            float3 segment   = particles[i].velocity * stretching;
            float projection = clamp(dot(-segment, relative) / dot(segment, segment), 0.f, 1.f);
            float3 nearest   = make_float3(__fmaf_rn(segment.x, projection, relative.x), __fmaf_rn(segment.y, projection, relative.y), __fmaf_rn(segment.z, projection, relative.z));
            float local_dist = length(nearest) - particles[i].size;

            float attenuation = clamp(local_dist, 0.f, 1.f);
            float3 velocity   = (particles[i].velocity + qrot(part_pos - p, particles[i].rotational_speed)) - (part_pos - p);
            extra_speed += make_float3(__fmaf_rn(-attenuation, velocity.x, velocity.x), __fmaf_rn(-attenuation, velocity.y, velocity.y), __fmaf_rn(-attenuation, velocity.z, velocity.z));
            dist = min(dist, local_dist);
        }
        return dist;
    }

    template <bool emission = true>
    static __device__ __forceinline__ float evaluate_shape_distance(const SceneQueries& params, float3 p, DistanceOp op, bool get_speed, float3& extra_speed, float& extra_mask_weight) {
        extra_mask_weight = 1.0f;
        extra_speed       = to_float3(0.0f);
        float4 size       = make_float4(op.params[0], op.params[1], op.params[2], op.params[3]);
        float3 original_p = p;

        if ((op.type != 13) && (op.type != 14) && (op.type != 17)) {

            p -= op.pos;
            p /= op.scale;
            p = qrot(p, qconj(op.rot));
        }

        float dist = 10000.0f;
        if (op.type == 0) {

            unsigned int trace_mode = __float_as_uint(op.params[1]);
            if (trace_mode == 0) {
                dist = signed_distance_sphere(p, size.x);
            } else {
                float3 pp = op.previous_pos - op.pos;
                pp /= op.scale;
                pp = qrot(pp, qconj(op.rot));

                if (trace_mode == 1) dist = trace_cone_distance(p, size.x, pp, op.params[2]);
                else dist = trace_capsule_distance(p, size.x, pp);
            }

        } else if (op.type == 1) {
            dist = signed_distance_box(p, 0.5f * to_float3(size));
        } else if (op.type == 2) {
            dist = signed_distance_box(p, 0.5f * (to_float3(size) - size.w * 1.4142135623731f)) - size.w;
        } else if (op.type == 3) {
            dist = signed_distance_capsule(p, make_float3(0, 0, -0.5f * size.x), make_float3(0, 0, 0.5f * size.x), size.y);
        } else if (op.type == 4) {
            dist = signed_distance_torus(p, to_float2(size));
        } else if (op.type == 5) {
            dist = signed_distance_cylinder(p, to_float2(size));
        } else if (op.type == 6) {
            dist = signed_distance_cylinder(p, to_float2(size) - size.w) - size.w;
        } else if (op.type == 7) {
            dist = signed_distance_tube(p, to_float2(size), size.z, size.w);
        } else if (op.type == 8) {
            dist = signed_distance_capped_cone(p, size.x, size.y, size.z);
        } else if (op.type == 9) {
            dist = signed_distance_rounded_cone(p, size.x, size.y, size.z);
        } else if (op.type == 10) {
            dist = signed_distance_ellipsoid(p, to_float3(size));
        } else if (op.type == 11) {
            dist = signed_distance_cutsphere(p, size.x, 0.0f);
        } else if (op.type == 12) {
            dist = signed_distance_spiral(p, size.x, max(0.01f, size.y), size.z, size.w);
        } else if (op.type == 13) {
            dist = get_speed ? distance_particles_with_velocity(params.particles, p, op.particles_info >> 16, op.particles_info & 0xFFFF, extra_speed) : distance_particles(params.particles, p, op.particles_info >> 16, op.particles_info & 0xFFFF);
            extra_speed *= op.params[5];
        } else if (op.type == 14) {
            dist = get_speed ? distance_particle_capsules_with_velocity(params.particles, p, op.particles_info >> 16, op.particles_info & 0xFFFF, extra_speed, op.params[6]) : distance_particle_capsules(params.particles, p, op.particles_info >> 16, op.particles_info & 0xFFFF, op.params[6]);
            extra_speed *= op.params[5];
        } else if (op.type == 17) {
            dist = distance_particle_impacts(params.particles, p, op.particles_info >> 16, op.particles_info & 0xFFFF);
            extra_speed *= op.params[5];
        } else if (op.type == 22) {
            float dist1 = signed_distance_cylinder(p, to_float2(size));
            float dist2 = signed_distance_cylinder(p, make_float2(size.x - size.z, size.y + 5.0f));
            dist        = max(-dist2, dist1);

            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 23) {
            float dist1_2 = signed_distance_sphere(p, size.x);
            float dist2_2 = signed_distance_sphere(p, size.x - size.z);
            dist          = max(-dist2_2, dist1_2);
            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        }
        if (op.type == 20) {
            dist = signed_distance_sphere(p, size.x);
            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 21) {
            dist = signed_distance_cylinder(p, to_float2(size));
            if (dist < 0.0f) {
                extra_speed = (p / (length(p) + 0.0001f)) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 24) {
            dist = signed_distance_rounded_cone(p - make_float3(0.0f, 0.0f, size.x * 0.05f), size.y, 0.0f, size.x * 0.95f);
            if (dist < 0.0f) {
                extra_speed = make_float3(0.0f, 0.0f, 1.0f) * op.params[4];
                extra_speed = qrot(extra_speed, op.rot);
            }
        } else if (op.type == 15) {
            unsigned int packed_float = __float_as_uint(op.params[0]);
            unsigned int seed         = packed_float & 0xFFFF;
            unsigned int octaves      = (packed_float >> 24);
            float lacunarity          = op.params[1];
            float gain                = op.params[2];
            float amplitude           = op.params[3];
            float bias                = op.params[4];
            float frequency           = 1.0f;
            dist                      = 0.0f;
            float anim_time           = params.time * op.params[5];
            float phase               = 1.0f;

            for (unsigned int i = 0; i < octaves; i++) {
                p = force_noise_rotation * p;

                float n = noise_in4_d_out1_d(to_float4(frequency * p, float(seed) + anim_time * phase), false);
                dist    = __fadd_rn(dist, __fmaf_rn(__fmul_rn(n, amplitude), 2.f, -amplitude));
                frequency *= lacunarity;
                amplitude *= gain;
                phase -= 0.01f;
            }
            dist += bias;
        } else if (op.type == 16) {

            int mask_index    = __float_as_int(op.params[3]);
            int texture_index = __float_as_int(op.params[4]);

            float4 velocity_density = to_float4(0.0f);
            float mask              = 1.0f;
            float3 image_size, uvw;

            switch (texture_index) {
            case 0:
                image_size       = to_float3(params.animation_sdf_velocity0.size);
                uvw              = (original_p + 0.5f) / image_size;
                velocity_density = sample_linear(params.animation_sdf_velocity0, uvw);
                if (mask_index >= 0) mask = component(sample_linear(params.animation_mask0, uvw), mask_index);
                break;
            case 1:
                image_size       = to_float3(params.animation_sdf_velocity1.size);
                uvw              = (original_p + 0.5f) / image_size;
                velocity_density = sample_linear(params.animation_sdf_velocity1, uvw);
                if (mask_index >= 0) mask = component(sample_linear(params.animation_mask1, uvw), mask_index);
                break;
            case 2:
                image_size       = to_float3(params.animation_sdf_velocity2.size);
                uvw              = (original_p + 0.5f) / image_size;
                velocity_density = sample_linear(params.animation_sdf_velocity2, uvw);
                if (mask_index >= 0) mask = component(sample_linear(params.animation_mask2, uvw), mask_index);
                break;
            case 3:
                image_size       = to_float3(params.animation_sdf_velocity3.size);
                uvw              = (original_p + 0.5f) / image_size;
                velocity_density = sample_linear(params.animation_sdf_velocity3, uvw);
                if (mask_index >= 0) mask = component(sample_linear(params.animation_mask3, uvw), mask_index);
                break;
            }

            float3 velocity = to_float3(velocity_density);
            float density   = velocity_density.w;

            dist = density;

            dist = dist - op.params[emission ? 2 : 0];

            extra_mask_weight = mask;
            extra_speed       = velocity;
            op.scale          = 1.0f;
        }

        return dist * op.scale;
    }

    template <bool emission = true, int capacity = 2>
    static __device__ __forceinline__ float distance_force_mask(const SceneQueries& params, float3 p, int start, int num) {
        float3 extra_speed;

        float stack_dist[capacity];
        unsigned int stack_len = 0;
        float dist_all         = 1e9f;

        for (int i = 0; i < num; i++) {

            DistanceOp op = params.shape_ops[start + i];

            if (op.type < 99) {
                float local_extra_mask_weight = 1.0f;
                float dist                    = evaluate_shape_distance<emission>(params, p, op, true, extra_speed, local_extra_mask_weight);
                dist                          = __fadd_rn(__fmaf_rn(-local_extra_mask_weight, 1000.0f, dist), 1000.0f);
                stack_dist[stack_len]         = dist;
                stack_len++;
            } else if (op.type < 199) {
                float orig_dist = stack_dist[stack_len - 1];

                float dist_2              = signed_distance_distance_op_modifier(p, op, orig_dist, extra_speed);
                stack_dist[stack_len - 1] = dist_2;
            } else if (op.type < 299) {
                float orig_dist0 = stack_dist[stack_len - 2];
                float orig_dist1 = stack_dist[stack_len - 1];

                float dist_3              = signed_distance_distance_op_blend(op, orig_dist0, orig_dist1);
                stack_dist[stack_len - 2] = dist_3;
                stack_len--;
            }
        }
        if (stack_len == 0) return dist_all;

        dist_all = stack_dist[0];
        return dist_all;
    }
    static __device__ __forceinline__ uint3 force_hash(uint4 v) {
        v = v * 1664525u + 1013904223u;

        v.x += v.y * v.w;
        v.y += v.z * v.x;
        v.z += v.x * v.y;
        v.w += v.y * v.z;
        v.x += v.y * v.w;
        v.y += v.z * v.x;
        v.z += v.x * v.y;
        return to_uint3(v) >> 16u;
    }
    static __device__ __forceinline__ Matrix4x3 simplex_coordinates(float3 p) {

        float3 tetbase = floor(p + dot(p, to_float3(1.f / 3.f)));
        float3 base    = tetbase - dot(tetbase, to_float3(1.f / 6.f));
        float3 tf      = p - base;

        float3 g = step(swizzle<1, 2, 2>(tf), swizzle<0, 1, 0>(tf));
        g.z      = 1.0f - g.z;
        float3 h = 1.f - swizzle<2, 0, 1>(g);

        return Matrix4x3(base, base + min(g, h) - 1.f / 6.f, base + max(g, h) - 1.f / 3.f, base + 0.5f);
    }
    static __device__ __forceinline__ float4 simplex_fade(Matrix4x3 f) {
        const float scale = 1024.f / 375.f;
        float4 d          = make_float4(dot(f[0], f[0]), dot(f[1], f[1]), dot(f[2], f[2]), dot(f[3], f[3]));
        float4 s          = clamp(2.f * d, 0.f, 1.f);

        return (1.f * scale + s * (-3.f * scale + s * (3.f * scale - s * scale)));
    }
    static __device__ __forceinline__ Matrix3x4 simplex_fade_derivative(Matrix4x3 f) {
        const float scale = 1024.f / 375.f;
        float4 d          = make_float4(dot(f[0], f[0]), dot(f[1], f[1]), dot(f[2], f[2]), dot(f[3], f[3]));
        float4 s          = clamp(2.f * d, 0.f, 1.f);

        s = -12.f * scale + s * (24.f * scale - s * (12.f * scale));

        return Matrix3x4(s * make_float4(component(f[0], 0), component(f[1], 0), component(f[2], 0), component(f[3], 0)), s * make_float4(component(f[0], 1), component(f[1], 1), component(f[2], 1), component(f[3], 1)), s * make_float4(component(f[0], 2), component(f[1], 2), component(f[2], 2), component(f[3], 2)));
    }
    static __device__ __forceinline__ float3 simplex_noise_gradient(float3 v, unsigned int offset) {
        const uint3 g_mask   = make_uint3(0x8000, 0x4000, 0x2000);
        const float3 g_scale = 1.f / make_float3(0x4000, 0x2000, 0x1000);

        Matrix4x3 t = simplex_coordinates(v), gvec[3], fv;
        Matrix3x4 grad;

        for (int i = 0; i < 4; ++i) {
            fv[i]                 = v - t[i];
            uint3 rand            = force_hash(to_uint4(to_int3(floor(6.f * t[i] + 0.5f)), offset));
            gvec[0][i]            = to_float3(swizzle<0, 0, 0>(rand) & g_mask) * g_scale - 1.f;
            gvec[1][i]            = to_float3(swizzle<1, 1, 1>(rand) & g_mask) * g_scale - 1.f;
            gvec[2][i]            = to_float3(swizzle<2, 2, 2>(rand) & g_mask) * g_scale - 1.f;
            component(grad[0], i) = dot(gvec[0][i], fv[i]);
            component(grad[1], i) = dot(gvec[1][i], fv[i]);
            component(grad[2], i) = dot(gvec[2][i], fv[i]);
        }

        float4 sv = simplex_fade(fv);
        return make_float3(dot(sv, grad[0]), dot(sv, grad[1]), dot(sv, grad[2]));
    }
    static __device__ __forceinline__ float3 curl_simplex(float3 v, unsigned int offset) {
        const uint3 g_mask   = make_uint3(0x8000, 0x4000, 0x2000);
        const float3 g_scale = 1.f / make_float3(0x4000, 0x2000, 0x1000);

        Matrix4x3 t = simplex_coordinates(v), gvec[3], fv;
        Matrix3x4 grad;

        for (int i = 0; i < 4; ++i) {
            fv[i]                 = v - t[i];
            uint3 rand            = force_hash(to_uint4(to_int3(floor(6.f * t[i] + 0.5f)), offset));
            gvec[0][i]            = to_float3(swizzle<0, 0, 0>(rand) & g_mask) * g_scale - 1.f;
            gvec[1][i]            = to_float3(swizzle<1, 1, 1>(rand) & g_mask) * g_scale - 1.f;
            gvec[2][i]            = to_float3(swizzle<2, 2, 2>(rand) & g_mask) * g_scale - 1.f;
            component(grad[0], i) = dot(gvec[0][i], fv[i]);
            component(grad[1], i) = dot(gvec[1][i], fv[i]);
            component(grad[2], i) = dot(gvec[2][i], fv[i]);
        }

        float4 sv    = simplex_fade(fv);
        Matrix3x4 ds = simplex_fade_derivative(fv);

        Matrix3 j;
        j[0] = ((gvec[0] * sv) + (grad[0] * ds));
        j[1] = ((gvec[1] * sv) + (grad[1] * ds));
        j[2] = ((gvec[2] * sv) + (grad[2] * ds));

        return make_float3(component(j[1], 2) - component(j[2], 1), component(j[2], 0) - component(j[0], 2), component(j[0], 1) - component(j[1], 0));
    }
    template <bool emission = true>
    static __device__ __forceinline__ float4 evaluate_force(const SceneQueries& params, float3 pos, int force_index, float time_in_seconds, float3 input_mask) {
        Force f = params.forces[force_index];

        if (f.num_shapes > 0) {
            float dist = distance_force_mask<emission>(params, pos, f.start_shapes, f.num_shapes);
            if (dist > 0.0f) return to_float4(0.0f);
        }

        float smoke_mask       = input_mask.x * 4.0f;
        float temperature_mask = input_mask.y * 0.00025f;
        float velocity_mask    = input_mask.z * 1.0f;

        float2 smoke_temperature_weight = unpack_half(f.weighting_params[0]);
        float2 velocity_constant_weight = unpack_half(f.weighting_params[1]);
        float2 smoke_thresholds         = unpack_half(f.weighting_params[2]);
        float2 temperature_thresholds   = unpack_half(f.weighting_params[3]);

        float weight = velocity_constant_weight.x * velocity_mask + smoke_temperature_weight.y * temperature_mask + smoke_temperature_weight.x * smoke_mask + velocity_constant_weight.y;

        if (temperature_mask < temperature_thresholds.x || temperature_mask > temperature_thresholds.y) weight = 0.0f;
        if (smoke_mask < smoke_thresholds.x || smoke_mask > smoke_thresholds.y) weight = 0.0f;

        weight = max(0.0f, weight);

        float3 force     = to_float3(0.0f);
        float divergence = 0.0f;

        if (f.type == 2) {
            if (weight > 1.0e-6f) {
                float3 p = pos;
                p -= f.pos;
                p /= max(0.0001f, f.scale);
                p = qrot(p, qconj(f.rot));

                unsigned int packed_float = __float_as_uint(f.params[0]);
                unsigned int seed         = packed_float & 0xFFFF;
                unsigned int octaves      = (packed_float >> 24);
                float lacunarity          = f.params[1];
                float gain                = f.params[2];
                float amplitude           = f.params[3];
                float3 bias               = make_float3(f.params[4], f.params[5], f.params[6]);
                float frequency           = 0.5f;
                float animation_speed     = f.params[7];
                float anim_time           = time_in_seconds * animation_speed;

                bool curl_noise = f.curl_noise;

                float3 ff = to_float3(0.0f);
                for (unsigned int i = 0; i < octaves; i++) {
                    if (curl_noise) {
                        if (animation_speed != 0.0f) {
                            int offset     = int(seed) + 16807 * int(floor(anim_time));
                            float fraction = fract(anim_time);

                            float3 c0 = curl_simplex(p * frequency, offset);
                            float3 c1 = curl_simplex(p * frequency, offset + 16807);

                            float3 c = amplitude * mix(c0, c1, fraction);
                            ff.x     = __fmaf_rn(c.x, 1.f / 7.f, ff.x);
                            ff.y     = __fmaf_rn(c.y, 1.f / 7.f, ff.y);
                            ff.z     = __fmaf_rn(c.z, 1.f / 7.f, ff.z);
                        } else {

                            float3 c_2 = amplitude * curl_simplex(p * frequency, int(seed));
                            ff.x       = __fmaf_rn(c_2.x, 1.f / 7.f, ff.x);
                            ff.y       = __fmaf_rn(c_2.y, 1.f / 7.f, ff.y);
                            ff.z       = __fmaf_rn(c_2.z, 1.f / 7.f, ff.z);
                        }
                    } else if (animation_speed != 0.0f) {
                        int offset_2     = int(seed) + 16807 * int(floor(anim_time));
                        float fraction_2 = fract(anim_time);

                        float3 g0 = simplex_noise_gradient(p * frequency, offset_2);
                        float3 g1 = simplex_noise_gradient(p * frequency, offset_2 + 16807);

                        float3 g = mix(g0, g1, fraction_2);

                        ff += amplitude * g;
                    } else {

                        float3 g_2 = simplex_noise_gradient(p * frequency, int(seed));
                        ff += amplitude * g_2;
                    }

                    frequency *= lacunarity;
                    amplitude *= gain;
                }
                force = (qrot(ff, f.rot) + bias) * weight;
            }
        } else {
            if (f.type == 3) {
                float strength = f.params[0];
                float3 size    = make_float3(f.params[1], f.params[2], f.params[3]);

                float3 p_2 = pos;
                p_2 -= f.pos;
                p_2 = qrot(p_2, qconj(f.rot));
                p_2 /= max(f.scale * size, 0.0001f);

                float3 ff_2 = to_float3(sample_linear(params.vector_field, p_2 + 0.5f)) * strength;
                force       = qrot(ff_2, f.rot) * weight;
            } else {
                divergence = f.scale;
                float3 p_3 = pos - f.pos;

                float inner_value      = f.params[3];
                float outer_value      = f.params[4];
                float inverse_exponent = f.params[5];
                float width            = f.params[6];
                float inner_bound      = f.params[7];

                float falloff_distance;
                if (f.type == 0) {
                    float repel_strength = f.params[0];

                    falloff_distance = length(p_3);

                    force = repel_strength * p_3 / max(0.0001f, falloff_distance);
                } else if (f.type == 1) {

                    float push_strength    = f.params[0];
                    float twist_strength   = f.params[1];
                    float repel_strength_2 = f.params[2];
                    float segment_length   = f.params[8];

                    float3 push_direction     = qrot(make_float3(0.0f, 0.0f, 1.0f), f.rot);
                    float distance_along_line = dot(p_3, push_direction);

                    float3 orthogonal_position = p_3 - distance_along_line * push_direction;
                    float distance_from_line   = length(orthogonal_position);

                    float3 repel_direction = orthogonal_position / max(0.0001f, distance_from_line);
                    float3 twist_direction = cross(push_direction, repel_direction);

                    if (segment_length >= 0.0f) {

                        float x          = distance_from_line - inner_bound;
                        float y          = abs(distance_along_line) - segment_length / 2.0f;
                        float d          = max(0, abs(x) * x) + max(0, abs(y) * y);
                        falloff_distance = sqrt(d) + inner_bound;
                    } else {

                        falloff_distance = distance_from_line;
                    }

                    force = (push_direction * push_strength) + (twist_direction * twist_strength) + (repel_direction * repel_strength_2);
                } else if (f.type == 4) {

                    float twist_strength_2 = f.params[0];
                    float push_strength_2  = f.params[1];
                    float repel_strength_3 = f.params[2];
                    float radius           = f.params[8];

                    p_3 = qrot(p_3, qconj(f.rot));

                    float radial_distance   = length(to_float2(p_3));
                    float3 radial_direction = to_float3(to_float2(p_3) / max(0.00001f, radial_distance), 0.0f);
                    falloff_distance        = length(p_3 - radial_direction * radius);

                    float3 twist_direction_2 = cross(make_float3(0.0f, 0.0f, 1.0f), radial_direction);

                    float3 repel_direction_2 = (p_3 - radial_direction * radius);
                    repel_direction_2 /= max(0.00001f, falloff_distance);

                    float3 push_direction_2 = cross(twist_direction_2, repel_direction_2);

                    force = (twist_direction_2 * twist_strength_2) + (push_direction_2 * push_strength_2) + (repel_direction_2 * repel_strength_3);

                    force = qrot(force, f.rot);
                }

                float normalized_falloff_distance = clamp((falloff_distance - inner_bound) / width, 0.0f, 1.0f);
                float falloff_intensity           = mix(inner_value, outer_value, pow(normalized_falloff_distance, inverse_exponent)) * weight;
                force *= falloff_intensity;

                divergence *= falloff_intensity;
            }

            float chaos_inverse_scale = f.chaos_params[0];
            float chaos_speed         = f.chaos_params[1];
            float chaos_intensity     = f.chaos_params[2];
            float chaos_seed          = f.chaos_params[3];
            if (chaos_intensity != 0.0f) {
                float noise_value = noise_in4_d_out1_d(to_float4(chaos_inverse_scale * pos, __fadd_rn(__fmaf_rn(time_in_seconds, chaos_speed, 1.f), chaos_seed)));
                force *= clamp(1.0f + 0.5f * noise_value * chaos_intensity, 0.0f, 2.0f);
            }
        }
        return to_float4(force, divergence);
    }
    template <bool emission = true>
    static __device__ __forceinline__ float4 sum_forces(const SceneQueries& params, float3 pos, int start_forces, int num_forces, float time_in_seconds, float3 input_mask) {
        float4 f = to_float4(0.0f);
        for (int i = 0; i < num_forces; i++) f += evaluate_force<emission>(params, pos, start_forces + i, time_in_seconds, input_mask);

        return f;
    }
    template <int capacity, typename Parameters>
    static __device__ __forceinline__ float collider_closest(const Parameters& params, float3 p, int id, int& closest, float3& extra_speed, float& extra_mask) {
        const Collider& collider = params.colliders[id];
        unsigned int stack[capacity];
        unsigned int length = 0;
        closest             = collider.start_shapes;
        extra_speed         = to_float3(0.f);
        extra_mask          = 1.f;
        for (int i = collider.start_shapes; i < collider.start_shapes + collider.num_shapes; ++i) {
            DistanceOp op = params.collision_shapes[i];
            if (op.type < 99) {
                float weight = 1.f;
                float3 speed = to_float3(0.f);
                float d      = evaluate_shape_distance<false>(params.queries, p, op, true, speed, weight);
                d            = __fadd_rn(__fmaf_rn(-weight, 1000.f, d), 1000.f);
                extra_speed += speed * weight;
                stack[length++] = pack_half(make_float2(d, float(i)));
            } else if (op.type < 199) {
                float2 top   = unpack_half(stack[length - 1]);
                float3 speed = to_float3(0.f);
                top.x        = signed_distance_distance_op_modifier(p, op, top.x, speed);
                extra_speed += speed;
                stack[length - 1] = pack_half(top);
            } else if (op.type < 299) {
                float2 a = unpack_half(stack[length - 2]), b = unpack_half(stack[length - 1]);
                int winner = 2;
                if (op.type == 200 || op.type == 201 || op.type == 206 || op.type == 207) winner = a.x < b.x ? 0 : 1;
                else if (op.type == 204 || op.type == 205) winner = a.x < b.x ? 1 : 0;
                else if (op.type == 202 || op.type == 203) winner = 0;
                stack[length - 2] = pack_half(make_float2(signed_distance_distance_op_blend(op, a.x, b.x), winner == 1 ? b.y : a.y));
                --length;
            }
        }
        if (length == 0) return 1e9f;
        float2 result = unpack_half(stack[0]);
        closest       = int(result.y);
        return result.x;
    }
    template <typename Parameters>
    static __device__ __forceinline__ float3 collider_velocity(const Parameters& params, float3 p, int id, int shape) {
        const DistanceOp& op = params.collision_shapes[shape];
        if (!op.is_moving) return to_float3(0.f);
        float3 local    = qrot((p - op.pos) / op.scale, qconj(op.rot));
        float3 previous = qrot(local, op.previous_rot) * op.previous_scale + op.previous_pos;
        return p - previous;
    }
    template <int capacity, typename Parameters>
    static __device__ __forceinline__ float3 collider_gradient(const Parameters& params, float3 p, int id, float& mask) {
        mask                 = 1.f;
        SceneQueries queries = params.queries;
        queries.shape_ops    = params.collision_shapes;
        const Collider& c    = params.colliders[id];
        float3 gradient      = make_float3(distance_force_mask<false, capacity>(queries, p + make_float3(1, 0, 0), c.start_shapes, c.num_shapes) - distance_force_mask<false, capacity>(queries, p - make_float3(1, 0, 0), c.start_shapes, c.num_shapes), distance_force_mask<false, capacity>(queries, p + make_float3(0, 1, 0), c.start_shapes, c.num_shapes) - distance_force_mask<false, capacity>(queries, p - make_float3(0, 1, 0), c.start_shapes, c.num_shapes), distance_force_mask<false, capacity>(queries, p + make_float3(0, 0, 1), c.start_shapes, c.num_shapes) - distance_force_mask<false, capacity>(queries, p - make_float3(0, 0, 1), c.start_shapes, c.num_shapes));
        return gradient * rsqrtf(__fmaf_rn(gradient.z, gradient.z, __fmaf_rn(gradient.y, gradient.y, __fmul_rn(gradient.x, gradient.x))));
    }

}
#endif
