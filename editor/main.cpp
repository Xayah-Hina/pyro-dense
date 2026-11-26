/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-26
 */

#include <Windows.h>
#include <fcntl.h>
#include <io.h>
#include <objbase.h>
#include <shellapi.h>
#include <stdio.h>
import std;
import editor.workspace;
import editor.headless;
int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    bool command_mode   = false;
    HRESULT initialized = E_FAIL;
    int result          = 0;
    try {
        int argc;
        std::unique_ptr<wchar_t*, decltype(&LocalFree)> argv(CommandLineToArgvW(GetCommandLineW(), &argc), &LocalFree);
        auto arguments = std::span(argv.get(), static_cast<std::size_t>(argc));
        command_mode   = std::ranges::any_of(arguments, [](const auto* argument) { return std::wstring_view(argument) == L"--headless" || std::wstring_view(argument) == L"--simulate" || std::wstring_view(argument) == L"--help"; });
        if (command_mode) {
            for (auto [file, identifier] : std::array{std::pair{stdout, STD_OUTPUT_HANDLE}, std::pair{stderr, STD_ERROR_HANDLE}}) {
                auto source = GetStdHandle(identifier);
                if (!source || source == INVALID_HANDLE_VALUE) continue;
                HANDLE pipe;
                if (!DuplicateHandle(GetCurrentProcess(), source, GetCurrentProcess(), &pipe, 0, false, DUPLICATE_SAME_ACCESS)) throw std::runtime_error("Cannot duplicate the command output handle");
                auto descriptor = _open_osfhandle(reinterpret_cast<std::intptr_t>(pipe), _O_WRONLY | _O_TEXT);
                FILE* redirected;
                if (freopen_s(&redirected, "NUL", "w", file) || _dup2(descriptor, _fileno(file))) throw std::runtime_error("Cannot bind the command output stream");
                _close(descriptor);
            }
        }
        editor::Headless options{.scene = PYRO_DEFAULT_PROJECT};
        bool headless = false, simulate = false;
        unsigned int frames = editor::default_simulation_steps;
        std::filesystem::path output;
        for (int i = 1; i < argc; ++i) {
            std::wstring_view option(arguments[i]);
            if (option == L"--headless") {
                headless = true;
                continue;
            }
            if (option == L"--simulate") {
                simulate = true;
                continue;
            }
            if (option == L"--help") {
                std::println("pyro_editor [file.pyro | --scene file.pyro]\n"
                             "  --simulate --frames N [--output DIRECTORY] runs physics and optionally exports fields.\n"
                             "  --headless --output DIRECTORY --width {} --height {}\n"
                             "  --start-frame {} --end-frame {} --frame-step {}\n"
                             "  --camera NAME --hdr {}\n"
                             "Without --headless, opens the interactive Editor.\n"
                             "Headless mode creates no window and exits when the frame range is complete.\n"
                             "Frame 0 represents the initial simulation state.\n"
                             "Frame-step skips output only; every simulation step is executed.\n"
                             "Output: frame_NNNNNN.png and frames.csv.\n"
                             "--hdr 1 also writes linear pre-tonemap RGBA32F, bottom row first.",
                    editor::default_batch_width, editor::default_batch_height, editor::default_batch_start_frame, editor::default_batch_end_frame, editor::default_batch_frame_step, static_cast<unsigned int>(editor::default_batch_linear_output));
                return 0;
            }
            if (!option.starts_with(L"--")) {
                options.scene = option;
                continue;
            }
            if (++i == argc) throw std::runtime_error("Missing option value");
            std::wstring_view value(arguments[i]);
            if (option == L"--scene") options.scene = value;
            else if (option == L"--output") output = value;
            else if (option == L"--frames") frames = std::stoul(std::wstring(value));
            else if (option == L"--width") options.width = std::stoul(std::wstring(value));
            else if (option == L"--height") options.height = std::stoul(std::wstring(value));
            else if (option == L"--start-frame") options.start_frame = std::stoul(std::wstring(value));
            else if (option == L"--end-frame") options.end_frame = std::stoul(std::wstring(value));
            else if (option == L"--frame-step") options.frame_step = std::stoul(std::wstring(value));
            else if (option == L"--hdr") options.linear_output = std::stoul(std::wstring(value)) != 0;
            else if (option == L"--camera") {
                auto utf8 = std::filesystem::path(value).u8string();
                options.camera.assign(utf8.begin(), utf8.end());
            } else throw std::runtime_error("Unknown option: " + std::filesystem::path(option).string());
        }
        if (simulate) {
            options.simulate_fields(frames, output);
            return 0;
        }
        if (!output.empty()) options.output = output;
        initialized = CoInitializeEx(nullptr, headless ? COINIT_MULTITHREADED : COINIT_APARTMENTTHREADED);
        if (FAILED(initialized)) throw std::runtime_error("Cannot initialize COM");
        if (headless) options.render_frames();
        else editor::Workspace{}.run(options.scene);
    } catch (const std::exception& error) {
        if (command_mode) std::println(stderr, "{}", error.what());
        else MessageBoxA(nullptr, error.what(), "Pyro", MB_OK | MB_ICONERROR);
        result = 1;
    }
    if (SUCCEEDED(initialized)) CoUninitialize();
    return result;
}
