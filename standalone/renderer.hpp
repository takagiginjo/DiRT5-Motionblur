#pragma once

#include <wrl/client.h>

#include <array>
#include <bit>
#include <cmath>
#include <cstdio>
#include <deque>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "prepare.inc"
#include "pack.inc"
#include "capture-motion.inc"
#include "companion-api.hpp"

namespace dirt5 {
using Microsoft::WRL::ComPtr;

inline std::wstring addon_directory;
inline void LogResult(const char* action, unsigned result) {
    char line[160];
    std::snprintf(line, sizeof(line), "[Dirt5MotionBlur] %s (0x%08X)", action, result);
    reshade::log::message(reshade::log::level::info, line);
}

inline D3D12_RESOURCE_BARRIER Transition(ID3D12Resource* image, D3D12_RESOURCE_STATES before,
                                         D3D12_RESOURCE_STATES after) {
    D3D12_RESOURCE_BARRIER barrier{};
    barrier.Transition = {image, D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES, before, after};
    return barrier;
}

struct Extent {
    UINT width = 0, height = 0;
    bool operator==(const Extent&) const = default;
};

struct Rect {
    UINT x = 0, y = 0;
    Extent size;
    bool operator==(const Rect&) const = default;

    bool Fits(Extent texture) const {
        return size.width && size.height && x < texture.width && y < texture.height &&
            size.width <= texture.width - x && size.height <= texture.height - y;
    }
};

inline Extent Size(ID3D12Resource* texture) {
    if (!texture) return {};
    const auto desc = texture->GetDesc();
    return {static_cast<UINT>(desc.Width), desc.Height};
}

inline void Dispatch(ID3D12GraphicsCommandList* list, Extent size) {
    list->Dispatch((size.width + 15) / 16, (size.height + 7) / 8, 1);
}

inline bool Texture(ID3D12Device* device, DXGI_FORMAT format, D3D12_RESOURCE_STATES state,
                    D3D12_RESOURCE_FLAGS flags, ID3D12Resource** result, Extent size) {
    const D3D12_HEAP_PROPERTIES heap{D3D12_HEAP_TYPE_DEFAULT, D3D12_CPU_PAGE_PROPERTY_UNKNOWN,
                                     D3D12_MEMORY_POOL_UNKNOWN, 1, 1};
    const D3D12_RESOURCE_DESC desc{D3D12_RESOURCE_DIMENSION_TEXTURE2D, 0, size.width, size.height, 1, 1,
                                  format, {1, 0}, D3D12_TEXTURE_LAYOUT_UNKNOWN, flags};
    return SUCCEEDED(device->CreateCommittedResource(&heap, D3D12_HEAP_FLAG_NONE, &desc, state, nullptr,
                                                     IID_PPV_ARGS(result)));
}

struct Staging {
    ComPtr<ID3D12Resource> color, motion;
    Extent color_size, motion_size;
    ComPtr<ID3D12Resource> capture_buffer;
    ComPtr<ID3D12RootSignature> capture_root;
    ComPtr<ID3D12PipelineState> capture_pso;
    D3D12_PLACED_SUBRESOURCE_FOOTPRINT capture_footprint{};
};
inline constexpr UINT kInstanceStride = 136;
struct Frame {
    std::shared_ptr<Staging> staging;
    ComPtr<ID3D12Resource> depth, history, batch, view;
    ComPtr<ID3D12Resource> capture_source;
    bool shader_captured = false;
    UINT64 batch_offset = 0, view_offset = 0;
    ComPtr<ID3D12Resource> instances;
    UINT instance_count = 0;
};

inline void CopyInput(ID3D12GraphicsCommandList* list, ID3D12Resource* source, ID3D12Resource* dest) {
    auto barrier = Transition(source, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE, D3D12_RESOURCE_STATE_COPY_SOURCE);
    list->ResourceBarrier(1, &barrier);
    list->CopyResource(dest, source);
    std::swap(barrier.Transition.StateBefore, barrier.Transition.StateAfter);
    list->ResourceBarrier(1, &barrier);
}

inline bool InitMotionCapture(ID3D12Device* dev, Staging& s) {
    if(s.capture_buffer && s.capture_root && s.capture_pso)return true;
    s.capture_buffer.Reset();s.capture_root.Reset();s.capture_pso.Reset();
    const auto texture=s.motion->GetDesc();
    UINT64 bytes=0;
    dev->GetCopyableFootprints(&texture,0,1,0,&s.capture_footprint,nullptr,nullptr,&bytes);
    if(!bytes || bytes>UINT32_MAX || s.capture_footprint.Offset!=0)return false;
    D3D12_DESCRIPTOR_RANGE srv{D3D12_DESCRIPTOR_RANGE_TYPE_SRV,1,0,0,0};
    D3D12_ROOT_PARAMETER params[3]{};
    params[0].ParameterType=D3D12_ROOT_PARAMETER_TYPE_DESCRIPTOR_TABLE;
    params[0].DescriptorTable={1,&srv};
    params[1].ParameterType=D3D12_ROOT_PARAMETER_TYPE_UAV;
    params[1].Descriptor={0,0};
    params[2].ParameterType=D3D12_ROOT_PARAMETER_TYPE_32BIT_CONSTANTS;
    params[2].Constants={0,0,3};
    D3D12_ROOT_SIGNATURE_DESC root{3,params,0,nullptr,D3D12_ROOT_SIGNATURE_FLAG_NONE};
    ComPtr<ID3DBlob> blob;
    if(FAILED(D3D12SerializeRootSignature(&root,D3D_ROOT_SIGNATURE_VERSION_1,&blob,nullptr)) ||
       FAILED(dev->CreateRootSignature(0,blob->GetBufferPointer(),blob->GetBufferSize(),IID_PPV_ARGS(&s.capture_root))))return false;
    D3D12_COMPUTE_PIPELINE_STATE_DESC pso{};
    pso.pRootSignature=s.capture_root.Get();pso.CS={kCaptureMotionCS,sizeof(kCaptureMotionCS)};
    if(FAILED(dev->CreateComputePipelineState(&pso,IID_PPV_ARGS(&s.capture_pso))))return false;
    D3D12_HEAP_PROPERTIES heap{D3D12_HEAP_TYPE_DEFAULT,D3D12_CPU_PAGE_PROPERTY_UNKNOWN,D3D12_MEMORY_POOL_UNKNOWN,1,1};
    D3D12_RESOURCE_DESC buffer{D3D12_RESOURCE_DIMENSION_BUFFER,0,bytes,1,1,1,DXGI_FORMAT_UNKNOWN,{1,0},
        D3D12_TEXTURE_LAYOUT_ROW_MAJOR,D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS};
    return SUCCEEDED(dev->CreateCommittedResource(&heap,D3D12_HEAP_FLAG_NONE,&buffer,
        D3D12_RESOURCE_STATE_UNORDERED_ACCESS,nullptr,IID_PPV_ARGS(&s.capture_buffer)));
}

inline void FinishMotionCapture(ID3D12GraphicsCommandList* list,Staging& s) {
    auto b=Transition(s.capture_buffer.Get(),D3D12_RESOURCE_STATE_UNORDERED_ACCESS,D3D12_RESOURCE_STATE_COPY_SOURCE);
    list->ResourceBarrier(1,&b);
    D3D12_TEXTURE_COPY_LOCATION src{},dst{};
    src.pResource=s.capture_buffer.Get();src.Type=D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
    src.PlacedFootprint=s.capture_footprint;
    dst.pResource=s.motion.Get();dst.Type=D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
    list->CopyTextureRegion(&dst,0,0,0,&src,nullptr);
    std::swap(b.Transition.StateBefore,b.Transition.StateAfter);
    list->ResourceBarrier(1,&b);
}

using ExecuteLists = void (STDMETHODCALLTYPE*)(ID3D12CommandQueue*, UINT, ID3D12CommandList* const*);

// Standalone post-TAA display filter. No NGX headers or API calls.
// The clean history is saved before the composite and restored afterwards.
class BlurQueue {
public:
    ~BlurQueue() {
        if (fence_ && fence_->GetCompletedValue() < serial_) {
            const HANDLE done = CreateEventW(nullptr, FALSE, FALSE, nullptr);
            if (done) {
                if (SUCCEEDED(fence_->SetEventOnCompletion(serial_, done))) WaitForSingleObject(done, INFINITE);
                CloseHandle(done);
            }
        }
        if(companion_context_)companion_api_->destroy(companion_context_);
        if(companion_module_)FreeLibrary(companion_module_);
    }
    bool CompanionAvailable() {
        if(!companion_api_){
            HMODULE module=GetModuleHandleW(L"Dirt5DLSSCompanion.addon64");
            if(!module)return false;
            auto get=reinterpret_cast<Dirt5GetDlssApi>(GetProcAddress(module,"Dirt5GetDlssApiV1"));
            if(!get)return false;
            const auto* api=get();
            if(!api||api->version!=1||api->size!=sizeof(Dirt5DlssApiV1))return false;
            if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS,reinterpret_cast<LPCWSTR>(get),&companion_module_))return false;
            companion_api_=api;
        }
        return companion_api_->enabled()!=FALSE;
    }
    bool Track(ID3D12CommandQueue* queue, const std::shared_ptr<Frame>& frame) {
        if (!fence_) {
            if (FAILED(queue->GetDevice(IID_PPV_ARGS(&device_))) ||
                FAILED(device_->CreateFence(0, D3D12_FENCE_FLAG_NONE, IID_PPV_ARGS(&fence_)))) {
                disabled_ = true;
                in_flight_.emplace_back(serial_ + 1, frame);
                return false;
            }
        }
        Prune();
        in_flight_.emplace_back(serial_ + 1, frame);
        if (FAILED(queue->Signal(fence_.Get(), serial_ + 1))) {
            disabled_ = true;
            return false;
        }
        ++serial_;
        return true;
    }
    bool Disabled() const { return disabled_; }
    void Prune() {
        if (!fence_) return;
        const UINT64 complete = fence_->GetCompletedValue();
        while (!in_flight_.empty() && in_flight_.front().first <= complete) in_flight_.pop_front();
    }
    bool Run(ID3D12CommandQueue* queue, ExecuteLists execute, const std::shared_ptr<Frame>& frame,
             Rect render, Rect history, D3D12_RESOURCE_STATES post_state,
             UINT game_count, ID3D12CommandList* const* game_lists, bool instances_readable, float blur_scale, float blur_length, UINT samples, UINT rejection, UINT ca, UINT disable_legacy_guards, float jitter_x, float jitter_y, bool reset) {
        if (disabled_ || !fence_ || !frame || !game_count || !game_lists || (blur_scale <= 0.0f && !CompanionAvailable())) return false;
        if (!render.Fits(frame->staging->color_size) || !history.Fits(Size(frame->history.Get()))) return false;
        Prune();
        if (!initialized_ && !Initialize()) { disabled_ = true; return false; }
        if (!EnsureSize(render.size, history.size)) return false;
        bool dlss=false;
        if(CompanionAvailable()){
            if(!companion_context_)companion_context_=companion_api_->create(device_.Get());
            if(companion_context_)dlss=companion_api_->ensure(companion_context_,queue,execute,
                render.size.width,render.size.height,history.size.width,history.size.height,
                fence_->GetCompletedValue()>=last_eval_serial_)!=FALSE;
        }
        if(!dlss){companion_reset_=true;if(blur_scale<=0.0f)return false;}
        EvalSlot* selected = nullptr;
        for (auto& slot : slots_) if (slot.serial <= fence_->GetCompletedValue()) { selected = &slot; break; }
        if (!selected) return false;
        auto& slot = *selected;
        if (FAILED(slot.allocator->Reset()) || FAILED(slot.list->Reset(slot.allocator.Get(), prepare_.Get())) ||
            FAILED(slot.restore_allocator->Reset()) || FAILED(slot.restore_list->Reset(slot.restore_allocator.Get(), nullptr))) {
            disabled_ = true;
            return false;
        }
        if(dlss&&!slot.reconstructed){
            if(!Texture(device_.Get(),DXGI_FORMAT_R16G16B16A16_FLOAT,D3D12_RESOURCE_STATE_UNORDERED_ACCESS,
                D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS,slot.reconstructed.GetAddressOf(),history.size))dlss=false;
        }
        if(!dlss&&blur_scale<=0.0f){slot.list->Close();slot.restore_list->Close();return false;}
        PopulateDescriptors(slot, *frame, instances_readable && frame->instances && frame->instance_count > 1,dlss);
        auto* list = slot.list.Get();
        auto* restore = slot.restore_list.Get();
        auto* staged_color = frame->staging->color.Get();
        auto* staged_motion = frame->staging->motion.Get();
        auto* native_history = frame->history.Get();
        auto* clean = slot.output.Get();
        constexpr auto read = D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE;
        constexpr auto write = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
        constexpr auto src = D3D12_RESOURCE_STATE_COPY_SOURCE;
        constexpr auto dst = D3D12_RESOURCE_STATE_COPY_DEST;
        D3D12_RESOURCE_BARRIER before[]{
            Transition(staged_color, dst, read), Transition(staged_motion, dst, read),
            Transition(native_history, read, src)
        };
        list->ResourceBarrier(static_cast<UINT>(std::size(before)), before);
        D3D12_TEXTURE_COPY_LOCATION game_image{}, scratch_image{};
        game_image.pResource = native_history;
        game_image.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
        scratch_image.pResource = clean;
        scratch_image.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
        const D3D12_BOX box{history.x, history.y, 0, history.x + history.size.width, history.y + history.size.height, 1};
        list->CopyTextureRegion(&scratch_image, 0, 0, 0, &game_image, &box);
        ID3D12DescriptorHeap* heaps[]{slot.descriptors.Get()};
        list->SetDescriptorHeaps(1, heaps);
        list->SetComputeRootSignature(prepare_root_.Get());
        list->SetComputeRootConstantBufferView(0, frame->batch->GetGPUVirtualAddress() + frame->batch_offset);
        list->SetComputeRootConstantBufferView(1, frame->view->GetGPUVirtualAddress() + frame->view_offset);
        list->SetComputeRootDescriptorTable(2, Gpu(slot, 0));
        const UINT render_rect[]{render.x, render.y, render.size.width, render.size.height};
        list->SetComputeRoot32BitConstants(3, 4, render_rect, 0);
        Dispatch(list, render.size);
        D3D12_RESOURCE_BARRIER prepare_done[]{
            Transition(staged_color, read, dst), Transition(slot.motion.Get(), write, read),
            Transition(slot.depth.Get(), write, read), Transition(slot.color.Get(), write, read),
            Transition(native_history, src, write), Transition(clean, dst, read)
        };
        list->ResourceBarrier(static_cast<UINT>(std::size(prepare_done)), prepare_done);
        if(dlss){
            if(!companion_api_->evaluate(companion_context_,list,slot.color.Get(),slot.depth.Get(),slot.motion.Get(),
                slot.reconstructed.Get(),render.size.width,render.size.height,jitter_x,jitter_y,reset||companion_reset_)){
                companion_reset_=true;list->Close();restore->Close();return false;
            }
            auto b=Transition(slot.reconstructed.Get(),write,read);
            list->ResourceBarrier(1,&b);
            list->SetDescriptorHeaps(1,heaps);
        }
        list->SetComputeRootSignature(pack_root_.Get());
        list->SetPipelineState(pack_.Get());
        list->SetComputeRootDescriptorTable(0, Gpu(slot, 6));
        const UINT settings[]{dlss?companion_api_->sharpening():0u, history.x, history.y, history.size.width, history.size.height,
            disable_legacy_guards, render.size.width, render.size.height, std::bit_cast<UINT>(blur_scale),
            render.x, render.y, std::bit_cast<UINT>(blur_length), samples, rejection, ca};
        list->SetComputeRoot32BitConstants(1, static_cast<UINT>(std::size(settings)), settings, 0);
        list->SetComputeRootConstantBufferView(2, frame->batch->GetGPUVirtualAddress() + frame->batch_offset);
        list->SetComputeRootConstantBufferView(3, frame->view->GetGPUVirtualAddress() + frame->view_offset);
        Dispatch(list, history.size);
        D3D12_RESOURCE_BARRIER done[]{
            Transition(staged_motion, read, dst), Transition(clean, read, src),
            Transition(native_history, write, read), Transition(slot.motion.Get(), read, write),
            Transition(slot.depth.Get(), read, write), Transition(slot.color.Get(), read, write)
        };
        list->ResourceBarrier(static_cast<UINT>(std::size(done)), done);
        if(dlss){auto b=Transition(slot.reconstructed.Get(),read,write);list->ResourceBarrier(1,&b);}

        // Record restoration before submitting anything, so an allocation or
        // recording failure cannot leave a deliberately blurred TAA history.
        auto restore_begin = Transition(native_history, post_state, dst);
        restore->ResourceBarrier(1, &restore_begin);
        restore->CopyTextureRegion(&game_image, history.x, history.y, 0, &scratch_image, nullptr);
        D3D12_RESOURCE_BARRIER restore_done[]{
            Transition(native_history, dst, post_state), Transition(clean, src, dst)
        };
        restore->ResourceBarrier(2, restore_done);
        if (FAILED(list->Close()) || FAILED(restore->Close())) {
            disabled_ = true;
            return false;
        }
        // Keep the original game batch intact in order and preserve the
        // ExecuteCommandLists boundary (implicit resource decay occurs there).
        // Only the verified first composite list sees the temporary blur.
        std::vector<ID3D12CommandList*> merged;
        merged.reserve(static_cast<size_t>(game_count)+2);
        merged.push_back(list);
        merged.push_back(game_lists[0]);
        merged.push_back(restore);
        for(UINT i=1;i<game_count;++i) merged.push_back(game_lists[i]);
        execute(queue,static_cast<UINT>(merged.size()),merged.data());
        slot.serial = serial_ + 1;
        last_eval_serial_=slot.serial;
        Track(queue, frame); // even if signaling fails, the composite was already submitted.
        companion_reset_=!dlss;
        if(dlss && (++dlss_frames_<=5||dlss_frames_%600==0))reshade::log::message(reshade::log::level::info,"[Dirt5MotionBlur] Companion reconstruction + motion blur composite submitted; native TAA restored.");
        return true;
    }
private:
    struct EvalSlot {
        ComPtr<ID3D12CommandAllocator> allocator, restore_allocator;
        ComPtr<ID3D12GraphicsCommandList> list, restore_list;
        ComPtr<ID3D12DescriptorHeap> descriptors;
        ComPtr<ID3D12Resource> motion, depth, color, output, reconstructed;
        UINT64 serial = 0;
    };
    std::array<EvalSlot, 3> slots_{};
    ComPtr<ID3D12Device> device_;
    ComPtr<ID3D12Fence> fence_;
    ComPtr<ID3D12RootSignature> prepare_root_, pack_root_;
    ComPtr<ID3D12PipelineState> prepare_, pack_;
    std::deque<std::pair<UINT64, std::shared_ptr<Frame>>> in_flight_;
    UINT64 serial_ = 0, last_eval_serial_ = 0;
    UINT increment_ = 0;
    bool initialized_ = false, disabled_ = false;
    Extent render_size_{}, history_size_{};
    HMODULE companion_module_=nullptr;
    const Dirt5DlssApiV1* companion_api_=nullptr;
    void* companion_context_=nullptr;
    bool companion_reset_=true;
    unsigned dlss_frames_=0;

    bool Pipeline(bool prepare, const void* code, size_t size, ID3D12RootSignature** signature,
                  ID3D12PipelineState** pipeline) {
        const UINT srvs = prepare ? 3u : 5u;
        const D3D12_DESCRIPTOR_RANGE ranges[]{
            {D3D12_DESCRIPTOR_RANGE_TYPE_SRV, srvs, 0, 0, 0},
            {D3D12_DESCRIPTOR_RANGE_TYPE_UAV, prepare ? 3u : 1u, 0, 0, srvs},
        };
        D3D12_ROOT_PARAMETER root[4]{};
        const UINT table = prepare ? 2 : 0;
        if (prepare) {
            root[0].ParameterType = D3D12_ROOT_PARAMETER_TYPE_CBV;
            root[1].ParameterType = D3D12_ROOT_PARAMETER_TYPE_CBV;
            root[1].Descriptor.ShaderRegister = 1;
            root[3].ParameterType = D3D12_ROOT_PARAMETER_TYPE_32BIT_CONSTANTS;
            root[3].Constants = {2, 0, 4};
        } else {
            root[1].ParameterType = D3D12_ROOT_PARAMETER_TYPE_32BIT_CONSTANTS;
            root[1].Constants = {2, 0, 15};
            root[2].ParameterType = D3D12_ROOT_PARAMETER_TYPE_CBV;
            root[3].ParameterType = D3D12_ROOT_PARAMETER_TYPE_CBV;
            root[3].Descriptor.ShaderRegister = 1;
        }
        root[table].ParameterType = D3D12_ROOT_PARAMETER_TYPE_DESCRIPTOR_TABLE;
        root[table].DescriptorTable = {2, ranges};
        D3D12_STATIC_SAMPLER_DESC sampler{};
        sampler.Filter = D3D12_FILTER_MIN_MAG_LINEAR_MIP_POINT;
        sampler.AddressU = sampler.AddressV = sampler.AddressW = D3D12_TEXTURE_ADDRESS_MODE_CLAMP;
        sampler.MaxAnisotropy = 1;
        sampler.ComparisonFunc = D3D12_COMPARISON_FUNC_ALWAYS;
        sampler.MaxLOD = D3D12_FLOAT32_MAX;
        const D3D12_ROOT_SIGNATURE_DESC desc{4, root, prepare ? 0u : 1u,
                                             prepare ? nullptr : &sampler, D3D12_ROOT_SIGNATURE_FLAG_NONE};
        ComPtr<ID3DBlob> blob;
        if (FAILED(D3D12SerializeRootSignature(&desc, D3D_ROOT_SIGNATURE_VERSION_1, &blob, nullptr)) ||
            FAILED(device_->CreateRootSignature(0, blob->GetBufferPointer(), blob->GetBufferSize(), IID_PPV_ARGS(signature)))) {
            return false;
        }
        D3D12_COMPUTE_PIPELINE_STATE_DESC pso{};
        pso.pRootSignature = *signature;
        pso.CS = {code, size};
        return SUCCEEDED(device_->CreateComputePipelineState(&pso, IID_PPV_ARGS(pipeline)));
    }

    bool Initialize() {
        if (!Pipeline(true, kPrepareCS, sizeof(kPrepareCS), prepare_root_.GetAddressOf(), prepare_.GetAddressOf()) ||
            !Pipeline(false, kPackCS, sizeof(kPackCS), pack_root_.GetAddressOf(), pack_.GetAddressOf())) return false;
        increment_ = device_->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV);
        const D3D12_DESCRIPTOR_HEAP_DESC heap{D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV, 12,
            D3D12_DESCRIPTOR_HEAP_FLAG_SHADER_VISIBLE, 0};
        for (auto& slot : slots_) {
            if (FAILED(device_->CreateCommandAllocator(D3D12_COMMAND_LIST_TYPE_DIRECT, IID_PPV_ARGS(&slot.allocator))) ||
                FAILED(device_->CreateCommandAllocator(D3D12_COMMAND_LIST_TYPE_DIRECT, IID_PPV_ARGS(&slot.restore_allocator))) ||
                FAILED(device_->CreateCommandList(0, D3D12_COMMAND_LIST_TYPE_DIRECT, slot.allocator.Get(), nullptr, IID_PPV_ARGS(&slot.list))) ||
                FAILED(device_->CreateCommandList(0, D3D12_COMMAND_LIST_TYPE_DIRECT, slot.restore_allocator.Get(), nullptr, IID_PPV_ARGS(&slot.restore_list))) ||
                FAILED(slot.list->Close()) || FAILED(slot.restore_list->Close()) ||
                FAILED(device_->CreateDescriptorHeap(&heap, IID_PPV_ARGS(&slot.descriptors)))) return false;
        }
        initialized_ = true;
        return true;
    }
    bool EnsureSize(Extent render, Extent history) {
        if (render == render_size_ && history == history_size_) return true;
        if (fence_->GetCompletedValue() < last_eval_serial_) return false;
        char resize_log[160];
        std::snprintf(resize_log,sizeof(resize_log),"[Dirt5MotionBlur] Reallocating evaluation textures: %ux%u -> %ux%u.",render.width,render.height,history.width,history.height);
        reshade::log::message(reshade::log::level::info,resize_log);
        constexpr auto write = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
        constexpr auto flags = D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS;
        for (auto& slot : slots_) {
            slot.reconstructed.Reset();
            if (!Texture(device_.Get(), DXGI_FORMAT_R16G16_FLOAT, write, flags, slot.motion.ReleaseAndGetAddressOf(), render) ||
                !Texture(device_.Get(), DXGI_FORMAT_R32_FLOAT, write, flags, slot.depth.ReleaseAndGetAddressOf(), render) ||
                !Texture(device_.Get(), DXGI_FORMAT_R16G16B16A16_FLOAT, write, flags, slot.color.ReleaseAndGetAddressOf(), render) ||
                !Texture(device_.Get(), DXGI_FORMAT_R11G11B10_FLOAT, D3D12_RESOURCE_STATE_COPY_DEST,
                    D3D12_RESOURCE_FLAG_NONE, slot.output.ReleaseAndGetAddressOf(), history)) {
                disabled_ = true;
                return false;
            }
        }
        render_size_ = render;
        history_size_ = history;
        return true;
    }
    D3D12_CPU_DESCRIPTOR_HANDLE Cpu(const EvalSlot& slot, UINT index) const {
        return {slot.descriptors->GetCPUDescriptorHandleForHeapStart().ptr + SIZE_T(index) * increment_};
    }
    D3D12_GPU_DESCRIPTOR_HANDLE Gpu(const EvalSlot& slot, UINT index) const {
        return {slot.descriptors->GetGPUDescriptorHandleForHeapStart().ptr + UINT64(index) * increment_};
    }
    void PopulateDescriptors(const EvalSlot& slot, const Frame& frame, bool use_instances,bool dlss) {
        auto srv = [&](UINT index, ID3D12Resource* image, DXGI_FORMAT format) {
            D3D12_SHADER_RESOURCE_VIEW_DESC desc{};
            desc.Format = format;
            desc.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
            desc.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
            desc.Texture2D.MipLevels = 1;
            device_->CreateShaderResourceView(image, &desc, Cpu(slot, index));
        };
        auto uav = [&](UINT index, ID3D12Resource* image, DXGI_FORMAT format) {
            D3D12_UNORDERED_ACCESS_VIEW_DESC desc{};
            desc.Format = format;
            desc.ViewDimension = D3D12_UAV_DIMENSION_TEXTURE2D;
            device_->CreateUnorderedAccessView(image, nullptr, &desc, Cpu(slot, index));
        };
        srv(0, frame.depth.Get(), DXGI_FORMAT_R32_FLOAT_X8X24_TYPELESS);
        srv(1, frame.staging->motion.Get(), DXGI_FORMAT_R16G16B16A16_FLOAT);
        srv(2, frame.staging->color.Get(), DXGI_FORMAT_R11G11B10_FLOAT);
        uav(3, slot.motion.Get(), DXGI_FORMAT_R16G16_FLOAT);
        uav(4, slot.depth.Get(), DXGI_FORMAT_R32_FLOAT);
        uav(5, slot.color.Get(), DXGI_FORMAT_R16G16B16A16_FLOAT);
        srv(6, dlss?slot.reconstructed.Get():slot.output.Get(), dlss?DXGI_FORMAT_R16G16B16A16_FLOAT:DXGI_FORMAT_R11G11B10_FLOAT);
        srv(7, slot.motion.Get(), DXGI_FORMAT_R16G16_FLOAT);
        srv(8, slot.depth.Get(), DXGI_FORMAT_R32_FLOAT);
        srv(9, frame.staging->motion.Get(), DXGI_FORMAT_R16G16B16A16_FLOAT);
        D3D12_SHADER_RESOURCE_VIEW_DESC instances{};
        instances.ViewDimension = D3D12_SRV_DIMENSION_BUFFER;
        instances.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        instances.Buffer.NumElements = use_instances ? frame.instance_count : 1;
        instances.Buffer.StructureByteStride = kInstanceStride;
        device_->CreateShaderResourceView(use_instances ? frame.instances.Get() : nullptr, &instances, Cpu(slot, 10));
        uav(11, frame.history.Get(), DXGI_FORMAT_R11G11B10_FLOAT);
    }
};
}  // namespace dirt5
