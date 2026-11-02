#ifndef PYRO_SHAPE_PARTICLES_CUH
#define PYRO_SHAPE_PARTICLES_CUH
#include "scene.cuh"
namespace pyro {
    void sample_shape_particles(Scene& scene, Field<Format::half4> velocity, ::cuda::std::span<ShapeParticleFeedback> feedback, float time, ::cuda::stream_ref stream);
}
#endif
