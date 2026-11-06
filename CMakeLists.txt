# ============================================================================
# Project.
# ============================================================================
cmake_minimum_required(VERSION 4.4)
set(CMAKE_EXPERIMENTAL_CXX_IMPORT_STD f35a9ac6-8463-4d38-8eec-5d6008153e7d)
file(STRINGS "${CMAKE_CURRENT_LIST_DIR}/VERSION" PYRO_VERSION LIMIT_COUNT 1)
project(PYRO_DENSE VERSION "${PYRO_VERSION}" LANGUAGES CXX CUDA)

# ============================================================================
# Project Configuration
# ============================================================================
set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "$<IF:$<STREQUAL:$<TARGET_PROPERTY:NAME>,@cmake_cxx_std>,${CMAKE_CURRENT_BINARY_DIR}/CMakeFiles/std,${CMAKE_CURRENT_BINARY_DIR}>")

set(CMAKE_CUDA_STANDARD 20)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)
set(CMAKE_CUDA_EXTENSIONS OFF)
set(CMAKE_CUDA_ARCHITECTURES 120a-real)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
option(PYRO_BUILD_EDITOR "Build the Windows visualization editor" ${WIN32})

# ============================================================================
# Dependencies
# ============================================================================
find_package(CUDAToolkit REQUIRED)
include(cmake/json.cmake)
if (PYRO_BUILD_EDITOR)
    include(cmake/vulkan.cmake)
    include(cmake/imgui.cmake)
    include(cmake/slang.cmake)
endif ()
configure_file(scenes/default_smoke.pyro scenes/default_smoke.pyro COPYONLY)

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
target_include_directories(pyro_core PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/pyro/solver" "${CMAKE_CURRENT_SOURCE_DIR}/pyro/node")
target_link_libraries(pyro_core PUBLIC CUDA::cudart PRIVATE nlohmann_json::nlohmann_json)
if (WIN32)
    target_compile_options(pyro_core PRIVATE -Xcompiler=/Zc:preprocessor)
    target_compile_definitions(pyro_core PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)
endif ()

# ============================================================================
# Simulation executable
# ============================================================================
add_executable(pyro_sim pyro/main.cu)
target_link_libraries(pyro_sim PRIVATE pyro_core)
target_compile_definitions(pyro_sim PRIVATE PYRO_DEFAULT_PROJECT="${CMAKE_CURRENT_BINARY_DIR}/scenes/default_smoke.pyro")
if (WIN32)
    target_compile_options(pyro_sim PRIVATE -Xcompiler=/Zc:preprocessor)
    target_compile_definitions(pyro_sim PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)
    add_custom_command(TARGET pyro_sim POST_BUILD
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different "${CUDAToolkit_BIN_DIR}/x64/cudart64_13.dll" "$<TARGET_FILE_DIR:pyro_sim>"
            VERBATIM
    )
endif ()

# ============================================================================
# Editor
# ============================================================================
if (PYRO_BUILD_EDITOR)
    set(render_shaders)
    foreach (shader IN ITEMS shadow-x shadow-y shadow-z volume_colored volume_unlit volume_unlit_colored shape_inject mip_reduce mip_mix occupancy lighting scatter_x scatter_y scatter_z scatter_merge volume_depth shape_depth sky ground shapes volume tonemap fxaa color bloom-downsample bloom-horizontal bloom-vertical composite-vertex composite-fragment)
        set(source "${shader}")
        set(entry main)
        set(stage compute)
        if (shader MATCHES "^composite-(.+)$")
            set(source composite)
            set(stage "${CMAKE_MATCH_1}")
            set(entry "${stage}_main")
        endif ()
        if (shader MATCHES "^bloom-(.+)$")
            set(source bloom)
            set(entry "${CMAKE_MATCH_1}")
        endif ()
        if (shader MATCHES "^shadow-(.+)$")
            set(source shadow)
            set(entry "${CMAKE_MATCH_1}_main")
        endif ()
        set(output "${CMAKE_CURRENT_BINARY_DIR}/editor/render/shaders/${shader}.spv")
        add_custom_command(OUTPUT "${output}"
                COMMAND "${CMAKE_COMMAND}" -E make_directory "${CMAKE_CURRENT_BINARY_DIR}/editor/render/shaders"
                COMMAND "${SLANG_COMPILER}" "${CMAKE_CURRENT_SOURCE_DIR}/editor/render/shaders/${source}.slang"
                -target spirv -profile spirv_1_6 -entry "${entry}" -stage "${stage}" -matrix-layout-column-major -fp-mode fast -O3 -o "${output}"
                DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/editor/render/shaders/${source}.slang" "${CMAKE_CURRENT_SOURCE_DIR}/editor/render/shaders/math.slang" "${CMAKE_CURRENT_SOURCE_DIR}/editor/render/shaders/geometry.slang"
                VERBATIM
        )
        list(APPEND render_shaders "${output}")
    endforeach ()
    set_source_files_properties(${render_shaders} PROPERTIES HEADER_FILE_ONLY TRUE)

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
    set_target_properties(pyro_editor PROPERTIES CXX_MODULE_STD ON)
    target_include_directories(pyro_editor PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/editor/render")
    target_compile_options(pyro_editor PRIVATE
            $<$<COMPILE_LANGUAGE:CXX>:/W4>
            $<$<COMPILE_LANGUAGE:CXX>:/permissive->
            $<$<COMPILE_LANGUAGE:CXX>:/Zc:preprocessor>
            $<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=/Zc:preprocessor>
    )
    target_compile_definitions(pyro_editor PRIVATE
            PYRO_DEFAULT_PROJECT="${CMAKE_CURRENT_BINARY_DIR}/scenes/default_smoke.pyro"
            PYRO_RENDER_SHADER_DIR="${CMAKE_CURRENT_BINARY_DIR}/editor/render/shaders"
            NOMINMAX WIN32_LEAN_AND_MEAN
    )
    target_link_libraries(pyro_editor PRIVATE pyro_core vulkan imgui windowscodecs user32 gdi32 dwmapi ole32 uuid shell32)

    add_custom_command(TARGET pyro_editor POST_BUILD
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different "${CUDAToolkit_BIN_DIR}/x64/cudart64_13.dll" "$<TARGET_FILE_DIR:pyro_editor>"
            VERBATIM
    )
endif ()
