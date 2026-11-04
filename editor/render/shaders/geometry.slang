module geometry;
import math;

public struct DistanceOp
{
    public float4 rot;
    public float3 pos;
    public float scale;
    public float4 previous_rot;
    public float3 previous_pos;
    public float previous_scale;
    public int type;
    public float params[7];
    public int unused2[2];
    public int particles_info;
    public bool is_moving;
};

public struct Particle_GPU
{
    public float3 position;
    public float size;
    public float3 velocity;
    public float current_life;
    public float4 rotational_speed;
    public float3 impact_position;
    public float impact_size;
};

public struct Collider
{
    public float3 collider_albedo;
    public float velocity_transfer_volume;
    public float3 collider_emissive;
    public float velocity_transfer_particle;
    public int start_shapes;
    public int num_shapes;
    public float collider_active;
    public uint flags;
};

public struct Emitter
{
    public float emit_pulse_cycle;
    public float temperature_strength;
    public float fuel_strength;
    public float smoke_strength;
    public float fuel_max;
    public float smoke_max;
    public float temperature_max;
    public float fuel_rate;
    public float smoke_rate;
    public float temperature_rate;
    public float3 smoke_primary_color;
    public float fuel_tightness;
    public float emit_active;
    public float smoke_tightness;
    public float emit_pulse_active;
    public float temperature_tightness;
    public float divergence_rate;
    public float velocity_transfer;
    public int start_shapes;
    public int num_shapes;
    public int start_forces;
    public int num_forces;
    public float divergence_rnd_scale;
    public float divergence_rnd_intensity;
    public int divergence_rnd_seed;
    public float divergence_rnd_speed;
    public float3 emitter_albedo;
    public float3 emitter_emissive;
    public uint flags;
    public float emission_smoothness;
};

public struct DistanceOp_1
{
    public float4 rot;
    public float3 pos;
    public float scale;
    public float4 previous_rot;
    public float3 previous_pos;
    public float previous_scale;
    public int type;
    public float params[7];
    public int unused2[2];
    public int particles_info;
    public uint is_moving;
};

public struct Force
{
    public float4 rot;
    public float3 pos;
    public float scale;
    public int type;
    public float params[12];
    public float chaos_params[7];
    public uint weighting_params[4];
    public int start_shapes;
    public int num_shapes;
    public bool curl_noise;
    public bool should_display;
};

public struct Force_1
{
    public float4 rot;
    public float3 pos;
    public float scale;
    public int type;
    public float params[12];
    public float chaos_params[7];
    public uint weighting_params[4];
    public int start_shapes;
    public int num_shapes;
    public uint curl_noise;
    public uint should_display;
};
[[vk::binding(31, 0)]]
public cbuffer GeometryParameters {
    public Emitter emitter[8];
    public Collider collider[8];
    public int emitter_count;
    public int collider_count;
    public float time_in_seconds;
    public int force_count;
};
[[vk::binding(64, 0)]] public ByteAddressBuffer emission_shapes;
[[vk::binding(65, 0)]] public ByteAddressBuffer collision_shapes;
[[vk::binding(66, 0)]] public ByteAddressBuffer shape_particles;
[[vk::binding(67, 0)]] public ByteAddressBuffer forces;

public float mod(float x, float y)
{
    return x - y * floor(x / y);
}

public float2 mod(float2 x, float2 y)
{
    return x - y * floor(x / y);
}

public float3 mod(float3 x, float3 y)
{
    return x - y * floor(x / y);
}

public float4 mod(float4 x, float4 y)
{
    return x - y * floor(x / y);
}

public float4 qconj(float4 q)
{
    return float4(-q.xyz, q.w);
}

public float3 qrot(float3 p, float4 q)
{
    return p + (cross(q.xyz, cross(q.xyz, p) + (p * q.w)) * 2.0f);
}

public float signed_distance_sphere(float3 p, float r)
{
    return length_native(p) - r;
}

public float signed_distance_box(float3 p, float3 b)
{
    float3 d = abs(p) - b;
    return length_native(max(d, 0.0f.xxx)) + min(max(d.x, max(d.y, d.z)), 0.0f);
}

public float signed_distance_capsule(float3 p, float3 a, float3 b, float r)
{
    float3 pa = p - a;
    float3 ba = b - a;
    float h = clamp(dot_native(pa, ba) / dot_native(ba, ba), 0.0f, 1.0f);
    return length_native(pa - (ba * h)) - r;
}

public float signed_distance_torus(float3 p, float2 t)
{
    float2 q = float2(length_native(p.xy) - t.x, p.z);
    return length_native(q) - t.y;
}

public float signed_distance_cylinder(float3 p, float2 h)
{
    float2 d = abs(float2(length_native(p.xy), p.z)) - h;
    return min(max(d.x, d.y), 0.0f) + length_native(max(d, 0.0f.xx));
}

public float signed_distance_tube(float3 p, float2 h, float caps, float thickness)
{
    float cap1 = step(1.5f, caps);
    float cap2 = step(0.5f, mod(caps, 2.0f));
    float thickness_adj = thickness + 0.5f;
    float3 param = p;
    float2 param_1 = h;
    float d1 = signed_distance_cylinder(param, param_1);
    float hole_height = ((h.y - (thickness_adj * 2.0f)) + ((thickness_adj * 2.0f) * (1.0f - cap1))) + ((thickness_adj * 2.0f) * (1.0f - cap2));
    float3 hole_p = p + float3(0.0f, 0.0f, ((cap1 * thickness_adj) * 2.0f) - ((cap2 * thickness_adj) * 2.0f));
    float3 param_2 = hole_p;
    float2 param_3 = float2(h.x - thickness, hole_height);
    float d2 = signed_distance_cylinder(param_2, param_3);
    return max(-d2, d1);
}

public float signed_distance_capped_cone(float3 p, float r1, float r2, float h)
{
    float2 q = float2(length_native(p.xy), p.z);
    float2 k1 = float2(r2, h);
    float2 k2 = float2(r2 - r1, 2.0f * h);
    float2 ca = float2(q.x - min(q.x, (q.y < 0.0f) ? r1 : r2), abs(q.y) - h);
    float2 cb = (q - k1) + (k2 * clamp(dot_native(k1 - q, k2) / dot_native(k2, k2), 0.0f, 1.0f));
    bool _872 = cb.x < 0.0f;
    bool _878;
    if (_872)
    {
        _878 = ca.y < 0.0f;
    }
    else
    {
        _878 = _872;
    }
    float s = _878 ? (-1.0f) : 1.0f;
    return s * sqrt(min(dot_native(ca, ca), dot_native(cb, cb)));
}

public float signed_distance_rounded_cone(float3 p, float r1, float r2, float h)
{
    float2 q = float2(length_native(p.xy), p.z);
    float b = (r1 - r2) / h;
    float a = sqrt(1.0f - (b * b));
    float k = dot_native(q, float2(-b, a));
    if (k < 0.0f)
    {
        return length_native(q) - r1;
    }
    if (k > (a * h))
    {
        return length_native(q - float2(0.0f, h)) - r2;
    }
    return dot_native(q, float2(a, b)) - r1;
}

public float signed_distance_ellipsoid(float3 p, float3 r)
{
    float k0 = length_native(p / r);
    float k1 = length_native(p / (r * r));
    return (k0 * (k0 - 1.0f)) / k1;
}

public float signed_distance_cutsphere(float3 p, float r, float h)
{
    float w = sqrt((r * r) - (h * h));
    float2 q = float2(length_native(p.xy), p.z);
    float s = max((((h - r) * q.x) * q.x) + ((w * w) * ((h + r) - (2.0f * q.y))), (h * q.x) - (w * q.y));
    float _632;
    if (s < 0.0f)
    {
        _632 = length_native(q) - r;
    }
    else
    {
        float _644;
        if (q.x < w)
        {
            _644 = h - q.y;
        }
        else
        {
            _644 = length_native(q - float2(w, h));
        }
        _632 = _644;
    }
    return _632;
}

public float signed_distance_spiral(float3 p, float radius, float revolutions, float height, float pinch)
{
    float a0 = mod(1.25f - (atan2(p.y, p.x) / 6.28318024f), 1.0f);
    float d = 1e+09f;
    for (float i = 0.0f; i <= revolutions; i += 1.0f)
    {
        float sub_pos = clamp((a0 / revolutions) + (i / revolutions), 0.0f, 1.0f);
        d = min(d, abs(p.z - (sub_pos * height)) + abs(length_native(p.xy) - (lerp(1.0f, 1.0f - sub_pos, pinch) * radius)));
    }
    d -= 0.5f;
    return d;
}

public float signed_distance_particles_and_speed(float3 p, int part_offset, int part_count, inout float3 extra_speed)
{
    float dist = 1e+09f;
    extra_speed = 0.0f.xxx;
    float dist_check = 1.0f;
    float inv_dist_check = 1.0f / dist_check;
    for (int i = part_offset; i < (part_offset + part_count); i++)
    {
        float3 part_pos = asfloat(shape_particles.Load3(i * 64 + 0));
        float local_dist = length_native(part_pos - p) - asfloat(shape_particles.Load(i * 64 + 12));
        float local_influence = 1.0f - (clamp(local_dist, 0.0f, dist_check) * inv_dist_check);
        float3 param = part_pos - p;
        float4 param_1 = asfloat(shape_particles.Load4(i * 64 + 32));
        extra_speed += (((asfloat(shape_particles.Load3(i * 64 + 16)) + qrot(param, param_1)) - (part_pos - p)) * local_influence);
        dist = min(dist, local_dist);
    }
    return dist;
}

public float signed_distance_particles(float3 p, int part_offset, int part_count)
{
    float dist = 1e+09f;
    for (int i = part_offset; i < (part_offset + part_count); i++)
    {
        float3 part_pos = asfloat(shape_particles.Load3(i * 64 + 0));
        dist = min(dist, length_native(part_pos - p) - asfloat(shape_particles.Load(i * 64 + 12)));
    }
    return dist;
}

public float signed_distance_particles_capsule_and_speed(float3 p, int part_offset, int part_count, inout float3 extra_speed, float stretching)
{
    float dist = 1e+09f;
    extra_speed = 0.0f.xxx;
    float dist_check = 1.0f;
    float inv_dist_check = 1.0f / dist_check;
    for (int i = part_offset; i < (part_offset + part_count); i++)
    {
        float3 part_pos = asfloat(shape_particles.Load3(i * 64 + 0));
        float3 param = p;
        float3 param_1 = part_pos;
        float3 param_2 = part_pos - (asfloat(shape_particles.Load3(i * 64 + 16)) * stretching);
        float param_3 = asfloat(shape_particles.Load(i * 64 + 12));
        float local_dist = signed_distance_capsule(param, param_1, param_2, param_3);
        float local_influence = 1.0f - (clamp(local_dist, 0.0f, dist_check) * inv_dist_check);
        float3 param_4 = part_pos - p;
        float4 param_5 = asfloat(shape_particles.Load4(i * 64 + 32));
        extra_speed += (((asfloat(shape_particles.Load3(i * 64 + 16)) + qrot(param_4, param_5)) - (part_pos - p)) * local_influence);
        dist = min(dist, local_dist);
    }
    return dist;
}

public float signed_distance_particles_capsule(float3 p, int part_offset, int part_count, float stretching)
{
    float dist = 1e+09f;
    for (int i = part_offset; i < (part_offset + part_count); i++)
    {
        float3 part_pos = asfloat(shape_particles.Load3(i * 64 + 0));
        float3 part_pos2 = part_pos - (asfloat(shape_particles.Load3(i * 64 + 16)) * stretching);
        float3 param = p;
        float3 param_1 = part_pos;
        float3 param_2 = part_pos2;
        float param_3 = asfloat(shape_particles.Load(i * 64 + 12));
        dist = min(dist, signed_distance_capsule(param, param_1, param_2, param_3));
    }
    return dist;
}

public float signed_distance_particles_impact(float3 p, int part_offset, int part_count)
{
    float dist = 1e+09f;
    for (int i = part_offset; i < (part_offset + part_count); i++)
    {
        if (asfloat(shape_particles.Load(i * 64 + 60)) <= 0.0f)
        {
            continue;
        }
        float3 part_pos = asfloat(shape_particles.Load3(i * 64 + 48));
        dist = min(dist, length_native(part_pos - p) - asfloat(shape_particles.Load(i * 64 + 60)));
    }
    return dist;
}

public float hash_in4_d_out1_d(inout uint4 q)
{
    q *= uint4(1597334673u, 3812015801u, 2798796415u, 16807u);
    uint n = (((q.x ^ q.y) ^ q.z) ^ q.w) * 1597334673u;
    return float(n) * 2.32830644e-10f;
}

public float noise_in4_d_out1_d(float4 x)
{
    uint4 p = uint4(int4(floor(x)));
    float4 f = frac(x);
    float4 _285 = f;
    float4 _287 = f;
    float4 _292 = f;
    float3 _297 = (_285.xyz * _287.xyz) * (3.0f.xxx - (_292.xyz * 2.0f));
    f.x = _297.x;
    f.y = _297.y;
    f.z = _297.z;
    uint4 param = p + uint4(0u, 0u, 0u, 0u);
    float _309 = hash_in4_d_out1_d(param);
    uint4 param_1 = p + uint4(1u, 0u, 0u, 0u);
    float _314 = hash_in4_d_out1_d(param_1);
    uint4 param_2 = p + uint4(0u, 1u, 0u, 0u);
    float _322 = hash_in4_d_out1_d(param_2);
    uint4 param_3 = p + uint4(1u, 1u, 0u, 0u);
    float _327 = hash_in4_d_out1_d(param_3);
    uint4 param_4 = p + uint4(0u, 0u, 1u, 0u);
    float _338 = hash_in4_d_out1_d(param_4);
    uint4 param_5 = p + uint4(1u, 0u, 1u, 0u);
    float _343 = hash_in4_d_out1_d(param_5);
    uint4 param_6 = p + uint4(0u, 1u, 1u, 0u);
    float _351 = hash_in4_d_out1_d(param_6);
    uint4 param_7 = p + uint4(1u, 1u, 1u, 0u);
    float _356 = hash_in4_d_out1_d(param_7);
    float n1 = lerp(lerp(lerp(_309, _314, f.x), lerp(_322, _327, f.x), f.y), lerp(lerp(_338, _343, f.x), lerp(_351, _356, f.x), f.y), f.z);
    uint4 param_8 = p + uint4(0u, 0u, 0u, 1u);
    float _371 = hash_in4_d_out1_d(param_8);
    uint4 param_9 = p + uint4(1u, 0u, 0u, 1u);
    float _376 = hash_in4_d_out1_d(param_9);
    uint4 param_10 = p + uint4(0u, 1u, 0u, 1u);
    float _384 = hash_in4_d_out1_d(param_10);
    uint4 param_11 = p + uint4(1u, 1u, 0u, 1u);
    float _389 = hash_in4_d_out1_d(param_11);
    uint4 param_12 = p + uint4(0u, 0u, 1u, 1u);
    float _400 = hash_in4_d_out1_d(param_12);
    uint4 param_13 = p + uint4(1u, 0u, 1u, 1u);
    float _405 = hash_in4_d_out1_d(param_13);
    uint4 param_14 = p + uint4(0u, 1u, 1u, 1u);
    float _413 = hash_in4_d_out1_d(param_14);
    uint4 param_15 = p + uint4(1u, 1u, 1u, 1u);
    float _418 = hash_in4_d_out1_d(param_15);
    float n2 = lerp(lerp(lerp(_371, _376, f.x), lerp(_384, _389, f.x), f.y), lerp(lerp(_400, _405, f.x), lerp(_413, _418, f.x), f.y), f.z);
    float n = lerp(n1, n2, f.w);
    return (-1.0f) + (2.0f * n);
}

public float signed_distance_distance_op(inout float3 p, inout DistanceOp op, bool get_speed, inout float3 extra_speed, out float extra_mask_weight)
{
    extra_mask_weight = 1.0f;
    extra_speed = 0.0f.xxx;
    float4 size = float4(op.params[0], op.params[1], op.params[2], op.params[3]);
    float3 original_p = p;
    bool _1882 = op.type != 13;
    bool _1889;
    if (_1882)
    {
        _1889 = op.type != 14;
    }
    else
    {
        _1889 = _1882;
    }
    bool _1896;
    if (_1889)
    {
        _1896 = op.type != 17;
    }
    else
    {
        _1896 = _1889;
    }
    if (_1896)
    {
        p -= op.pos;
        p /= op.scale.xxx;
        float4 param = op.rot;
        float3 param_1 = p;
        float4 param_2 = qconj(param);
        p = qrot(param_1, param_2);
    }
    float3 q = p;
    float dist = 10000.0f;
    if (op.type == 0)
    {
        float3 param_3 = p;
        float param_4 = size.x;
        dist = signed_distance_sphere(param_3, param_4);
    }
    else if (op.type == 1)
        {
            float3 param_5 = p;
            float3 param_6 = size.xyz * 0.5f;
            dist = signed_distance_box(param_5, param_6);
        }
        else if (op.type == 2)
            {
                float3 param_7 = p;
                float3 param_8 = (size.xyz - (size.w * 1.41421354f).xxx) * 0.5f;
                dist = signed_distance_box(param_7, param_8) - size.w;
            }
            else if (op.type == 3)
                {
                    float3 param_9 = p;
                    float3 param_10 = float3(0.0f, 0.0f, (-0.5f) * size.x);
                    float3 param_11 = float3(0.0f, 0.0f, 0.5f * size.x);
                    float param_12 = size.y;
                    dist = signed_distance_capsule(param_9, param_10, param_11, param_12);
                }
                else if (op.type == 4)
                    {
                        float3 param_13 = p;
                        float2 param_14 = size.xy;
                        dist = signed_distance_torus(param_13, param_14);
                    }
                    else if (op.type == 5)
                        {
                            float3 param_15 = p;
                            float2 param_16 = size.xy;
                            dist = signed_distance_cylinder(param_15, param_16);
                        }
                        else if (op.type == 6)
                            {
                                float3 param_17 = p;
                                float2 param_18 = size.xy - size.w.xx;
                                dist = signed_distance_cylinder(param_17, param_18) - size.w;
                            }
                            else if (op.type == 7)
                                {
                                    float3 param_19 = p;
                                    float2 param_20 = size.xy;
                                    float param_21 = size.z;
                                    float param_22 = size.w;
                                    dist = signed_distance_tube(param_19, param_20, param_21, param_22);
                                }
                                else if (op.type == 8)
                                    {
                                        float3 param_23 = p;
                                        float param_24 = size.x;
                                        float param_25 = size.y;
                                        float param_26 = size.z;
                                        dist = signed_distance_capped_cone(param_23, param_24, param_25, param_26);
                                    }
                                    else if (op.type == 9)
                                        {
                                            float3 param_27 = p;
                                            float param_28 = size.x;
                                            float param_29 = size.y;
                                            float param_30 = size.z;
                                            dist = signed_distance_rounded_cone(param_27, param_28, param_29, param_30);
                                        }
                                        else if (op.type == 10)
                                            {
                                                float3 param_31 = p;
                                                float3 param_32 = size.xyz;
                                                dist = signed_distance_ellipsoid(param_31, param_32);
                                            }
                                            else if (op.type == 11)
                                                {
                                                    float3 param_33 = p;
                                                    float param_34 = size.x;
                                                    float param_35 = 0.0f;
                                                    dist = signed_distance_cutsphere(param_33, param_34, param_35);
                                                }
                                                else if (op.type == 12)
                                                    {
                                                        float3 param_36 = p;
                                                        float param_37 = size.x;
                                                        float param_38 = max(0.00999999978f, size.y);
                                                        float param_39 = size.z;
                                                        float param_40 = size.w;
                                                        dist = signed_distance_spiral(param_36, param_37, param_38, param_39, param_40);
                                                    }
                                                    else if (op.type == 13)
                                                        {
                                                            float _2144;
                                                            if (get_speed)
                                                            {
                                                                float3 param_41 = p;
                                                                int param_42 = op.particles_info >> 16;
                                                                int param_43 = op.particles_info & 65535;
                                                                float3 param_44;
                                                                float _2160 = signed_distance_particles_and_speed(param_41, param_42, param_43, param_44);
                                                                extra_speed = param_44;
                                                                _2144 = _2160;
                                                            }
                                                            else
                                                            {
                                                                float3 param_45 = p;
                                                                int param_46 = op.particles_info >> 16;
                                                                int param_47 = op.particles_info & 65535;
                                                                _2144 = signed_distance_particles(param_45, param_46, param_47);
                                                            }
                                                            dist = _2144;
                                                            extra_speed *= op.params[5];
                                                        }
                                                        else if (op.type == 14)
                                                            {
                                                                float _2186;
                                                                if (get_speed)
                                                                {
                                                                    float3 param_48 = p;
                                                                    int param_49 = op.particles_info >> 16;
                                                                    int param_50 = op.particles_info & 65535;
                                                                    float param_52 = op.params[6];
                                                                    float3 param_51;
                                                                    float _2203 = signed_distance_particles_capsule_and_speed(param_48, param_49, param_50, param_51, param_52);
                                                                    extra_speed = param_51;
                                                                    _2186 = _2203;
                                                                }
                                                                else
                                                                {
                                                                    float3 param_53 = p;
                                                                    int param_54 = op.particles_info >> 16;
                                                                    int param_55 = op.particles_info & 65535;
                                                                    float param_56 = op.params[6];
                                                                    _2186 = signed_distance_particles_capsule(param_53, param_54, param_55, param_56);
                                                                }
                                                                dist = _2186;
                                                                extra_speed *= op.params[5];
                                                            }
                                                            else if (op.type == 17)
                                                                {
                                                                    float3 param_57 = p;
                                                                    int param_58 = op.particles_info >> 16;
                                                                    int param_59 = op.particles_info & 65535;
                                                                    dist = signed_distance_particles_impact(param_57, param_58, param_59);
                                                                    extra_speed *= op.params[5];
                                                                }
                                                                else if (op.type == 22)
                                                                    {
                                                                        float3 param_60 = p;
                                                                        float2 param_61 = size.xy;
                                                                        float dist1 = signed_distance_cylinder(param_60, param_61);
                                                                        float3 param_62 = p;
                                                                        float2 param_63 = float2(size.x - size.z, size.y + 5.0f);
                                                                        float dist2 = signed_distance_cylinder(param_62, param_63);
                                                                        dist = max(-dist2, dist1);
                                                                        if (dist < 0.0f)
                                                                        {
                                                                            extra_speed = (p / (length_native(p) + 9.99999975e-05f).xxx) * op.params[4];
                                                                            float3 param_64 = extra_speed;
                                                                            float4 param_65 = op.rot;
                                                                            extra_speed = qrot(param_64, param_65);
                                                                        }
                                                                    }
                                                                    else if (op.type == 23)
                                                                        {
                                                                            float3 param_66 = p;
                                                                            float param_67 = size.x;
                                                                            float dist1_1 = signed_distance_sphere(param_66, param_67);
                                                                            float3 param_68 = p;
                                                                            float param_69 = size.x - size.z;
                                                                            float dist2_1 = signed_distance_sphere(param_68, param_69);
                                                                            dist = max(-dist2_1, dist1_1);
                                                                            if (dist < 0.0f)
                                                                            {
                                                                                extra_speed = (p / (length_native(p) + 9.99999975e-05f).xxx) * op.params[4];
                                                                                float3 param_70 = extra_speed;
                                                                                float4 param_71 = op.rot;
                                                                                extra_speed = qrot(param_70, param_71);
                                                                            }
                                                                        }
    if (op.type == 20)
    {
        float3 param_72 = p;
        float param_73 = size.x;
        dist = signed_distance_sphere(param_72, param_73);
        if (dist < 0.0f)
        {
            extra_speed = (p / (length_native(p) + 9.99999975e-05f).xxx) * op.params[4];
            float3 param_74 = extra_speed;
            float4 param_75 = op.rot;
            extra_speed = qrot(param_74, param_75);
        }
    }
    else if (op.type == 21)
        {
            float3 param_76 = p;
            float2 param_77 = size.xy;
            dist = signed_distance_cylinder(param_76, param_77);
            if (dist < 0.0f)
            {
                extra_speed = (p / (length_native(p) + 9.99999975e-05f).xxx) * op.params[4];
                float3 param_78 = extra_speed;
                float4 param_79 = op.rot;
                extra_speed = qrot(param_78, param_79);
            }
        }
        else if (op.type == 24)
            {
                float3 param_80 = p - float3(0.0f, 0.0f, size.x * 0.0500000007f);
                float param_81 = size.y;
                float param_82 = 0.0f;
                float param_83 = size.x * 0.949999988f;
                dist = signed_distance_rounded_cone(param_80, param_81, param_82, param_83);
                if (dist < 0.0f)
                {
                    extra_speed = float3(0.0f, 0.0f, 1.0f) * op.params[4];
                    float3 param_84 = extra_speed;
                    float4 param_85 = op.rot;
                    extra_speed = qrot(param_84, param_85);
                }
            }
            else if (op.type == 15)
                {
                    uint packed_float = asuint(op.params[0]);
                    uint seed = packed_float & 65535u;
                    uint octaves = packed_float >> uint(24);
                    float lacunarity = op.params[1];
                    float gain = op.params[2];
                    float amplitude = op.params[3];
                    float bias = op.params[4];
                    float frequency = 1.0f;
                    dist = 0.0f;
                    float anim_time = time_in_seconds * op.params[5];
                    float phase = 1.0f;
                    for (uint i = 0u; i < octaves; i++)
                    {
                        p = mul(p, float3x3(float3(0.0f, 0.800000012f, 0.600000024f), float3(-0.800000012f, 0.360000014f, -0.479999989f), float3(-0.600000024f, -0.479999989f, 0.639999986f)));
                        float4 param_86 = float4(p * frequency, float(seed) + (anim_time * phase));
                        dist += (amplitude * noise_in4_d_out1_d(param_86));
                        frequency *= lacunarity;
                        amplitude *= gain;
                        phase -= 0.00999999978f;
                    }
                    dist += bias;
                }
                else
                {
                    {}
                }
    return dist * op.scale;
}

public float signed_distance_distance_op_modifier(inout float3 p, DistanceOp op, float input1, inout float3 extra_speed)
{
    extra_speed = 0.0f.xxx;
    float dist = 10000.0f;
    if (op.type == 100)
    {
        dist = input1 - op.params[0];
    }
    else if (op.type == 101)
        {
            float freq = op.params[1] * 0.00999999978f;
            float disp = abs((sin(freq * p.x) * sin(freq * p.y)) * sin(freq * p.z)) * op.params[2];
            dist = input1 + disp;
        }
        else if (op.type == 102)
            {
                dist = (-input1) - op.params[3];
            }
            else if (op.type == 103)
                {
                    dist = abs(input1 - op.params[4]) - op.params[3];
                }
                else if (op.type == 110)
                    {
                        float4 size = float4(op.params[0], op.params[1], op.params[2], op.params[3]);
                        float3 original_p = p;
                        p -= op.pos;
                        p /= op.scale.xxx;
                        float4 param = op.rot;
                        float3 param_1 = p;
                        float4 param_2 = qconj(param);
                        p = qrot(param_1, param_2);
                        float3 q = p;
                        float3 param_3 = p;
                        float param_4 = size.x;
                        dist = min(input1, signed_distance_sphere(param_3, param_4));
                        if (dist < 0.0f)
                        {
                            extra_speed = (p / (length_native(p) + 9.99999975e-05f).xxx) * op.params[4];
                            float3 param_5 = extra_speed;
                            float4 param_6 = op.rot;
                            extra_speed = qrot(param_5, param_6);
                        }
                    }
                    else if (op.type == 111)
                        {
                            float4 size_1 = float4(op.params[0], op.params[1], op.params[2], op.params[3]);
                            float3 original_p_1 = p;
                            p -= op.pos;
                            p /= op.scale.xxx;
                            float4 param_7 = op.rot;
                            float3 param_8 = p;
                            float4 param_9 = qconj(param_7);
                            p = qrot(param_8, param_9);
                            float3 q_1 = p;
                            float3 param_10 = p;
                            float2 param_11 = size_1.xy;
                            dist = min(input1, signed_distance_cylinder(param_10, param_11));
                            if (dist < 0.0f)
                            {
                                extra_speed = (p / (length_native(p) + 9.99999975e-05f).xxx) * op.params[4];
                                float3 param_12 = extra_speed;
                                float4 param_13 = op.rot;
                                extra_speed = qrot(param_12, param_13);
                            }
                        }
                        else if (op.type == 112)
                            {
                                float4 size_2 = float4(op.params[0], op.params[1], op.params[2], op.params[3]);
                                float3 original_p_2 = p;
                                p -= op.pos;
                                p /= op.scale.xxx;
                                float4 param_14 = op.rot;
                                float3 param_15 = p;
                                float4 param_16 = qconj(param_14);
                                p = qrot(param_15, param_16);
                                float3 q_2 = p;
                                float3 param_17 = p;
                                float2 param_18 = size_2.xy;
                                float dist1 = signed_distance_cylinder(param_17, param_18);
                                float3 param_19 = p;
                                float2 param_20 = float2(size_2.x - size_2.z, size_2.y + 5.0f);
                                float dist2 = signed_distance_cylinder(param_19, param_20);
                                dist = min(input1, max(-dist2, dist1));
                                if (dist < 0.0f)
                                {
                                    extra_speed = (p / (length_native(p) + 9.99999975e-05f).xxx) * op.params[4];
                                    float3 param_21 = extra_speed;
                                    float4 param_22 = op.rot;
                                    extra_speed = qrot(param_21, param_22);
                                }
                            }
                            else if (op.type == 113)
                                {
                                    float4 size_3 = float4(op.params[0], op.params[1], op.params[2], op.params[3]);
                                    float3 original_p_3 = p;
                                    p -= op.pos;
                                    p /= op.scale.xxx;
                                    float4 param_23 = op.rot;
                                    float3 param_24 = p;
                                    float4 param_25 = qconj(param_23);
                                    p = qrot(param_24, param_25);
                                    float3 q_3 = p;
                                    float3 param_26 = p;
                                    float param_27 = size_3.x;
                                    float dist1_1 = signed_distance_sphere(param_26, param_27);
                                    float3 param_28 = p;
                                    float param_29 = size_3.x - size_3.z;
                                    float dist2_1 = signed_distance_sphere(param_28, param_29);
                                    dist = min(input1, max(-dist2_1, dist1_1));
                                    if (dist < 0.0f)
                                    {
                                        extra_speed = (p / (length_native(p) + 9.99999975e-05f).xxx) * op.params[4];
                                        float3 param_30 = extra_speed;
                                        float4 param_31 = op.rot;
                                        extra_speed = qrot(param_30, param_31);
                                    }
                                }
                                else if (op.type == 114)
                                    {
                                        float4 size_4 = float4(op.params[0], op.params[1], op.params[2], op.params[3]);
                                        float3 original_p_4 = p;
                                        p -= op.pos;
                                        p /= op.scale.xxx;
                                        float4 param_32 = op.rot;
                                        float3 param_33 = p;
                                        float4 param_34 = qconj(param_32);
                                        p = qrot(param_33, param_34);
                                        float3 q_4 = p;
                                        float3 param_35 = p - float3(0.0f, 0.0f, size_4.x * 0.0500000007f);
                                        float param_36 = size_4.y;
                                        float param_37 = 0.0f;
                                        float param_38 = size_4.x * 0.949999988f;
                                        dist = min(input1, signed_distance_rounded_cone(param_35, param_36, param_37, param_38));
                                        if (dist < 0.0f)
                                        {
                                            extra_speed = float3(0.0f, 0.0f, 1.0f) * op.params[4];
                                            float3 param_39 = extra_speed;
                                            float4 param_40 = op.rot;
                                            extra_speed = qrot(param_39, param_40);
                                        }
                                    }
    return dist;
}

public float signed_distance_distance_op_blend(DistanceOp op, float input1, float input2)
{
    float dist = 10000.0f;
    if (op.type == 200)
    {
        dist = min(input1, input2);
    }
    else if (op.type == 201)
        {
            float d1 = input1;
            float d2 = input2;
            float k = op.params[0];
            float h = max(k - abs(d1 - d2), 0.0f);
            dist = min(d1, d2) - (((h * h) * 0.25f) / k);
        }
        else if (op.type == 202)
            {
                dist = max(((-input2) + 3.0f) + op.params[3], input1);
            }
            else if (op.type == 203)
                {
                    float d1_1 = (input2 - 3.0f) - op.params[3];
                    float d2_1 = input1;
                    float k_1 = op.params[0];
                    float h_1 = max(k_1 - abs((-d1_1) - d2_1), 0.0f);
                    dist = max(-d1_1, d2_1) + (((h_1 * h_1) * 0.25f) / k_1);
                }
                else if (op.type == 204)
                    {
                        dist = max(input1, input2);
                    }
                    else if (op.type == 205)
                        {
                            float d1_2 = input1;
                            float d2_2 = input2;
                            float k_2 = op.params[0];
                            float h_2 = max(k_2 - abs(d1_2 - d2_2), 0.0f);
                            dist = max(d1_2, d2_2) + (((h_2 * h_2) * 0.25f) / k_2);
                        }
                        else if (op.type == 206)
                            {
                                dist = input1 - ((smoothstep((-op.params[0]) * 0.5f, op.params[0] * 0.5f, input2 + op.params[3]) - 0.5f) * op.params[2]);
                            }
                            else if (op.type == 207)
                                {
                                    dist = lerp(input1, input2, op.params[3]);
                                }
    return dist;
}

public float get_collider_mask(float3 p, int col_id, out float extra_mask_weight)
{
    extra_mask_weight = 1.0f;
    Collider e;
    e.collider_albedo = collider[col_id].collider_albedo;
    e.velocity_transfer_volume = collider[col_id].velocity_transfer_volume;
    e.collider_emissive = collider[col_id].collider_emissive;
    e.velocity_transfer_particle = collider[col_id].velocity_transfer_particle;
    e.start_shapes = collider[col_id].start_shapes;
    e.num_shapes = collider[col_id].num_shapes;
    e.collider_active = collider[col_id].collider_active;
    e.flags = collider[col_id].flags;
    uint stack_len = 0u;
    float dist_all = 1e+09f;
    DistanceOp op;
    float3 extra_speed;
    float3 param_3;
    float param_4;
    uint stack_dist[2] = {0u, 0u};
    float3 param_8;
    for (int i = e.start_shapes; i < (e.start_shapes + e.num_shapes); i++)
    {
        DistanceOp_1 _2805;
        _2805.rot = asfloat(collision_shapes.Load4(i * 112 + 0));
        _2805.pos = asfloat(collision_shapes.Load3(i * 112 + 16));
        _2805.scale = asfloat(collision_shapes.Load(i * 112 + 28));
        _2805.previous_rot = asfloat(collision_shapes.Load4(i * 112 + 32));
        _2805.previous_pos = asfloat(collision_shapes.Load3(i * 112 + 48));
        _2805.previous_scale = asfloat(collision_shapes.Load(i * 112 + 60));
        _2805.type = int(collision_shapes.Load(i * 112 + 64));
        [unroll]
        for (int _12ident = 0; _12ident < 7; _12ident++)
        {
            _2805.params[_12ident] = asfloat(collision_shapes.Load(_12ident * 4 + i * 112 + 68));
        }
        [unroll]
        for (int _13ident = 0; _13ident < 2; _13ident++)
        {
            _2805.unused2[_13ident] = int(collision_shapes.Load(_13ident * 4 + i * 112 + 96));
        }
        _2805.particles_info = int(collision_shapes.Load(i * 112 + 104));
        _2805.is_moving = collision_shapes.Load(i * 112 + 108);
        op.rot = _2805.rot;
        op.pos = _2805.pos;
        op.scale = _2805.scale;
        op.previous_rot = _2805.previous_rot;
        op.previous_pos = _2805.previous_pos;
        op.previous_scale = _2805.previous_scale;
        op.type = _2805.type;
        op.params[0] = _2805.params[0];
        op.params[1] = _2805.params[1];
        op.params[2] = _2805.params[2];
        op.params[3] = _2805.params[3];
        op.params[4] = _2805.params[4];
        op.params[5] = _2805.params[5];
        op.params[6] = _2805.params[6];
        op.unused2[0] = _2805.unused2[0];
        op.unused2[1] = _2805.unused2[1];
        op.particles_info = _2805.particles_info;
        op.is_moving = _2805.is_moving != 0u;
        if (op.type < 99)
        {
            float local_extra_mask_weight = 1.0f;
            float3 param = p;
            DistanceOp param_1 = op;
            bool param_2 = true;
            float _2866 = signed_distance_distance_op(param, param_1, param_2, param_3, param_4);
            extra_speed = param_3;
            local_extra_mask_weight = param_4;
            float dist = _2866;
            dist += ((1.0f - local_extra_mask_weight) * 1000.0f);
            stack_dist[stack_len] = asuint(dist);
            stack_len++;
        }
        else if (op.type < 199)
            {
                float orig_dist = asfloat(stack_dist[stack_len - 1u]);
                float3 param_5 = p;
                DistanceOp param_6 = op;
                float param_7 = orig_dist;
                float _2905 = signed_distance_distance_op_modifier(param_5, param_6, param_7, param_8);
                extra_speed = param_8;
                float dist_1 = _2905;
                stack_dist[stack_len - 1u] = asuint(dist_1);
            }
            else if (op.type < 299)
                {
                    float orig_dist0 = asfloat(stack_dist[stack_len - 2u]);
                    float orig_dist1 = asfloat(stack_dist[stack_len - 1u]);
                    DistanceOp param_9 = op;
                    float param_10 = orig_dist0;
                    float param_11 = orig_dist1;
                    float dist_2 = signed_distance_distance_op_blend(param_9, param_10, param_11);
                    stack_dist[stack_len - 2u] = asuint(dist_2);
                    stack_len--;
                }
    }
    if (stack_len == 0u)
    {
        return dist_all;
    }
    return asfloat(stack_dist[0]);
}

public float get_emitter_mask_noramp(float3 p, int emit_id, out float extra_mask_weight)
{
    extra_mask_weight = 1.0f;
    Emitter e;
    e.emit_pulse_cycle = emitter[emit_id].emit_pulse_cycle;
    e.temperature_strength = emitter[emit_id].temperature_strength;
    e.fuel_strength = emitter[emit_id].fuel_strength;
    e.smoke_strength = emitter[emit_id].smoke_strength;
    e.fuel_max = emitter[emit_id].fuel_max;
    e.smoke_max = emitter[emit_id].smoke_max;
    e.temperature_max = emitter[emit_id].temperature_max;
    e.fuel_rate = emitter[emit_id].fuel_rate;
    e.smoke_rate = emitter[emit_id].smoke_rate;
    e.temperature_rate = emitter[emit_id].temperature_rate;
    e.smoke_primary_color = emitter[emit_id].smoke_primary_color;
    e.fuel_tightness = emitter[emit_id].fuel_tightness;
    e.emit_active = emitter[emit_id].emit_active;
    e.smoke_tightness = emitter[emit_id].smoke_tightness;
    e.emit_pulse_active = emitter[emit_id].emit_pulse_active;
    e.temperature_tightness = emitter[emit_id].temperature_tightness;
    e.divergence_rate = emitter[emit_id].divergence_rate;
    e.velocity_transfer = emitter[emit_id].velocity_transfer;
    e.start_shapes = emitter[emit_id].start_shapes;
    e.num_shapes = emitter[emit_id].num_shapes;
    e.start_forces = emitter[emit_id].start_forces;
    e.num_forces = emitter[emit_id].num_forces;
    e.divergence_rnd_scale = emitter[emit_id].divergence_rnd_scale;
    e.divergence_rnd_intensity = emitter[emit_id].divergence_rnd_intensity;
    e.divergence_rnd_seed = emitter[emit_id].divergence_rnd_seed;
    e.divergence_rnd_speed = emitter[emit_id].divergence_rnd_speed;
    e.emitter_albedo = emitter[emit_id].emitter_albedo;
    e.emitter_emissive = emitter[emit_id].emitter_emissive;
    e.flags = emitter[emit_id].flags;
    e.emission_smoothness = emitter[emit_id].emission_smoothness;
    uint stack_len = 0u;
    float dist_all = 1e+09f;
    DistanceOp op;
    float3 extra_speed;
    float3 param_3;
    float param_4;
    float stack_dist[2] = {0.0f, 0.0f};
    float3 param_8;
    for (int i = e.start_shapes; i < (e.start_shapes + e.num_shapes); i++)
    {
        DistanceOp_1 _3056;
        _3056.rot = asfloat(emission_shapes.Load4(i * 112 + 0));
        _3056.pos = asfloat(emission_shapes.Load3(i * 112 + 16));
        _3056.scale = asfloat(emission_shapes.Load(i * 112 + 28));
        _3056.previous_rot = asfloat(emission_shapes.Load4(i * 112 + 32));
        _3056.previous_pos = asfloat(emission_shapes.Load3(i * 112 + 48));
        _3056.previous_scale = asfloat(emission_shapes.Load(i * 112 + 60));
        _3056.type = int(emission_shapes.Load(i * 112 + 64));
        [unroll]
        for (int _14ident = 0; _14ident < 7; _14ident++)
        {
            _3056.params[_14ident] = asfloat(emission_shapes.Load(_14ident * 4 + i * 112 + 68));
        }
        [unroll]
        for (int _15ident = 0; _15ident < 2; _15ident++)
        {
            _3056.unused2[_15ident] = int(emission_shapes.Load(_15ident * 4 + i * 112 + 96));
        }
        _3056.particles_info = int(emission_shapes.Load(i * 112 + 104));
        _3056.is_moving = emission_shapes.Load(i * 112 + 108);
        op.rot = _3056.rot;
        op.pos = _3056.pos;
        op.scale = _3056.scale;
        op.previous_rot = _3056.previous_rot;
        op.previous_pos = _3056.previous_pos;
        op.previous_scale = _3056.previous_scale;
        op.type = _3056.type;
        op.params[0] = _3056.params[0];
        op.params[1] = _3056.params[1];
        op.params[2] = _3056.params[2];
        op.params[3] = _3056.params[3];
        op.params[4] = _3056.params[4];
        op.params[5] = _3056.params[5];
        op.params[6] = _3056.params[6];
        op.unused2[0] = _3056.unused2[0];
        op.unused2[1] = _3056.unused2[1];
        op.particles_info = _3056.particles_info;
        op.is_moving = _3056.is_moving != 0u;
        if (op.type < 99)
        {
            float local_extra_mask_weight = 1.0f;
            float3 param = p;
            DistanceOp param_1 = op;
            bool param_2 = true;
            float _3113 = signed_distance_distance_op(param, param_1, param_2, param_3, param_4);
            extra_speed = param_3;
            local_extra_mask_weight = param_4;
            float dist = _3113;
            dist += ((1.0f - local_extra_mask_weight) * 1000.0f);
            stack_dist[stack_len] = dist;
            stack_len++;
        }
        else if (op.type < 199)
            {
                float orig_dist = stack_dist[stack_len - 1u];
                float3 param_5 = p;
                DistanceOp param_6 = op;
                float param_7 = orig_dist;
                float _3148 = signed_distance_distance_op_modifier(param_5, param_6, param_7, param_8);
                extra_speed = param_8;
                float dist_1 = _3148;
                stack_dist[stack_len - 1u] = dist_1;
            }
            else if (op.type < 299)
                {
                    float orig_dist0 = stack_dist[stack_len - 2u];
                    float orig_dist1 = stack_dist[stack_len - 1u];
                    DistanceOp param_9 = op;
                    float param_10 = orig_dist0;
                    float param_11 = orig_dist1;
                    float dist_2 = signed_distance_distance_op_blend(param_9, param_10, param_11);
                    stack_dist[stack_len - 2u] = dist_2;
                    stack_len--;
                }
    }
    if (stack_len == 0u)
    {
        return dist_all;
    }
    dist_all = stack_dist[0];
    return dist_all;
}

public float get_force_mask_noramp(float3 p, int start, int num)
{
    uint stack_len = 0u;
    float dist_all = 1e+09f;
    DistanceOp op;
    float3 extra_speed;
    float3 param_3;
    float param_4;
    float stack_dist[2] = {0.0f, 0.0f};
    float3 param_8;
    for (int i = 0; i < num; i++)
    {
        DistanceOp_1 _3213;
        _3213.rot = asfloat(emission_shapes.Load4((start + i) * 112 + 0));
        _3213.pos = asfloat(emission_shapes.Load3((start + i) * 112 + 16));
        _3213.scale = asfloat(emission_shapes.Load((start + i) * 112 + 28));
        _3213.previous_rot = asfloat(emission_shapes.Load4((start + i) * 112 + 32));
        _3213.previous_pos = asfloat(emission_shapes.Load3((start + i) * 112 + 48));
        _3213.previous_scale = asfloat(emission_shapes.Load((start + i) * 112 + 60));
        _3213.type = int(emission_shapes.Load((start + i) * 112 + 64));
        [unroll]
        for (int _16ident = 0; _16ident < 7; _16ident++)
        {
            _3213.params[_16ident] = asfloat(emission_shapes.Load(_16ident * 4 + (start + i) * 112 + 68));
        }
        [unroll]
        for (int _17ident = 0; _17ident < 2; _17ident++)
        {
            _3213.unused2[_17ident] = int(emission_shapes.Load(_17ident * 4 + (start + i) * 112 + 96));
        }
        _3213.particles_info = int(emission_shapes.Load((start + i) * 112 + 104));
        _3213.is_moving = emission_shapes.Load((start + i) * 112 + 108);
        op.rot = _3213.rot;
        op.pos = _3213.pos;
        op.scale = _3213.scale;
        op.previous_rot = _3213.previous_rot;
        op.previous_pos = _3213.previous_pos;
        op.previous_scale = _3213.previous_scale;
        op.type = _3213.type;
        op.params[0] = _3213.params[0];
        op.params[1] = _3213.params[1];
        op.params[2] = _3213.params[2];
        op.params[3] = _3213.params[3];
        op.params[4] = _3213.params[4];
        op.params[5] = _3213.params[5];
        op.params[6] = _3213.params[6];
        op.unused2[0] = _3213.unused2[0];
        op.unused2[1] = _3213.unused2[1];
        op.particles_info = _3213.particles_info;
        op.is_moving = _3213.is_moving != 0u;
        if (op.type < 99)
        {
            float local_extra_mask_weight = 1.0f;
            float3 param = p;
            DistanceOp param_1 = op;
            bool param_2 = true;
            float _3270 = signed_distance_distance_op(param, param_1, param_2, param_3, param_4);
            extra_speed = param_3;
            local_extra_mask_weight = param_4;
            float dist = _3270;
            dist += ((1.0f - local_extra_mask_weight) * 1000.0f);
            stack_dist[stack_len] = dist;
            stack_len++;
        }
        else if (op.type < 199)
            {
                float orig_dist = stack_dist[stack_len - 1u];
                float3 param_5 = p;
                DistanceOp param_6 = op;
                float param_7 = orig_dist;
                float _3303 = signed_distance_distance_op_modifier(param_5, param_6, param_7, param_8);
                extra_speed = param_8;
                float dist_1 = _3303;
                stack_dist[stack_len - 1u] = dist_1;
            }
            else if (op.type < 299)
                {
                    float orig_dist0 = stack_dist[stack_len - 2u];
                    float orig_dist1 = stack_dist[stack_len - 1u];
                    DistanceOp param_9 = op;
                    float param_10 = orig_dist0;
                    float param_11 = orig_dist1;
                    float dist_2 = signed_distance_distance_op_blend(param_9, param_10, param_11);
                    stack_dist[stack_len - 2u] = dist_2;
                    stack_len--;
                }
    }
    if (stack_len == 0u)
    {
        return dist_all;
    }
    dist_all = stack_dist[0];
    return dist_all;
}
