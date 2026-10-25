#include "solver/solver.cuh"
#include <bit>
#include <cuda/stream>
#include <format>
#include <iostream>
#include <string>

int main(int argc, char** argv) {
    int3 size{192, 384, 256};
    int pressure_levels = 4;
    int warmup          = 120;
    int frames          = 600;
    pyro::Config config;
    for (int i = 1; i < argc; ++i) {
        std::string argument = argv[i];
        if (argument == "--size") {
            size.x = std::stoi(argv[++i]);
            size.y = std::stoi(argv[++i]);
            size.z = std::stoi(argv[++i]);
        } else if (argument == "--pressure-levels") pressure_levels = std::stoi(argv[++i]);
        else if (argument == "--timestep") config.timestep = std::stod(argv[++i]);
        else if (argument == "--coarse-iterations") config.pressure.coarse_iterations = std::stoi(argv[++i]);
        else if (argument == "--pressure-omega") config.pressure.omega = std::stof(argv[++i]);
        else if (argument == "--warmup") warmup = std::stoi(argv[++i]);
        else if (argument == "--frames") frames = std::stoi(argv[++i]);
    }
    pyro::Solver solver(size, pressure_levels, config);

    auto& inputs           = solver.scene;
    auto& emitters         = inputs.emitters;
    auto& source           = solver.config.source;
    source.pressure_offset = make_float3(96.0f, 192.0f, 0.0f);
    inputs.emission_shapes.resize(1);
    inputs.emission_shapes[0].rot            = make_float4(0.0f, 0.0f, 0.0f, 1.0f);
    inputs.emission_shapes[0].pos            = make_float3(79.4421921f, 52.3265533f, 23.3233757f);
    inputs.emission_shapes[0].scale          = 1.0f;
    inputs.emission_shapes[0].previous_rot   = make_float4(0.0f, 0.0f, 0.0f, 1.0f);
    inputs.emission_shapes[0].previous_pos   = make_float3(79.4421921f, 52.3265533f, 23.3233757f);
    inputs.emission_shapes[0].previous_scale = 1.0f;
    inputs.emission_shapes[0].params[0]      = 10.0f;
    inputs.emission_shapes[0].params[2]      = 10.0f;
    inputs.forces.resize(3);
    inputs.forces[0].rot                 = make_float4(-0.707106769f, 0.0f, 0.0f, 0.707106769f);
    inputs.forces[0].pos                 = make_float3(96.0f, 192.0f, 221.464249f);
    inputs.forces[0].type                = 1;
    inputs.forces[0].params[0]           = 0.5f;
    inputs.forces[0].params[3]           = 1.0f;
    inputs.forces[0].params[4]           = 1.0f;
    inputs.forces[0].params[5]           = 1.0f;
    inputs.forces[0].params[6]           = 1.0f;
    inputs.forces[0].params[8]           = -1.0f;
    inputs.forces[0].chaos_params[0]     = 0.666666687f;
    inputs.forces[0].chaos_params[1]     = 3.0f;
    inputs.forces[0].chaos_params[2]     = 2.5f;
    inputs.forces[0].chaos_params[3]     = 1.0f;
    inputs.forces[0].weighting_params[1] = 0x3c000000u;
    inputs.forces[0].weighting_params[2] = 0x4a000000u;
    inputs.forces[0].weighting_params[3] = 0x41000000u;
    inputs.forces[1].rot                 = make_float4(0.0f, 0.0f, 0.0f, 1.0f);
    inputs.forces[1].pos                 = make_float3(96.0f, 192.0f, 0.0f);
    inputs.forces[1].scale               = 10.0f;
    inputs.forces[1].type                = 2;
    inputs.forces[1].params[0]           = std::bit_cast<float>(0x04000000u);
    inputs.forces[1].params[1]           = 2.0f;
    inputs.forces[1].params[2]           = 0.5f;
    inputs.forces[1].params[3]           = 2.0f;
    inputs.forces[1].params[7]           = 2.0f;
    inputs.forces[1].params[8]           = -31.803875f;
    inputs.forces[1].weighting_params[0] = 0x00003c00u;
    inputs.forces[1].weighting_params[2] = 0x4a000000u;
    inputs.forces[1].weighting_params[3] = 0x41000000u;
    inputs.forces[1].curl_noise          = true;
    inputs.forces[2].rot                 = make_float4(0.0f, 0.0f, 0.0f, 1.0f);
    inputs.forces[2].pos                 = make_float3(96.0f, 192.0f, 0.0f);
    inputs.forces[2].scale               = 8.0f;
    inputs.forces[2].type                = 2;
    inputs.forces[2].params[0]           = std::bit_cast<float>(0x04001f80u);
    inputs.forces[2].params[1]           = 2.0f;
    inputs.forces[2].params[2]           = 0.5f;
    inputs.forces[2].params[3]           = 0x1.7aaaaap+4f;
    inputs.forces[2].params[7]           = 2.0f;
    inputs.forces[2].params[8]           = -2.01544844e-06f;
    inputs.forces[2].weighting_params[0] = 0x00003c00u;
    inputs.forces[2].weighting_params[1] = 0x3c000000u;
    inputs.forces[2].weighting_params[2] = 0x4a000000u;
    inputs.forces[2].weighting_params[3] = 0x41000000u;
    inputs.forces[2].start_shapes        = 1;
    inputs.forces[2].curl_noise          = true;
    emitters[0].emit_pulse_cycle         = 0.5f;
    emitters[0].temperature_strength     = 4100.0f;
    emitters[0].fuel_max                 = 100000.0f;
    emitters[0].smoke_max                = 100000.0f;
    emitters[0].temperature_max          = 6000.0f;
    emitters[0].smoke_rate               = 1.8f;
    emitters[0].smoke_primary_color      = make_float3(1.0f, 0.5f, 0.0f);
    emitters[0].emit_active              = 1.0f;
    emitters[0].emit_pulse_active        = 0.998004019f;
    emitters[0].temperature_tightness    = 1.0f;
    emitters[0].velocity_transfer        = 5.0f;
    emitters[0].num_shapes               = 1;
    emitters[0].start_forces             = 2;
    emitters[0].num_forces               = 1;
    emitters[0].divergence_rnd_scale     = 0.100000001f;
    emitters[0].divergence_rnd_intensity = 0.75f;
    emitters[0].emitter_albedo           = make_float3(0.0500000007f, 0.0500000007f, 0.0500000007f);
    emitters[0].flags                    = 0x00000003u;
    emitters[0].emission_smoothness      = 50.0f;
    inputs.emitter_count                 = 1;
    source.num_forces                    = 2;
    solver.config.vorticity.vorticity    = 0x1.999998p-3f;

    emitters[0].fuel_rate         = .6f;
    emitters[0].fuel_strength     = .3f;
    emitters[0].fuel_tightness    = .2f;
    source.combustion_gas_release = .2f;
    inputs.upload();

    for (int frame = 0; frame < warmup; ++frame) solver.advance();

    ::cuda::timed_event begin(solver.device);
    ::cuda::timed_event end(solver.device);
    begin.record(solver.stream);
    for (int frame = 0; frame < frames; ++frame) solver.advance();
    end.record(solver.stream);
    end.sync();

    double gpu_ms = static_cast<double>((end - begin).count()) * 1e-6;
    std::cout << std::format("Grid: {} x {} x {}, dt: {:.9g} s, pressure levels: {}\nWarmup: {} steps, measured: {} steps\nGPU: {:.3f} ms total, {:.3f} ms/step, {:.1f} steps/s\n", solver.grid.size.x, solver.grid.size.y, solver.grid.size.z, solver.config.timestep, solver.pressure.levels.size(), warmup, frames, gpu_ms, gpu_ms / frames, frames * 1000.0 / gpu_ms);
}
