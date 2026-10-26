find_package(Vulkan 1.4.357 REQUIRED)

add_library(pyro_vulkan STATIC)
target_sources(pyro_vulkan PUBLIC
    FILE_SET CXX_MODULES
    BASE_DIRS "${Vulkan_INCLUDE_DIR}"
    FILES "${Vulkan_INCLUDE_DIR}/vulkan/vulkan.cppm"
)
target_compile_features(pyro_vulkan PUBLIC cxx_std_23)
set_target_properties(pyro_vulkan PROPERTIES CXX_MODULE_STD ON)
target_include_directories(pyro_vulkan PUBLIC "${Vulkan_INCLUDE_DIR}")
target_compile_definitions(pyro_vulkan PUBLIC VK_USE_PLATFORM_WIN32_KHR VULKAN_HPP_NO_STRUCT_CONSTRUCTORS NOMINMAX WIN32_LEAN_AND_MEAN)
target_link_libraries(pyro_vulkan PUBLIC Vulkan::Vulkan)
