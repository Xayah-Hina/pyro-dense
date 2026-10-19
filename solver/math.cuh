#ifndef PYRO_MATH_CUH
#define PYRO_MATH_CUH
#include <cuda_fp16.h>
#include <cuda_runtime.h>

namespace pyro {

    __host__ __device__ inline float2 to_float2(float x) {
        return make_float2(x, x);
    }
    __host__ __device__ inline float2 to_float2(float3 x) {
        return make_float2(static_cast<float>(x.x), static_cast<float>(x.y));
    }
    __host__ __device__ inline float2 to_float2(float4 x) {
        return make_float2(static_cast<float>(x.x), static_cast<float>(x.y));
    }
    __host__ __device__ inline float2 to_float2(int2 x) {
        return make_float2(static_cast<float>(x.x), static_cast<float>(x.y));
    }
    __host__ __device__ inline float3 to_float3(float x) {
        return make_float3(x, x, x);
    }
    __host__ __device__ inline float3 to_float3(float4 x) {
        return make_float3(static_cast<float>(x.x), static_cast<float>(x.y), static_cast<float>(x.z));
    }
    __host__ __device__ inline float3 to_float3(int3 x) {
        return make_float3(static_cast<float>(x.x), static_cast<float>(x.y), static_cast<float>(x.z));
    }
    __host__ __device__ inline float3 to_float3(uint3 x) {
        return make_float3(static_cast<float>(x.x), static_cast<float>(x.y), static_cast<float>(x.z));
    }
    __host__ __device__ inline float3 to_float3(float2 x, float z) {
        return make_float3(x.x, x.y, z);
    }
    __host__ __device__ inline float4 to_float4(float x) {
        return make_float4(x, x, x, x);
    }
    __host__ __device__ inline float4 to_float4(float3 x, float w) {
        return make_float4(x.x, x.y, x.z, w);
    }
    __host__ __device__ inline float4 to_float4(float2 x, float2 y) {
        return make_float4(x.x, x.y, y.x, y.y);
    }
    __host__ __device__ inline int2 to_int2(int x) {
        return make_int2(x, x);
    }
    __host__ __device__ inline int2 to_int2(uint2 x) {
        return make_int2(static_cast<int>(x.x), static_cast<int>(x.y));
    }
    __host__ __device__ inline int3 to_int3(int x) {
        return make_int3(x, x, x);
    }
    __host__ __device__ inline int3 to_int3(float3 x) {
        return make_int3(static_cast<int>(x.x), static_cast<int>(x.y), static_cast<int>(x.z));
    }
    __host__ __device__ inline int3 to_int3(uint3 x) {
        return make_int3(static_cast<int>(x.x), static_cast<int>(x.y), static_cast<int>(x.z));
    }
    __host__ __device__ inline int3 to_int3(int2 x, int z) {
        return make_int3(x.x, x.y, z);
    }
    __host__ __device__ inline uint2 to_uint2(unsigned int x) {
        return make_uint2(x, x);
    }
    __host__ __device__ inline uint2 to_uint2(uint3 x) {
        return make_uint2(static_cast<unsigned int>(x.x), static_cast<unsigned int>(x.y));
    }
    __host__ __device__ inline uint3 to_uint3(unsigned int x) {
        return make_uint3(x, x, x);
    }
    __host__ __device__ inline uint3 to_uint3(int3 x) {
        return make_uint3(static_cast<unsigned int>(x.x), static_cast<unsigned int>(x.y), static_cast<unsigned int>(x.z));
    }
    __host__ __device__ inline uint3 to_uint3(uint4 x) {
        return make_uint3(static_cast<unsigned int>(x.x), static_cast<unsigned int>(x.y), static_cast<unsigned int>(x.z));
    }
    __host__ __device__ inline uint4 to_uint4(unsigned int x) {
        return make_uint4(x, x, x, x);
    }
    __host__ __device__ inline float2 operator+(float2 a, float2 b) {
        return make_float2(a.x + b.x, a.y + b.y);
    }
    __host__ __device__ inline float2 operator-(float2 a, float2 b) {
        return make_float2(a.x - b.x, a.y - b.y);
    }
    __host__ __device__ inline float2 operator-(float2 a, float b) {
        return a - to_float2(b);
    }
    __host__ __device__ inline float2 operator-(float a, float2 b) {
        return to_float2(a) - b;
    }
    __host__ __device__ inline float2 operator*(float2 a, float2 b) {
        return make_float2(a.x * b.x, a.y * b.y);
    }
    __host__ __device__ inline float2 operator*(float2 a, float b) {
        return a * to_float2(b);
    }
    __host__ __device__ inline float2 operator*(float a, float2 b) {
        return to_float2(a) * b;
    }
    __host__ __device__ inline float2 operator/(float2 a, float2 b) {
        return make_float2(a.x / b.x, a.y / b.y);
    }
    __host__ __device__ inline float2 operator/(float2 a, float b) {
        return a / to_float2(b);
    }
    __host__ __device__ inline float2 operator-(float2 a) {
        return make_float2(-a.x, -a.y);
    }
    __host__ __device__ inline float3 operator+(float3 a, float3 b) {
        return make_float3(a.x + b.x, a.y + b.y, a.z + b.z);
    }
    __host__ __device__ inline float3 operator+(float3 a, float b) {
        return a + to_float3(b);
    }
    __host__ __device__ inline float3 operator+(float a, float3 b) {
        return to_float3(a) + b;
    }
    __host__ __device__ inline float3& operator+=(float3& a, float3 b) {
        a = a + b;
        return a;
    }
    __host__ __device__ inline float3 operator-(float3 a, float3 b) {
        return make_float3(a.x - b.x, a.y - b.y, a.z - b.z);
    }
    __host__ __device__ inline float3 operator-(float3 a, float b) {
        return a - to_float3(b);
    }
    __host__ __device__ inline float3 operator-(float a, float3 b) {
        return to_float3(a) - b;
    }
    __host__ __device__ inline float3& operator-=(float3& a, float3 b) {
        a = a - b;
        return a;
    }
    __host__ __device__ inline float3 operator*(float3 a, float3 b) {
        return make_float3(a.x * b.x, a.y * b.y, a.z * b.z);
    }
    __host__ __device__ inline float3 operator*(float3 a, float b) {
        return a * to_float3(b);
    }
    __host__ __device__ inline float3 operator*(float a, float3 b) {
        return to_float3(a) * b;
    }
    __host__ __device__ inline float3& operator*=(float3& a, float b) {
        a = a * b;
        return a;
    }
    __host__ __device__ inline float3 operator/(float3 a, float3 b) {
        return make_float3(a.x / b.x, a.y / b.y, a.z / b.z);
    }
    __host__ __device__ inline float3 operator/(float3 a, float b) {
        return a / to_float3(b);
    }
    __host__ __device__ inline float3 operator/(float a, float3 b) {
        return to_float3(a) / b;
    }
    __host__ __device__ inline float3& operator/=(float3& a, float3 b) {
        a = a / b;
        return a;
    }
    __host__ __device__ inline float3& operator/=(float3& a, float b) {
        a = a / b;
        return a;
    }
    __host__ __device__ inline float3 operator-(float3 a) {
        return make_float3(-a.x, -a.y, -a.z);
    }
    __host__ __device__ inline float2 xy(float3 a) {
        return make_float2(a.x, a.y);
    }
    __host__ __device__ inline float4 operator+(float4 a, float4 b) {
        return make_float4(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w);
    }
    __host__ __device__ inline float4 operator+(float a, float4 b) {
        return to_float4(a) + b;
    }
    __host__ __device__ inline float4& operator+=(float4& a, float4 b) {
        a = a + b;
        return a;
    }
    __host__ __device__ inline float4 operator-(float4 a, float4 b) {
        return make_float4(a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w);
    }
    __host__ __device__ inline float4 operator-(float4 a, float b) {
        return a - to_float4(b);
    }
    __host__ __device__ inline float4 operator-(float a, float4 b) {
        return to_float4(a) - b;
    }
    __host__ __device__ inline float4 operator*(float4 a, float4 b) {
        return make_float4(a.x * b.x, a.y * b.y, a.z * b.z, a.w * b.w);
    }
    __host__ __device__ inline float4 operator*(float4 a, float b) {
        return a * to_float4(b);
    }
    __host__ __device__ inline float4 operator*(float a, float4 b) {
        return to_float4(a) * b;
    }
    __host__ __device__ inline float4& operator*=(float4& a, float4 b) {
        a = a * b;
        return a;
    }
    __host__ __device__ inline float4& operator*=(float4& a, float b) {
        a = a * b;
        return a;
    }
    __host__ __device__ inline float4 operator/(float4 a, float4 b) {
        return make_float4(a.x / b.x, a.y / b.y, a.z / b.z, a.w / b.w);
    }
    __host__ __device__ inline float4 operator/(float4 a, float b) {
        return a / to_float4(b);
    }
    __host__ __device__ inline float4& operator/=(float4& a, float b) {
        a = a / b;
        return a;
    }
    __host__ __device__ inline float4 operator-(float4 a) {
        return make_float4(-a.x, -a.y, -a.z, -a.w);
    }
    __host__ __device__ inline float2 xw(float4 a) {
        return make_float2(a.x, a.w);
    }
    __host__ __device__ inline float3 xyz(float4 a) {
        return make_float3(a.x, a.y, a.z);
    }
    __host__ __device__ inline float2 yz(float4 a) {
        return make_float2(a.y, a.z);
    }
    __host__ __device__ inline float4 zxyw(float4 a) {
        return make_float4(a.z, a.x, a.y, a.w);
    }
    __host__ __device__ inline int2 operator-(int2 a, int2 b) {
        return make_int2(a.x - b.x, a.y - b.y);
    }
    __host__ __device__ inline int2 operator-(int2 a, int b) {
        return a - to_int2(b);
    }
    __host__ __device__ inline int2 operator-(int a, int2 b) {
        return to_int2(a) - b;
    }
    __host__ __device__ inline int2 operator*(int2 a, int2 b) {
        return make_int2(a.x * b.x, a.y * b.y);
    }
    __host__ __device__ inline int2 operator*(int2 a, int b) {
        return a * to_int2(b);
    }
    __host__ __device__ inline int2 operator*(int a, int2 b) {
        return to_int2(a) * b;
    }
    __host__ __device__ inline int2 operator-(int2 a) {
        return make_int2(-a.x, -a.y);
    }
    __host__ __device__ inline float2 operator-(int2 a, float b) {
        return to_float2(a) - b;
    }
    __host__ __device__ inline float2 operator-(float a, int2 b) {
        return a - to_float2(b);
    }
    __host__ __device__ inline float2 operator-(int2 a, float2 b) {
        return to_float2(a) - b;
    }
    __host__ __device__ inline float2 operator-(float2 a, int2 b) {
        return a - to_float2(b);
    }
    __host__ __device__ inline float2 operator*(int2 a, float b) {
        return to_float2(a) * b;
    }
    __host__ __device__ inline float2 operator*(float a, int2 b) {
        return a * to_float2(b);
    }
    __host__ __device__ inline float2 operator*(int2 a, float2 b) {
        return to_float2(a) * b;
    }
    __host__ __device__ inline float2 operator*(float2 a, int2 b) {
        return a * to_float2(b);
    }
    __host__ __device__ inline int3 operator+(int3 a, int3 b) {
        return make_int3(a.x + b.x, a.y + b.y, a.z + b.z);
    }
    __host__ __device__ inline int3 operator+(int3 a, int b) {
        return a + to_int3(b);
    }
    __host__ __device__ inline int3 operator+(int a, int3 b) {
        return to_int3(a) + b;
    }
    __host__ __device__ inline int3 operator-(int3 a, int3 b) {
        return make_int3(a.x - b.x, a.y - b.y, a.z - b.z);
    }
    __host__ __device__ inline int3 operator-(int3 a, int b) {
        return a - to_int3(b);
    }
    __host__ __device__ inline int3 operator-(int a, int3 b) {
        return to_int3(a) - b;
    }
    __host__ __device__ inline int3 operator*(int3 a, int3 b) {
        return make_int3(a.x * b.x, a.y * b.y, a.z * b.z);
    }
    __host__ __device__ inline int3 operator*(int3 a, int b) {
        return a * to_int3(b);
    }
    __host__ __device__ inline int3 operator*(int a, int3 b) {
        return to_int3(a) * b;
    }
    __host__ __device__ inline int3 operator/(int3 a, int3 b) {
        return make_int3(a.x / b.x, a.y / b.y, a.z / b.z);
    }
    __host__ __device__ inline int3 operator/(int3 a, int b) {
        return a / to_int3(b);
    }
    __host__ __device__ inline int3 operator%(int3 a, int3 b) {
        return make_int3(a.x % b.x, a.y % b.y, a.z % b.z);
    }
    __host__ __device__ inline int3 operator%(int3 a, int b) {
        return a % to_int3(b);
    }
    __host__ __device__ inline int3 operator-(int3 a) {
        return make_int3(-a.x, -a.y, -a.z);
    }
    __host__ __device__ inline float3 operator+(int3 a, float b) {
        return to_float3(a) + b;
    }
    __host__ __device__ inline float3 operator-(int3 a, float b) {
        return to_float3(a) - b;
    }
    __host__ __device__ inline float3 operator-(float a, int3 b) {
        return a - to_float3(b);
    }
    __host__ __device__ inline float3 operator-(int3 a, float3 b) {
        return to_float3(a) - b;
    }
    __host__ __device__ inline float3 operator-(float3 a, int3 b) {
        return a - to_float3(b);
    }
    __host__ __device__ inline float3 operator*(int3 a, float b) {
        return to_float3(a) * b;
    }
    __host__ __device__ inline float3 operator*(float a, int3 b) {
        return a * to_float3(b);
    }
    __host__ __device__ inline float3 operator*(int3 a, float3 b) {
        return to_float3(a) * b;
    }
    __host__ __device__ inline float3 operator*(float3 a, int3 b) {
        return a * to_float3(b);
    }
    __host__ __device__ inline uint2 operator-(uint2 a, uint2 b) {
        return make_uint2(a.x - b.x, a.y - b.y);
    }
    __host__ __device__ inline uint2 operator-(uint2 a, unsigned int b) {
        return a - to_uint2(b);
    }
    __host__ __device__ inline uint2 operator-(unsigned int a, uint2 b) {
        return to_uint2(a) - b;
    }
    __host__ __device__ inline uint2 operator*(uint2 a, uint2 b) {
        return make_uint2(a.x * b.x, a.y * b.y);
    }
    __host__ __device__ inline uint2 operator*(uint2 a, unsigned int b) {
        return a * to_uint2(b);
    }
    __host__ __device__ inline uint2 operator*(unsigned int a, uint2 b) {
        return to_uint2(a) * b;
    }
    __host__ __device__ inline uint2 operator-(uint2 a) {
        return make_uint2(-a.x, -a.y);
    }
    __host__ __device__ inline uint3 operator+(uint3 a, uint3 b) {
        return make_uint3(a.x + b.x, a.y + b.y, a.z + b.z);
    }
    __host__ __device__ inline uint3 operator+(unsigned int a, uint3 b) {
        return to_uint3(a) + b;
    }
    __host__ __device__ inline uint3 operator-(uint3 a, uint3 b) {
        return make_uint3(a.x - b.x, a.y - b.y, a.z - b.z);
    }
    __host__ __device__ inline uint3 operator-(uint3 a, unsigned int b) {
        return a - to_uint3(b);
    }
    __host__ __device__ inline uint3 operator-(unsigned int a, uint3 b) {
        return to_uint3(a) - b;
    }
    __host__ __device__ inline uint3 operator*(uint3 a, uint3 b) {
        return make_uint3(a.x * b.x, a.y * b.y, a.z * b.z);
    }
    __host__ __device__ inline uint3 operator*(uint3 a, unsigned int b) {
        return a * to_uint3(b);
    }
    __host__ __device__ inline uint3 operator*(unsigned int a, uint3 b) {
        return to_uint3(a) * b;
    }
    __host__ __device__ inline uint3 operator/(uint3 a, uint3 b) {
        return make_uint3(a.x / b.x, a.y / b.y, a.z / b.z);
    }
    __host__ __device__ inline uint3 operator/(uint3 a, unsigned int b) {
        return a / to_uint3(b);
    }
    __host__ __device__ inline uint3 operator&(uint3 a, uint3 b) {
        return make_uint3(a.x & b.x, a.y & b.y, a.z & b.z);
    }
    __host__ __device__ inline uint3 operator>>(uint3 a, uint3 b) {
        return make_uint3(a.x >> b.x, a.y >> b.y, a.z >> b.z);
    }
    __host__ __device__ inline uint3 operator>>(uint3 a, unsigned int b) {
        return a >> to_uint3(b);
    }
    __host__ __device__ inline uint3 operator-(uint3 a) {
        return make_uint3(-a.x, -a.y, -a.z);
    }
    __host__ __device__ inline uint3 xyz(uint3 a) {
        return make_uint3(a.x, a.y, a.z);
    }
    __host__ __device__ inline uint4 operator+(uint4 a, uint4 b) {
        return make_uint4(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w);
    }
    __host__ __device__ inline uint4 operator+(uint4 a, unsigned int b) {
        return a + to_uint4(b);
    }
    __host__ __device__ inline uint4 operator-(uint4 a, uint4 b) {
        return make_uint4(a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w);
    }
    __host__ __device__ inline uint4 operator-(uint4 a, unsigned int b) {
        return a - to_uint4(b);
    }
    __host__ __device__ inline uint4 operator-(unsigned int a, uint4 b) {
        return to_uint4(a) - b;
    }
    __host__ __device__ inline uint4 operator*(uint4 a, uint4 b) {
        return make_uint4(a.x * b.x, a.y * b.y, a.z * b.z, a.w * b.w);
    }
    __host__ __device__ inline uint4 operator*(uint4 a, unsigned int b) {
        return a * to_uint4(b);
    }
    __host__ __device__ inline uint4 operator*(unsigned int a, uint4 b) {
        return to_uint4(a) * b;
    }
    __host__ __device__ inline uint4& operator*=(uint4& a, uint4 b) {
        a = a * b;
        return a;
    }
    __host__ __device__ inline uint4 operator-(uint4 a) {
        return make_uint4(-a.x, -a.y, -a.z, -a.w);
    }
    __host__ __device__ inline float min(float a, float b) {
        return fminf(a, b);
    }
    __host__ __device__ inline float max(float a, float b) {
        return fmaxf(a, b);
    }
    __host__ __device__ inline int min(int a, int b) {
        return a < b ? a : b;
    }
    __host__ __device__ inline int max(int a, int b) {
        return a > b ? a : b;
    }
    __host__ __device__ inline float clamp(float a, float lo, float hi) {
        return min(max(a, lo), hi);
    }
    __host__ __device__ inline float fract(float x) {
        return x - floorf(x);
    }
    __host__ __device__ inline float mix(float a, float b, float t) {
        return a + (b - a) * t;
    }
    __host__ __device__ inline float step(float a, float b) {
        return b < a ? 0.f : 1.f;
    }
    __host__ __device__ inline float smoothstep(float a, float b, float x) {
        float t = clamp((x - a) / (b - a), 0.f, 1.f);
        return t * t * (3.f - 2.f * t);
    }
    __host__ __device__ inline float abs(float x) {
        return fabsf(x);
    }
    __host__ __device__ inline float2 min(float2 a, float2 b) {
        return make_float2(min(a.x, b.x), min(a.y, b.y));
    }
    __host__ __device__ inline float2 max(float2 a, float2 b) {
        return make_float2(max(a.x, b.x), max(a.y, b.y));
    }
    __host__ __device__ inline float2 max(float2 a, float b) {
        return max(a, to_float2(b));
    }
    __host__ __device__ inline float2 clamp(float2 a, float2 lo, float2 hi) {
        return min(max(a, lo), hi);
    }
    __host__ __device__ inline float2 floor(float2 a) {
        return make_float2(floorf(a.x), floorf(a.y));
    }
    __host__ __device__ inline float2 abs(float2 a) {
        return make_float2(abs(a.x), abs(a.y));
    }
    __host__ __device__ inline float dot(float2 a, float2 b) {
        return fmaf(a.y, b.y, a.x * b.x);
    }
    __host__ __device__ inline float length(float2 a) {
        return sqrtf(dot(a, a));
    }
    __host__ __device__ inline float2 mix(float2 a, float2 b, float t) {
        return a + (b - a) * t;
    }
    __host__ __device__ inline float2 mix(float2 a, float2 b, float2 t) {
        return a + (b - a) * t;
    }
    __host__ __device__ inline int2 greater_equal(float2 a, float2 b) {
        return make_int2(a.x >= b.x, a.y >= b.y);
    }
    __host__ __device__ inline bool any(float2 a) {
        return a.x != 0 || a.y != 0;
    }
    __host__ __device__ inline float3 min(float3 a, float3 b) {
        return make_float3(min(a.x, b.x), min(a.y, b.y), min(a.z, b.z));
    }
    __host__ __device__ inline float3 max(float3 a, float3 b) {
        return make_float3(max(a.x, b.x), max(a.y, b.y), max(a.z, b.z));
    }
    __host__ __device__ inline float3 max(float3 a, float b) {
        return max(a, to_float3(b));
    }
    __host__ __device__ inline float3 clamp(float3 a, float3 lo, float3 hi) {
        return min(max(a, lo), hi);
    }
    __host__ __device__ inline float3 floor(float3 a) {
        return make_float3(floorf(a.x), floorf(a.y), floorf(a.z));
    }
    __host__ __device__ inline float3 fract(float3 a) {
        return make_float3(fract(a.x), fract(a.y), fract(a.z));
    }
    __host__ __device__ inline float3 abs(float3 a) {
        return make_float3(abs(a.x), abs(a.y), abs(a.z));
    }
    __host__ __device__ inline float dot(float3 a, float3 b) {
        return fmaf(a.z, b.z, fmaf(a.y, b.y, a.x * b.x));
    }
    __host__ __device__ inline float length(float3 a) {
        return sqrtf(dot(a, a));
    }
    __host__ __device__ inline float3 mix(float3 a, float3 b, float t) {
        return a + (b - a) * t;
    }
    __host__ __device__ inline float3 mix(float3 a, float3 b, float3 t) {
        return a + (b - a) * t;
    }
    __host__ __device__ inline int3 greater_equal(float3 a, float3 b) {
        return make_int3(a.x >= b.x, a.y >= b.y, a.z >= b.z);
    }
    __host__ __device__ inline bool any(float3 a) {
        return a.x != 0 || a.y != 0 || a.z != 0;
    }
    __host__ __device__ inline float4 min(float4 a, float4 b) {
        return make_float4(min(a.x, b.x), min(a.y, b.y), min(a.z, b.z), min(a.w, b.w));
    }
    __host__ __device__ inline float4 max(float4 a, float4 b) {
        return make_float4(max(a.x, b.x), max(a.y, b.y), max(a.z, b.z), max(a.w, b.w));
    }
    __host__ __device__ inline float4 clamp(float4 a, float4 lo, float4 hi) {
        return min(max(a, lo), hi);
    }
    __host__ __device__ inline float4 clamp(float4 a, float lo, float hi) {
        return clamp(a, to_float4(lo), to_float4(hi));
    }
    __host__ __device__ inline float4 floor(float4 a) {
        return make_float4(floorf(a.x), floorf(a.y), floorf(a.z), floorf(a.w));
    }
    __host__ __device__ inline float4 fract(float4 a) {
        return make_float4(fract(a.x), fract(a.y), fract(a.z), fract(a.w));
    }
    __host__ __device__ inline float4 exp(float4 a) {
        return make_float4(expf(a.x), expf(a.y), expf(a.z), expf(a.w));
    }
    __host__ __device__ inline float dot(float4 a, float4 b) {
        return fmaf(a.w, b.w, fmaf(a.z, b.z, fmaf(a.y, b.y, a.x * b.x)));
    }
    __host__ __device__ inline float4 mix(float4 a, float4 b, float t) {
        return a + (b - a) * t;
    }
    __host__ __device__ inline float4 mix(float4 a, float4 b, float4 t) {
        return a + (b - a) * t;
    }
    __host__ __device__ inline int2 greater_equal(int2 a, int2 b) {
        return make_int2(a.x >= b.x, a.y >= b.y);
    }
    __host__ __device__ inline bool any(int2 a) {
        return a.x != 0 || a.y != 0;
    }
    __host__ __device__ inline int3 min(int3 a, int3 b) {
        return make_int3(min(a.x, b.x), min(a.y, b.y), min(a.z, b.z));
    }
    __host__ __device__ inline int3 max(int3 a, int3 b) {
        return make_int3(max(a.x, b.x), max(a.y, b.y), max(a.z, b.z));
    }
    __host__ __device__ inline int3 clamp(int3 a, int3 lo, int3 hi) {
        return min(max(a, lo), hi);
    }
    __host__ __device__ inline int3 equal(int3 a, int3 b) {
        return make_int3(a.x == b.x, a.y == b.y, a.z == b.z);
    }
    __host__ __device__ inline int3 greater_equal(int3 a, int3 b) {
        return make_int3(a.x >= b.x, a.y >= b.y, a.z >= b.z);
    }
    __host__ __device__ inline int3 less_equal(int3 a, int3 b) {
        return make_int3(a.x <= b.x, a.y <= b.y, a.z <= b.z);
    }
    __host__ __device__ inline int3 greater(int3 a, int3 b) {
        return make_int3(a.x > b.x, a.y > b.y, a.z > b.z);
    }
    __host__ __device__ inline int3 less(int3 a, int3 b) {
        return make_int3(a.x < b.x, a.y < b.y, a.z < b.z);
    }
    __host__ __device__ inline bool any(int3 a) {
        return a.x != 0 || a.y != 0 || a.z != 0;
    }
    __host__ __device__ inline bool all(int3 a) {
        return a.x != 0 && a.y != 0 && a.z != 0;
    }
    __host__ __device__ inline int2 greater_equal(uint2 a, uint2 b) {
        return make_int2(a.x >= b.x, a.y >= b.y);
    }
    __host__ __device__ inline bool any(uint2 a) {
        return a.x != 0 || a.y != 0;
    }
    __host__ __device__ inline int3 equal(uint3 a, uint3 b) {
        return make_int3(a.x == b.x, a.y == b.y, a.z == b.z);
    }
    __host__ __device__ inline int3 greater_equal(uint3 a, uint3 b) {
        return make_int3(a.x >= b.x, a.y >= b.y, a.z >= b.z);
    }
    __host__ __device__ inline bool any(uint3 a) {
        return a.x != 0 || a.y != 0 || a.z != 0;
    }
    __host__ __device__ inline float3 cross(float3 a, float3 b) {
        return make_float3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x);
    }
    __device__ inline unsigned int pack_half(float2 x) {
        return __half_as_ushort(__float2half_rn(x.x)) | (unsigned(__half_as_ushort(__float2half_rn(x.y))) << 16);
    }
    __device__ inline float2 unpack_half(unsigned int x) {
        return make_float2(__half2float(__ushort_as_half(x)), __half2float(__ushort_as_half(x >> 16)));
    }
    __device__ inline float4 unpack_unorm(unsigned int x) {
        return make_float4(float(x & 255), float((x >> 8) & 255), float((x >> 16) & 255), float(x >> 24)) / 255.f;
    }
    __device__ inline unsigned int extract_bits(unsigned int x, int offset, int count) {
        return (x >> offset) & ((1u << count) - 1);
    }
    __host__ __device__ inline float floor(float x) {
        return floorf(x);
    }
    __host__ __device__ inline float exp(float x) {
        return expf(x);
    }
    __host__ __device__ inline float sqrt(float x) {
        return sqrtf(x);
    }
    __host__ __device__ inline int abs(int x) {
        return x < 0 ? -x : x;
    }

    __host__ __device__ inline int4 to_int4(int x) {
        return make_int4(x, x, x, x);
    }
    __host__ __device__ inline uint4 to_uint4(int3 a, unsigned int w) {
        return make_uint4(unsigned(a.x), unsigned(a.y), unsigned(a.z), w);
    }
    __host__ __device__ inline uint4 to_uint4(unsigned int a, uint3 b) {
        return make_uint4(a, b.x, b.y, b.z);
    }
    __host__ __device__ inline float mix(float a, float b, bool t) {
        return t ? b : a;
    }
    __host__ __device__ inline float max(int a, float b) {
        return max(float(a), b);
    }
    __host__ __device__ inline float& component(float2& v, int i) {
        return reinterpret_cast<float*>(&v)[i];
    }
    __host__ __device__ inline const float& component(const float2& v, int i) {
        return reinterpret_cast<const float*>(&v)[i];
    }
    template <int A, int B>
    __host__ __device__ inline float2 swizzle(float2 v) {
        return make_float2(component(v, A), component(v, B));
    }
    template <int A, int B, int C>
    __host__ __device__ inline float3 swizzle(float2 v) {
        return make_float3(component(v, A), component(v, B), component(v, C));
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline float4 swizzle(float2 v) {
        return make_float4(component(v, A), component(v, B), component(v, C), component(v, D));
    }
    __host__ __device__ inline float2 mix(float2 a, float2 b, bool t) {
        return t ? b : a;
    }
    __host__ __device__ inline float& component(float3& v, int i) {
        return reinterpret_cast<float*>(&v)[i];
    }
    __host__ __device__ inline const float& component(const float3& v, int i) {
        return reinterpret_cast<const float*>(&v)[i];
    }
    template <int A, int B>
    __host__ __device__ inline float2 swizzle(float3 v) {
        return make_float2(component(v, A), component(v, B));
    }
    template <int A, int B, int C>
    __host__ __device__ inline float3 swizzle(float3 v) {
        return make_float3(component(v, A), component(v, B), component(v, C));
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline float4 swizzle(float3 v) {
        return make_float4(component(v, A), component(v, B), component(v, C), component(v, D));
    }
    __host__ __device__ inline float3 sin(float3 a) {
        return make_float3(sinf(a.x), sinf(a.y), sinf(a.z));
    }
    __host__ __device__ inline float3 step(float3 a, float3 b) {
        return make_float3(float(b.x >= a.x), float(b.y >= a.y), float(b.z >= a.z));
    }
    __host__ __device__ inline float3 mix(float3 a, float3 b, bool t) {
        return t ? b : a;
    }
    __host__ __device__ inline float& component(float4& v, int i) {
        return reinterpret_cast<float*>(&v)[i];
    }
    __host__ __device__ inline const float& component(const float4& v, int i) {
        return reinterpret_cast<const float*>(&v)[i];
    }
    template <int A, int B>
    __host__ __device__ inline float2 swizzle(float4 v) {
        return make_float2(component(v, A), component(v, B));
    }
    template <int A, int B, int C>
    __host__ __device__ inline float3 swizzle(float4 v) {
        return make_float3(component(v, A), component(v, B), component(v, C));
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline float4 swizzle(float4 v) {
        return make_float4(component(v, A), component(v, B), component(v, C), component(v, D));
    }
    __host__ __device__ inline float4 mix(float4 a, float4 b, bool t) {
        return t ? b : a;
    }
    __host__ __device__ inline int4 greater_equal(float4 a, float4 b) {
        return make_int4(a.x >= b.x, a.y >= b.y, a.z >= b.z, a.w >= b.w);
    }
    __host__ __device__ inline float component(float v, int) {
        return v;
    }
    template <int A, int B>
    __host__ __device__ inline float2 swizzle(float v) {
        return to_float2(v);
    }
    template <int A, int B, int C>
    __host__ __device__ inline float3 swizzle(float v) {
        return to_float3(v);
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline float4 swizzle(float v) {
        return to_float4(v);
    }
    __host__ __device__ inline int& component(int2& v, int i) {
        return reinterpret_cast<int*>(&v)[i];
    }
    __host__ __device__ inline const int& component(const int2& v, int i) {
        return reinterpret_cast<const int*>(&v)[i];
    }
    template <int A, int B>
    __host__ __device__ inline int2 swizzle(int2 v) {
        return make_int2(component(v, A), component(v, B));
    }
    template <int A, int B, int C>
    __host__ __device__ inline int3 swizzle(int2 v) {
        return make_int3(component(v, A), component(v, B), component(v, C));
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline int4 swizzle(int2 v) {
        return make_int4(component(v, A), component(v, B), component(v, C), component(v, D));
    }
    __host__ __device__ inline int& component(int3& v, int i) {
        return reinterpret_cast<int*>(&v)[i];
    }
    __host__ __device__ inline const int& component(const int3& v, int i) {
        return reinterpret_cast<const int*>(&v)[i];
    }
    template <int A, int B>
    __host__ __device__ inline int2 swizzle(int3 v) {
        return make_int2(component(v, A), component(v, B));
    }
    template <int A, int B, int C>
    __host__ __device__ inline int3 swizzle(int3 v) {
        return make_int3(component(v, A), component(v, B), component(v, C));
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline int4 swizzle(int3 v) {
        return make_int4(component(v, A), component(v, B), component(v, C), component(v, D));
    }
    __host__ __device__ inline int& component(int4& v, int i) {
        return reinterpret_cast<int*>(&v)[i];
    }
    __host__ __device__ inline const int& component(const int4& v, int i) {
        return reinterpret_cast<const int*>(&v)[i];
    }
    template <int A, int B>
    __host__ __device__ inline int2 swizzle(int4 v) {
        return make_int2(component(v, A), component(v, B));
    }
    template <int A, int B, int C>
    __host__ __device__ inline int3 swizzle(int4 v) {
        return make_int3(component(v, A), component(v, B), component(v, C));
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline int4 swizzle(int4 v) {
        return make_int4(component(v, A), component(v, B), component(v, C), component(v, D));
    }
    __host__ __device__ inline int4 to_int4(float4 a) {
        return make_int4(static_cast<int>(a.x), static_cast<int>(a.y), static_cast<int>(a.z), static_cast<int>(a.w));
    }
    __host__ __device__ inline int4 greater_equal(int4 a, int4 b) {
        return make_int4(a.x >= b.x, a.y >= b.y, a.z >= b.z, a.w >= b.w);
    }
    __host__ __device__ inline int component(int v, int) {
        return v;
    }
    template <int A, int B>
    __host__ __device__ inline int2 swizzle(int v) {
        return to_int2(v);
    }
    template <int A, int B, int C>
    __host__ __device__ inline int3 swizzle(int v) {
        return to_int3(v);
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline int4 swizzle(int v) {
        return to_int4(v);
    }
    __host__ __device__ inline unsigned int& component(uint2& v, int i) {
        return reinterpret_cast<unsigned int*>(&v)[i];
    }
    __host__ __device__ inline const unsigned int& component(const uint2& v, int i) {
        return reinterpret_cast<const unsigned int*>(&v)[i];
    }
    template <int A, int B>
    __host__ __device__ inline uint2 swizzle(uint2 v) {
        return make_uint2(component(v, A), component(v, B));
    }
    template <int A, int B, int C>
    __host__ __device__ inline uint3 swizzle(uint2 v) {
        return make_uint3(component(v, A), component(v, B), component(v, C));
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline uint4 swizzle(uint2 v) {
        return make_uint4(component(v, A), component(v, B), component(v, C), component(v, D));
    }
    __host__ __device__ inline unsigned int& component(uint3& v, int i) {
        return reinterpret_cast<unsigned int*>(&v)[i];
    }
    __host__ __device__ inline const unsigned int& component(const uint3& v, int i) {
        return reinterpret_cast<const unsigned int*>(&v)[i];
    }
    template <int A, int B>
    __host__ __device__ inline uint2 swizzle(uint3 v) {
        return make_uint2(component(v, A), component(v, B));
    }
    template <int A, int B, int C>
    __host__ __device__ inline uint3 swizzle(uint3 v) {
        return make_uint3(component(v, A), component(v, B), component(v, C));
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline uint4 swizzle(uint3 v) {
        return make_uint4(component(v, A), component(v, B), component(v, C), component(v, D));
    }
    __host__ __device__ inline unsigned int& component(uint4& v, int i) {
        return reinterpret_cast<unsigned int*>(&v)[i];
    }
    __host__ __device__ inline const unsigned int& component(const uint4& v, int i) {
        return reinterpret_cast<const unsigned int*>(&v)[i];
    }
    template <int A, int B>
    __host__ __device__ inline uint2 swizzle(uint4 v) {
        return make_uint2(component(v, A), component(v, B));
    }
    template <int A, int B, int C>
    __host__ __device__ inline uint3 swizzle(uint4 v) {
        return make_uint3(component(v, A), component(v, B), component(v, C));
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline uint4 swizzle(uint4 v) {
        return make_uint4(component(v, A), component(v, B), component(v, C), component(v, D));
    }
    __host__ __device__ inline uint4 to_uint4(int4 a) {
        return make_uint4(static_cast<unsigned int>(a.x), static_cast<unsigned int>(a.y), static_cast<unsigned int>(a.z), static_cast<unsigned int>(a.w));
    }
    __host__ __device__ inline int4 greater_equal(uint4 a, uint4 b) {
        return make_int4(a.x >= b.x, a.y >= b.y, a.z >= b.z, a.w >= b.w);
    }
    __host__ __device__ inline unsigned int component(unsigned int v, int) {
        return v;
    }
    template <int A, int B>
    __host__ __device__ inline uint2 swizzle(unsigned int v) {
        return to_uint2(v);
    }
    template <int A, int B, int C>
    __host__ __device__ inline uint3 swizzle(unsigned int v) {
        return to_uint3(v);
    }
    template <int A, int B, int C, int D>
    __host__ __device__ inline uint4 swizzle(unsigned int v) {
        return to_uint4(v);
    }
    template <int A, int B, typename T, typename U>
    __host__ __device__ inline void set_swizzle(T& target, U value) {
        component(target, A) = component(value, 0);
        component(target, B) = component(value, 1);
    }
    template <int A, int B, int C, typename T, typename U>
    __host__ __device__ inline void set_swizzle(T& target, U value) {
        component(target, A) = component(value, 0);
        component(target, B) = component(value, 1);
        component(target, C) = component(value, 2);
    }
    template <int A, int B, int C, int D, typename T, typename U>
    __host__ __device__ inline void set_swizzle(T& target, U value) {
        component(target, A) = component(value, 0);
        component(target, B) = component(value, 1);
        component(target, C) = component(value, 2);
        component(target, D) = component(value, 3);
    }
    __host__ __device__ inline float sin(float x) {
        return sinf(x);
    }
    __host__ __device__ inline float log2(float x) {
        return log2f(x);
    }
    __host__ __device__ inline float mod(float a, float b) {
        return a - b * floorf(a / b);
    }
    __host__ __device__ inline float pow(float a, float b) {
        return powf(a, b);
    }
    struct Matrix3 {
        float3 columns[3];
        Matrix3() = default;
        __host__ __device__ constexpr Matrix3(float a0, float a1, float a2, float a3, float a4, float a5, float a6, float a7, float a8)
            : columns{float3{a0, a1, a2}, float3{a3, a4, a5}, float3{a6, a7, a8}} {}
        __host__ __device__ float3& operator[](int i) {
            return columns[i];
        }
        __host__ __device__ const float3& operator[](int i) const {
            return columns[i];
        }
    };
    __host__ __device__ inline float3 operator*(Matrix3 a, float3 b) {
        return make_float3(dot(make_float3(a[1].x, a[0].x, a[2].x), make_float3(b.y, b.x, b.z)), dot(make_float3(a[1].y, a[0].y, a[2].y), make_float3(b.y, b.x, b.z)), dot(make_float3(a[1].z, a[0].z, a[2].z), make_float3(b.y, b.x, b.z)));
    }
    struct Matrix4x3 {
        float3 columns[4];
        Matrix4x3() = default;
        __host__ __device__ Matrix4x3(float3 c0, float3 c1, float3 c2, float3 c3)
            : columns{c0, c1, c2, c3} {}
        __host__ __device__ float3& operator[](int i) {
            return columns[i];
        }
        __host__ __device__ const float3& operator[](int i) const {
            return columns[i];
        }
    };
    __host__ __device__ inline float3 operator*(Matrix4x3 a, float4 b) {
        return make_float3(dot(make_float4(a[1].x, a[0].x, a[2].x, a[3].x), make_float4(b.y, b.x, b.z, b.w)), dot(make_float4(a[1].y, a[0].y, a[2].y, a[3].y), make_float4(b.y, b.x, b.z, b.w)), dot(make_float4(a[1].z, a[0].z, a[2].z, a[3].z), make_float4(b.y, b.x, b.z, b.w)));
    }
    struct Matrix3x4 {
        float4 columns[3];
        Matrix3x4() = default;
        __host__ __device__ Matrix3x4(float4 c0, float4 c1, float4 c2)
            : columns{c0, c1, c2} {}
        __host__ __device__ float4& operator[](int i) {
            return columns[i];
        }
        __host__ __device__ const float4& operator[](int i) const {
            return columns[i];
        }
    };
    __host__ __device__ inline float3 operator*(float4 a, Matrix3x4 b) {
        return make_float3(dot(a, b[0]), dot(a, b[1]), dot(a, b[2]));
    }

    __device__ __forceinline__ float native_reciprocal(float x) {
        float y;
        asm("rcp.approx.ftz.f32 %0, %1;" : "=f"(y) : "f"(x));
        return y;
    }
    __device__ __forceinline__ float native_atan2(float y, float x) {
        float ax = fabsf(x), ay = fabsf(y), pi = 0x1.921fb6p+1f;
        if (ax == 0.f && ay == 0.f) return x < 0.f ? (y < 0.f ? -pi : pi) : 0.f;
        float big = fmaxf(ax, ay), small = fminf(ax, ay);
        if (big >= 16.f) {
            big *= .0625f;
            small *= .0625f;
        }
        float r = __fdividef(small, big), s = r * r;
        float den = __fmaf_rn(s, s + 11.3353882f, 28.8424683f);
        den       = __fmaf_rn(s, den, 19.6966705f);
        float num = __fmaf_rn(s, -.823362947f, -5.67486715f);
        num       = __fmaf_rn(num, s, -6.5655551f);
        num       = __fmul_rn(__fmul_rn(num, s), r);
        float a   = __fmaf_rn(num, native_reciprocal(den), r);
        if (ay > ax) a = 0x1.921fb6p+0f - a;
        if (x < 0.f) a = pi - a;
        return y < 0.f ? -a : a;
    }

}
#endif
