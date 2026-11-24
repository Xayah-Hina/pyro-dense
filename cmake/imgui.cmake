include_guard(GLOBAL)

include(FetchContent)
FetchContent_Declare(imgui
    URL https://github.com/ocornut/imgui/archive/d88f238d1d363ef387382b2e29ad12cf96f826ac.zip
    URL_HASH SHA256=6890505c0c842f44354bd23713c762a72dc5a071f0ad11b46d00af374e94afd1
)
FetchContent_MakeAvailable(imgui)

add_library(imgui STATIC
    "${imgui_SOURCE_DIR}/imgui.cpp"
    "${imgui_SOURCE_DIR}/imgui_draw.cpp"
    "${imgui_SOURCE_DIR}/imgui_tables.cpp"
    "${imgui_SOURCE_DIR}/imgui_widgets.cpp"
    "${imgui_SOURCE_DIR}/misc/cpp/imgui_stdlib.cpp"
    "${imgui_SOURCE_DIR}/backends/imgui_impl_win32.cpp"
    "${imgui_SOURCE_DIR}/backends/imgui_impl_vulkan.cpp"
)
set_property(TARGET imgui PROPERTY CXX_SCAN_FOR_MODULES OFF)
target_include_directories(imgui SYSTEM PUBLIC "${imgui_SOURCE_DIR}" "${imgui_SOURCE_DIR}/backends")
target_compile_definitions(imgui PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)
target_link_libraries(imgui PRIVATE Vulkan::Vulkan dwmapi)
