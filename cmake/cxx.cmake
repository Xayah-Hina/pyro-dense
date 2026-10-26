include_guard(GLOBAL)

enable_language(CXX)

# Avoid treating CMake's generated standard-library archive as a response file.
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY
    "$<IF:$<STREQUAL:$<TARGET_PROPERTY:NAME>,@cmake_cxx_std>,${CMAKE_CURRENT_BINARY_DIR}/CMakeFiles/std,${CMAKE_CURRENT_BINARY_DIR}>"
)
