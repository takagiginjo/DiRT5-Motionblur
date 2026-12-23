#include <windows.h>
#include <d3d12.h>
#include <imgui.h>
#include <include/reshade.hpp>
#include <MinHook.h>
#include "renderer.hpp"
#include "motion-id.inc"
#include "native-41177900.inc"
#include "native-8507BAFD.inc"
#include "native-984E7E8B.inc"
#include "native-70615BEB.inc"

#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <cwchar>
#include <cwctype>
#include <iterator>
#include <mutex>
#include <unordered_map>
#include <unordered_set>
#include <variant>
#include <vector>

namespace {
using namespace reshade::api;
using Event = reshade::addon_event;
uint32_t ComputeCRC32(const uint8_t* bytes, size_t size) {
    uint32_t crc=~0u;
    for(size_t i=0;i<size;++i){crc^=bytes[i];for(int bit=0;bit<8;++bit)crc=(crc>>1)^(0xEDB88320u&(0u-(crc&1u)));}
    return ~crc;
}
bool OtherAddonPresent() { return GetModuleHandleW(L"Dirt5DLSS.addon64") != nullptr; }
constexpr uint32_t kTaaHash = 0xF35783D3;
constexpr uint32_t kCompositeHash = 0x41177900;
// Startup-only PSO substitution: no write to game constant buffers.
bool native_sharpen_pending = false;
bool native_sharpen_active = false; // true = preserve stock sharpening
std::atomic<unsigned> native_sharpen_patches{0};
struct NativeSharpVariant {
    uint32_t hash;
    size_t original_size;
    const unsigned char* code;
    size_t size;
};
constexpr NativeSharpVariant kNativeSharpVariants[] = {
    {0x41177900, 7795, kNativeNoSharp_41177900, sizeof(kNativeNoSharp_41177900)},
    {0x8507BAFD, 8239, kNativeNoSharp_8507BAFD, sizeof(kNativeNoSharp_8507BAFD)},
    {0x984E7E8B, 20231, kNativeNoSharp_984E7E8B, sizeof(kNativeNoSharp_984E7E8B)},
    {0x70615BEB, 20723, kNativeNoSharp_70615BEB, sizeof(kNativeNoSharp_70615BEB)},
};
bool IsOriginalOrPatchedComposite(const shader_desc& shader) {
    const auto& v = kNativeSharpVariants[0];
    if (!shader.code) return false;
    if (shader.code_size == v.size && std::memcmp(shader.code, v.code, v.size) == 0) return true;
    return shader.code_size == v.original_size &&
        ComputeCRC32(static_cast<const uint8_t*>(shader.code), shader.code_size) == kCompositeHash;
}
constexpr uint32_t kMotionPixelHash = 0x9FA3C08F;
constexpr uint32_t kMaxRootParameters = 64;
constexpr uint64_t kBatchBytes = 144;
constexpr uint64_t kViewBytes = 3248;

struct Binding {
    uint32_t param = kMaxRootParameters;
    uint32_t offset = 0;
};
enum Input {
    kBatch, kView, kDepth, kColor, kMotion, kHistory0, kHistory1,
    kComposite0, kComposite1, kInstances, kBindingCount,
};
constexpr uint32_t kTaaMask = (1u << kComposite0) - 1;
enum class RestoreKind : uint8_t { Unsupported, Table, Cbv, Constants };
struct Layout {
    std::array<RestoreKind, kMaxRootParameters> restore_kind{};
    std::array<uint32_t, kMaxRootParameters> constant_count{};
    std::array<Binding, kBindingCount> bindings{};
    uint32_t parameter_count = 0;
    uint32_t found = 0;
    bool motion_draw_constants = false;
};

struct Slot {
    descriptor_type type{};
    resource image{};
    resource_view_desc view{};
    uint64_t generation = 0;
    buffer_range cbv{};
};
struct ConstantCopy {
    resource source{}, destination{};
    uint64_t source_offset = 0, destination_offset = 0, size = 0;
};
struct TaaConstants {
    buffer_range batch{}, view{};
    uint32_t phase = 0;
    std::shared_ptr<dirt5::Frame> frame;
    size_t transition_count = 0;
    uint32_t groups_x = 0, groups_y = 0;
};
struct BatchSample {
    dirt5::Rect history, render;
    std::array<float, 2> sample_offset{}, center_offset{};
    uint32_t phase = UINT32_MAX;
};
struct UploadSnapshot {
    BatchSample batch{};
    std::array<float, 2> projection_offset{};
    std::array<float, 4> camera_position{}, camera_forward{};
    uint64_t size = 0, generation = 0;
};
struct ReadyFrame {
    std::shared_ptr<dirt5::Frame> frame;
    float jitter_x = 0, jitter_y = 0;
    uint32_t phase = 0;
    std::array<float, 4> camera_position{}, camera_forward{};
    bool depth_readable = false;
    uint64_t submission_serial = 0;
    dirt5::Rect render, history;
    int preset = 0;
    bool instances_readable = false;
};
struct QueueTrace {
    std::unordered_map<uint64_t, std::unordered_map<uint64_t, UploadSnapshot>> uploads;
    unsigned matches = 0;
    std::unique_ptr<dirt5::BlurQueue> renderer;
    ReadyFrame ready, last;
    unsigned evaluated = 0, fallbacks = 0, resets = 0, depth_recoveries = 0;
    bool reset = true;
    std::chrono::steady_clock::time_point last_evaluation{};
};
struct __declspec(uuid("5D9B334E-6C82-4B10-A0A6-25BCBF8E57F1")) DeviceData {
    std::recursive_mutex mutex;
    std::unordered_map<uint64_t, std::vector<Slot>> heaps;
    std::unordered_map<uint64_t, uint64_t> generations;
    std::unordered_map<uint64_t, Layout> layouts;
    std::unordered_set<uint64_t> taa_pipelines;
    std::unordered_set<uint64_t> composite_pipelines;
    std::unordered_map<command_queue*, QueueTrace> trace_queues;
    std::vector<std::shared_ptr<dirt5::Staging>> staging_pool;
    command_queue* dlaa_queue = nullptr;
    uint64_t next_generation = 0;
    unsigned reports = 0;
    unsigned matches = 0;
};
struct Transition {
    resource image{};
    resource_usage before{};
    resource_usage after{};
    D3D12_RESOURCE_BARRIER_FLAGS flags = D3D12_RESOURCE_BARRIER_FLAG_NONE;
    bool whole_resource = false;
};
struct __declspec(uuid("9E2C17C1-368F-4526-B70B-351D5BA7C610")) ListData {
    pipeline_layout layout{};
    std::array<descriptor_table, kMaxRootParameters> tables{};
    std::array<buffer_range, kMaxRootParameters> root_cbvs{};
    pipeline_layout graphics_layout{};
    std::array<descriptor_table, kMaxRootParameters> graphics_tables{};
    bool taa = false;
    pipeline taa_pso{};
    bool composite = false;
    std::array<Transition, 32> barriers{};
    uint32_t barrier_count = 0;
    std::vector<std::variant<ConstantCopy, TaaConstants>> trace_commands;
    std::vector<Transition> native_transitions;
    resource final_history{};
    size_t composite_transition_count = 0;
    bool incomplete_transitions = false;
};

bool pass_through = false;
bool trace_jitter = false;
bool enable_blur = false;
std::atomic_int sharpening{0};
bool shader_dump_active = false;
bool shader_dump_pending = false;
std::mutex shader_dump_mutex;
std::unordered_set<uint64_t> shader_dump_seen;
std::wstring shader_dump_dir;

void DumpShader(const shader_desc& shader, bool pixel) {
    if (!shader_dump_active || !shader.code || !shader.code_size || shader.code_size > 32u * 1024u * 1024u) return;
    const auto crc = ComputeCRC32(static_cast<const uint8_t*>(shader.code), shader.code_size);
    const uint64_t key = (static_cast<uint64_t>(pixel) << 32) | crc;
    const std::scoped_lock lock(shader_dump_mutex);
    if (shader_dump_seen.contains(key)) return;
    wchar_t name[80]{};
    std::swprintf(name, std::size(name), L"%ls_%08X_%zu.cso", pixel ? L"ps" : L"cs", static_cast<unsigned>(crc), shader.code_size);
    const auto path = shader_dump_dir + L"\\" + name;
    HANDLE file = CreateFileW(path.c_str(), GENERIC_WRITE, FILE_SHARE_READ, nullptr, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (file == INVALID_HANDLE_VALUE) return;
    DWORD written = 0;
    const bool ok = WriteFile(file, shader.code, static_cast<DWORD>(shader.code_size), &written, nullptr) != FALSE && written == shader.code_size;
    CloseHandle(file);
    if (!ok) { DeleteFileW(path.c_str()); return; }
    shader_dump_seen.insert(key);
}
std::atomic_uint motion_view_range{0};
std::atomic_int motion_blur{1};
std::atomic_int motion_blur_intensity{150};
std::atomic_int motion_blur_length{100};
std::atomic_int motion_blur_quality{0};
std::atomic_int chromatic_aberration{0}, radial_blur_px{0};
std::atomic_int film0{0};
std::atomic_int film1{0};
std::atomic_int film2{0};
std::atomic_int film3{26};
std::atomic_int film4{3};
std::atomic_int dirtGrade[7]{};
std::atomic_int motion_blur_rejection{50};
std::atomic_int legacy_vehicle_guards{1};

constexpr char kSettingsSection[] = "DIRT5_STANDALONE_MOTION_BLUR";
constexpr char kSettingsTab[] = "Vector Motion Blur";
void LoadSettings() {
    native_sharpen_pending=false;
    reshade::get_config_value(nullptr,kSettingsSection,"NativeSharpening",native_sharpen_pending);
    native_sharpen_active=native_sharpen_pending;
    native_sharpen_patches.store(0);
    auto load = [](const char* name, std::atomic_int& value, int lo, int hi) {
        int v = value.load();
        reshade::get_config_value(nullptr, kSettingsSection, name, v);
        value.store(std::clamp(v,lo,hi));
    };
    load("Exposure",motion_blur,0,2);
    load("Intensity",motion_blur_intensity,0,400);
    load("Length",motion_blur_length,25,400);
    load("Quality",motion_blur_quality,0,1);
    load("Film0",film0,0,100);
    load("Film1",film1,0,100);
    load("Film2",film2,0,200);
    load("Film3",film3,0,63);
    load("Film4",film4,0,7);
    load("D5Grade0",dirtGrade[0],-20,20);
    load("D5Grade1",dirtGrade[1],-20,20);
    load("D5Grade2",dirtGrade[2],-20,20);
    load("D5Grade3",dirtGrade[3],-20,20);
    load("D5Grade4",dirtGrade[4],0,31);
    load("D5Grade5",dirtGrade[5],0,31);
    load("D5Grade6",dirtGrade[6],0,31);
    load("RadialBlurTenths",radial_blur_px,0,40);
    load("ChromaticAberration",chromatic_aberration,0,100);
    load("Rejection",motion_blur_rejection,0,100);
    load("LegacyVehicleGuards",legacy_vehicle_guards,0,1);
}
void DrawSettings(effect_runtime*) {
    ImGui::TextUnformatted("DIRT 5 Adaptive VMB2 - legacy guards toggle - Vector Motion Blur renderer");
    ImGui::TextUnformatted("Stock TAA supported; optional DLSS companion available.");
    if (OtherAddonPresent()) ImGui::TextUnformatted("Remove Dirt5DLSS.addon64 before using Vector Motion Blur.");
    if(ImGui::Checkbox("Native sharpening (restart required)",&native_sharpen_pending))
        reshade::set_config_value(nullptr,kSettingsSection,"NativeSharpening",native_sharpen_pending);
    ImGui::Text("Native CAS: %s (%u substitutions)",native_sharpen_active?"stock":"bypass requested",native_sharpen_patches.load());
    int exposure=motion_blur.load();
    const char* exposures[]{"Off","1/150 s","1/300 s"};
    if(ImGui::Combo("Shutter (live)",&exposure,exposures,3)){
        motion_blur.store(exposure);reshade::set_config_value(nullptr,kSettingsSection,"Exposure",exposure);
    }
    int quality=motion_blur_quality.load();
    if(ImGui::Combo("Motion blur quality",&quality,"Performance (8)\0Quality (16)\0")){
        motion_blur_quality.store(quality);reshade::set_config_value(nullptr,kSettingsSection,"Quality",quality);
    }
    auto slider=[](const char* label,const char* key,std::atomic_int& value,int lo,int hi,const char* format){
        int v=value.load();
        if(ImGui::SliderInt(label,&v,lo,hi,format,ImGuiSliderFlags_AlwaysClamp)){
            value.store(v);reshade::set_config_value(nullptr,kSettingsSection,key,v);
        }
    };
    slider("Mountain Morning","Film0",film0,0,100,"%d");
    slider("Rivals inspired","Film1",film1,0,100,"%d");
    slider("Added bloom","Film2",film2,0,200,"%d");
    slider("Bloom threshold x40","Film3",film3,0,63,"%d");
    slider("Bloom radius trim","Film4",film4,0,7,"%d");
    slider("Exposure EV x10","D5Grade0",dirtGrade[0],-20,20,"%d");
    slider("Contrast trim","D5Grade1",dirtGrade[1],-20,20,"%d");
    slider("Saturation trim","D5Grade2",dirtGrade[2],-20,20,"%d");
    slider("Temperature trim","D5Grade3",dirtGrade[3],-20,20,"%d");
    slider("Highlight rolloff","D5Grade4",dirtGrade[4],0,31,"%d");
    slider("Atmospheric haze","D5Grade5",dirtGrade[5],0,31,"%d");
    slider("Vignette","D5Grade6",dirtGrade[6],0,31,"%d");
    slider("Peripheral defocus (tenths of a pixel)","RadialBlurTenths",radial_blur_px,0,40,"%d");
    slider("Chromatic aberration","ChromaticAberration",chromatic_aberration,0,100,"%d%%");
    slider("Motion blur intensity","Intensity",motion_blur_intensity,0,400,"%d%%");
    slider("Maximum blur length (multiplier)","Length",motion_blur_length,25,400,"%d%%");
    slider("Motion / depth rejection","Rejection",motion_blur_rejection,0,100,"%d%%");
    bool guards=legacy_vehicle_guards.load()!=0;
    if(ImGui::Checkbox("Legacy vehicle / wheel / light guards",&guards)) {
        legacy_vehicle_guards.store(guards?1:0);
        reshade::set_config_value(nullptr,kSettingsSection,"LegacyVehicleGuards",guards?1:0);
    }
    ImGui::TextUnformatted("Off: adaptive velocity weighting remains; wheel spin exposure remains.");
    ImGui::TextUnformatted("Check ReShade.log for standalone blur submissions / guarded fallback.");
}


struct PendingSubmission {
    ID3D12CommandQueue* queue;
    ID3D12CommandList* list;
    DeviceData* device;
    command_queue* proxy;
    std::vector<std::shared_ptr<dirt5::Frame>> staged;
    ReadyFrame ready;
    resource final_history{};
    std::vector<resource> final_depth;
    bool taa = false;
    bool restore_verified = false;
    D3D12_RESOURCE_STATES history_post_state = D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE;
};
thread_local std::vector<PendingSubmission> pending;
std::mutex hook_mutex;
struct SubmissionOrder {
    std::recursive_mutex mutex;
    uint64_t serial = 0;
};
std::mutex submission_orders_mutex;
std::unordered_map<ID3D12CommandQueue*, std::shared_ptr<SubmissionOrder>> submission_orders;
void* execute_target = nullptr;
void* barrier_target = nullptr;
std::atomic_bool native_queue_hook_ready{false};
std::atomic_bool native_barrier_hook_ready{false};
dirt5::ExecuteLists original_execute = nullptr;
using ResourceBarrier = void (STDMETHODCALLTYPE*)(ID3D12GraphicsCommandList*, UINT, const D3D12_RESOURCE_BARRIER*);
ResourceBarrier original_barrier = nullptr;
struct ObservedBarriers {
    ID3D12GraphicsCommandList* list = nullptr;
    std::vector<D3D12_RESOURCE_BARRIER> barriers;
};
thread_local ObservedBarriers observed_barriers;

// Track only native game lists registered by ReShade. Do not change heaps.
struct NativeParam {
    D3D12_GPU_DESCRIPTOR_HANDLE table{};
    D3D12_GPU_VIRTUAL_ADDRESS cbv=0;
    std::array<UINT,64> constants{};
    uint64_t written=0;
};
struct NativeCompute {
    ID3D12RootSignature* root=nullptr;
    ID3D12PipelineState* pso=nullptr;
    std::array<NativeParam,kMaxRootParameters> params{};
};
std::mutex compute_mutex;
std::unordered_map<ID3D12GraphicsCommandList*,NativeCompute> compute_states;
std::atomic_bool capture_hooks_ready{false};
void* capture_targets[7]{};
using SetPsoFn=void(STDMETHODCALLTYPE*)(ID3D12GraphicsCommandList*,ID3D12PipelineState*);
using SetHeapsFn=void(STDMETHODCALLTYPE*)(ID3D12GraphicsCommandList*,UINT,ID3D12DescriptorHeap* const*);
using SetRootFn=void(STDMETHODCALLTYPE*)(ID3D12GraphicsCommandList*,ID3D12RootSignature*);
using SetTableFn=void(STDMETHODCALLTYPE*)(ID3D12GraphicsCommandList*,UINT,D3D12_GPU_DESCRIPTOR_HANDLE);
using SetCbvFn=void(STDMETHODCALLTYPE*)(ID3D12GraphicsCommandList*,UINT,D3D12_GPU_VIRTUAL_ADDRESS);
using SetConstantFn=void(STDMETHODCALLTYPE*)(ID3D12GraphicsCommandList*,UINT,UINT,UINT);
using SetConstantsFn=void(STDMETHODCALLTYPE*)(ID3D12GraphicsCommandList*,UINT,UINT,const void*,UINT);
SetPsoFn real_pso=nullptr;SetHeapsFn real_heaps=nullptr;SetRootFn real_root=nullptr;
SetTableFn real_table=nullptr;SetCbvFn real_cbv=nullptr;SetConstantFn real_constant=nullptr;SetConstantsFn real_constants=nullptr;
template<class F> void WithCompute(ID3D12GraphicsCommandList* l,F&& f){
    const std::scoped_lock lock(compute_mutex);
    if(auto i=compute_states.find(l);i!=compute_states.end())f(i->second);
}
void STDMETHODCALLTYPE CapturePso(ID3D12GraphicsCommandList* l,ID3D12PipelineState* p){
    real_pso(l,p);WithCompute(l,[&](auto& s){s.pso=p;});
}
void STDMETHODCALLTYPE CaptureHeaps(ID3D12GraphicsCommandList* l,UINT n,ID3D12DescriptorHeap* const* h){
    real_heaps(l,n,h);WithCompute(l,[](auto& s){for(auto& p:s.params)p.table={};});
}
void STDMETHODCALLTYPE CaptureRoot(ID3D12GraphicsCommandList* l,ID3D12RootSignature* r){
    real_root(l,r);WithCompute(l,[&](auto& s){if(s.root!=r){s.root=r;s.params={};}});
}
void STDMETHODCALLTYPE CaptureTable(ID3D12GraphicsCommandList* l,UINT i,D3D12_GPU_DESCRIPTOR_HANDLE v){
    real_table(l,i,v);WithCompute(l,[&](auto& s){if(i<s.params.size())s.params[i].table=v;});
}
void STDMETHODCALLTYPE CaptureCbv(ID3D12GraphicsCommandList* l,UINT i,D3D12_GPU_VIRTUAL_ADDRESS v){
    real_cbv(l,i,v);WithCompute(l,[&](auto& s){if(i<s.params.size())s.params[i].cbv=v;});
}
void STDMETHODCALLTYPE CaptureConstant(ID3D12GraphicsCommandList* l,UINT i,UINT v,UINT offset){
    real_constant(l,i,v,offset);WithCompute(l,[&](auto& s){if(i<s.params.size()&&offset<64){
        s.params[i].constants[offset]=v;s.params[i].written|=uint64_t(1)<<offset;}});
}
void STDMETHODCALLTYPE CaptureConstants(ID3D12GraphicsCommandList* l,UINT i,UINT n,const void* v,UINT offset){
    real_constants(l,i,n,v,offset);WithCompute(l,[&](auto& s){if(i<s.params.size()&&v&&offset<=64&&n<=64-offset){
        auto& p=s.params[i];std::memcpy(p.constants.data()+offset,v,n*sizeof(UINT));
        for(UINT k=0;k<n;++k)p.written|=uint64_t(1)<<(offset+k);}});
}


void STDMETHODCALLTYPE ExecuteHook(ID3D12CommandQueue* queue, UINT count, ID3D12CommandList* const* lists);
void STDMETHODCALLTYPE BarrierHook(ID3D12GraphicsCommandList* list, UINT count, const D3D12_RESOURCE_BARRIER* barriers) {
    original_barrier(list, count, barriers);
    observed_barriers.list = list;
    observed_barriers.barriers.clear();
    if (count) observed_barriers.barriers.assign(barriers, barriers + count);
}

bool InstallHook(void* target, void* detour, void** original, void** installed) {
    const std::scoped_lock lock(hook_mutex);
    if (*installed) return *installed == target;
    if (MH_CreateHook(target, detour, original) != MH_OK) return false;
    if (MH_EnableHook(target) != MH_OK) {
        MH_RemoveHook(target);
        return false;
    }
    *installed = target;
    return true;
}
bool InstallCaptureHooks(void** table){
    return InstallHook(table[25],reinterpret_cast<void*>(&CapturePso),reinterpret_cast<void**>(&real_pso),&capture_targets[0]) &&
        InstallHook(table[28],reinterpret_cast<void*>(&CaptureHeaps),reinterpret_cast<void**>(&real_heaps),&capture_targets[1]) &&
        InstallHook(table[29],reinterpret_cast<void*>(&CaptureRoot),reinterpret_cast<void**>(&real_root),&capture_targets[2]) &&
        InstallHook(table[31],reinterpret_cast<void*>(&CaptureTable),reinterpret_cast<void**>(&real_table),&capture_targets[3]) &&
        InstallHook(table[37],reinterpret_cast<void*>(&CaptureCbv),reinterpret_cast<void**>(&real_cbv),&capture_targets[4]) &&
        InstallHook(table[33],reinterpret_cast<void*>(&CaptureConstant),reinterpret_cast<void**>(&real_constant),&capture_targets[5]) &&
        InstallHook(table[35],reinterpret_cast<void*>(&CaptureConstants),reinterpret_cast<void**>(&real_constants),&capture_targets[6]);
}
template <class T, class H> T* Data(H* object) {
    return object->template get_private_data<T>();
}
template <class T, class H> void CreateData(H* object) {
    object->set_private_data(reinterpret_cast<const uint8_t*>(&__uuidof(T)), reinterpret_cast<uint64_t>(new T{}));
}
template <class T, class H> void DeleteData(H* object) {
    auto* data = Data<T>(object);
    object->set_private_data(reinterpret_cast<const uint8_t*>(&__uuidof(T)), 0);
    delete data;
}
template <class T> T* Native(resource object) {
    return reinterpret_cast<T*>(static_cast<uintptr_t>(object.handle));
}

void InitDevice(device* dev) {
    if (dev->get_api() != device_api::d3d12) return;
    if (OtherAddonPresent()) {
        reshade::log::message(reshade::log::level::warning,"[Dirt5MotionBlur] DLSS addon present; standalone hooks disabled.");
        return;
    }
    CreateData<DeviceData>(dev);
}
void DestroyDevice(device* dev) { DeleteData<DeviceData>(dev); }
void InitList(command_list* cmd) {
    if (!Data<DeviceData>(cmd->get_device())) return;
    CreateData<ListData>(cmd);
    if (enable_blur && cmd->get_native()) {
        // ID3D12GraphicsCommandList::ResourceBarrier in the COM vtable.
        auto* native=reinterpret_cast<ID3D12GraphicsCommandList*>(static_cast<uintptr_t>(cmd->get_native()));
        auto** table = *reinterpret_cast<void***>(static_cast<uintptr_t>(cmd->get_native()));
        if(InstallCaptureHooks(table)){
            {const std::scoped_lock lock(compute_mutex);compute_states.try_emplace(native);}
            if(!capture_hooks_ready.exchange(true))
                reshade::log::message(reshade::log::level::info,"[Dirt5MotionBlur] Native compute-state capture hooks ready.");
        }
        if (InstallHook(table[26], reinterpret_cast<void*>(&BarrierHook),
                        reinterpret_cast<void**>(&original_barrier), &barrier_target) &&
            !native_barrier_hook_ready.exchange(true)) {
            reshade::log::message(reshade::log::level::info, "[Dirt5MotionBlur] Native D3D12 barrier hook ready.");
        }
    }
}
void DestroyList(command_list* cmd) {
    {const std::scoped_lock lock(compute_mutex);compute_states.erase(reinterpret_cast<ID3D12GraphicsCommandList*>(static_cast<uintptr_t>(cmd->get_native())));}
    DeleteData<ListData>(cmd);
}
void InitDlaaQueue(command_queue* queue) {
    if (!Data<DeviceData>(queue->get_device()) || !queue->get_native()) return;
    auto* native = reinterpret_cast<ID3D12CommandQueue*>(static_cast<uintptr_t>(queue->get_native()));
    if (native->GetDesc().Type != D3D12_COMMAND_LIST_TYPE_DIRECT) return;
    // ID3D12CommandQueue::ExecuteCommandLists in the COM vtable.
    auto** table = *reinterpret_cast<void***>(native);
    if (!InstallHook(table[10], reinterpret_cast<void*>(&ExecuteHook),
                     reinterpret_cast<void**>(&original_execute), &execute_target)) return;
    {
        const std::scoped_lock lock(submission_orders_mutex);
        submission_orders.try_emplace(native, std::make_shared<SubmissionOrder>());
    }
    if (!native_queue_hook_ready.exchange(true)) {
        reshade::log::message(reshade::log::level::info, "[Dirt5MotionBlur] Native D3D12 queue hook ready.");
    }
}
void ResetList(command_list* cmd) {
    if (auto* list = Data<ListData>(cmd)) *list = {};
    WithCompute(reinterpret_cast<ID3D12GraphicsCommandList*>(static_cast<uintptr_t>(cmd->get_native())),[](auto& s){s={};});
}

void InitResource(device* dev, const resource_desc&, const subresource_data*, resource_usage, resource image) {
    if (auto* data = Data<DeviceData>(dev)) {
        const std::scoped_lock lock(data->mutex);
        data->generations[image.handle] = ++data->next_generation;
    }
}
void DestroyResource(device* dev, resource image) {
    if (auto* data = Data<DeviceData>(dev)) {
        const std::scoped_lock lock(data->mutex);
        data->generations.erase(image.handle);
        for (auto& [queue, trace] : data->trace_queues) trace.uploads.erase(image.handle);
    }
}

bool RecordConstantCopy(command_list* cmd, resource source, uint64_t source_offset,
                        resource destination, uint64_t destination_offset, uint64_t size) {
    if (auto* list = Data<ListData>(cmd); list && size != 0) {
        list->trace_commands.emplace_back(ConstantCopy{source, destination, source_offset, destination_offset, size});
    }
    return false;
}

UploadSnapshot ReadConstantCopy(const DeviceData& data, const ConstantCopy& copy) {
    const auto dest = data.generations.find(copy.destination.handle);
    if (dest == data.generations.end() || !data.generations.contains(copy.source.handle)) return {};
    auto* src = Native<ID3D12Resource>(copy.source);
    D3D12_HEAP_PROPERTIES heap{};
    if (FAILED(src->GetHeapProperties(&heap, nullptr))) return {};
    if (heap.Type != D3D12_HEAP_TYPE_UPLOAD &&
        !(heap.Type == D3D12_HEAP_TYPE_CUSTOM && heap.MemoryPoolPreference == D3D12_MEMORY_POOL_L0 &&
          (heap.CPUPageProperty == D3D12_CPU_PAGE_PROPERTY_WRITE_COMBINE ||
           heap.CPUPageProperty == D3D12_CPU_PAGE_PROPERTY_WRITE_BACK))) return {};
    const auto desc = src->GetDesc();
    if (desc.Dimension != D3D12_RESOURCE_DIMENSION_BUFFER || copy.source_offset > desc.Width ||
        copy.size > desc.Width - copy.source_offset) return {};
    const size_t offset = static_cast<size_t>(copy.source_offset);
    const D3D12_RANGE read{offset, offset + (copy.size == kBatchBytes ? 124u : 104u)};
    void* mapped = nullptr;
    if (FAILED(src->Map(0, &read, &mapped)) || !mapped) return {};
    const auto* bytes = static_cast<const uint8_t*>(mapped) + offset;
    UploadSnapshot snapshot;
    snapshot.size = copy.size;
    snapshot.generation = dest->second;
    if (copy.size == kBatchBytes) {
        // The TAA shader uses c0 to bound its history stores and c2 to clamp
        // its scene/depth taps. The render bounds are inclusive.
        static_assert(sizeof(dirt5::Rect) == 16);
        std::memcpy(&snapshot.batch.history, bytes, sizeof(dirt5::Rect));
        std::memcpy(snapshot.batch.sample_offset.data(), bytes + 24, sizeof(snapshot.batch.sample_offset));
        std::array<uint32_t, 4> bounds{};
        std::memcpy(bounds.data(), bytes + 32, sizeof(bounds));
        if (bounds[2] >= bounds[0] && bounds[3] >= bounds[1] &&
            bounds[2] < D3D12_REQ_TEXTURE2D_U_OR_V_DIMENSION && bounds[3] < D3D12_REQ_TEXTURE2D_U_OR_V_DIMENSION) {
            snapshot.batch.render = {bounds[0], bounds[1], {bounds[2] - bounds[0] + 1, bounds[3] - bounds[1] + 1}};
        }
        std::memcpy(snapshot.batch.center_offset.data(), bytes + 64, sizeof(snapshot.batch.center_offset));
        std::memcpy(&snapshot.batch.phase, bytes + 120, sizeof(snapshot.batch.phase));
    } else {
        std::memcpy(snapshot.projection_offset.data(), bytes + 96, sizeof(snapshot.projection_offset));
        std::memcpy(snapshot.camera_forward.data(), bytes + 32, sizeof(snapshot.camera_forward));
        std::memcpy(snapshot.camera_position.data(), bytes + 48, sizeof(snapshot.camera_position));
    }
    const D3D12_RANGE written{0, 0};
    src->Unmap(0, &written);
    return snapshot;
}

const UploadSnapshot* FindUpload(const DeviceData& data, const QueueTrace& trace,
                                  buffer_range binding, uint64_t size) {
    const auto live = data.generations.find(binding.buffer.handle);
    const auto buffer = trace.uploads.find(binding.buffer.handle);
    if (live == data.generations.end() || buffer == trace.uploads.end()) return nullptr;
    const auto sample = buffer->second.find(binding.offset);
    if (sample == buffer->second.end() || sample->second.size != size ||
        sample->second.generation != live->second) return nullptr;
    return &sample->second;
}

const char* ValidateJitter(const UploadSnapshot* batch, const UploadSnapshot* view,
                           uint32_t phase, float* x, float* y) {
    if (!batch || !view) return !batch ? (!view ? "missing-both" : "missing-batch") : "missing-view";
    const auto render = batch->batch.render;
    if (!render.size.width || !render.size.height) return "render-extent";
    if (batch->batch.phase != phase) return "history-phase";
    *x = batch->batch.sample_offset[0] - batch->batch.center_offset[0];
    *y = batch->batch.sample_offset[1] - batch->batch.center_offset[1];
    if (!(std::abs(*x) <= 0.5f && std::abs(*y) <= 0.5f)) return "sample-offset";
    const float projected_x = view->projection_offset[0] * (-0.5f * render.size.width);
    const float projected_y = view->projection_offset[1] * (0.5f * render.size.height);
    return std::abs(*x - projected_x) <= 0.001f && std::abs(*y - projected_y) <= 0.001f
        ? "verified" : "projection-mismatch";
}

bool PreservedAfterTaa(const ListData& list, resource input, size_t first) {
    if (list.incomplete_transitions || first > list.native_transitions.size()) return false;
    for (size_t i = first; i < list.native_transitions.size(); ++i) {
        const auto& transition = list.native_transitions[i];
        if (!transition.image.handle || transition.image == input) return false;
    }
    return true;
}

void TraceSubmission(command_queue* queue, command_list* cmd) {
    auto* list = Data<ListData>(cmd);
    if (!list || (list->trace_commands.empty() && !list->final_history.handle)) return;
    auto* data = Data<DeviceData>(cmd->get_device());
    const std::scoped_lock lock(data->mutex);
    auto& trace = data->trace_queues[queue];
    PendingSubmission submission{
        reinterpret_cast<ID3D12CommandQueue*>(static_cast<uintptr_t>(queue->get_native())),
        reinterpret_cast<ID3D12CommandList*>(static_cast<uintptr_t>(cmd->get_native())), data, queue};
    // Keep copies by submission order. Recording runs on several worker threads.
    for (const auto& entry : list->trace_commands) {
        if (const auto* copy = std::get_if<ConstantCopy>(&entry)) {
            if (const auto buffer = trace.uploads.find(copy->destination.handle); buffer != trace.uploads.end()) {
                std::erase_if(buffer->second, [&](const auto& sample) {
                    const uint64_t start = sample.first;
                    const uint64_t write = copy->destination_offset;
                    return write <= start ? start - write < copy->size : write - start < sample.second.size;
                });
            }
            if (copy->size == kBatchBytes || copy->size == kViewBytes) {
                const auto sample = ReadConstantCopy(*data, *copy);
                if (sample.size) trace.uploads[copy->destination.handle][copy->destination_offset] = sample;
            }
            continue;
        }
        const auto& taa = std::get<TaaConstants>(entry);
        const auto* batch = FindUpload(*data, trace, taa.batch, kBatchBytes);
        const auto* view = FindUpload(*data, trace, taa.view, kViewBytes);
        float x = 0, y = 0;
        const char* status = ValidateJitter(batch, view, taa.phase, &x, &y);
        if (taa.frame && std::strcmp(status, "verified") == 0) {
            const auto render = batch->batch.render;
            const auto history = batch->batch.history;
            if (!render.Fits(taa.frame->staging->color_size) || !render.Fits(taa.frame->staging->motion_size) ||
                !render.Fits(dirt5::Size(taa.frame->depth.Get())) || !history.Fits(dirt5::Size(taa.frame->history.Get())) ||
                taa.groups_x != (history.size.width + 15) / 16 || taa.groups_y != (history.size.height + 7) / 8) {
                status = "render-or-history-bounds";
            }
        }
        if (enable_blur) {
            submission.taa = true;
            submission.ready = {};
            if (taa.frame) {
                submission.staged.push_back(taa.frame);
                const auto history = reinterpret_cast<uintptr_t>(taa.frame->history.Get());
                for (auto it = list->native_transitions.rbegin(); it != list->native_transitions.rend(); ++it) {
                    if (it->image.handle != history) continue;
                    if (it->whole_resource && it->flags == D3D12_RESOURCE_BARRIER_FLAG_NONE &&
                        it->before == resource_usage::unordered_access &&
                        it->after == resource_usage::shader_resource_non_pixel && std::strcmp(status, "verified") == 0) {
                        submission.ready = {taa.frame, x, y, taa.phase, view->camera_position, view->camera_forward};
                        submission.ready.render = batch->batch.render;
                        submission.ready.history = batch->batch.history;
                        const resource depth{reinterpret_cast<uintptr_t>(taa.frame->depth.Get())};
                        submission.ready.depth_readable = PreservedAfterTaa(*list, depth, taa.transition_count);
                        if (taa.frame->instances) {
                            const resource instances{reinterpret_cast<uintptr_t>(taa.frame->instances.Get())};
                            submission.ready.instances_readable = PreservedAfterTaa(*list, instances, taa.transition_count);
                        }
                    }
                    break;
                }
            }
        }
        const auto match = ++trace.matches;
        if (match <= 24 || match % 600 == 0) {
            char line[300];
            const auto render = batch ? batch->batch.render : dirt5::Rect{};
            const auto history = batch ? batch->batch.history : dirt5::Rect{};
            std::snprintf(line, sizeof(line), "[Dirt5MotionBlur] Jitter submit #%u phase=%u status=%s offset=(%.6f,%.6f) batch=%s view=%s render=%ux%u history=%ux%u",
                          match, taa.phase, status, x, y, batch ? "found" : "missing", view ? "found" : "missing",
                          render.size.width, render.size.height, history.size.width, history.size.height);
            reshade::log::message(reshade::log::level::info, line);
        }
        trace.uploads.clear();
    }
    if (!enable_blur || !native_queue_hook_ready.load() || (!submission.taa && !list->final_history.handle)) return;
    if (list->final_history.handle) {
        submission.final_history = list->final_history;
        // A single complete composite list must leave history in a known
        // read-only state; otherwise do not temporarily modify the history.
        bool safe = !list->incomplete_transitions;
        auto usage = resource_usage::shader_resource_pixel;
        for(size_t i=list->composite_transition_count;i<list->native_transitions.size();++i){
            const auto& t=list->native_transitions[i];
            if(!t.image.handle){safe=false;break;}
            if(t.image!=list->final_history)continue;
            if(!t.whole_resource||t.flags!=D3D12_RESOURCE_BARRIER_FLAG_NONE||t.before!=usage||
               (t.after!=resource_usage::shader_resource_pixel &&
                t.after!=resource_usage::shader_resource_non_pixel &&
                t.after!=resource_usage::shader_resource)){safe=false;break;}
            usage=t.after;
        }
        submission.restore_verified=safe;
        if(usage==resource_usage::shader_resource_non_pixel) submission.history_post_state=D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE;
        else if(usage==resource_usage::shader_resource) submission.history_post_state=D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE|D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE;
        constexpr auto depth_read = resource_usage::depth_stencil_read | resource_usage::shader_resource;
        for (size_t i = list->composite_transition_count; i < list->native_transitions.size(); ++i) {
            const auto& transition = list->native_transitions[i];
            if (!transition.whole_resource || transition.flags != D3D12_RESOURCE_BARRIER_FLAG_NONE ||
                transition.before != depth_read || transition.after != resource_usage::depth_stencil_write) continue;
            bool earlier = false;
            for (size_t j = 0; j < i; ++j) earlier |= list->native_transitions[j].image == transition.image;
            if (!earlier) submission.final_depth.push_back(transition.image);
        }
    }
    pending.push_back(std::move(submission));
}

void DestroyTraceQueue(command_queue* queue) {
    if (enable_blur) {
        const std::scoped_lock lock(submission_orders_mutex);
        submission_orders.erase(reinterpret_cast<ID3D12CommandQueue*>(static_cast<uintptr_t>(queue->get_native())));
    }
    if (auto* data = Data<DeviceData>(queue->get_device())) {
        const std::scoped_lock lock(data->mutex);
        if (data->dlaa_queue == queue) data->dlaa_queue = nullptr;
        data->trace_queues.erase(queue);
    }
}

bool CameraCut(const ReadyFrame& previous, const ReadyFrame& current) {
    float distance_squared = 0, direction_dot = 0;
    for (size_t i = 0; i < 3; ++i) {
        const float delta = current.camera_position[i] - previous.camera_position[i];
        distance_squared += delta * delta;
        direction_dot += current.camera_forward[i] * previous.camera_forward[i];
    }
    return !(distance_squared <= 9.0f && direction_dot >= 0.94f) || current.phase == previous.phase;
}

void STDMETHODCALLTYPE ExecuteHook(ID3D12CommandQueue* queue, UINT count, ID3D12CommandList* const* lists) {
    std::shared_ptr<SubmissionOrder> order;
    {
        const std::scoped_lock lock(submission_orders_mutex);
        if (const auto found = submission_orders.find(queue); found != submission_orders.end()) order = found->second;
    }
    std::unique_lock<std::recursive_mutex> queue_lock;
    uint64_t serial = 0;
    if (order) {
        queue_lock = std::unique_lock(order->mutex);
        if (count) ++order->serial;
        serial = order->serial;
    }
    std::vector<PendingSubmission> batch;
    if (!pending.empty()) {
        for (UINT i = 0; i < count; ++i) {
            const auto found = std::find_if(pending.begin(), pending.end(), [&](const PendingSubmission& entry) {
                return entry.queue == queue && entry.list == lists[i];
            });
            if (found == pending.end()) continue;
            batch.push_back(std::move(*found));
            pending.erase(found);
        }
    }
    if (batch.empty()) {
        original_execute(queue, count, lists);
        return;
    }
    auto& data = *batch.front().device;
    const std::scoped_lock lock(data.mutex);
    auto* proxy = batch.front().proxy;
    auto& trace = data.trace_queues[proxy];
    const bool contains_taa = std::any_of(batch.begin(), batch.end(), [](const auto& entry) { return entry.taa; });
    if (!data.dlaa_queue && contains_taa && queue->GetDesc().Type == D3D12_COMMAND_LIST_TYPE_DIRECT) data.dlaa_queue = proxy;
    if (data.dlaa_queue != proxy) {
        original_execute(queue, count, lists);
        for (const auto& entry : batch) {
            for (const auto& frame : entry.staged) {
                if (!trace.renderer) trace.renderer = std::make_unique<dirt5::BlurQueue>();
                trace.renderer->Track(queue, frame);
            }
        }
        return;
    }
    if (!trace.renderer) trace.renderer = std::make_unique<dirt5::BlurQueue>();
    bool consumed = false, submitted = false;
    for (const auto& entry : batch) {
        if (!entry.final_history.handle || consumed) continue;
        consumed = true;
        auto& ready = trace.ready;
        const char* failure = nullptr;
        if (entry.list != lists[0]) failure = "composite not first in batch";
        else if (contains_taa) failure = "TAA and composite in one submission";
        else if (!entry.restore_verified) failure = "unverified history restore state";
        else if (!ready.frame) failure = "no staged frame with verified jitter";
        else if (reinterpret_cast<uintptr_t>(ready.frame->history.Get()) != entry.final_history.handle) failure = "history mismatch";
        else {
            const resource depth{reinterpret_cast<uintptr_t>(ready.frame->depth.Get())};
            const bool composite_depth = std::find(entry.final_depth.begin(), entry.final_depth.end(), depth) != entry.final_depth.end();
            const bool preceding_taa_depth = ready.depth_readable && ready.submission_serial && serial == ready.submission_serial + 1;
            if (!composite_depth && !preceding_taa_depth) failure = "depth state";
        }
        if (!failure) {
            const bool reset = trace.reset || trace.last.render != ready.render || trace.last.history != ready.history || CameraCut(trace.last,ready);
            const auto now = std::chrono::steady_clock::now();
            const float frame_seconds = std::chrono::duration<float>(now-trace.last_evaluation).count();
            const int exposure=motion_blur.load();
            float scale=0.0f;
            if(!reset && exposure && frame_seconds>0.0f && frame_seconds<=0.1f)
                scale=std::min(1.0f,(exposure==1?1.0f/150.0f:1.0f/300.0f)*float(motion_blur_intensity.load())/100.0f/frame_seconds);
            if(scale>0.0f || trace.renderer->CompanionAvailable()) {
                submitted=trace.renderer->Run(queue,original_execute,ready.frame,ready.render,ready.history,
                    entry.history_post_state,count,lists,ready.instances_readable && serial == ready.submission_serial + 1,scale,float(motion_blur_length.load())/100.0f,
                    motion_blur_quality.load()?16u:8u,(static_cast<UINT>(motion_blur_rejection.load()) | (static_cast<UINT>(dirtGrade[0].load()+20)<<8) | (static_cast<UINT>(dirtGrade[1].load()+20)<<14) | (static_cast<UINT>(dirtGrade[2].load()+20)<<20) | (static_cast<UINT>(dirtGrade[3].load()+20)<<26)),(static_cast<UINT>(chromatic_aberration.load()) | (static_cast<UINT>(radial_blur_px.load())<<8) | (static_cast<UINT>(dirtGrade[4].load())<<16) | (static_cast<UINT>(dirtGrade[5].load())<<21) | (static_cast<UINT>(dirtGrade[6].load())<<26)),((legacy_vehicle_guards.load()?0u:1u)|(static_cast<UINT>(film0.load())<<1)|(static_cast<UINT>(film1.load())<<8)|(static_cast<UINT>(film2.load())<<15)|(static_cast<UINT>(film3.load())<<23)|(static_cast<UINT>(film4.load())<<29)),ready.jitter_x,ready.jitter_y,reset);
                if(!submitted && scale>0.0f) failure="standalone renderer or evaluation slot unavailable";
                else if(submitted) {
                    ++trace.evaluated;
                    if(trace.evaluated<=10||trace.evaluated%600==0) {
                        char line[180];
                        std::snprintf(line,sizeof(line),"[Dirt5MotionBlur] Vector Motion Blur blur submitted #%u; clean TAA history restored; motion=%s.",trace.evaluated,ready.frame->shader_captured?"TAA-shader-capture":"staged-copy");
                        reshade::log::message(reshade::log::level::info,line);
                    }
                }
            }
            trace.last_evaluation=now;
            trace.last=ready;trace.last.frame.reset();trace.reset=false;
        }
        if(failure) {
            trace.reset=true;
            if(++trace.fallbacks<=12||trace.fallbacks%600==0) {
                char line[180];
                std::snprintf(line,sizeof(line),"[Dirt5MotionBlur] Stock TAA unchanged: %s (batch=%u).",failure,count);
                reshade::log::message(reshade::log::level::info,line);
            }
        }
        ready={};
    }
    if(!submitted) original_execute(queue,count,lists);
    if (contains_taa) {
        if (trace.ready.frame) {
            trace.reset = true;
            if (++trace.fallbacks <= 10) {
                reshade::log::message(reshade::log::level::info,
                    "[Dirt5MotionBlur] Stock TAA: no matching composite submission.");
            }
        }
        for (const auto& entry : batch) {
            if (!entry.taa) continue;
            trace.ready = entry.list == lists[count - 1] ? entry.ready : ReadyFrame{};
            trace.ready.submission_serial = serial;
            for (const auto& frame : entry.staged) {
                if (!trace.renderer->Track(queue, frame)) trace.ready = {};
            }
        }
    }
}

Slot ReadSlot(device* dev, const DeviceData& data, descriptor_table table, uint32_t binding) {
    if (!table.handle) return {};
    descriptor_heap heap{};
    uint32_t index = 0;
    dev->get_descriptor_heap_offset(table, binding, 0, &heap, &index);
    const auto found = data.heaps.find(heap.handle);
    if (found == data.heaps.end() || index >= found->second.size()) return {};
    const auto slot = found->second[index];
    if (slot.image.handle) {
        const auto live = data.generations.find(slot.image.handle);
        if (live == data.generations.end() || live->second != slot.generation) return {};
    }
    return slot;
}

bool UpdateDescriptors(device* dev, uint32_t count, const descriptor_table_update* updates) {
    auto* data = Data<DeviceData>(dev);
    if (!data) return false;
    const std::scoped_lock lock(data->mutex);
    for (uint32_t i = 0; i < count; ++i) {
        const auto& update = updates[i];
        if (!update.table.handle || update.array_offset || !update.count) continue;
        descriptor_heap heap{};
        uint32_t first = 0;
        dev->get_descriptor_heap_offset(update.table, update.binding, 0, &heap, &first);
        if (!heap.handle) continue;
        auto& slots = data->heaps[heap.handle];
        if (slots.size() < size_t(first) + update.count) slots.resize(size_t(first) + update.count);
        for (uint32_t n = 0; n < update.count; ++n) {
            auto& slot = slots[first + n];
            slot = {};
            slot.type = update.type;
            if (update.type == descriptor_type::constant_buffer) {
                slot.cbv = static_cast<const buffer_range*>(update.descriptors)[n];
            } else if (update.type == descriptor_type::buffer_shader_resource_view ||
                       update.type == descriptor_type::texture_shader_resource_view ||
                       update.type == descriptor_type::texture_unordered_access_view) {
                const auto view = static_cast<const resource_view*>(update.descriptors)[n];
                if (!view.handle) continue;
                slot.image = dev->get_resource_from_view(view);
                if (const auto live = data->generations.find(slot.image.handle); live != data->generations.end()) {
                    slot.generation = live->second;
                    slot.view = dev->get_resource_view_desc(view);
                }
            }
        }
    }
    return false;
}

bool CopyDescriptors(device* dev, uint32_t count, const descriptor_table_copy* copies) {
    auto* data = Data<DeviceData>(dev);
    if (!data) return false;
    const std::scoped_lock lock(data->mutex);
    for (uint32_t i = 0; i < count; ++i) {
        const auto& copy = copies[i];
        if (!copy.source_table.handle || !copy.dest_table.handle || !copy.count ||
            copy.source_array_offset || copy.dest_array_offset) continue;
        descriptor_heap source{}, dest{};
        uint32_t src_index = 0, dst_index = 0;
        dev->get_descriptor_heap_offset(copy.source_table, copy.source_binding, 0, &source, &src_index);
        dev->get_descriptor_heap_offset(copy.dest_table, copy.dest_binding, 0, &dest, &dst_index);
        if (!source.handle || !dest.handle) continue;
        auto& target = data->heaps[dest.handle];
        if (target.size() < size_t(dst_index) + copy.count) target.resize(size_t(dst_index) + copy.count);
        const auto found = data->heaps.find(source.handle);
        for (uint32_t n = 0; n < copy.count; ++n) {
            target[dst_index + n] = found != data->heaps.end() && src_index + n < found->second.size()
                ? found->second[src_index + n] : Slot{};
        }
    }
    return false;
}

Layout ResolveLayout(uint32_t count, const pipeline_layout_param* params) {
    Layout result;
    result.parameter_count = count;
    if (!params) return result;
    if (count && params[0].type == pipeline_layout_param_type::push_constants) {
        const auto& constants = params[0].push_constants;
        result.motion_draw_constants = constants.dx_register_index == 0 && constants.dx_register_space == 0 &&
            constants.count == 2 && (constants.visibility & shader_stage::pixel) != 0;
    }
    struct Register {
        descriptor_type type;
        uint32_t index;
        uint32_t space;
    };
    constexpr std::array<Register, kBindingCount> registers{{
        {descriptor_type::constant_buffer, 1, 0},
        {descriptor_type::constant_buffer, 0, 1},
        {descriptor_type::shader_resource_view, 0, 0},
        {descriptor_type::shader_resource_view, 6, 0},
        {descriptor_type::shader_resource_view, 7, 0},
        {descriptor_type::unordered_access_view, 0, 26},
        {descriptor_type::unordered_access_view, 1, 26},
        {descriptor_type::shader_resource_view, 4, 79},
        {descriptor_type::shader_resource_view, 5, 79},
        {descriptor_type::shader_resource_view, 31, 512},
    }};
    auto match = [&](uint32_t param, const descriptor_range& range, bool root_cbv) {
        for (uint32_t i = 0; i < registers.size(); ++i) {
            const auto& expected = registers[i];
            const auto stage = i == kComposite0 || i == kComposite1 ? shader_stage::pixel : shader_stage::compute;
            if ((range.visibility & stage) == 0 || (i == kBatch) != root_cbv || range.type != expected.type ||
                range.dx_register_space != expected.space || expected.index < range.dx_register_index) continue;
            const uint32_t delta = expected.index - range.dx_register_index;
            if (delta >= range.count || range.binding > UINT32_MAX - delta) continue;
            if (result.found & (1u << i)) {
                // Ambiguous bindings must never be used for a write.
                result.bindings[i] = {};
            } else {
                result.found |= 1u << i;
                result.bindings[i] = {param, range.binding + delta};
            }
        }
    };
    for (uint32_t i = 0; i < count && i < kMaxRootParameters; ++i) {
        const auto& param = params[i];
        if(param.type==pipeline_layout_param_type::descriptor_table || param.type==pipeline_layout_param_type::descriptor_table_with_flags)
            result.restore_kind[i]=RestoreKind::Table;
        else if(param.type==pipeline_layout_param_type::push_descriptors && param.push_descriptors.type==descriptor_type::constant_buffer && param.push_descriptors.count==1)
            result.restore_kind[i]=RestoreKind::Cbv;
        else if(param.type==pipeline_layout_param_type::push_descriptors_with_ranges_and_flags &&
            param.descriptor_table_with_flags.count==1 &&
            param.descriptor_table_with_flags.ranges[0].type==descriptor_type::constant_buffer &&
            param.descriptor_table_with_flags.ranges[0].count==1)
            result.restore_kind[i]=RestoreKind::Cbv;
        else if(param.type==pipeline_layout_param_type::push_constants){
            result.restore_kind[i]=RestoreKind::Constants;result.constant_count[i]=param.push_constants.count;
        }
        if (param.type == pipeline_layout_param_type::push_descriptors) {
            match(i, param.push_descriptors, true);
        } else if (param.type == pipeline_layout_param_type::descriptor_table) {
            for (uint32_t n = 0; n < param.descriptor_table.count; ++n) {
                match(i, param.descriptor_table.ranges[n], false);
            }
        } else if (param.type == pipeline_layout_param_type::descriptor_table_with_flags) {
            const auto& table = param.descriptor_table_with_flags;
            for (uint32_t n = 0; n < table.count; ++n) match(i, table.ranges[n], false);
        } else if (param.type == pipeline_layout_param_type::push_descriptors_with_ranges_and_flags) {
            const auto& root = param.descriptor_table_with_flags;
            if (root.count == 1) match(i, root.ranges[0], true);
        }
    }
    result.found = 0;
    for (uint32_t i = 0; i < result.bindings.size(); ++i) {
        if (result.bindings[i].param != kMaxRootParameters) result.found |= 1u << i;
    }
    return result;
}

void InitLayout(device* dev, uint32_t count, const pipeline_layout_param* p, pipeline_layout layout) {
    auto* data = Data<DeviceData>(dev);
    if (!data) return;
    const std::scoped_lock lock(data->mutex);
    data->layouts.insert_or_assign(layout.handle, ResolveLayout(count, p));
}
void DestroyLayout(device* dev, pipeline_layout layout) {
    if (auto* data = Data<DeviceData>(dev)) {
        const std::scoped_lock lock(data->mutex);
        data->layouts.erase(layout.handle);
    }
}

bool CreatePipeline(device* dev, pipeline_layout layout, uint32_t count, const pipeline_subobject* objects) {
    shader_desc* pixel = nullptr;
    bool motion_target = false;
    for (uint32_t i = 0; i < count; ++i) {
        const auto& object = objects[i];
        if (object.count != 1 || !object.data) continue;
        if (object.type == pipeline_subobject_type::pixel_shader) {
            pixel = static_cast<shader_desc*>(object.data);
        } else if (object.type == pipeline_subobject_type::render_target_formats) {
            motion_target = *static_cast<const format*>(object.data) == format::r16g16b16a16_float;
        }
    }
    if (pixel && pixel->code && !native_sharpen_active) {
        for (const auto& v : kNativeSharpVariants) {
            if (pixel->code_size != v.original_size ||
                ComputeCRC32(static_cast<const uint8_t*>(pixel->code), pixel->code_size) != v.hash) continue;
            pixel->code = v.code;
            pixel->code_size = v.size;
            ++native_sharpen_patches;
            char line[128];
            std::snprintf(line, sizeof(line), "[Dirt5MotionBlur] Native sharpening bypass substituted PS %08X.", static_cast<unsigned>(v.hash));
            reshade::log::message(reshade::log::level::info, line);
            return true;
        }
    }
    if (!motion_target || !pixel || !pixel->code || pixel->code_size != 5067 ||
        ComputeCRC32(static_cast<const uint8_t*>(pixel->code), pixel->code_size) != kMotionPixelHash) return false;
    auto* data = Data<DeviceData>(dev);
    if (!data) return false;
    const std::scoped_lock lock(data->mutex);
    const auto root = data->layouts.find(layout.handle);
    if (root == data->layouts.end() || !root->second.motion_draw_constants) return false;
    pixel->code = kMotionIdPS;
    pixel->code_size = sizeof(kMotionIdPS);
    static std::once_flag reported;
    std::call_once(reported, [] {
        reshade::log::message(reshade::log::level::info, "[Dirt5MotionBlur] Enabled motion surface IDs in MotionVectors_PS.");
    });
    return true;
}

void InitPipeline(device* dev, pipeline_layout, uint32_t count,
                  const pipeline_subobject* objects, pipeline pso) {
    if (shader_dump_active) {
        for (uint32_t i = 0; i < count; ++i) {
            const bool pixel = objects[i].type == pipeline_subobject_type::pixel_shader;
            if ((!pixel && objects[i].type != pipeline_subobject_type::compute_shader) || objects[i].count != 1 || !objects[i].data) continue;
            DumpShader(*static_cast<const shader_desc*>(objects[i].data), pixel);
        }
    }
    auto* data = Data<DeviceData>(dev);
    if (!data) return;
    for (uint32_t i = 0; i < count; ++i) {
        if (objects[i].count != 1 || !objects[i].data ||
            (objects[i].type != pipeline_subobject_type::compute_shader &&
             (!enable_blur || objects[i].type != pipeline_subobject_type::pixel_shader))) continue;
        const auto& shader = *static_cast<const shader_desc*>(objects[i].data);
        if (objects[i].type == pipeline_subobject_type::pixel_shader) {
            if (IsOriginalOrPatchedComposite(shader)) {
                const std::scoped_lock lock(data->mutex);
                data->composite_pipelines.insert(pso.handle);
                reshade::log::message(reshade::log::level::info, "[Dirt5MotionBlur] Found HistoryToBackBufferPSMain 41177900.");
            }
            continue;
        }
        if (shader.code_size != 16828 || !shader.code ||
            ComputeCRC32(static_cast<const uint8_t*>(shader.code), shader.code_size) != kTaaHash) continue;
        const std::scoped_lock lock(data->mutex);
        data->taa_pipelines.insert(pso.handle);
        reshade::log::message(reshade::log::level::info, "[Dirt5MotionBlur] Found UpdateHistoryBufferCS F35783D3.");
    }
}

void DestroyPipeline(device* dev, pipeline pso) {
    if (auto* data = Data<DeviceData>(dev)) {
        const std::scoped_lock lock(data->mutex);
        data->taa_pipelines.erase(pso.handle);
        data->composite_pipelines.erase(pso.handle);
    }
}
void BindPipeline(command_list* cmd, pipeline_stage stages, pipeline pso) {
    auto* list = Data<ListData>(cmd);
    if (!list) return;
    auto* data = Data<DeviceData>(cmd->get_device());
    const std::scoped_lock lock(data->mutex);
    if ((stages & pipeline_stage::compute_shader) != 0) {list->taa = data->taa_pipelines.contains(pso.handle);list->taa_pso=pso;}
    if (enable_blur && (stages & pipeline_stage::pixel_shader) != 0) {
        list->composite = data->composite_pipelines.contains(pso.handle);
    }
}

void SetLayout(ListData* list, pipeline_layout layout) {
    if (list->layout == layout) return;
    list->layout = layout;
    list->tables = {};
    list->root_cbvs = {};
}
void BindTables(command_list* cmd, shader_stage stages, pipeline_layout layout, uint32_t first,
                uint32_t count, const descriptor_table* tables, uint32_t dynamic_offset_count, const uint32_t*) {
    auto* list = Data<ListData>(cmd);
    if (!list) return;
    auto bind = [&](auto& slots) {
        for (uint32_t i = 0; first < slots.size() && i < count && i < slots.size() - first; ++i) {
            slots[first + i] = dynamic_offset_count == 0 ? tables[i] : descriptor_table{};
        }
    };
    if ((stages & shader_stage::compute) != 0) {
        SetLayout(list, layout);
        bind(list->tables);
    }
    if (enable_blur && (stages & shader_stage::pixel) != 0) {
        if (list->graphics_layout != layout) {
            list->graphics_layout = layout;
            list->graphics_tables = {};
        }
        bind(list->graphics_tables);
    }
}
void BindRootDescriptors(command_list* cmd, shader_stage stages, pipeline_layout layout,
                         uint32_t param, const descriptor_table_update& update) {
    auto* list = Data<ListData>(cmd);
    if (!list || (stages & shader_stage::compute) == 0) return;
    SetLayout(list, layout);
    if (param < list->root_cbvs.size()) {
        list->root_cbvs[param] = update.type == descriptor_type::constant_buffer && update.count == 1
            ? *static_cast<const buffer_range*>(update.descriptors) : buffer_range{};
    }
}

void Barriers(command_list* cmd, uint32_t count, const resource* images,
              const resource_usage* before, const resource_usage* after) {
    auto* list = Data<ListData>(cmd);
    if (!list) return;
    list->barrier_count = count <= list->barriers.size() ? count : 0;
    const bool observed = enable_blur && observed_barriers.barriers.size() == count &&
        observed_barriers.list == reinterpret_cast<ID3D12GraphicsCommandList*>(static_cast<uintptr_t>(cmd->get_native()));
    for (uint32_t i = 0; i < list->barrier_count; ++i) {
        list->barriers[i] = {images[i], before[i], after[i]};
    }
    if (!enable_blur) return;
    if (!observed) {
        if (count) list->incomplete_transitions = true;
        return;
    }
    for (uint32_t i = 0; i < count; ++i) {
        const auto& native = observed_barriers.barriers[i];
        if (native.Type == D3D12_RESOURCE_BARRIER_TYPE_ALIASING) {
            // A wildcard aliasing barrier can affect any depth resource.
            const resource from{reinterpret_cast<uintptr_t>(native.Aliasing.pResourceBefore)};
            const resource to{reinterpret_cast<uintptr_t>(native.Aliasing.pResourceAfter)};
            list->native_transitions.push_back({from});
            list->native_transitions.push_back({to});
            continue;
        }
        if (native.Type != D3D12_RESOURCE_BARRIER_TYPE_TRANSITION) continue;
        if (reinterpret_cast<uintptr_t>(native.Transition.pResource) != images[i].handle) {
            list->incomplete_transitions = true;
            continue;
        }
        const Transition transition{images[i], before[i], after[i], native.Flags,
            native.Transition.Subresource == D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES};
        if (i < list->barrier_count) list->barriers[i] = transition;
        list->native_transitions.push_back(transition);
    }
    observed_barriers.barriers.clear();
}

bool HasTransition(const ListData& list, resource image, resource_usage before, resource_usage after) {
    if (!image.handle) return false;
    for (uint32_t i = 0; i < list.barrier_count; ++i) {
        const auto& barrier = list.barriers[i];
        if (barrier.image == image && barrier.before == before && barrier.after == after) return true;
    }
    return false;
}

bool IsColor(const Slot& slot, descriptor_type type) {
    if (!slot.image.handle || slot.type != type || slot.view.type != resource_view_type::texture_2d ||
        slot.view.format != format::r11g11b10_float || slot.view.texture.first_level != 0 ||
        (slot.view.texture.levels != 1 && slot.view.texture.levels != UINT32_MAX)) return false;
    const auto desc = Native<ID3D12Resource>(slot.image)->GetDesc();
    return desc.Dimension == D3D12_RESOURCE_DIMENSION_TEXTURE2D && desc.Format == DXGI_FORMAT_R11G11B10_FLOAT &&
        desc.DepthOrArraySize == 1 && desc.MipLevels == 1 && desc.SampleDesc.Count == 1;
}

bool IsTexture(ID3D12Resource* image, DXGI_FORMAT format) {
    if (!image) return false;
    const auto desc = image->GetDesc();
    return desc.Dimension == D3D12_RESOURCE_DIMENSION_TEXTURE2D && desc.Format == format && desc.MipLevels == 1 &&
        desc.DepthOrArraySize == 1 && desc.SampleDesc.Count == 1;
}

// Return a reason without recording commands unless the entire original
// compute root state is available. The existing GPU heap remains bound.
const char* CaptureMotionAtTaa(DeviceData& data,const ListData& list,ID3D12GraphicsCommandList* native,
                               dirt5::Frame& frame,ID3D12Resource* source){
    if(!capture_hooks_ready.load())return "compute hooks unavailable";
    const auto known=data.layouts.find(list.layout.handle);
    if(known==data.layouts.end())return "unknown compute layout";
    const auto& layout=known->second;
    if(!layout.parameter_count || layout.parameter_count>kMaxRootParameters)return "root parameter count";
    NativeCompute state;bool found=false;
    WithCompute(native,[&](auto& s){state=s;found=true;});
    if(!found || !state.root || !state.pso ||
       reinterpret_cast<uintptr_t>(state.root)!=list.layout.handle ||
       reinterpret_cast<uintptr_t>(state.pso)!=list.taa_pso.handle)return "native root or PSO mismatch";
    for(UINT i=0;i<layout.parameter_count;++i){
        const auto& p=state.params[i];
        switch(layout.restore_kind[i]){
        case RestoreKind::Table:if(!p.table.ptr)return "untracked root table";break;
        case RestoreKind::Cbv:if(!p.cbv)return "untracked root CBV";break;
        case RestoreKind::Constants:{
            const UINT n=layout.constant_count[i];
            if(!n||n>64)return "unsupported root constants";
            const uint64_t mask=n==64?~uint64_t(0):(uint64_t(1)<<n)-1;
            if((p.written&mask)!=mask)return "untracked root constants";break;
        }
        default:return "unsupported root parameter";
        }
    }
    const auto binding=layout.bindings[kMotion];
    if(binding.param>=layout.parameter_count || layout.restore_kind[binding.param]!=RestoreKind::Table)return "motion root binding";
    dirt5::ComPtr<ID3D12Device> dev;
    if(FAILED(native->GetDevice(IID_PPV_ARGS(&dev))))return "capture device";
    auto& s=*frame.staging;
    if(!dirt5::InitMotionCapture(dev.Get(),s))return "capture pipeline or buffer creation";
    D3D12_GPU_DESCRIPTOR_HANDLE srv=state.params[binding.param].table;
    srv.ptr+=UINT64(binding.offset)*dev->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV);
    // Use the actual game descriptor in its already-bound heap. Native TAA
    // uses this SRV immediately afterward, so no game resource barrier is added.
    frame.capture_source=source;
    native->SetComputeRootSignature(s.capture_root.Get());
    native->SetPipelineState(s.capture_pso.Get());
    native->SetComputeRootDescriptorTable(0,srv);
    native->SetComputeRootUnorderedAccessView(1,s.capture_buffer->GetGPUVirtualAddress());
    const UINT settings[]{s.motion_size.width,s.motion_size.height,s.capture_footprint.Footprint.RowPitch};
    native->SetComputeRoot32BitConstants(2,3,settings,0);
    dirt5::Dispatch(native,s.motion_size);
    native->SetComputeRootSignature(state.root);
    native->SetPipelineState(state.pso);
    for(UINT i=0;i<layout.parameter_count;++i){
        const auto& p=state.params[i];
        switch(layout.restore_kind[i]){
        case RestoreKind::Table:native->SetComputeRootDescriptorTable(i,p.table);break;
        case RestoreKind::Cbv:native->SetComputeRootConstantBufferView(i,p.cbv);break;
        case RestoreKind::Constants:native->SetComputeRoot32BitConstants(i,layout.constant_count[i],p.constants.data(),0);break;
        default:break;
        }
    }
    dirt5::FinishMotionCapture(native,s);
    frame.shader_captured=true;
    return nullptr;
}

std::shared_ptr<dirt5::Frame> StageFrame(DeviceData& data, const ListData& list,
                                       ID3D12GraphicsCommandList* native, const Slot& color,
                                       const Slot& depth, const Slot& motion, const Slot& history,
                                       buffer_range batch, buffer_range view, const Slot& instances = {}) {
    auto has_input_transition = [&](resource image, resource_usage before, D3D12_RESOURCE_BARRIER_FLAGS flags) {
        for (uint32_t i = 0; i < list.barrier_count; ++i) {
            const auto& transition = list.barriers[i];
            if (transition.image == image && transition.before == before &&
                transition.after == resource_usage::shader_resource_non_pixel &&
                transition.whole_resource && transition.flags == flags) return true;
        }
        return false;
    };
    // Preserve the tested v0.5 fast path exactly. For a cold start,
    // accept a completed local transition only if it is the last known
    // transition for this resource, with no ambiguous aliasing.
    const bool legacy_motion=has_input_transition(motion.image, resource_usage::render_target, D3D12_RESOURCE_BARRIER_FLAG_END_ONLY);
    const auto alternative_motion = [&]() {
        if(list.incomplete_transitions) return false;
        for(auto it=list.native_transitions.rbegin();it!=list.native_transitions.rend();++it){
            if(!it->image.handle)return false;
            if(it->image!=motion.image)continue;
            return it->whole_resource && it->after==resource_usage::shader_resource_non_pixel &&
                (it->flags==D3D12_RESOURCE_BARRIER_FLAG_NONE || it->flags==D3D12_RESOURCE_BARRIER_FLAG_END_ONLY);
        }
        return false;
    };
    const bool use_shader_capture=!legacy_motion&&!alternative_motion();
    const char* stage_reason=nullptr;
    if (!has_input_transition(color.image, resource_usage::unordered_access, D3D12_RESOURCE_BARRIER_FLAG_NONE)) stage_reason="color barrier";
    else if (depth.type != descriptor_type::texture_shader_resource_view || depth.view.format != format::r32_float_x8_uint) stage_reason="depth view";
    else if (motion.type != descriptor_type::texture_shader_resource_view || motion.view.format != format::r16g16b16a16_float) stage_reason="motion view";
    else if (!IsTexture(Native<ID3D12Resource>(depth.image), DXGI_FORMAT_R32G8X24_TYPELESS) ||
        (Native<ID3D12Resource>(depth.image)->GetDesc().Flags & D3D12_RESOURCE_FLAG_ALLOW_DEPTH_STENCIL) == 0) stage_reason="depth resource";
    else if (!IsTexture(Native<ID3D12Resource>(motion.image), DXGI_FORMAT_R16G16B16A16_FLOAT)) stage_reason="motion resource";
    else if (use_shader_capture && (motion.view.type!=resource_view_type::texture_2d ||
        motion.view.texture.first_level!=0 ||
        (motion.view.texture.levels!=1&&motion.view.texture.levels!=UINT32_MAX))) stage_reason="capture motion view";
    else if (!data.generations.contains(batch.buffer.handle) || !data.generations.contains(view.buffer.handle)) stage_reason="constant generation";
    else if (((batch.offset | view.offset) % D3D12_CONSTANT_BUFFER_DATA_PLACEMENT_ALIGNMENT) != 0) stage_reason="constant alignment";
    if(stage_reason){
        if(data.matches<=2 || data.matches%3600==0){
            char line[256];
            std::snprintf(line,sizeof(line),"[Dirt5MotionBlur] Stage rejected: %s; barriers=%u incomplete=%d",stage_reason,list.barrier_count,int(list.incomplete_transitions));
            reshade::log::message(reshade::log::level::info,line);
        }
        return {};
    }
    if (data.dlaa_queue) {
        auto& trace = data.trace_queues.at(data.dlaa_queue);
        if (trace.renderer) {
            if (trace.renderer->Disabled()) return {};
            trace.renderer->Prune();
        }
    }
    const auto size = dirt5::Size(Native<ID3D12Resource>(color.image));
    const auto motion_size = dirt5::Size(Native<ID3D12Resource>(motion.image));
    auto matching_size = [&](const auto& item) { return item->color_size == size && item->motion_size == motion_size; };
    std::erase_if(data.staging_pool, [&](const auto& item) { return item.use_count() == 1 && !matching_size(item); });
    std::shared_ptr<dirt5::Staging> staging;
    for (const auto& item : data.staging_pool) {
        if (item.use_count() == 1 && matching_size(item)) {
            staging = item;
            break;
        }
    }
    if (!staging) {
        if (data.staging_pool.size() >= 8) return {};
        dirt5::ComPtr<ID3D12Device> device;
        if (FAILED(native->GetDevice(IID_PPV_ARGS(&device)))) return {};
        staging = std::make_shared<dirt5::Staging>();
        staging->color_size = size;
        staging->motion_size = motion_size;
        constexpr auto copy = D3D12_RESOURCE_STATE_COPY_DEST;
        constexpr auto none = D3D12_RESOURCE_FLAG_NONE;
        if (!dirt5::Texture(device.Get(), DXGI_FORMAT_R11G11B10_FLOAT, copy, none, staging->color.GetAddressOf(), size) ||
            !dirt5::Texture(device.Get(), DXGI_FORMAT_R16G16B16A16_FLOAT, copy, none, staging->motion.GetAddressOf(), motion_size)) return {};
        data.staging_pool.push_back(staging);
    }
    auto frame = std::make_shared<dirt5::Frame>();
    frame->staging = std::move(staging);
    frame->history = Native<ID3D12Resource>(history.image);
    frame->depth = Native<ID3D12Resource>(depth.image);
    frame->batch = Native<ID3D12Resource>(batch.buffer);
    frame->view = Native<ID3D12Resource>(view.buffer);
    frame->batch_offset = batch.offset;
    frame->view_offset = view.offset;
    if (instances.type == descriptor_type::buffer_shader_resource_view &&
        instances.view.type == resource_view_type::buffer && instances.view.format == format::unknown &&
        instances.view.buffer.offset == 0 && instances.view.buffer.structured.stride == dirt5::kInstanceStride &&
        instances.view.buffer.structured.count == 98304 && instances.image.handle) {
        auto* buffer = Native<ID3D12Resource>(instances.image);
        const auto desc = buffer->GetDesc();
        if (desc.Dimension == D3D12_RESOURCE_DIMENSION_BUFFER &&
            desc.Width == UINT64{98304} * dirt5::kInstanceStride) {
            frame->instances = buffer;
            frame->instance_count = 98304;
        }
    }
    if(use_shader_capture){
        const char* failure=CaptureMotionAtTaa(data,list,native,*frame,Native<ID3D12Resource>(motion.image));
        if(failure){
            if(data.matches<=10||data.matches%600==0){
                char line[240];std::snprintf(line,sizeof(line),"[Dirt5MotionBlur] TAA capture rejected: %s.",failure);
                reshade::log::message(reshade::log::level::info,line);
            }
            return {};
        }
        if(data.matches<=10||data.matches%600==0)
            reshade::log::message(reshade::log::level::info,"[Dirt5MotionBlur] Motion snapshot recorded at TAA; native compute state restored.");
    }
    dirt5::CopyInput(native, Native<ID3D12Resource>(color.image), frame->staging->color.Get());
    if(!use_shader_capture)dirt5::CopyInput(native, Native<ID3D12Resource>(motion.image), frame->staging->motion.Get());
    return frame;
}

bool FindComposite(command_list* cmd, uint32_t vertices, uint32_t instances, uint32_t first, uint32_t first_instance) {
    auto* list = Data<ListData>(cmd);
    if (!list || !list->composite || vertices != 3 || instances != 1 || first != 0 || first_instance != 0) return false;
    auto* dev = cmd->get_device();
    auto* data = Data<DeviceData>(dev);
    const std::scoped_lock lock(data->mutex);
    const auto layout = data->layouts.find(list->graphics_layout.handle);
    if (layout == data->layouts.end()) return false;
    for (const auto input : {kComposite0, kComposite1}) {
        const auto binding = layout->second.bindings[input];
        if (binding.param == kMaxRootParameters) continue;
        const auto history = ReadSlot(dev, *data, list->graphics_tables[binding.param], binding.offset);
        if (!IsColor(history, descriptor_type::texture_shader_resource_view)) continue;
        // The history must enter the composite list in NON_PIXEL_SHADER_RESOURCE.
        bool started = false, finished = false;
        for (const auto& transition : list->native_transitions) {
            if (transition.image != history.image) continue;
            if (finished || !transition.whole_resource || transition.before != resource_usage::shader_resource_non_pixel ||
                transition.after != resource_usage::shader_resource_pixel) {
                finished = false;
                break;
            }
            if (!started && transition.flags == D3D12_RESOURCE_BARRIER_FLAG_BEGIN_ONLY) {
                started = true;
            } else if (transition.flags == (started ? D3D12_RESOURCE_BARRIER_FLAG_END_ONLY : D3D12_RESOURCE_BARRIER_FLAG_NONE)) {
                finished = true;
            } else {
                break;
            }
        }
        if (finished) {
            if (list->final_history.handle) {
                list->final_history = {};
                return false;
            }
            list->final_history = history.image;
            list->composite_transition_count = list->native_transitions.size();
        }
    }
    return false;
}

void RecordPassThrough(ID3D12GraphicsCommandList* cmd, ID3D12Resource* src,
                       ID3D12Resource* dst, uint32_t x, uint32_t y, uint32_t z) {
    // Record the stock dispatch exactly once, then replace only its RGB result.
    cmd->Dispatch(x, y, z);
    D3D12_RESOURCE_BARRIER transitions[2]{};
    transitions[0].Transition = {src, D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES,
                                D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE, D3D12_RESOURCE_STATE_COPY_SOURCE};
    transitions[1].Transition = {dst, D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES,
                                D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_COPY_DEST};
    cmd->ResourceBarrier(2, transitions);
    cmd->CopyResource(dst, src);
    for (auto& barrier : transitions) {
        std::swap(barrier.Transition.StateBefore, barrier.Transition.StateAfter);
    }
    cmd->ResourceBarrier(2, transitions);
}

bool Dispatch(command_list* cmd, uint32_t x, uint32_t y, uint32_t z) {
    auto* list = Data<ListData>(cmd);
    if (!list) return false;
    if (!list->taa) {
        list->barrier_count = 0;
        return false;
    }
    auto* dev = cmd->get_device();
    auto* data = Data<DeviceData>(dev);
    const std::scoped_lock lock(data->mutex);
    ++data->matches;
    const auto known_layout = data->layouts.find(list->layout.handle);
    const Layout empty_layout;
    const auto& layout = known_layout == data->layouts.end() ? empty_layout : known_layout->second;
    const bool layout_ok = (layout.found & kTaaMask) == kTaaMask;
    auto resolve = [&](Input input) {
        const auto& binding = layout.bindings[input];
        return binding.param == kMaxRootParameters ? Slot{} :
            ReadSlot(dev, *data, list->tables[binding.param], binding.offset);
    };
    const auto source = resolve(kColor);
    const auto depth = resolve(kDepth);
    const auto motion = resolve(kMotion);
    const auto view = resolve(kView);
    const std::array history{resolve(kHistory0), resolve(kHistory1)};
    const bool to_uav_0 = HasTransition(*list, history[0].image, resource_usage::shader_resource, resource_usage::unordered_access);
    const bool to_uav_1 = HasTransition(*list, history[1].image, resource_usage::shader_resource, resource_usage::unordered_access);
    const int phase = to_uav_0 == to_uav_1 ? -1 : (to_uav_0 ? 1 : 0);
    const auto batch_param = layout.bindings[kBatch].param;
    const auto batch_binding = list->root_cbvs[batch_param == kMaxRootParameters ? 0 : batch_param];
    const auto target = phase < 0 ? Slot{} : history[1 - phase];
    auto* native = reinterpret_cast<ID3D12GraphicsCommandList*>(static_cast<uintptr_t>(cmd->get_native()));
    const char* guard = nullptr;
    if (!layout_ok) {
        guard = "layout";
    } else if (!x || !y || z != 1) {
        guard = "dispatch-size";
    } else if (!native || native->GetType() != D3D12_COMMAND_LIST_TYPE_DIRECT) {
        guard = "command-list-type";
    } else if (phase < 0) {
        guard = "history-transition";
    } else if (!IsColor(source, descriptor_type::texture_shader_resource_view) ||
               !IsColor(target, descriptor_type::texture_unordered_access_view) || source.image == target.image) {
        guard = "color-textures";
    } else if (!HasTransition(*list, source.image, resource_usage::unordered_access, resource_usage::shader_resource_non_pixel)) {
        guard = "scene-color-transition";
    } else if (pass_through && dirt5::Size(Native<ID3D12Resource>(source.image)) != dirt5::Size(Native<ID3D12Resource>(target.image))) {
        guard = "pass-through-size";
    }
    const bool compatible = guard == nullptr;
    bool staged = false;
    if ((trace_jitter || enable_blur) && compatible && batch_binding.buffer.handle && view.cbv.buffer.handle) {
        auto frame = enable_blur && native_queue_hook_ready.load() && native_barrier_hook_ready.load() ?
            StageFrame(*data, *list, native, source, depth, motion, target, batch_binding, view.cbv,
                       resolve(kInstances)) : nullptr;
        staged = bool(frame);
        list->trace_commands.emplace_back(TaaConstants{batch_binding, view.cbv, static_cast<uint32_t>(phase),
            std::move(frame), list->native_transitions.size(), x, y});
    }
    list->barrier_count = 0;

    if (data->reports < 10 || data->matches % 600 == 0) {
        char line[640];
        std::snprintf(line, sizeof(line),
            "[Dirt5MotionBlur] TAA #%u groups=%ux%ux%u layout=%s root=%llX params=%u bindings=%02X "
            "phase=%d color=%llX depth=%llX motion=%llX "
            "history=%llX historyCandidates=%llX/%llX viewCB=%llX+%llu batchCB=%llX+%llu copy=%s guard=%s staged=%d",
            data->matches, x, y, z, layout_ok ? "ok" : known_layout == data->layouts.end() ? "missing" : "partial",
            static_cast<unsigned long long>(list->layout.handle), layout.parameter_count, layout.found,
            phase,
            static_cast<unsigned long long>(source.image.handle), static_cast<unsigned long long>(depth.image.handle),
            static_cast<unsigned long long>(motion.image.handle), static_cast<unsigned long long>(target.image.handle),
            static_cast<unsigned long long>(history[0].image.handle), static_cast<unsigned long long>(history[1].image.handle),
            static_cast<unsigned long long>(view.cbv.buffer.handle), static_cast<unsigned long long>(view.cbv.offset),
            static_cast<unsigned long long>(batch_binding.buffer.handle), static_cast<unsigned long long>(batch_binding.offset),
            compatible ? (pass_through ? "recorded" : "ready") : "guarded", guard ? guard : "none", int(staged));
        reshade::log::message(reshade::log::level::info, line);
        ++data->reports;
    }
    if (!pass_through || !compatible) return false;

    RecordPassThrough(native, Native<ID3D12Resource>(source.image), Native<ID3D12Resource>(target.image), x, y, z);
    return true;
}

template <bool Register> void Events() {
#define DIRT5_EVENT(event, callback) \
    if constexpr (Register) reshade::register_event<Event::event>(callback); \
    else reshade::unregister_event<Event::event>(callback)
    DIRT5_EVENT(init_device, InitDevice);
    DIRT5_EVENT(destroy_device, DestroyDevice);
    DIRT5_EVENT(init_command_list, InitList);
    DIRT5_EVENT(destroy_command_list, DestroyList);
    DIRT5_EVENT(reset_command_list, ResetList);
    DIRT5_EVENT(init_resource, InitResource);
    DIRT5_EVENT(destroy_resource, DestroyResource);
    DIRT5_EVENT(update_descriptor_tables, UpdateDescriptors);
    DIRT5_EVENT(copy_descriptor_tables, CopyDescriptors);
    DIRT5_EVENT(init_pipeline_layout, InitLayout);
    DIRT5_EVENT(destroy_pipeline_layout, DestroyLayout);
    DIRT5_EVENT(init_pipeline, InitPipeline);
    DIRT5_EVENT(destroy_pipeline, DestroyPipeline);
    DIRT5_EVENT(bind_pipeline, BindPipeline);
    DIRT5_EVENT(bind_descriptor_tables, BindTables);
    DIRT5_EVENT(push_descriptors, BindRootDescriptors);
    DIRT5_EVENT(barrier, Barriers);
    DIRT5_EVENT(dispatch, Dispatch);
    if (enable_blur) {
        DIRT5_EVENT(create_pipeline, CreatePipeline);
        DIRT5_EVENT(init_command_queue, InitDlaaQueue);
        DIRT5_EVENT(draw, FindComposite);
    }
    if (trace_jitter || enable_blur) {
        DIRT5_EVENT(copy_buffer_region, RecordConstantCopy);
        DIRT5_EVENT(execute_command_list, TraceSubmission);
        DIRT5_EVENT(destroy_command_queue, DestroyTraceQueue);
    }
#undef DIRT5_EVENT
}
}  // namespace

extern "C" __declspec(dllexport) const char* NAME = "DIRT 5 Motion Blur";
extern "C" __declspec(dllexport) const char* DESCRIPTION = "Standalone centered-shutter display blur for stock DIRT 5 TAA.";
extern "C" __declspec(dllexport) bool AddonInit(HMODULE addon,HMODULE reshade_module) {
    if(!reshade::register_addon(addon,reshade_module))return false;
    wchar_t exe[32768]{};
    GetModuleFileNameW(nullptr,exe,static_cast<DWORD>(std::size(exe)));
    const wchar_t* base=std::wcsrchr(exe,L'\\');base=base?base+1:exe;
    if(_wcsicmp(base,L"DIRT5.exe")!=0 && _wcsicmp(base,L"game_release.exe")!=0){
        reshade::log::message(reshade::log::level::warning,"[Dirt5MotionBlur] Unsupported executable; not loaded.");
        reshade::unregister_addon(addon,reshade_module);return false;
    }
    if(OtherAddonPresent()){
        reshade::log::message(reshade::log::level::warning,"[Dirt5MotionBlur] DLSS addon present; not loaded.");
        reshade::unregister_addon(addon,reshade_module);return false;
    }
    LoadSettings();
    if(MH_Initialize()!=MH_OK){reshade::unregister_addon(addon,reshade_module);return false;}
    enable_blur=true;
    Events<true>();
    reshade::register_overlay(kSettingsTab,DrawSettings);
    reshade::log::message(reshade::log::level::info,"[Dirt5MotionBlur] Standalone v0.21-glass-light-guard initialized; no NGX, stock TAA retained.");
    return true;
}
extern "C" __declspec(dllexport) void AddonUninit(HMODULE addon,HMODULE reshade_module) {
    reshade::unregister_overlay(kSettingsTab,DrawSettings);
    Events<false>();
    if(enable_blur){
        native_queue_hook_ready.store(false);native_barrier_hook_ready.store(false);
        capture_hooks_ready.store(false);
        MH_Uninitialize();execute_target=barrier_target=nullptr;
        for(auto& target:capture_targets)target=nullptr;
        {const std::scoped_lock lock(compute_mutex);compute_states.clear();}
        pending.clear();
        const std::scoped_lock lock(submission_orders_mutex);
        submission_orders.clear();
    }
    reshade::unregister_addon(addon,reshade_module);
}
