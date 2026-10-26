# ============================================================================
# Project.
# ============================================================================
cmake_minimum_required(VERSION 4.4)
set(CMAKE_EXPERIMENTAL_CXX_IMPORT_STD f35a9ac6-8463-4d38-8eec-5d6008153e7d)
file(STRINGS "${CMAKE_CURRENT_LIST_DIR}/VERSION" PYRO_VERSION LIMIT_COUNT 1)
project(PYRO_DENSE VERSION "${PYRO_VERSION}" LANGUAGES CUDA)

# ============================================================================
# Project Configuration
# ============================================================================
set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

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
if(WIN32)
    include(cmake/cxx.cmake)
    include(cmake/vulkan.cmake)
    include(cmake/imgui.cmake)
    include(cmake/slang.cmake)
endif()

# ============================================================================
# Solver
# ============================================================================
add_library(pyro_dense_solver STATIC
    solver/grid.cu
    solver/scene.cu
    solver/advection.cu
    solver/forces.cu
    solver/collision.cu
    solver/pressure.cu
    solver/output.cu
    solver/solver.cu
)
target_include_directories(pyro_dense_solver PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/solver")
target_link_libraries(pyro_dense_solver PUBLIC CUDA::cudart)
target_compile_options(pyro_dense_solver PRIVATE --use_fast_math)

if(WIN32)
    target_compile_options(pyro_dense_solver PRIVATE -Xcompiler=/Zc:preprocessor)
    target_compile_definitions(pyro_dense_solver PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)
endif()

# ============================================================================
# Editor
# ============================================================================
if(WIN32)
    set(editor_shaders)
    foreach(shader IN ITEMS lighting volume composite-vertex composite-fragment)
        set(source "${shader}")
        set(entry main)
        set(stage compute)
        if(shader MATCHES "^composite-(.+)$")
            set(source composite)
            set(stage "${CMAKE_MATCH_1}")
            set(entry "${stage}_main")
        endif()
        set(output "${CMAKE_CURRENT_BINARY_DIR}/editor/shaders/${shader}.spv")
        add_custom_command(OUTPUT "${output}"
            COMMAND "${CMAKE_COMMAND}" -E make_directory "${CMAKE_CURRENT_BINARY_DIR}/editor/shaders"
            COMMAND "${SLANG_COMPILER}" "${CMAKE_CURRENT_SOURCE_DIR}/editor/shaders/${source}.slang"
                -target spirv -profile spirv_1_6 -entry "${entry}" -stage "${stage}" -O3 -o "${output}"
            DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/editor/shaders/${source}.slang" "${CMAKE_CURRENT_SOURCE_DIR}/editor/shaders/view.slang"
            VERBATIM
        )
        list(APPEND editor_shaders "${output}")
    endforeach()
    add_custom_target(pyro_dense_editor_shaders DEPENDS ${editor_shaders})

    add_executable(pyro_dense_editor WIN32
        editor/main.cpp
        editor/editor.cpp
        editor/renderer.cpp
        editor/ui.cpp
        editor/scene.cu
        editor/simulation.cu
    )
    target_sources(pyro_dense_editor PRIVATE
        FILE_SET CXX_MODULES
        BASE_DIRS "${CMAKE_CURRENT_SOURCE_DIR}/editor"
        FILES editor/editor.ixx editor/renderer.ixx editor/ui.ixx
    )
    set_target_properties(pyro_dense_editor PROPERTIES CXX_MODULE_STD ON)
    target_compile_options(pyro_dense_editor PRIVATE
        $<$<COMPILE_LANGUAGE:CXX>:/W4>
        $<$<COMPILE_LANGUAGE:CXX>:/permissive->
        $<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=/Zc:preprocessor>
    )
    target_compile_definitions(pyro_dense_editor PRIVATE PYRO_EDITOR_SHADER_DIR="${CMAKE_CURRENT_BINARY_DIR}/editor/shaders" NOMINMAX WIN32_LEAN_AND_MEAN)
    target_link_libraries(pyro_dense_editor PRIVATE pyro_vulkan pyro_imgui pyro_dense_solver user32 gdi32 dwmapi)
    add_dependencies(pyro_dense_editor pyro_dense_editor_shaders)
    add_custom_command(TARGET pyro_dense_editor POST_BUILD
        COMMAND "${CMAKE_COMMAND}" -E copy_if_different "${CUDAToolkit_BIN_DIR}/x64/cudart64_13.dll" "$<TARGET_FILE_DIR:pyro_dense_editor>"
        VERBATIM
    )
endif()
