include_guard(GLOBAL)

find_program(slang_compiler
    NAMES slangc
    PATHS "$ENV{VULKAN_SDK}/Bin"
    NO_DEFAULT_PATH
    NO_CACHE
    REQUIRED
)
add_executable(Slang::Compiler IMPORTED)
set_property(TARGET Slang::Compiler PROPERTY IMPORTED_LOCATION "${slang_compiler}")
