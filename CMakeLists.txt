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
option(PYRO_BUILD_EDITOR "Build the Windows visualization editor" "${WIN32}")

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
endif ()

# ============================================================================
# Editor
# ============================================================================
if (WIN32 AND PYRO_BUILD_EDITOR)
    include("cmake/json.cmake")
    include("cmake/vulkan.cmake")
    include("cmake/imgui.cmake")
    include("cmake/slang.cmake")

    # ============================================================================
    # Compile Render Shaders
    # ============================================================================
    set(shader_source_dir "${CMAKE_CURRENT_SOURCE_DIR}/editor/render/shaders")
    set(shader_output_dir "${CMAKE_CURRENT_BINARY_DIR}/editor/render/shaders")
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
    # Configure the Editor Target
    # ============================================================================
    set_source_files_properties(editor/runtime/volume_process.cu PROPERTIES COMPILE_OPTIONS --use_fast_math)
    set(default_project "${PROJECT_BINARY_DIR}/scenes/default_smoke.pyro")
    configure_file("${PROJECT_SOURCE_DIR}/scenes/default_smoke.pyro" "${default_project}" COPYONLY)

    add_executable(pyro_editor WIN32
            editor/graph/curve.cpp
            editor/graph/definitions/catalog.cpp
            editor/graph/definitions/forces.cpp
            editor/graph/definitions/particles.cpp
            editor/graph/definitions/rendering.cpp
            editor/graph/definitions/shapes.cpp
            editor/graph/definitions/signals.cpp
            editor/graph/definitions/simulation.cpp
            editor/graph/definitions/sources.cpp
            editor/graph/evaluation.cpp
            editor/graph/gradient.cpp
            editor/graph/graph.cpp
            editor/graph/modulation.cpp
            editor/graph/scene_file.cpp
            editor/graph/math.cpp
            editor/main.cpp
            editor/render/image_output.cpp
            editor/render/interop.cu
            editor/render/renderer.cpp
            editor/render/targets.cpp
            editor/headless.cpp
            editor/runtime/burst.cu
            editor/runtime/domain.cpp
            editor/runtime/particle_sources.cu
            editor/runtime/runtime.cu
            editor/runtime/scene_inputs.cu
            editor/runtime/shape_inputs.cu
            editor/runtime/shape_particles.cu
            editor/runtime/volume_process.cu
            editor/ui/curve_editor.cpp
            editor/ui/document.cpp
            editor/ui/inspector.cpp
            editor/ui/node_canvas.cpp
            editor/ui/presentation.cpp
            editor/ui/ui.cpp
            editor/ui/window.cpp
            editor/ui/workspace.cpp
            ${render_shaders}
    )
    target_sources(pyro_editor PRIVATE
            FILE_SET CXX_MODULES BASE_DIRS "${CMAKE_CURRENT_SOURCE_DIR}/editor" FILES
            editor/graph/scene_file.ixx
            editor/render/image_output.ixx
            editor/render/renderer.ixx
            editor/render/targets.ixx
            editor/headless.ixx
            editor/ui/curve_editor.ixx
            editor/ui/document.ixx
            editor/ui/inspector.ixx
            editor/ui/layout.ixx
            editor/ui/node_canvas.ixx
            editor/ui/presentation.ixx
            editor/ui/ui.ixx
            editor/ui/window.ixx
            editor/ui/workspace.ixx
    )
    set_property(TARGET pyro_editor PROPERTY CXX_SCAN_FOR_MODULES ON)
    set_property(TARGET pyro_editor PROPERTY RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}")
    target_include_directories(pyro_editor PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/editor")
    target_compile_options(pyro_editor PRIVATE
            "$<$<COMPILE_LANGUAGE:CXX>:/W4;/permissive-;/Zc:preprocessor>"
            "$<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=/Zc:preprocessor>"
    )
    target_compile_definitions(pyro_editor PRIVATE PYRO_RENDER_SHADER_DIR="${shader_output_dir}" PYRO_DEFAULT_PROJECT="${default_project}" NOMINMAX WIN32_LEAN_AND_MEAN)
    target_link_libraries(pyro_editor PRIVATE pyro_solver nlohmann_json::nlohmann_json vulkan imgui windowscodecs user32 gdi32 dwmapi ole32 uuid shell32)
    add_custom_command(TARGET pyro_editor POST_BUILD
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different "${CUDAToolkit_BIN_DIR}/x64/cudart64_${CUDAToolkit_VERSION_MAJOR}.dll" "$<TARGET_FILE_DIR:pyro_editor>"
            VERBATIM
    )
endif ()
