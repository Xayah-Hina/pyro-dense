# ============================================================================
# Project
# ============================================================================
cmake_minimum_required(VERSION 4.5)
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
# Dependencies
# ============================================================================
find_package(CUDAToolkit REQUIRED)

# ============================================================================
# Pyro
# ============================================================================
set(solver_sources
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
set_source_files_properties(${solver_sources} PROPERTIES COMPILE_OPTIONS --use_fast_math)

add_library(pyro_solver STATIC ${solver_sources})
target_include_directories(pyro_solver PUBLIC solver)
target_link_libraries(pyro_solver PUBLIC CUDA::cudart)

if (WIN32)
    target_compile_options(pyro_solver PRIVATE "$<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=/Zc:preprocessor>")
    target_compile_definitions(pyro_solver PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)

    option(PYRO_BUILD_HEADLESS "Build the Windows headless command-line application" ON)
    option(PYRO_BUILD_EDITOR "Build the Windows visualization editor" ON)

    # ============================================================================
    # Headless Scene Runtime
    # ============================================================================
    if (PYRO_BUILD_HEADLESS OR PYRO_BUILD_EDITOR)
        include("cmake/json.cmake")
        include("cmake/vulkan.cmake")
        include("cmake/slang.cmake")

        # ============================================================================
        # Compile Render Shaders
        # ============================================================================
        set(shader_source_dir "${CMAKE_CURRENT_SOURCE_DIR}/headless/render/shaders")
        set(shader_output_dir "${CMAKE_CURRENT_BINARY_DIR}/headless/render/shaders")
        set(render_shaders "")
        foreach (shader IN ITEMS
                shadow-x shadow-y shadow-z
                volume_colored volume_unlit volume_unlit_colored
                shape_inject mip_reduce mip_mix occupancy lighting
                scatter_x scatter_y scatter_z scatter_merge
                volume_depth shape_depth sky ground shapes volume tonemap fxaa color
                bloom-downsample bloom-horizontal bloom-vertical
                composite-vertex composite-fragment
        )
            set(source "${shader}")
            set(entry main)
            set(stage compute)
            if (shader MATCHES "^composite-(.+)$")
                set(source composite)
                set(stage "${CMAKE_MATCH_1}")
                set(entry "${stage}_main")
            elseif (shader MATCHES "^bloom-(.+)$")
                set(source bloom)
                set(entry "${CMAKE_MATCH_1}")
            elseif (shader MATCHES "^shadow-(.+)$")
                set(source shadow)
                set(entry "${CMAKE_MATCH_1}_main")
            endif ()
            set(shader_source "${shader_source_dir}/${source}.slang")
            set(shader_output "${shader_output_dir}/${shader}.spv")
            set(shader_depfile "${shader_output}.d")
            add_custom_command(OUTPUT "${shader_output}"
                    COMMAND "${CMAKE_COMMAND}" -E make_directory "${shader_output_dir}"
                    COMMAND Slang::Compiler "${shader_source}"
                            -target spirv -profile spirv_1_6 -entry "${entry}" -stage "${stage}"
                            -matrix-layout-column-major -fp-mode fast -O3
                            -o "${shader_output}" -depfile "${shader_depfile}"
                    DEPENDS "${shader_source}" Slang::Compiler
                    DEPFILE "${shader_depfile}"
                    DEPENDS_EXPLICIT_ONLY
                    VERBATIM
            )
            list(APPEND render_shaders "${shader_output}")
        endforeach ()
        set_source_files_properties(${render_shaders} PROPERTIES HEADER_FILE_ONLY TRUE)

        # ============================================================================
        # Build the Headless Library
        # ============================================================================
        set(CMAKE_CXX_SCAN_FOR_MODULES ON)
        set_source_files_properties(headless/runtime/volume_process.cu PROPERTIES COMPILE_OPTIONS --use_fast_math)
        set(default_project "${PROJECT_BINARY_DIR}/scenes/default_smoke.pyro")
        configure_file("${PROJECT_SOURCE_DIR}/scenes/default_smoke.pyro" "${default_project}" COPYONLY)
        set(cudart_dll "cudart64_${CUDAToolkit_VERSION_MAJOR}.dll")
        configure_file("${CUDAToolkit_BIN_DIR}/x64/${cudart_dll}" "${PROJECT_BINARY_DIR}/${cudart_dll}" COPYONLY)
        add_library(pyro_headless_core STATIC
                headless/graph/curve.cpp
                headless/graph/definitions/catalog.cpp
                headless/graph/definitions/forces.cpp
                headless/graph/definitions/particles.cpp
                headless/graph/definitions/rendering.cpp
                headless/graph/definitions/shapes.cpp
                headless/graph/definitions/signals.cpp
                headless/graph/definitions/simulation.cpp
                headless/graph/definitions/sources.cpp
                headless/graph/evaluation.cpp
                headless/graph/gradient.cpp
                headless/graph/graph.cpp
                headless/graph/math.cpp
                headless/graph/modulation.cpp
                headless/graph/scene_file.cpp
                headless/runtime/burst.cu
                headless/runtime/domain.cpp
                headless/runtime/particle_sources.cu
                headless/runtime/runtime.cu
                headless/runtime/scene_inputs.cu
                headless/runtime/shape_inputs.cu
                headless/runtime/shape_particles.cu
                headless/runtime/volume_process.cu
                headless/render/image_output.cpp
                headless/render/interop.cu
                headless/render/renderer.cpp
                headless/render/targets.cpp
                headless/session.cpp
                ${render_shaders}
        )
        target_sources(pyro_headless_core PUBLIC
                FILE_SET CXX_MODULES BASE_DIRS "${CMAKE_CURRENT_SOURCE_DIR}/headless" FILES
                headless/graph/scene_file.ixx
                headless/render/image_output.ixx
                headless/render/renderer.ixx
                headless/render/targets.ixx
                headless/session.ixx
        )
        target_include_directories(pyro_headless_core PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/headless")
        target_compile_options(pyro_headless_core PUBLIC
                "$<$<COMPILE_LANGUAGE:CXX>:/W4;/permissive-;/Zc:preprocessor>"
                "$<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=/Zc:preprocessor>"
        )
        target_compile_definitions(pyro_headless_core PRIVATE PYRO_RENDER_SHADER_DIR="${shader_output_dir}")
        target_link_libraries(pyro_headless_core PUBLIC pyro_solver vulkan PRIVATE nlohmann_json::nlohmann_json windowscodecs ole32 uuid)
    endif ()

    # ============================================================================
    # Headless Command Line
    # ============================================================================
    if (PYRO_BUILD_HEADLESS)
        add_executable(pyro_headless headless/main.cpp)
        target_compile_definitions(pyro_headless PRIVATE PYRO_DEFAULT_PROJECT="${default_project}")
        target_link_libraries(pyro_headless PRIVATE pyro_headless_core ole32)
    endif ()

    # ============================================================================
    # Interactive Editor
    # ============================================================================
    if (PYRO_BUILD_EDITOR)
        include("cmake/imgui.cmake")
        add_executable(pyro_editor WIN32
                editor/curve_editor.cpp
                editor/document.cpp
                editor/inspector.cpp
                editor/main.cpp
                editor/node_canvas.cpp
                editor/presentation.cpp
                editor/ui.cpp
                editor/window.cpp
                editor/workspace.cpp
        )
        target_sources(pyro_editor PRIVATE
                FILE_SET CXX_MODULES BASE_DIRS "${CMAKE_CURRENT_SOURCE_DIR}/editor" FILES
                editor/curve_editor.ixx
                editor/document.ixx
                editor/inspector.ixx
                editor/layout.ixx
                editor/node_canvas.ixx
                editor/presentation.ixx
                editor/ui.ixx
                editor/window.ixx
                editor/workspace.ixx
        )
        target_compile_definitions(pyro_editor PRIVATE PYRO_DEFAULT_PROJECT="${default_project}")
        target_link_libraries(pyro_editor PRIVATE pyro_headless_core imgui user32 gdi32 dwmapi ole32 uuid shell32)
    endif ()
endif ()
