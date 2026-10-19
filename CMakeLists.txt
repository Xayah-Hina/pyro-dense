# ============================================================================
# Project.
# ============================================================================
cmake_minimum_required(VERSION 4.4)
file(STRINGS "${CMAKE_CURRENT_LIST_DIR}/VERSION" PYRO_VERSION LIMIT_COUNT 1)
project(PYRO_DENSE VERSION "${PYRO_VERSION}" LANGUAGES CUDA)

# ============================================================================
# Project Configuration
# ============================================================================
set(CMAKE_CUDA_STANDARD 20)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)
set(CMAKE_CUDA_EXTENSIONS OFF)
set(CMAKE_CUDA_RUNTIME_LIBRARY Shared)
set(CMAKE_CUDA_ARCHITECTURES 120a-real)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# ============================================================================
# Dependencies
# ============================================================================
find_package(CUDAToolkit 13.4 REQUIRED)

# ============================================================================
# Executable
# ============================================================================
add_executable(pyro_dense
    main.cu
    solver/grid.cu
    solver/scene.cu
    solver/advection.cu
    solver/forces.cu
    solver/collision.cu
    solver/pressure.cu
    solver/output.cu
    solver/solver.cu
)
target_link_libraries(pyro_dense PRIVATE CUDA::cudart)
target_compile_options(pyro_dense PRIVATE --use_fast_math)
if(WIN32)
    target_compile_options(pyro_dense PRIVATE -Xcompiler=/Zc:preprocessor)
    target_compile_definitions(pyro_dense PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)
    add_custom_command(TARGET pyro_dense POST_BUILD
        COMMAND "${CMAKE_COMMAND}" -E copy_if_different "${CUDAToolkit_BIN_DIR}/x64/cudart64_13.dll" "$<TARGET_FILE_DIR:pyro_dense>"
        VERBATIM
    )
endif()
