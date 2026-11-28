#pragma once
#include <windows.h>
#include <d3d12.h>
#include <cstdint>
// All resources owned by core; prepared inputs in NON_PIXEL_SHADER_RESOURCE,
// output in UAV. Companion may record commands only; core submits and fences.
struct Dirt5DlssApiV1 {
    uint32_t size, version;
    void* (WINAPI *create)(ID3D12Device*);
    void (WINAPI *destroy)(void*);
    BOOL (WINAPI *enabled)();
    BOOL (WINAPI *ensure)(void*, ID3D12CommandQueue*, void (STDMETHODCALLTYPE*)(ID3D12CommandQueue*,UINT,ID3D12CommandList* const*), UINT,UINT,UINT,UINT,BOOL);
    BOOL (WINAPI *evaluate)(void*,ID3D12GraphicsCommandList*,ID3D12Resource*,ID3D12Resource*,ID3D12Resource*,ID3D12Resource*,UINT,UINT,float,float,BOOL);
    UINT (WINAPI *sharpening)();
};
using Dirt5GetDlssApi=const Dirt5DlssApiV1* (WINAPI*)();
