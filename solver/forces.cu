#include "forces.cuh"
#include "shape.cuh"
#include <cuda/launch>

namespace pyro {
    struct VelocityReductionParameters {
        Field<Format::half4> velocity_input{};
        Field<Format::half4> reduced_velocity_output{};

        float3 reciprocal_size{};
    };

    struct VorticityParameters {
        Field<Format::half4> velocity_input{};
        Field<Format::half4> vorticity_output{};
    };

    struct VorticityConfinementParameters {
        Field<Format::half4> vorticity_input{};
        Field<Format::half4> velocity_input{};
        Field<Format::half4> voxel_input{};
        Field<Format::half4> vorticity_small_input{};
        Field<Format::half4> velocity_coarse_input{};

        Field<Format::half4> velocity_output{};

        int3 size{};
        float dt{};

        VorticityConfig config;
    };

    __global__ void velocity_reduction(VelocityReductionParameters params) {

        int3 gid   = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        float3 uvw = (to_float3((4 * gid + 1)) * params.reciprocal_size);

        float3 sum = to_float3(0.0f);
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, 0, 0)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(2, 0, 0)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, 2, 0)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(2, 2, 0)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, 0, 2)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(2, 0, 2)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(0, 2, 2)));
        sum += to_float3(sample_offset(params.velocity_input, uvw, make_int3(2, 2, 2)));

        store(params.reduced_velocity_output, gid, to_float4(sum / 8.0f, 0.0f));
    }

    __global__ void vorticity(VorticityParameters params) {

        int3 index = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));

        int3 upper = make_int3(index.x, index.y, index.z);
        int3 lower = upper - 1;

        float3 v_wsd = to_float3(load(params.velocity_input, make_int3(lower.x, lower.y, lower.z)));
        float3 v_esd = to_float3(load(params.velocity_input, make_int3(upper.x, lower.y, lower.z)));
        float3 v_wnd = to_float3(load(params.velocity_input, make_int3(lower.x, upper.y, lower.z)));
        float3 v_end = to_float3(load(params.velocity_input, make_int3(upper.x, upper.y, lower.z)));
        float3 v_wsu = to_float3(load(params.velocity_input, make_int3(lower.x, lower.y, upper.z)));
        float3 v_esu = to_float3(load(params.velocity_input, make_int3(upper.x, lower.y, upper.z)));
        float3 v_wnu = to_float3(load(params.velocity_input, make_int3(lower.x, upper.y, upper.z)));
        float3 v_enu = to_float3(load(params.velocity_input, make_int3(upper.x, upper.y, upper.z)));

        float dvdx = 0.25f * ((v_esd.y + v_end.y + v_esu.y + v_enu.y) - (v_wsd.y + v_wnd.y + v_wsu.y + v_wnu.y));
        float dwdx = 0.25f * ((v_esd.z + v_end.z + v_esu.z + v_enu.z) - (v_wsd.z + v_wnd.z + v_wsu.z + v_wnu.z));

        float dudy = 0.25f * ((v_wnd.x + v_end.x + v_wnu.x + v_enu.x) - (v_wsd.x + v_esd.x + v_wsu.x + v_esu.x));
        float dwdy = 0.25f * ((v_wnd.z + v_end.z + v_wnu.z + v_enu.z) - (v_wsd.z + v_esd.z + v_wsu.z + v_esu.z));

        float dudz = 0.25f * ((v_wsu.x + v_esu.x + v_wnu.x + v_enu.x) - (v_wsd.x + v_esd.x + v_wnd.x + v_end.x));
        float dvdz = 0.25f * ((v_wsu.y + v_esu.y + v_wnu.y + v_enu.y) - (v_wsd.y + v_esd.y + v_wnd.y + v_end.y));

        float3 w = make_float3(dwdy - dvdz, dudz - dwdx, dvdx - dudy);
        if (any(equal(index, to_int3(0)))) w = to_float3(0.0f);

        store(params.vorticity_output, index, to_float4(w, 0.0f));
    }

    static __device__ __forceinline__ uint2 vorticity_confinement_fetch_and_encode(const VorticityConfinementParameters& params, int3 idx) {
        int3 idx2 = clamp(idx, to_int3(1), params.size - 1);
        float3 w  = to_float3(load(params.vorticity_input, idx2));
        return make_uint2(pack_half(to_float2(w)), pack_half(make_float2(w.z, length(w))));
    }
    static __device__ __forceinline__ float4 vorticity_confinement_decode(int3 idx, uint2 (&shared_v)[17][17][17]) {
        uint2 u = shared_v[idx.z][idx.y][idx.x];
        return to_float4(unpack_half(u.x), unpack_half(u.y));
    }
    __global__ void vorticity_confinement(VorticityConfinementParameters params) {
        __shared__ uint2 shared_v[17][17][17];
        int3 lid   = to_int3(make_uint3(threadIdx.x, threadIdx.y, threadIdx.z));
        int3 wid   = to_int3(make_uint3(blockIdx.x, blockIdx.y, blockIdx.z));
        int lindex = int((threadIdx.x + blockDim.x * (threadIdx.y + blockDim.y * threadIdx.z)));

        shared_v[lid.z + 0][lid.y + 0][lid.x + 0] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 0));
        shared_v[lid.z + 0][lid.y + 0][lid.x + 8] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 0));
        shared_v[lid.z + 0][lid.y + 8][lid.x + 0] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 0));
        shared_v[lid.z + 0][lid.y + 8][lid.x + 8] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 0));
        shared_v[lid.z + 8][lid.y + 0][lid.x + 0] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 0, 8));
        shared_v[lid.z + 8][lid.y + 0][lid.x + 8] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 0, 8));
        shared_v[lid.z + 8][lid.y + 8][lid.x + 0] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(0, 8, 8));
        shared_v[lid.z + 8][lid.y + 8][lid.x + 8] = vorticity_confinement_fetch_and_encode(params, 16 * wid + lid + make_int3(8, 8, 8));

        if (lindex < 256) {
            int2 lid_2                     = make_int2(lindex % 16, lindex / 16);
            shared_v[lid_2.y][16][lid_2.x] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(lid_2.x, 16, lid_2.y));
            shared_v[lid_2.y][lid_2.x][16] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(16, lid_2.x, lid_2.y));
        } else {
            int2 lid_3                     = make_int2(lindex % 16, (lindex / 16) - 16);
            shared_v[16][lid_3.y][lid_3.x] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(lid_3.x, lid_3.y, 16));

            if (lindex < 256 + 1 * 64) {
                if (lindex < 256 + 0 * 64 + 16) {
                    int lid_4               = lindex % 16;
                    shared_v[lid_4][16][16] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(16, 16, lid_4));
                }
            } else if (lindex < 256 + 2 * 64) {
                if (lindex < 256 + 1 * 64 + 16) {
                    int lid_5               = lindex % 16;
                    shared_v[16][lid_5][16] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(16, lid_5, 16));
                }
            } else if (lindex < 256 + 3 * 64) {
                if (lindex < 256 + 2 * 64 + 16) {
                    int lid_6               = lindex % 16;
                    shared_v[16][16][lid_6] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(lid_6, 16, 16));
                }
            } else if (lindex < 256 + 4 * 64) {
                if (lindex < 256 + 3 * 64 + 1) shared_v[16][16][16] = vorticity_confinement_fetch_and_encode(params, 16 * wid + make_int3(16, 16, 16));
            }
        }

        __threadfence_block();
        __syncthreads();

        for (int k = 0; k < 2; k++)
            for (int j = 0; j < 2; j++)
                for (int i = 0; i < 2; i++) {
                    int3 lid_7 = lid + 8 * make_int3(i, j, k);
                    int3 index = 16 * wid + lid_7;

                    int3 volume_size = params.vorticity_input.size;
                    float3 uvw       = ((to_float3(index) + to_float3(0.5f)) / to_float3(volume_size));

                    float4 v = load(params.velocity_input, index);

                    float coarse_velocity = length(to_float3(sample_linear(params.velocity_coarse_input, uvw)));
                    float4 vox_data       = load(params.voxel_input, index);
                    if (coarse_velocity > 0.0f) coarse_velocity = log2(coarse_velocity + 1.0f);

                    float vorticity_mask = params.config.vorticity_temperature * vox_data.y * 0.00025f;
                    vorticity_mask       = __fmaf_rn(params.config.vorticity_velocity, coarse_velocity, vorticity_mask);
                    vorticity_mask       = __fmaf_rn(params.config.vorticity_smoke, vox_data.x, vorticity_mask);
                    vorticity_mask += params.config.vorticity_constant;

                    if (vox_data.y < params.config.vorticity_temperature_thresholds.x || vox_data.y > params.config.vorticity_temperature_thresholds.y) vorticity_mask = 0.0f;
                    if (vox_data.x < params.config.vorticity_smoke_thresholds.x || vox_data.x > params.config.vorticity_smoke_thresholds.y) vorticity_mask = 0.0f;

                    if (vorticity_mask != 0.0f) {

                        float3 base_vorticity_vector = to_float3(0.0f);
                        if (params.config.vorticity > 0.0f) {
                            float4 w_wsd = vorticity_confinement_decode(lid_7 + make_int3(0, 0, 0), shared_v);
                            float4 w_esd = vorticity_confinement_decode(lid_7 + make_int3(+1, 0, 0), shared_v);
                            float4 w_wnd = vorticity_confinement_decode(lid_7 + make_int3(0, +1, 0), shared_v);
                            float4 w_end = vorticity_confinement_decode(lid_7 + make_int3(+1, +1, 0), shared_v);
                            float4 w_wsu = vorticity_confinement_decode(lid_7 + make_int3(0, 0, +1), shared_v);
                            float4 w_esu = vorticity_confinement_decode(lid_7 + make_int3(+1, 0, +1), shared_v);
                            float4 w_wnu = vorticity_confinement_decode(lid_7 + make_int3(0, +1, +1), shared_v);
                            float4 w_enu = vorticity_confinement_decode(lid_7 + make_int3(+1, +1, +1), shared_v);

                            float4 w_m = 0.125f * (w_wsd + w_esd + w_wnd + w_end + w_wsu + w_esu + w_wnu + w_enu);

                            float dwdx = 0.25f * ((w_esd.w + w_end.w + w_esu.w + w_enu.w) - (w_wsd.w + w_wnd.w + w_wsu.w + w_wnu.w));
                            float dwdy = 0.25f * ((w_wnd.w + w_end.w + w_wnu.w + w_enu.w) - (w_wsd.w + w_esd.w + w_wsu.w + w_esu.w));
                            float dwdz = 0.25f * ((w_wsu.w + w_esu.w + w_wnu.w + w_enu.w) - (w_wsd.w + w_esd.w + w_wnd.w + w_end.w));

                            float3 w = to_float3(w_m);

                            float3 n = make_float3(dwdx, dwdy, dwdz);

                            n = n / (length(n) + 1.0e-6f);
                            if (params.config.vorticity_ramp <= 1000.0f) {
                                float ramp = min(w_m.w * params.config.vorticity_ramp, 1.0f);
                                n *= (ramp * ramp) * ramp;
                            }

                            base_vorticity_vector = cross(n, w);
                        }

                        float3 large_vorticity_vector = to_float3(0.0f);
                        if (params.config.large_vorticity > 0.0f) {
                            float3 vorticity_small_volume_size = to_float3(params.vorticity_small_input.size);

                            float3 inv_size = to_float3(1.0f) / vorticity_small_volume_size;

                            float3 uvw2 = uvw + 0.5f * inv_size;

                            float w_w = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(-1, 0, 0) * inv_size)));
                            float w_e = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(+1, 0, 0) * inv_size)));
                            float w_s = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(0, -1, 0) * inv_size)));
                            float w_n = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(0, +1, 0) * inv_size)));
                            float w_d = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(0, 0, -1) * inv_size)));
                            float w_u = length(to_float3(sample_linear(params.vorticity_small_input, uvw2 + make_float3(0, 0, +1) * inv_size)));

                            float3 n_2 = make_float3(w_e - w_w, w_n - w_s, w_u - w_d);

                            n_2 = n_2 / (length(n_2) + 1.0e-6f);
                            float4 w_m_2;
                            set_swizzle<0, 1, 2>(w_m_2, to_float3(sample_linear(params.vorticity_small_input, uvw2)));
                            w_m_2.w    = length(to_float3(w_m_2));
                            float3 w_2 = to_float3(w_m_2);

                            if (params.config.vorticity_ramp <= 1000.0f) {
                                float ramp = min(w_m_2.w * params.config.vorticity_ramp, 1.0f);
                                n_2 *= (ramp * ramp) * ramp;
                            }

                            large_vorticity_vector = cross(n_2, w_2);
                        }

                        bool is_inside          = all(greater(index, to_int3(0))) && all(less(index, volume_size - 1));
                        float3 combined         = make_float3(__fmaf_rn(params.config.vorticity, base_vorticity_vector.x, __fmul_rn(params.config.large_vorticity, large_vorticity_vector.x)), __fmaf_rn(params.config.vorticity, base_vorticity_vector.y, __fmul_rn(params.config.large_vorticity, large_vorticity_vector.y)), __fmaf_rn(params.config.vorticity, base_vorticity_vector.z, __fmul_rn(params.config.large_vorticity, large_vorticity_vector.z)));
                        float3 vorticity_vector = float(is_inside) * vorticity_mask * combined;
                        set_swizzle<0, 1, 2>(v, to_float3(v) + (vorticity_vector * params.dt * 60.0f));

                        store(params.velocity_output, index, to_float4(to_float3(v), 0.0f));
                    }
                }
    }

    struct InjectionParameters {
        Field<Format::half4> velocity_input{};
        Field<Format::half4> voxel_input{};

        Field<Format::half4> velocity_output{};
        Field<Format::half4> voxel_output{};
        Field<Format::half1> extra_divergence_output{};

        Field<Format::float4> vectorfield_input{};
        Field<Format::half4> animation_sdf_velocity0{};
        Field<Format::half4> animation_sdf_velocity1{};
        Field<Format::half4> animation_sdf_velocity2{};
        Field<Format::half4> animation_sdf_velocity3{};
        Field<Format::unorm4> animation_mask0{};
        Field<Format::unorm4> animation_mask1{};
        Field<Format::unorm4> animation_mask2{};
        Field<Format::unorm4> animation_mask3{};

        Emitter emitter[8]{};
        int emitter_count{};
        const DistanceOp* ops_emit{};
        const Force* forces{};
        const Particle* part{};

        int3 num_voxels{};
        float dt{};
        float time_in_seconds{};
        float3 pressure_offset{};

        SourceConfig config;
    };

    static __device__ const Matrix3 inject_random_helper_rotation = Matrix3(0.00f, 0.80f, 0.60f, -0.80f, 0.36f, -0.48f, -0.60f, -0.48f, 0.64f);

    static __device__ __forceinline__ float3 inject_noise_continuous_in1_d_out3_d(float p) {
        float3 f = fract(p + make_float3(0.0f, 1.0f, 2.0f) / 3.0f);
        float3 i = floor(p + make_float3(0.0f, 1.0f, 2.0f) / 3.0f);

        float3 f2 = f * f;
        float3 f3 = f2 * f;
        f         = make_float3(__fmaf_rn(3.f, f2.x, -2.f * f3.x), __fmaf_rn(3.f, f2.y, -2.f * f3.y), __fmaf_rn(3.f, f2.z, -2.f * f3.z));

        return mix(fract(sin(543.0f * (i + make_float3(0.0f, 71.0f, 153.0f))) * 43758.5453123f), fract(sin(543.0f * (i + make_float3(1.0f, 72.0f, 154.0f))) * 43758.5453123f), f);
    }

    static __device__ __forceinline__ float inject_sd_capped_cone(float3 p, float3 a, float3 b, float ra, float rb) {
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
    static __device__ __forceinline__ float inject_signed_distance_sphere_trace_cone(float3 p, float r, float3 pp, float pr) {
        float d_first_sphere  = signed_distance_sphere(p - pp, pr);
        float d_second_sphere = signed_distance_sphere(p, r);
        float d_rounded_cone  = inject_sd_capped_cone(p, pp, to_float3(0.0f), pr, r);

        return min(max(-d_first_sphere, d_second_sphere), max(-d_first_sphere, d_rounded_cone));
    }
    static __device__ __forceinline__ float inject_signed_distance_sphere_trace_capsule(float3 p, float r, float3 pp) {
        float d_first_sphere  = signed_distance_sphere(p - pp, r);
        float d_second_sphere = signed_distance_sphere(p, r);
        float d_capsule       = signed_distance_capsule(p, pp, to_float3(0.0f), r);

        return min(max(-d_first_sphere, d_second_sphere), max(-d_first_sphere, d_capsule));
    }

    static __device__ __forceinline__ float inject_signed_distance_particles_impact(const InjectionParameters& params, float3 p, int part_offset, int part_count) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            if (params.part[i].impact_size <= 0.0f) continue;
            float3 part_pos = params.part[i].impact_position;
            dist            = min(dist, length(part_pos - p) - params.part[i].impact_size);
        }
        return dist;
    }
    static __device__ __forceinline__ float inject_signed_distance_particles(const InjectionParameters& params, float3 p, int part_offset, int part_count) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos = params.part[i].position;

            dist = min(dist, length(part_pos - p) - params.part[i].size);
        }
        return dist;
    }
    static __device__ __forceinline__ float inject_signed_distance_particles_capsule(const InjectionParameters& params, float3 p, int part_offset, int part_count, float stretching) {
        float dist = 1e9f;
        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos  = params.part[i].position;
            float3 part_pos2 = part_pos - params.part[i].velocity * stretching;
            dist             = min(dist, signed_distance_capsule(p, part_pos, part_pos2, params.part[i].size));
        }

        return dist;
    }
    static __device__ __forceinline__ float inject_signed_distance_particles_and_speed(const InjectionParameters& params, float3 p, int part_offset, int part_count, float3& extra_speed) {
        float dist  = 1e9f;
        extra_speed = to_float3(0.0f);

        float dist_check     = 1.0f;
        float inv_dist_check = 1.0f / dist_check;

        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos  = params.part[i].position;
            float local_dist = length(part_pos - p) - params.part[i].size;

            float local_influence = 1.0f - clamp(local_dist, 0.0f, dist_check) * inv_dist_check;
            extra_speed += local_influence * ((params.part[i].velocity + qrot(part_pos - p, params.part[i].rotational_speed)) - (part_pos - p));

            dist = min(dist, local_dist);
        }
        return dist;
    }
    static __device__ __forceinline__ float inject_signed_distance_particles_capsule_and_speed(const InjectionParameters& params, float3 p, int part_offset, int part_count, float3& extra_speed, float stretching) {
        float dist  = 1e9f;
        extra_speed = to_float3(0.0f);

        float dist_check     = 1.0f;
        float inv_dist_check = 1.0f / dist_check;

        for (int i = part_offset; i < (part_offset + part_count); i++) {
            float3 part_pos  = params.part[i].position;
            float local_dist = signed_distance_capsule(p, part_pos, part_pos - params.part[i].velocity * stretching, params.part[i].size);

            float local_influence = 1.0f - clamp(local_dist, 0.0f, dist_check) * inv_dist_check;
            extra_speed += local_influence * ((params.part[i].velocity + qrot(part_pos - p, params.part[i].rotational_speed)) - (part_pos - p));
            dist = min(dist, local_dist);
        }
        return dist;
    }

    static __device__ __forceinline__ float inject_signed_distance_distance_op(const InjectionParameters& params, float3 p, DistanceOp op, bool get_speed, float3& extra_speed, float& extra_mask_weight) {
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

                if (trace_mode == 1) dist = inject_signed_distance_sphere_trace_cone(p, size.x, pp, op.params[2]);
                else dist = inject_signed_distance_sphere_trace_capsule(p, size.x, pp);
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
            dist = get_speed ? inject_signed_distance_particles_and_speed(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF, extra_speed) : inject_signed_distance_particles(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF);
            extra_speed *= op.params[5];
        } else if (op.type == 14) {
            dist = get_speed ? inject_signed_distance_particles_capsule_and_speed(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF, extra_speed, op.params[6]) : inject_signed_distance_particles_capsule(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF, op.params[6]);
            extra_speed *= op.params[5];
        } else if (op.type == 17) {
            dist = inject_signed_distance_particles_impact(params, p, op.particles_info >> 16, op.particles_info & 0xFFFF);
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
            float anim_time           = params.time_in_seconds * op.params[5];
            float phase               = 1.0f;

            for (unsigned int i = 0; i < octaves; i++) {
                p = inject_random_helper_rotation * p;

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

            dist = dist - op.params[2];

            extra_mask_weight = mask;
            extra_speed       = velocity;
            op.scale          = 1.0f;
        }

        return dist * op.scale;
    }
    static __device__ __forceinline__ float inject_get_emitter_mask(const InjectionParameters& params, float3 p, int emit_id, int& closest, float3& extra_speed, float& extra_mask_weight) {
        extra_mask_weight = 1.0f;
        Emitter e         = params.emitter[emit_id];
        closest           = -1;
        extra_speed       = to_float3(0.0f);

        float stack_dist[2];
        int stack_id[2];
        unsigned int stack_len = 0;

        float dist_all = 1e9f;

        for (int i = e.start_shapes; i < e.start_shapes + e.num_shapes; i++) {
            DistanceOp op = params.ops_emit[i];

            if (op.type < 99) {
                float3 local_extra_speed      = to_float3(0.0f);
                float local_extra_mask_weight = 1.0f;
                float dist                    = inject_signed_distance_distance_op(params, p, op, true, local_extra_speed, local_extra_mask_weight);

                extra_speed += local_extra_speed * local_extra_mask_weight;
                dist = __fadd_rn(__fmaf_rn(-local_extra_mask_weight, 1000.0f, dist), 1000.0f);

                stack_dist[stack_len] = dist;
                stack_id[stack_len]   = i;
                stack_len++;
            } else if (op.type < 199) {
                float orig_dist = stack_dist[stack_len - 1];

                float3 local_extra_speed_2 = to_float3(0.0f);
                float dist_2               = signed_distance_distance_op_modifier(p, op, orig_dist, local_extra_speed_2);

                extra_speed += local_extra_speed_2;

                stack_dist[stack_len - 1] = dist_2;
            } else if (op.type < 299) {
                float orig_dist0 = stack_dist[stack_len - 2];
                float orig_dist1 = stack_dist[stack_len - 1];

                int id0 = stack_id[stack_len - 2];
                int id1 = stack_id[stack_len - 1];

                float dist_3 = signed_distance_distance_op_blend(op, orig_dist0, orig_dist1);
                int id_index = tell_me_which_input_wins(op, orig_dist0, orig_dist1);

                stack_dist[stack_len - 2] = dist_3;
                stack_id[stack_len - 2]   = id_index == 1 ? id1 : id0;
                stack_len--;
            }
        }

        if (stack_len == 0) return 0.0f;

        dist_all = stack_dist[0];
        closest  = stack_id[0];

        float w = 1.0f + e.emission_smoothness;
        float s = smoothstep(0.0f, -w, dist_all - w * 0.5f);
        s *= step(fract(params.time_in_seconds / e.emit_pulse_cycle), e.emit_pulse_active) * e.emit_active;

        return s;
    }
    static __device__ __forceinline__ float3 inject_get_emitter_velocity(const InjectionParameters& params, float3 p, int emit_id, int shape_id) {

        DistanceOp op = params.ops_emit[shape_id];

        float3 spd        = to_float3(0.0f);
        float3 original_p = p;

        p -= op.pos;
        p /= op.scale;
        p = qrot(p, qconj(op.rot));

        p = qrot(p, op.previous_rot);
        p *= op.previous_scale;
        p += op.previous_pos;

        return (original_p - p);
    }
    static __device__ __forceinline__ float inject_get_force_mask_noramp(const InjectionParameters& params, float3 p, int start, int num) {
        float3 extra_speed;

        float stack_dist[2];
        unsigned int stack_len = 0;
        float dist_all         = 1e9f;

        for (int i = 0; i < num; i++) {

            DistanceOp op = params.ops_emit[start + i];

            if (op.type < 99) {
                float local_extra_mask_weight = 1.0f;
                float dist                    = inject_signed_distance_distance_op(params, p, op, true, extra_speed, local_extra_mask_weight);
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
    static __device__ __forceinline__ uint3 inject_pcg4d3(uint4 v) {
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
    static __device__ __forceinline__ Matrix4x3 inject_simplex_coords(float3 p) {

        float3 tetbase = floor(p + dot(p, to_float3(1.f / 3.f)));
        float3 base    = tetbase - dot(tetbase, to_float3(1.f / 6.f));
        float3 tf      = p - base;

        float3 g = step(swizzle<1, 2, 2>(tf), swizzle<0, 1, 0>(tf));
        g.z      = 1.0f - g.z;
        float3 h = 1.f - swizzle<2, 0, 1>(g);

        return Matrix4x3(base, base + min(g, h) - 1.f / 6.f, base + max(g, h) - 1.f / 3.f, base + 0.5f);
    }
    static __device__ __forceinline__ float4 inject_smooth(Matrix4x3 f) {
        const float scale = 1024.f / 375.f;
        float4 d          = make_float4(dot(f[0], f[0]), dot(f[1], f[1]), dot(f[2], f[2]), dot(f[3], f[3]));
        float4 s          = clamp(2.f * d, 0.f, 1.f);

        return (1.f * scale + s * (-3.f * scale + s * (3.f * scale - s * scale)));
    }
    static __device__ __forceinline__ Matrix3x4 inject_d_smooth(Matrix4x3 f) {
        const float scale = 1024.f / 375.f;
        float4 d          = make_float4(dot(f[0], f[0]), dot(f[1], f[1]), dot(f[2], f[2]), dot(f[3], f[3]));
        float4 s          = clamp(2.f * d, 0.f, 1.f);

        s = -12.f * scale + s * (24.f * scale - s * (12.f * scale));

        return Matrix3x4(s * make_float4(component(f[0], 0), component(f[1], 0), component(f[2], 0), component(f[3], 0)), s * make_float4(component(f[0], 1), component(f[1], 1), component(f[2], 1), component(f[3], 1)), s * make_float4(component(f[0], 2), component(f[1], 2), component(f[2], 2), component(f[3], 2)));
    }
    static __device__ __forceinline__ float3 inject_simplex_triple2(float3 v, unsigned int offset) {
        const uint3 g_mask   = make_uint3(0x8000, 0x4000, 0x2000);
        const float3 g_scale = 1.f / make_float3(0x4000, 0x2000, 0x1000);

        Matrix4x3 t = inject_simplex_coords(v), gvec[3], fv;
        Matrix3x4 grad;

        for (int i = 0; i < 4; ++i) {
            fv[i]                 = v - t[i];
            uint3 rand            = inject_pcg4d3(to_uint4(to_int3(floor(6.f * t[i] + 0.5f)), offset));
            gvec[0][i]            = to_float3(swizzle<0, 0, 0>(rand) & g_mask) * g_scale - 1.f;
            gvec[1][i]            = to_float3(swizzle<1, 1, 1>(rand) & g_mask) * g_scale - 1.f;
            gvec[2][i]            = to_float3(swizzle<2, 2, 2>(rand) & g_mask) * g_scale - 1.f;
            component(grad[0], i) = dot(gvec[0][i], fv[i]);
            component(grad[1], i) = dot(gvec[1][i], fv[i]);
            component(grad[2], i) = dot(gvec[2][i], fv[i]);
        }

        float4 sv = inject_smooth(fv);
        return make_float3(dot(sv, grad[0]), dot(sv, grad[1]), dot(sv, grad[2]));
    }
    static __device__ __forceinline__ float3 inject_curl_simplex2(float3 v, unsigned int offset) {
        const uint3 g_mask   = make_uint3(0x8000, 0x4000, 0x2000);
        const float3 g_scale = 1.f / make_float3(0x4000, 0x2000, 0x1000);

        Matrix4x3 t = inject_simplex_coords(v), gvec[3], fv;
        Matrix3x4 grad;

        for (int i = 0; i < 4; ++i) {
            fv[i]                 = v - t[i];
            uint3 rand            = inject_pcg4d3(to_uint4(to_int3(floor(6.f * t[i] + 0.5f)), offset));
            gvec[0][i]            = to_float3(swizzle<0, 0, 0>(rand) & g_mask) * g_scale - 1.f;
            gvec[1][i]            = to_float3(swizzle<1, 1, 1>(rand) & g_mask) * g_scale - 1.f;
            gvec[2][i]            = to_float3(swizzle<2, 2, 2>(rand) & g_mask) * g_scale - 1.f;
            component(grad[0], i) = dot(gvec[0][i], fv[i]);
            component(grad[1], i) = dot(gvec[1][i], fv[i]);
            component(grad[2], i) = dot(gvec[2][i], fv[i]);
        }

        float4 sv    = inject_smooth(fv);
        Matrix3x4 ds = inject_d_smooth(fv);

        Matrix3 j;
        j[0] = ((gvec[0] * sv) + (grad[0] * ds));
        j[1] = ((gvec[1] * sv) + (grad[1] * ds));
        j[2] = ((gvec[2] * sv) + (grad[2] * ds));

        return make_float3(component(j[1], 2) - component(j[2], 1), component(j[2], 0) - component(j[0], 2), component(j[0], 1) - component(j[1], 0));
    }
    static __device__ __forceinline__ float4 inject_get_force(const InjectionParameters& params, float3 pos, int force_index, float time_in_seconds, float3 input_mask) {
        Force f = params.forces[force_index];

        if (f.num_shapes > 0) {
            float dist = inject_get_force_mask_noramp(params, pos, f.start_shapes, f.num_shapes);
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

                            float3 c0 = inject_curl_simplex2(p * frequency, offset);
                            float3 c1 = inject_curl_simplex2(p * frequency, offset + 16807);

                            float3 c = amplitude * mix(c0, c1, fraction);
                            ff.x     = __fmaf_rn(c.x, 1.f / 7.f, ff.x);
                            ff.y     = __fmaf_rn(c.y, 1.f / 7.f, ff.y);
                            ff.z     = __fmaf_rn(c.z, 1.f / 7.f, ff.z);
                        } else {

                            float3 c_2 = amplitude * inject_curl_simplex2(p * frequency, int(seed));
                            ff.x       = __fmaf_rn(c_2.x, 1.f / 7.f, ff.x);
                            ff.y       = __fmaf_rn(c_2.y, 1.f / 7.f, ff.y);
                            ff.z       = __fmaf_rn(c_2.z, 1.f / 7.f, ff.z);
                        }
                    } else if (animation_speed != 0.0f) {
                        int offset_2     = int(seed) + 16807 * int(floor(anim_time));
                        float fraction_2 = fract(anim_time);

                        float3 g0 = inject_simplex_triple2(p * frequency, offset_2);
                        float3 g1 = inject_simplex_triple2(p * frequency, offset_2 + 16807);

                        float3 g = mix(g0, g1, fraction_2);

                        ff += amplitude * g;
                    } else {

                        float3 g_2 = inject_simplex_triple2(p * frequency, int(seed));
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

                float3 ff_2 = to_float3(sample_linear(params.vectorfield_input, p_2 + 0.5f)) * strength;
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
    static __device__ __forceinline__ float4 inject_sum_forces(const InjectionParameters& params, float3 pos, int start_forces, int num_forces, float time_in_seconds, float3 input_mask) {
        float4 f = to_float4(0.0f);
        for (int i = 0; i < num_forces; i++) f += inject_get_force(params, pos, start_forces + i, time_in_seconds, input_mask);

        return f;
    }
    static __device__ __forceinline__ float4 inject_emit_voxel_combustion(const InjectionParameters& params, float4 old_voxel, float4 source, float& additional_divergence) {

        float fuel   = max(0.0f, old_voxel.z * params.config.fuel_dissipation_rate - params.config.fuel_dissipation);
        float flames = max(0.0f, old_voxel.w * params.config.flames_dissipation_rate - params.config.flames_dissipation);
        float temp   = mix(0.0f, old_voxel.y, params.config.temperature_cooling);

        float smoke = max(0.0f, old_voxel.x * params.config.smoke_dissipation_rate - params.config.smoke_dissipation);

        smoke += source.x;
        temp = __fmaf_rn(old_voxel.y, params.config.temperature_cooling, source.y);
        fuel += source.z;
        flames += source.w;

        float oxygen = __fmaf_rn(-flames, params.config.flames_oxygen_weight, -smoke - fuel);
        oxygen       = __fmaf_rn(fuel, params.config.fuel_oif, oxygen);
        oxygen       = clamp(oxygen + 1.0f, 0.0f, 1.0f);

        float arg1                                = temp / params.config.extinction_smoke_temperature;
        float temperature_dependence_extinction_p = exp(-(arg1 * arg1));
        float temperature_dependence_extinction_s = step(temp, params.config.extinction_smoke_temperature);
        float temperature_dependence_extinction   = mix(temperature_dependence_extinction_s, temperature_dependence_extinction_p, params.config.combustion_prog_extinction);

        temperature_dependence_extinction *= flames;
        float extinction_change = temperature_dependence_extinction * params.dt * 60.0f;
        flames -= params.config.extinction_flames_loss * extinction_change;
        smoke += params.config.extinction_smoke_gain * extinction_change;
        flames = max(flames, 0.0f);

        float temperature_dependence_combustion_p = exp(-params.config.combustion_ignition_temperature / max(temp, 0.01f));
        float temperature_dependence_combustion_s = step(params.config.combustion_ignition_temperature, temp);
        float temperature_dependence_combustion   = mix(temperature_dependence_combustion_s, temperature_dependence_combustion_p, params.config.combustion_prog_combustion);

        temperature_dependence_combustion *= step(0.0001f, fuel);

        float combustion_change = temperature_dependence_combustion * max(0.0f, min(fuel, oxygen)) * params.dt * 60.0f;
        fuel -= params.config.combustion_fuel_loss * combustion_change;
        flames += params.config.combustion_flames_gain * combustion_change;
        temp += params.config.combustion_temperature_gain * combustion_change;

        additional_divergence = params.config.combustion_gas_release * combustion_change;

        smoke  = max(smoke, 0.0f);
        flames = max(flames, 0.0f);
        temp   = max(temp, 0.0f);
        fuel   = max(fuel, 0.0f);

        return make_float4(smoke, temp, fuel, flames);
    }
    __global__ void inject(InjectionParameters params) {

        int3 index          = to_int3((make_uint3(blockIdx.x * blockDim.x + threadIdx.x, blockIdx.y * blockDim.y + threadIdx.y, blockIdx.z * blockDim.z + threadIdx.z)));
        int3 original_index = index;

        float3 volume_size      = to_float3(params.velocity_input.size);
        float3 data_volume_size = to_float3(params.voxel_input.size);
        int upscale             = int(roundf((data_volume_size / volume_size).x));
        if (params.config.advection_mode == 1) upscale = 1;

        float extra_divergence = 0.0f;

        index         = index / upscale;
        float3 findex = ((to_float3(original_index) + 0.5f)) / float(upscale);

        float3 advected_velocity = to_float3(load(params.velocity_input, index));
        float4 advected_voxel    = (load(params.voxel_input, original_index));

        {

            if (params.config.wind_speed + params.config.wind_chaos > 0.0f) {

                float3 scaled_pos = ((to_float3(index) + 0.45f)) * 0.025f + params.config.wind_direction * params.time_in_seconds * 0.1f;
                float rnd         = noise_in4_d_out1_d(to_float4(scaled_pos, params.time_in_seconds), false);

                float3 rnd2      = 2.0f * inject_noise_continuous_in1_d_out3_d(params.time_in_seconds) - 1.0f;
                float3 chaos     = make_float3(__fmaf_rn(2.f, rnd2.x * rnd, -rnd2.x), __fmaf_rn(2.f, rnd2.y * rnd, -rnd2.y), __fmaf_rn(2.f, rnd2.z * rnd, -rnd2.z)) * params.config.wind_chaos;
                float3 base      = params.config.wind_direction + params.config.wind_randomization * rnd2;
                float3 direction = make_float3(__fmaf_rn(base.x, params.config.wind_speed, chaos.x), __fmaf_rn(base.y, params.config.wind_speed, chaos.y), __fmaf_rn(base.z, params.config.wind_speed, chaos.z));
                set_swizzle<0, 1, 2>(advected_velocity, (advected_velocity) + (direction * params.dt));
            }
        }

        {

            set_swizzle<0, 1, 2>(advected_velocity, (advected_velocity) * (params.config.force_dissipation_rate));

            float4 norms = to_float4(0.0f);
            float4 sums  = to_float4(0.0f);
            float3 sums2 = to_float3(0.0f);

            float3 input_mask = to_float3(0.0f);
            {
                float velocity = length(advected_velocity);
                if (velocity > 0.0f) velocity = log2(velocity + 1.0f);
                input_mask.z = velocity;
            }

            set_swizzle<0, 1>(input_mask, to_float2(advected_voxel));

            for (int emit_id = 0; emit_id < params.emitter_count; emit_id++) {
                float3 extra_speed = to_float3(0.0f);
                Emitter e          = params.emitter[emit_id];
                int closest        = 0;
                float local_mask   = 1.0f;
                float4 m           = swizzle<0, 0, 0, 0>(inject_get_emitter_mask(params, findex, emit_id, closest, extra_speed, local_mask));
                m *= local_mask;
                extra_speed *= local_mask * e.velocity_transfer;

                if (closest >= 0) extra_speed += inject_get_emitter_velocity(params, findex, emit_id, closest) * e.velocity_transfer;

                extra_speed *= m.x;

                m.w = 0.0f;

                m = min(to_float4(1.0f), m);

                float4 s         = make_float4(e.smoke_strength, e.temperature_strength, e.fuel_strength, 0.0f);
                float4 r         = make_float4(e.smoke_rate, e.temperature_rate, e.fuel_rate, 0.0f);
                float4 t         = make_float4(e.smoke_tightness, e.temperature_tightness, e.fuel_tightness, 0.0f);
                float4 max_voxel = make_float4(e.smoke_max, e.temperature_max, e.fuel_max, 0.0f);

                float divergence_scale = 1.0f;
                if (e.divergence_rnd_intensity > 0.0f) {
                    float3 scaled_pos_2 = ((to_float3(index) + 0.5f) - params.pressure_offset) * e.divergence_rnd_scale;
                    float rnd_2         = noise_in4_d_out1_d(to_float4(scaled_pos_2, float(e.divergence_rnd_seed) + params.time_in_seconds * e.divergence_rnd_speed)) * 2.0f;
                    divergence_scale    = mix(1.0f, rnd_2, e.divergence_rnd_intensity);
                }
                extra_divergence += e.divergence_rate * m.x * divergence_scale;

                float4 mixed = m * min(max_voxel - advected_voxel, mix(r * params.dt, s - advected_voxel, t));

                sums += m * mixed;
                norms += m;

                if (m.x > 0.0f) {
                    float4 forces_and_divergence = inject_sum_forces(params, to_float3(index) + to_float3(0.5f), e.start_forces, e.num_forces, params.time_in_seconds, input_mask);
                    float3 f                     = to_float3(forces_and_divergence) + extra_speed;
                    extra_divergence += m.x * forces_and_divergence.w;
                    float3 mixed2 = swizzle<0, 0, 0>(m) * f * params.dt;
                    sums2 += mixed2;
                }
            }

            float4 source = make_float4(abs(component(sums, 0) * component(norms, 0)) > 0 ? component(sums, 0) / component(norms, 0) : 0.0f, abs(component(sums, 1) * component(norms, 1)) > 0 ? component(sums, 1) / component(norms, 1) : 0.0f, abs(component(sums, 2) * component(norms, 2)) > 0 ? component(sums, 2) / component(norms, 2) : 0.0f, abs(component(sums, 3) * component(norms, 3)) > 0 ? component(sums, 3) / component(norms, 3) : 0.0f);

            float3 source2 = make_float3(abs(component(sums2, 0) * component(norms, 0)) > 0 ? component(sums2, 0) / component(norms, 0) : 0.0f, abs(component(sums2, 1) * component(norms, 0)) > 0 ? component(sums2, 1) / component(norms, 0) : 0.0f, abs(component(sums2, 2) * component(norms, 0)) > 0 ? component(sums2, 2) / component(norms, 0) : 0.0f);

            if (params.config.num_forces > 0) {
                float4 forces_and_divergence2 = inject_sum_forces(params, to_float3(index) + to_float3(0.5f), params.config.start_forces, params.config.num_forces, params.time_in_seconds, input_mask);
                float3 f2                     = to_float3(forces_and_divergence2);
                extra_divergence += forces_and_divergence2.w;
                source2 += mix(f2 * params.dt, f2 - (advected_velocity), params.config.force_tightness);
            }

            float4 channel_mask = to_float4(0.0f);

            {
                float additional_divergence;
                advected_voxel = inject_emit_voxel_combustion(params, advected_voxel, source, additional_divergence);
                extra_divergence += additional_divergence;
            }

            set_swizzle<0, 1, 2>(advected_velocity, (advected_velocity) + (source2));
        }

        {

            float temperature = advected_voxel.y;
            float flames      = advected_voxel.w;

            float threshold = params.config.shredding_temp_threshold;
            float width     = params.config.shredding_threshold_width;
            float intensity = params.config.shredding_intensity;

            if (intensity != 0.0f) {

                intensity = (intensity * clamp(flames * 5.0f, 0.0f, 1.0f)) * 0.05f;

                float strech = smoothstep(threshold - width, threshold - width - 0.0005f, temperature);
                float squash = smoothstep(threshold + width, threshold + width + 0.0005f, temperature);

                float grow          = squash * intensity;
                float shrink        = -strech * intensity;
                advected_velocity.x = __fmaf_rn(grow, advected_velocity.x, advected_velocity.x);
                advected_velocity.y = __fmaf_rn(grow, advected_velocity.y, advected_velocity.y);
                advected_velocity.z = __fmaf_rn(grow, advected_velocity.z, advected_velocity.z);
                advected_velocity.x = __fmaf_rn(shrink, advected_velocity.x, advected_velocity.x);
                advected_velocity.y = __fmaf_rn(shrink, advected_velocity.y, advected_velocity.y);
                advected_velocity.z = __fmaf_rn(shrink, advected_velocity.z, advected_velocity.z);
            }
        }

        {

            float smoke_weight    = params.config.smoke_weight;
            float fuel_weight     = params.config.fuel_weight;
            float buoyancy        = params.config.buoyancy;
            float overall_gravity = params.config.overall_gravity;
            float dt              = params.dt;

            float smoke         = advected_voxel.x;
            float temperature_2 = advected_voxel.y;
            float fuel          = advected_voxel.z;
            float flames_2      = advected_voxel.w;

            float plus  = 0.0f;
            float minus = 0.0f;

            {

                float smoke_force = smoke_weight * smoke;
                float difference  = __fmaf_rn(fuel_weight, fuel, -smoke_force);
                minus += __fmaf_rn(fuel / max(0.00001f, fuel + smoke + flames_2), difference, smoke_force);
                plus += (temperature_2 * buoyancy) * .001f;
            }

            plus = max(0.0f, plus);

            advected_velocity.z = __fmaf_rn(((plus - minus) * overall_gravity) * dt, 60.f, advected_velocity.z);
        }

        {

            float mask_intensity = params.config.mask_intensity;
            int3 num_voxels      = params.num_voxels;
            int mask_shape       = params.config.mask_shape;
            float mask_distance  = params.config.mask_distance;
            float dt_2           = params.dt;

            if (mask_intensity > 0.0f) {

                float3 normalized_position = (((to_float3(index) + 0.5f)) / to_float3(num_voxels)) - 0.5f;
                float normalized_size      = 0.5f;

                float distance = 1.0f;
                if (mask_shape == 0) distance = signed_distance_sphere(normalized_position, normalized_size);
                else if (mask_shape == 1) distance = signed_distance_box(normalized_position, swizzle<0, 0, 0>(normalized_size));
                else if (mask_shape == 2) distance = signed_distance_cylinder(normalized_position, swizzle<0, 0>(normalized_size));
                float mask       = smoothstep(0.0f, 0.5f * mask_distance, -distance);
                float scale      = (mask_intensity * dt_2) * 60.f;
                float factor     = __fmaf_rn(pow(mask, 0.1f), scale, -scale);
                advected_voxel.x = __fmaf_rn(factor, advected_voxel.x, advected_voxel.x);
                advected_voxel.y = __fmaf_rn(factor, advected_voxel.y, advected_voxel.y);
                advected_voxel.z = __fmaf_rn(factor, advected_voxel.z, advected_voxel.z);
                advected_voxel.w = __fmaf_rn(factor, advected_voxel.w, advected_voxel.w);
            }
        }

        {

            if (((params.config.advection_mode & 1) == 1)) {
                store(params.extra_divergence_output, index, swizzle<0, 0, 0, 0>(extra_divergence) * params.dt * 60.0f);
                store(params.velocity_output, index, to_float4(advected_velocity, 0.0f));
            }
            if (((params.config.advection_mode & 2) == 2)) store(params.voxel_output, original_index, advected_voxel);
        }
    }

    void apply_sources(Grid& grid, const Scene& scene, const SourceConfig& config, float timestep, float time, ::cuda::stream_ref stream) {
        InjectionParameters params;
        params.velocity_input          = grid.next.velocity;
        params.voxel_input             = grid.state.scalars;
        params.velocity_output         = grid.next.velocity;
        params.voxel_output            = grid.state.scalars;
        params.extra_divergence_output = grid.extra_divergence;
        params.vectorfield_input       = scene.vector_field;
        params.animation_sdf_velocity0 = scene.animation_velocity[0];
        params.animation_mask0         = scene.animation_mask[0];
        params.animation_sdf_velocity1 = scene.animation_velocity[1];
        params.animation_mask1         = scene.animation_mask[1];
        params.animation_sdf_velocity2 = scene.animation_velocity[2];
        params.animation_mask2         = scene.animation_mask[2];
        params.animation_sdf_velocity3 = scene.animation_velocity[3];
        params.animation_mask3         = scene.animation_mask[3];
        for (int i = 0; i < scene.emitter_count; ++i) params.emitter[i] = scene.emitters[i];
        params.emitter_count   = scene.emitter_count;
        params.ops_emit        = scene.emission_storage.data();
        params.forces          = scene.force_storage.data();
        params.part            = scene.particle_storage.data();
        params.num_voxels      = grid.size;
        params.dt              = timestep;
        params.time_in_seconds = time;
        params.pressure_offset = config.pressure_offset;
        params.config          = config;
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 7) / 8, (grid.size.y + 7) / 8, (grid.size.z + 3) / 4)), ::cuda::block_dims<8, 8, 4>()), inject, params);
    }
    void apply_vorticity(Grid& grid, const VorticityConfig& config, float timestep, ::cuda::stream_ref stream) {
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.velocity_coarse.size.x + 7) / 8, (grid.velocity_coarse.size.y + 7) / 8, (grid.velocity_coarse.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), velocity_reduction, VelocityReductionParameters{grid.next.velocity, grid.velocity_coarse, to_float3(1.f) / to_float3(grid.size)});
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.velocity_coarse.size.x + 7) / 8, (grid.velocity_coarse.size.y + 7) / 8, (grid.velocity_coarse.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), vorticity, VorticityParameters{grid.velocity_coarse, grid.vorticity_coarse});
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 7) / 8, (grid.size.y + 7) / 8, (grid.size.z + 7) / 8)), ::cuda::block_dims<8, 8, 8>()), vorticity, VorticityParameters{grid.next.velocity, grid.state.velocity});
        ::cuda::launch(stream, ::cuda::make_config(::cuda::grid_dims(dim3((grid.size.x + 15) / 16, (grid.size.y + 15) / 16, (grid.size.z + 15) / 16)), ::cuda::block_dims<8, 8, 8>()), vorticity_confinement, VorticityConfinementParameters{grid.state.velocity, grid.next.velocity, grid.state.scalars, grid.vorticity_coarse, grid.velocity_coarse, grid.next.velocity, grid.size, timestep, config});
    }

}
