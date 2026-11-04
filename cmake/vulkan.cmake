include_guard(GLOBAL)

find_package(Vulkan REQUIRED)

add_library(vulkan STATIC)
target_sources(vulkan PUBLIC
    FILE_SET CXX_MODULES
    BASE_DIRS "${Vulkan_INCLUDE_DIR}"
    FILES "${Vulkan_INCLUDE_DIR}/vulkan/vulkan.cppm"
)
target_compile_features(vulkan PUBLIC cxx_std_23)
target_compile_options(vulkan PRIVATE /W4 /permissive- /Zc:preprocessor)
set_target_properties(vulkan PROPERTIES CXX_MODULE_STD ON)
target_include_directories(vulkan PUBLIC "${Vulkan_INCLUDE_DIR}")
target_compile_definitions(vulkan
    PRIVATE VULKAN_HPP_CXX_MODULE_EXPERIMENTAL_WARNING
    PUBLIC VK_USE_PLATFORM_WIN32_KHR VULKAN_HPP_NO_STRUCT_CONSTRUCTORS NOMINMAX WIN32_LEAN_AND_MEAN
)
target_link_libraries(vulkan PUBLIC Vulkan::Vulkan)
