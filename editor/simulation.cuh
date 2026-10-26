#ifndef PYRO_EDITOR_SIMULATION_CUH
#define PYRO_EDITOR_SIMULATION_CUH
#include "scene.cuh"
#include <array>
#include <cstdint>
namespace editor {
    struct SharedVolume {
        void* memory[2]{};
        std::uint64_t allocation_bytes[2]{};
        void* ready{};
        void* consumed{};
    };
    struct SimulationInfo {
        int frame{};
        double time{};
        double timestep{};
        std::uint64_t version{};
        unsigned int slot{};
        double gpu_ms{-1};
    };
    std::array<unsigned char, 16> initialize_simulation(const SceneConfig& config);
    void connect_simulation(const SharedVolume& volume);
    SimulationInfo advance_simulation(unsigned int steps, const std::array<std::uint64_t, 2>& last_use);
    SimulationInfo collect_simulation();
    void release_simulation();
}
#endif
