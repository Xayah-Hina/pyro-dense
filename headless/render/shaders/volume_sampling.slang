/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

module volume_sampling;
import math;

public struct VolumeSampling {
    public Texture3D<float4> voxels;
    public SamplerState voxel_filter;
    public Texture3D<float4> shadows;
    public SamplerState shadow_filter;
    public Texture3D<float4> ambient_light;
    public SamplerState ambient_filter;
    public float3 volume_size;
    public float3 shadow_size;
    public float lighting_scale;
    public float4 sharpening;
    public bool sharpen;
    public bool tricubic_voxels;
    public bool tricubic_shadows;
    public bool tricubic_ambient;

    public float4 sample_voxels(float3 position, float3 size) {
        float3 uvw = position / size;
        if (!sharpen) {
            if (tricubic_voxels) return sample_tricubic(voxels, voxel_filter, uvw, volume_size);
            return voxels.SampleLevel(voxel_filter, uvw, 0.0f);
        }
        float4 data = sample_tricubic(voxels, voxel_filter, uvw, volume_size);
        float3 pixel_size = 1.25f.xxx / volume_size;
        float4 blurred = data * 3.0f;
        float3 hash = float3(dot_native(position, float3(127.099998f, 311.700012f, 74.6999969f)), dot_native(position, float3(269.5f, 183.300003f, 246.100006f)), dot_native(position, float3(113.5f, 271.899994f, 124.599998f)));
        float3 noise = (-1.0f).xxx + frac(sin(hash) * 43758.5469f) * 2.0f;
        float3 random_vector = (noise + 1.0f.xxx) * 0.5f;
        float theta          = random_vector.x * 6.28318548f;
        float phi            = random_vector.y * 6.28318548f;
        float z              = random_vector.z * 2.0f;
        float r              = sqrt(z);
        float vx             = sin(phi) * r;
        float vy             = cos(phi) * r;
        float vz             = sqrt(2.0f - z);
        float st             = sin(theta);
        float ct             = cos(theta);
        float sx             = (vx * ct) - (vy * st);
        float sy             = (vx * st) + (vy * ct);
        float3 axis1         = float3((vx * sx) - ct, (vx * sy) - st, vx * vz) * pixel_size;
        float3 axis2         = float3((vy * sx) + st, (vy * sy) - ct, vy * vz) * pixel_size;
        float3 axis3         = float3(vz * sx, vz * sy, 1.0f - z) * pixel_size;
        blurred += (voxels.SampleLevel(voxel_filter, uvw + axis1, 0.0f) * 1.75f);
        blurred += (voxels.SampleLevel(voxel_filter, uvw - axis1, 0.0f) * 1.75f);
        blurred += (voxels.SampleLevel(voxel_filter, uvw + axis2, 0.0f) * 1.75f);
        blurred += (voxels.SampleLevel(voxel_filter, uvw - axis2, 0.0f) * 1.75f);
        blurred += (voxels.SampleLevel(voxel_filter, uvw + axis3, 0.0f) * 1.75f);
        blurred += (voxels.SampleLevel(voxel_filter, uvw - axis3, 0.0f) * 1.75f);
        blurred /= 13.5f.xxxx;
        return max(lerp(data, blurred, -sharpening), 0.0f.xxxx);
    }
    public float4 sample_shadow(float3 position, float3 size) {
        float3 uvw = (position + 0.5f.xxx * lighting_scale) / (size * lighting_scale);
        if (tricubic_shadows) return sample_tricubic(shadows, shadow_filter, uvw, shadow_size * lighting_scale);
        return shadows.SampleLevel(shadow_filter, uvw, 0.0f);
    }
    public float4 sample_ambient(float3 uvw, float3 size) {
        if (tricubic_ambient) return sample_tricubic(ambient_light, ambient_filter, uvw, size);
        return ambient_light.SampleLevel(ambient_filter, uvw, 0.0f);
    }
    public float sample_occlusion(float3 offset, float3 right, float3 up, float3 forward, float3 uvw) {
        return voxels.SampleLevel(voxel_filter, ((uvw + right * offset.x) + up * offset.y) + forward * offset.z, 0.0f).x;
    }
};
