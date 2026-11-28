include_guard(GLOBAL)

include(FetchContent)

block()
    set(BUILD_SHARED_LIBS ON)
    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CXX_SCAN_FOR_MODULES OFF)
    set(TBB_TEST OFF)
    set(TBB_STRICT OFF)
    set(TBBMALLOC_BUILD OFF)
    set(TBB_DISABLE_HWLOC_AUTOMATIC_SEARCH ON)
    set(TCM_BUILD OFF)

    FetchContent_Declare(TBB
            URL https://codeload.github.com/uxlfoundation/oneTBB/tar.gz/refs/tags/v2023.2.0
            URL_HASH SHA256=80cb62e62defeee67ea1885a6f72d97ac81404f8fde9cded62fb51524808a30c
            SYSTEM EXCLUDE_FROM_ALL OVERRIDE_FIND_PACKAGE
    )
    FetchContent_MakeAvailable(TBB)
    set_target_properties(tbb PROPERTIES
            RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}"
            LIBRARY_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}"
    )
    target_compile_definitions(tbb INTERFACE __TBB_NO_IMPLICIT_LINKAGE=1)
endblock()
