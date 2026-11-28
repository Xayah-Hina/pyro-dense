# ============================================================================
# Project
# ============================================================================
cmake_minimum_required(VERSION 4.5)
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS VERSION)
file(STRINGS "${CMAKE_CURRENT_LIST_DIR}/VERSION" pyro_version LIMIT_COUNT 1)
project(PYRO_DENSE VERSION "${pyro_version}" LANGUAGES CXX CUDA)

# ============================================================================
# Project Configuration
# ============================================================================
set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(CMAKE_CUDA_STANDARD 20)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)
set(CMAKE_CUDA_EXTENSIONS OFF)
set(CMAKE_CUDA_ARCHITECTURES 120a-real)
set(CMAKE_CUDA_RUNTIME_LIBRARY Shared)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# ============================================================================
# CUDA Solver
# ============================================================================
find_package(CUDAToolkit REQUIRED)
add_library(pyro_solver STATIC)
target_sources(pyro_solver PRIVATE
        solver/grid.cu
        solver/scene.cu
        solver/particles.cu
        solver/advection.cu
        solver/diffusion.cu
        solver/forces.cu
        solver/vorticles.cu
        solver/collision.cu
        solver/pressure.cu
        solver/solver.cu
)
target_compile_options(pyro_solver PRIVATE --use_fast_math)
target_include_directories(pyro_solver PUBLIC solver)
target_link_libraries(pyro_solver PUBLIC CUDA::cudart)

if (WIN32)
    target_compile_options(pyro_solver PUBLIC
            "$<$<COMPILE_LANGUAGE:CXX>:/Zc:preprocessor>"
            "$<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=/Zc:preprocessor>"
    )
    target_compile_definitions(pyro_solver PUBLIC NOMINMAX WIN32_LEAN_AND_MEAN)
    configure_file("${CUDAToolkit_BIN_DIR}/x64/cudart64_${CUDAToolkit_VERSION_MAJOR}.dll" "${PROJECT_BINARY_DIR}" COPYONLY)

    # ============================================================================
    # Windows Application Dependencies
    # ============================================================================
    include("cmake/onetbb.cmake")
    include("cmake/openusd.cmake")
    include("cmake/vulkan.cmake")
    include("cmake/slang.cmake")

    # ============================================================================
    # Headless Command Line
    # ============================================================================
    add_executable(pyro_headless)
    target_sources(pyro_headless
        PRIVATE
            app/headless/main.cpp
            app/headless/commands.cpp
            app/headless/image_writer.cpp
        PRIVATE FILE_SET CXX_MODULES BASE_DIRS app FILES
            app/headless/commands.ixx
            app/headless/image_writer.ixx
    )
    target_link_libraries(pyro_headless PRIVATE windowscodecs ole32 uuid)

    # ============================================================================
    # Interactive Editor
    # ============================================================================
    add_executable(pyro_editor WIN32)
    target_sources(pyro_editor
        PRIVATE
            app/editor/editor.cpp
            app/editor/window.cpp
            app/editor/presentation.cpp
        PRIVATE FILE_SET CXX_MODULES BASE_DIRS app FILES
            app/editor/window.ixx
            app/editor/presentation.ixx
    )
    target_link_libraries(pyro_editor PRIVATE user32 shell32 dwmapi)

    # ============================================================================
    # Shared Application Sources
    # ============================================================================
    set_source_files_properties(app/simulation/volume_process.cu PROPERTIES COMPILE_OPTIONS --use_fast_math)
    set_property(SOURCE app/headless/main.cpp app/editor/editor.cpp PROPERTY COMPILE_DEFINITIONS
            PYRO_DEFAULT_SCENE="${PROJECT_SOURCE_DIR}/scenes/smoke_plume.usda"
    )
    set_property(SOURCE app/render/device.cpp PROPERTY COMPILE_DEFINITIONS
            PYRO_VERSION_MAJOR=${PROJECT_VERSION_MAJOR}
            PYRO_VERSION_MINOR=${PROJECT_VERSION_MINOR}
            PYRO_VERSION_PATCH=${PROJECT_VERSION_PATCH}
    )

    foreach (target IN ITEMS pyro_headless pyro_editor)
        target_sources(${target}
            PRIVATE
                app/scene/document.cpp
                app/scene/stage_reader.cpp
                app/simulation/mesh_volume.cu
                app/simulation/simulation.cu
                app/simulation/volume_process.cu
                app/render/device.cpp
                app/render/interop.cu
                app/render/shared_volume.cpp
                app/render/renderer.cpp
                app/render/volume_view.cpp
            PRIVATE FILE_SET CXX_MODULES FILES
                app/scene/document.ixx
                app/scene/stage_reader.ixx
                app/simulation/playback.ixx
                app/render/device.ixx
                app/render/renderer.ixx
                app/render/volume_view.ixx
        )
        target_include_directories(${target} PRIVATE app)
        target_link_libraries(${target} PRIVATE pyro_solver OpenUSD::Core vulkan)
        target_compile_options(${target} PRIVATE "$<$<COMPILE_LANGUAGE:CXX>:/W4;/permissive->")

        # ============================================================================
        # Compile Render Shaders
        # ============================================================================
        set(shader_dir "${PROJECT_BINARY_DIR}/app/${target}/shaders")
        target_compile_definitions(${target} PRIVATE PYRO_RENDER_SHADER_DIR="${shader_dir}")
        foreach (shader IN ITEMS
                volume_colored volume_unlit volume_unlit_colored
                shape_inject mip_reduce mip_mix occupancy lighting scatter_merge
                volume_depth shape_depth sky ground shapes volume tonemap fxaa color
        )
            compile_slang_shader(${target} "${shader_dir}" ${shader} main compute ${shader})
        endforeach ()
        foreach (axis IN ITEMS x y z)
            compile_slang_shader(${target} "${shader_dir}" shadow ${axis}_main compute shadow-${axis})
            compile_slang_shader(${target} "${shader_dir}" scatter ${axis}_main compute scatter-${axis})
        endforeach ()
        foreach (pass IN ITEMS downsample horizontal vertical)
            compile_slang_shader(${target} "${shader_dir}" bloom ${pass} compute bloom-${pass})
        endforeach ()
        foreach (stage IN ITEMS vertex fragment)
            compile_slang_shader(${target} "${shader_dir}" composite ${stage}_main ${stage} composite-${stage})
        endforeach ()
    endforeach ()
endif ()
