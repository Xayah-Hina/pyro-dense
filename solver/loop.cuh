#ifndef PYRO_LOOP_CUH
#define PYRO_LOOP_CUH
#include "grid.cuh"
namespace pyro {
    struct Loop {
        std::array<FieldStorage, 6> storage;
        Fields interval;
        Fields synchronized;
        Fields blended;

        Loop(int3 size, ::cuda::stream_ref stream);
    };
    void copy_loop_fields(Fields input, Fields output, ::cuda::stream_ref stream);
    void swap_loop_fields(Fields first, Fields second, ::cuda::stream_ref stream);
    void blend_loop_fields(Fields first, Fields second, Fields output, float weight, ::cuda::stream_ref stream);
}
#endif
