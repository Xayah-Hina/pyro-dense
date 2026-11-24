include_guard(GLOBAL)

find_package(Vulkan 1.4 REQUIRED)

add_library(vulkan STATIC)
target_sources(vulkan PUBLIC
    FILE_SET CXX_MODULES
    BASE_DIRS "${Vulkan_INCLUDE_DIRS}"
    FILES "${Vulkan_INCLUDE_DIRS}/vulkan/vulkan.cppm"
)
set_property(TARGET vulkan PROPERTY CXX_SCAN_FOR_MODULES ON)
target_compile_options(vulkan PRIVATE /W4 /permissive- /Zc:preprocessor)
target_compile_definitions(vulkan
    PRIVATE VULKAN_HPP_CXX_MODULE_EXPERIMENTAL_WARNING
    PUBLIC VK_USE_PLATFORM_WIN32_KHR VULKAN_HPP_NO_STRUCT_CONSTRUCTORS NOMINMAX WIN32_LEAN_AND_MEAN
)
target_link_libraries(vulkan PUBLIC Vulkan::Vulkan)
