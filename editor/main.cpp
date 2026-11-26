/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-27
 */

#include <Windows.h>
#include <objbase.h>
#include <shellapi.h>
import std;
import editor.workspace;
int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    HRESULT initialized = CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
    int result          = 0;
    try {
        if (FAILED(initialized)) throw std::runtime_error("Cannot initialize COM");
        int argc;
        std::unique_ptr<wchar_t*, decltype(&LocalFree)> argv(CommandLineToArgvW(GetCommandLineW(), &argc), &LocalFree);
        std::filesystem::path scene;
        if (argc == 2 && std::wstring_view(argv.get()[1]) != L"--scene") scene = argv.get()[1];
        else if (argc == 3 && std::wstring_view(argv.get()[1]) == L"--scene") scene = argv.get()[2];
        else if (argc != 1) throw std::runtime_error("Usage: pyro_editor [scene.pyro | --scene scene.pyro]");
        editor::Workspace{}.run(scene);
    } catch (const std::exception& error) {
        MessageBoxA(nullptr, error.what(), "Pyro", MB_OK | MB_ICONERROR);
        result = 1;
    }
    if (SUCCEEDED(initialized)) CoUninitialize();
    return result;
}
