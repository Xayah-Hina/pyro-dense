include_guard(GLOBAL)

if(TARGET FBXSDK::FBXSDK)
    return()
endif()

if(WIN32)
    set(FBXSDK_ROOT "C:/Program Files/Side Effects Software/Houdini 22.0.466" CACHE PATH "FBX SDK installation")
    add_library(FBXSDK::FBXSDK SHARED IMPORTED GLOBAL)
    set_target_properties(FBXSDK::FBXSDK PROPERTIES
        IMPORTED_IMPLIB "${FBXSDK_ROOT}/custom/houdini/dsolib/libfbxsdk.lib"
        IMPORTED_LOCATION "${FBXSDK_ROOT}/bin/libfbxsdk.dll"
        INTERFACE_INCLUDE_DIRECTORIES "${FBXSDK_ROOT}/toolkit/include/fbx"
        INTERFACE_COMPILE_DEFINITIONS "FBXSDK_SHARED;FBXSDK_NAMESPACE_USING=0"
    )
else()
    set(FBXSDK_ROOT "$ENV{HFS}" CACHE PATH "FBX SDK installation")
    add_library(FBXSDK::FBXSDK SHARED IMPORTED GLOBAL)
    set_target_properties(FBXSDK::FBXSDK PROPERTIES
        IMPORTED_LOCATION "${FBXSDK_ROOT}/dsolib/libfbxsdk.so"
        INTERFACE_INCLUDE_DIRECTORIES "${FBXSDK_ROOT}/toolkit/include/fbx"
        INTERFACE_COMPILE_DEFINITIONS "FBXSDK_SHARED;FBXSDK_NAMESPACE_USING=0"
    )
endif()
