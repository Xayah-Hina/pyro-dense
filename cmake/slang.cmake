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

function(compile_slang_shader target directory source entry stage name)
    set(input "${PROJECT_SOURCE_DIR}/app/render/shaders/${source}.slang")
    set(output "${directory}/${name}.spv")
    add_custom_command(OUTPUT "${output}"
            COMMAND "${CMAKE_COMMAND}" -E make_directory "${directory}"
            COMMAND Slang::Compiler "${input}" -target spirv -profile spirv_1_6 -entry "${entry}" -stage "${stage}"
                    -matrix-layout-column-major -fp-mode fast -O3 -o "${output}" -depfile "${output}.d"
            DEPENDS "${input}" Slang::Compiler
            DEPFILE "${output}.d"
            DEPENDS_EXPLICIT_ONLY
            VERBATIM
    )
    target_sources(${target} PRIVATE "${output}")
endfunction()
