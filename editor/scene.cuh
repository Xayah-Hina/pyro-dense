#ifndef PYRO_EDITOR_SCENE_CUH
#define PYRO_EDITOR_SCENE_CUH
#include <array>
namespace pyro {
    struct Solver;
}
namespace editor {
    struct SceneConfig {
        std::array<unsigned int, 3> size{192, 384, 256};
        int pressure_levels{4};
        double timestep{1.0 / 60.0};
        float voxel_size{1.f / 128.f};
        std::array<float, 3> domain_min{-.75f, -1.5f, 0.f};
    };
    void load_default_scene(pyro::Solver& solver);
}
#endif
