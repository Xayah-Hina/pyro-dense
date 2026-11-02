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
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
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
include(cmake/json.cmake)
include(cmake/fbxsdk.cmake)
include(cmake/alembic.cmake)

# ============================================================================
# Solver
# ============================================================================
add_library(pyro_dense_solver STATIC
    solver/grid.cu
    solver/scene.cu
    solver/geometry.cu
    solver/particles.cu
    solver/shape_particles.cu
    solver/advection.cu
    solver/diffusion.cu
    solver/forces.cu
    solver/vorticles.cu
    solver/collision.cu
    solver/pressure.cu
    solver/output.cu
    solver/loop.cu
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
# Nodes
# ============================================================================
add_library(pyro_dense_node STATIC
    node/asset.cu
    node/gradient.cu
    node/curve.cu
    node/particles.cu
    node/shape_particles.cu
    node/burst.cu
    node/schema.cu
    node/graph.cu
    node/modulation.cu
    node/math.cu
    node/transform.cu
    node/project.cu
    node/playback.cu
    node/runtime.cu
)
target_include_directories(pyro_dense_node PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/node")
target_link_libraries(pyro_dense_node PUBLIC pyro_dense_solver PRIVATE nlohmann_json::nlohmann_json FBXSDK::FBXSDK Alembic::Alembic)
if(WIN32)
    target_compile_options(pyro_dense_node PRIVATE -Xcompiler=/Zc:preprocessor)
    target_compile_definitions(pyro_dense_node PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)
endif()

# ============================================================================
# Rendering and Editor
# ============================================================================
add_executable(pyro_dense_simulate headless/simulate.cu)
target_link_libraries(pyro_dense_simulate PRIVATE pyro_dense_node)
target_compile_definitions(pyro_dense_simulate PRIVATE PYRO_DEFAULT_PROJECT="${CMAKE_CURRENT_SOURCE_DIR}/scenes/default_flame.pyro")
if(WIN32)
    target_compile_options(pyro_dense_simulate PRIVATE -Xcompiler=/Zc:preprocessor)
    target_compile_definitions(pyro_dense_simulate PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)
    add_custom_command(TARGET pyro_dense_simulate POST_BUILD
        COMMAND "${CMAKE_COMMAND}" -E copy_if_different "${CUDAToolkit_BIN_DIR}/x64/cudart64_13.dll" "$<TARGET_FILE_DIR:pyro_dense_simulate>"
        COMMAND "${CMAKE_COMMAND}" -E copy_if_different "$<TARGET_FILE:Alembic::Alembic>" "${ALEMBIC_ROOT}/bin/Imath_sidefx.dll" "${ALEMBIC_ROOT}/bin/zlib1.dll" "$<TARGET_FILE_DIR:pyro_dense_simulate>"
        COMMAND "${CMAKE_COMMAND}" -E copy_if_different "$<TARGET_FILE:FBXSDK::FBXSDK>" "$<TARGET_FILE_DIR:pyro_dense_simulate>"
        VERBATIM
    )
endif()
if(WIN32)
    configure_file(scenes/default_flame.pyro scenes/default_flame.pyro COPYONLY)

    set(render_shaders)
    foreach(shader IN ITEMS lighting volume composite-vertex composite-fragment)
        set(source "${shader}")
        set(entry main)
        set(stage compute)
        if(shader MATCHES "^composite-(.+)$")
            set(source composite)
            set(stage "${CMAKE_MATCH_1}")
            set(entry "${stage}_main")
        endif()
        set(output "${CMAKE_CURRENT_BINARY_DIR}/render/shaders/${shader}.spv")
        add_custom_command(OUTPUT "${output}"
            COMMAND "${CMAKE_COMMAND}" -E make_directory "${CMAKE_CURRENT_BINARY_DIR}/render/shaders"
            COMMAND "${SLANG_COMPILER}" "${CMAKE_CURRENT_SOURCE_DIR}/render/shaders/${source}.slang"
                -target spirv -profile spirv_1_6 -entry "${entry}" -stage "${stage}" -O3 -o "${output}"
            DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/render/shaders/${source}.slang" "${CMAKE_CURRENT_SOURCE_DIR}/render/shaders/view.slang"
            VERBATIM
        )
        list(APPEND render_shaders "${output}")
    endforeach()
    add_custom_target(pyro_dense_render_shaders DEPENDS ${render_shaders})

    add_library(pyro_dense_renderer STATIC
        render/renderer.cpp
        render/output.cpp
        render/interop.cu
    )
    target_sources(pyro_dense_renderer PUBLIC
        FILE_SET CXX_MODULES
        BASE_DIRS "${CMAKE_CURRENT_SOURCE_DIR}/render"
        FILES render/renderer.ixx render/output.ixx
    )
    set_target_properties(pyro_dense_renderer PROPERTIES CXX_MODULE_STD ON)
    target_include_directories(pyro_dense_renderer PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/render")
    target_link_libraries(pyro_dense_renderer PUBLIC vulkan pyro_dense_node PRIVATE windowscodecs ole32)
    target_compile_options(pyro_dense_renderer PRIVATE
        $<$<COMPILE_LANGUAGE:CXX>:/W4>
        $<$<COMPILE_LANGUAGE:CXX>:/permissive->
        $<$<COMPILE_LANGUAGE:CXX>:/Zc:preprocessor>
        $<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=/Zc:preprocessor>
    )
    target_compile_definitions(pyro_dense_renderer PRIVATE
        PYRO_RENDER_SHADER_DIR="${CMAKE_CURRENT_BINARY_DIR}/render/shaders"
        NOMINMAX WIN32_LEAN_AND_MEAN
    )
    add_dependencies(pyro_dense_renderer pyro_dense_render_shaders)

    add_executable(pyro_dense_editor WIN32
        editor/main.cpp
        editor/editor.cpp
        editor/viewport.cpp
        editor/ui.cpp
        editor/nodes.cpp
        editor/details.cpp
        editor/curve.cpp
    )
    target_sources(pyro_dense_editor PRIVATE
        FILE_SET CXX_MODULES
        BASE_DIRS "${CMAKE_CURRENT_SOURCE_DIR}/editor"
        FILES editor/editor.ixx editor/viewport.ixx editor/ui.ixx editor/nodes.ixx editor/details.ixx editor/curve.ixx
    )
    set_target_properties(pyro_dense_editor PROPERTIES CXX_MODULE_STD ON)
    target_compile_options(pyro_dense_editor PRIVATE /W4 /permissive- /Zc:preprocessor)
    target_compile_definitions(pyro_dense_editor PRIVATE
        PYRO_EDITOR_DEFAULT_PROJECT="${CMAKE_CURRENT_BINARY_DIR}/scenes/default_flame.pyro"
        NOMINMAX WIN32_LEAN_AND_MEAN
    )
    target_link_libraries(pyro_dense_editor PRIVATE pyro_dense_renderer imgui user32 gdi32 dwmapi ole32 uuid)

    add_executable(pyro_dense_render headless/main.cpp)
    set_target_properties(pyro_dense_render PROPERTIES CXX_MODULE_STD ON)
    target_compile_options(pyro_dense_render PRIVATE /W4 /permissive- /Zc:preprocessor)
    target_compile_definitions(pyro_dense_render PRIVATE
        PYRO_DEFAULT_PROJECT="${CMAKE_CURRENT_BINARY_DIR}/scenes/default_flame.pyro"
        NOMINMAX WIN32_LEAN_AND_MEAN
    )
    target_link_libraries(pyro_dense_render PRIVATE pyro_dense_renderer ole32)

    foreach(target IN ITEMS pyro_dense_editor pyro_dense_render)
        add_custom_command(TARGET ${target} POST_BUILD
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different "${CUDAToolkit_BIN_DIR}/x64/cudart64_13.dll" "$<TARGET_FILE_DIR:${target}>"
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different "$<TARGET_FILE:Alembic::Alembic>" "${ALEMBIC_ROOT}/bin/Imath_sidefx.dll" "${ALEMBIC_ROOT}/bin/zlib1.dll" "$<TARGET_FILE_DIR:${target}>"
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different "$<TARGET_FILE:FBXSDK::FBXSDK>" "$<TARGET_FILE_DIR:${target}>"
            VERBATIM
        )
    endforeach()
endif()
