cmake_minimum_required(VERSION 3.18)
project(vk_layer_surface_format LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_library(VkLayer_surface_format SHARED
    layer/surface_format_layer.cpp)

# Vulkan headers (incl. vulkan/vk_layer.h) ship in the Android NDK sysroot,
# so no extra include paths are needed for an NDK build. For a host build,
# point CMAKE_PREFIX_PATH at a Vulkan-Headers install.
find_path(VULKAN_LAYER_HEADER vulkan/vk_layer.h)
if(VULKAN_LAYER_HEADER)
    target_include_directories(VkLayer_surface_format PRIVATE ${VULKAN_LAYER_HEADER})
endif()

target_compile_options(VkLayer_surface_format PRIVATE
    -Wall -Wextra -fvisibility=hidden -O2)

if(ANDROID)
    target_link_libraries(VkLayer_surface_format PRIVATE log)
endif()

# Drop the "lib" prefix? No — the loader resolves the exact library_path from
# the manifest ("./libVkLayer_surface_format.so"), so keep the default name.
