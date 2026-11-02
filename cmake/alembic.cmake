include_guard(GLOBAL)

if(TARGET Alembic::Alembic)
    return()
endif()

add_library(Alembic::Alembic SHARED IMPORTED GLOBAL)
if(WIN32)
    set(ALEMBIC_ROOT "C:/Program Files/Side Effects Software/Houdini 22.0.466" CACHE PATH "Alembic installation")
    set_target_properties(Alembic::Alembic PROPERTIES
        IMPORTED_IMPLIB "${ALEMBIC_ROOT}/custom/houdini/dsolib/Alembic_sidefx.lib"
        IMPORTED_LOCATION "${ALEMBIC_ROOT}/bin/Alembic_sidefx.dll"
    )
else()
    set(ALEMBIC_ROOT "$ENV{HFS}" CACHE PATH "Alembic installation")
    set_target_properties(Alembic::Alembic PROPERTIES
        IMPORTED_LOCATION "$ENV{HFS}/dsolib/libAlembic_sidefx.so"
    )
endif()
set_target_properties(Alembic::Alembic PROPERTIES
    INTERFACE_INCLUDE_DIRECTORIES "${ALEMBIC_ROOT}/toolkit/include;${ALEMBIC_ROOT}/toolkit/include/Imath"
    INTERFACE_COMPILE_DEFINITIONS ALEMBIC_DLL
)
