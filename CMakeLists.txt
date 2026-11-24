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
include(cmake/json.cmake)

# ============================================================================
# Pyro
# ============================================================================
set(solver_sources
        pyro/solver/grid.cu
        pyro/solver/scene.cu
        pyro/solver/particles.cu
        pyro/solver/advection.cu
        pyro/solver/diffusion.cu
        pyro/solver/forces.cu
        pyro/solver/vorticles.cu
        pyro/solver/collision.cu
        pyro/solver/pressure.cu
        pyro/solver/output.cu
        pyro/solver/solver.cu
)
set_source_files_properties(${solver_sources} PROPERTIES COMPILE_OPTIONS --use_fast_math)

add_library(pyro_core STATIC
        ${solver_sources}
        pyro/node/gradient.cu
        pyro/node/curve.cu
        pyro/node/shape_particles.cu
        pyro/node/burst.cu
        pyro/node/schema.cu
        pyro/node/graph.cu
        pyro/node/modulation.cu
        pyro/node/math.cu
        pyro/node/rendering.cu
        pyro/node/runtime.cu
)
target_include_directories(pyro_core PUBLIC pyro/solver pyro/node)
target_link_libraries(pyro_core
        PUBLIC CUDA::cudart
        PRIVATE nlohmann_json::nlohmann_json
)

# ============================================================================
# Simulation Executable
# ============================================================================
set(default_project "${CMAKE_CURRENT_BINARY_DIR}/scenes/default_smoke.pyro")
configure_file(scenes/default_smoke.pyro "${default_project}" COPYONLY)

add_executable(pyro_sim pyro/main.cu)
target_link_libraries(pyro_sim PRIVATE pyro_core)
set(pyro_executables pyro_sim)

# ============================================================================
# Editor
# ============================================================================
if (PYRO_BUILD_EDITOR)
    include(cmake/vulkan.cmake)
    include(cmake/imgui.cmake)
    include(cmake/slang.cmake)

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
    add_executable(pyro_editor WIN32
            editor/main.cpp
            editor/editor.cpp
            editor/ui/project.cpp
            editor/ui/presentation.cpp
            editor/ui/ui.cpp
            editor/ui/nodes.cpp
            editor/ui/details.cpp
            editor/render/renderer.cpp
            editor/render/output.cpp
            editor/render/interop.cu
            ${render_shaders}
    )
    target_sources(pyro_editor PRIVATE
            FILE_SET CXX_MODULES
            BASE_DIRS "${CMAKE_CURRENT_SOURCE_DIR}/editor"
            FILES
            editor/editor.ixx
            editor/ui/layout.ixx
            editor/ui/project.ixx
            editor/ui/presentation.ixx
            editor/ui/ui.ixx
            editor/ui/nodes.ixx
            editor/ui/details.ixx
            editor/render/renderer.ixx
            editor/render/output.ixx
    )
    set_property(TARGET pyro_editor PROPERTY CXX_SCAN_FOR_MODULES ON)
    target_include_directories(pyro_editor PRIVATE editor/render)
    target_compile_options(pyro_editor PRIVATE
            "$<$<COMPILE_LANGUAGE:CXX>:/W4;/permissive-;/Zc:preprocessor>"
    )
    target_compile_definitions(pyro_editor PRIVATE PYRO_RENDER_SHADER_DIR="${shader_output_dir}")
    target_link_libraries(pyro_editor PRIVATE pyro_core vulkan imgui windowscodecs user32 gdi32 dwmapi ole32 uuid shell32)
    list(APPEND pyro_executables pyro_editor)
endif ()

# ============================================================================
# Shared Target Settings
# ============================================================================
foreach (target IN LISTS pyro_executables)
    target_compile_definitions(${target} PRIVATE PYRO_DEFAULT_PROJECT="${default_project}")
endforeach ()

if (WIN32)
    foreach (target IN ITEMS pyro_core ${pyro_executables})
        target_compile_options(${target} PRIVATE "$<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=/Zc:preprocessor>")
        target_compile_definitions(${target} PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)
    endforeach ()

    set(cuda_runtime_dll "${CUDAToolkit_BIN_DIR}/x64/cudart64_${CUDAToolkit_VERSION_MAJOR}.dll")
    foreach (target IN LISTS pyro_executables)
        add_custom_command(TARGET ${target} POST_BUILD
                COMMAND "${CMAKE_COMMAND}" -E copy_if_different "${cuda_runtime_dll}" "$<TARGET_FILE_DIR:${target}>"
                VERBATIM
        )
    endforeach ()
endif ()
