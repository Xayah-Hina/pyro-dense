/*
 * Last Review: 2026-11-07
 * Last Update: 2026-11-28
 */

#ifndef PYRO_SIMULATION_VOLUME_PROCESS_CUH
#define PYRO_SIMULATION_VOLUME_PROCESS_CUH
#include <scene/scene.hpp>
#include <solver.cuh>

namespace runtime {
    struct VolumeProcess {
        scene::VolumeOutput::Filter filter{};
        float gain{1.f}, cutoff{}, maximum{1.f}, border_width{}, mask_feather{};
        std::vector<pyro::DistanceOp> masks;
        ::cuda::buffer<pyro::DistanceOp, ::cuda::mr::device_accessible> mask_storage;
        std::uint64_t version{};
        bool dirty{true};

        explicit VolumeProcess(pyro::Solver& solver);
        void process(pyro::Solver& solver);
    };
}
#endif
