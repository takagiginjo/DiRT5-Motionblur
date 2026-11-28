#include <windows.h>
#include <d3d12.h>
#include <wrl/client.h>
#include <imgui.h>
#include <include/reshade.hpp>
#include <nvsdk_ngx_helpers.h>
#include <atomic>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <new>
#include <string>
#include "../standalone/companion-api.hpp"
using Microsoft::WRL::ComPtr;
namespace {
std::atomic_bool active{true};
std::atomic_int preset{0},sharp{0};
std::wstring directory;
constexpr char section[]="Dirt5DLSSCompanion";
constexpr NVSDK_NGX_DLSS_Hint_Render_Preset presets[]={
 NVSDK_NGX_DLSS_Hint_Render_Preset_Default,NVSDK_NGX_DLSS_Hint_Render_Preset_J,
 NVSDK_NGX_DLSS_Hint_Render_Preset_K,NVSDK_NGX_DLSS_Hint_Render_Preset_L,
 NVSDK_NGX_DLSS_Hint_Render_Preset_M,NVSDK_NGX_DLSS_Hint_Render_Preset_F};
void log(const char* s){reshade::log::message(reshade::log::level::info,s);}
struct Context {
 ComPtr<ID3D12Device> device;
 NVSDK_NGX_Parameter* caps=nullptr,*params=nullptr;
 NVSDK_NGX_Handle* feature=nullptr;
 bool initialized=false,failed=false,reset=true;
 UINT iw=0,ih=0,ow=0,oh=0;
 int model=-1;
 UINT rejected_w=0,rejected_h=0,rejected_ow=0,rejected_oh=0;int rejected_model=-1;
 ~Context(){
  if(feature)NVSDK_NGX_D3D12_ReleaseFeature(feature);
  if(params)NVSDK_NGX_D3D12_DestroyParameters(params);
  if(caps)NVSDK_NGX_D3D12_DestroyParameters(caps);
  if(initialized)NVSDK_NGX_D3D12_Shutdown1(device.Get());
 }
 bool init(){
  if(initialized)return !failed;
  const wchar_t* path=directory.c_str();
  NVSDK_NGX_FeatureCommonInfo info{};info.PathListInfo={&path,1};
  auto r=NVSDK_NGX_D3D12_Init_with_ProjectID("6ebfc817-214f-42ac-89b5-080a633d88e0",NVSDK_NGX_ENGINE_TYPE_CUSTOM,"1.0",directory.c_str(),device.Get(),&info);
  if(NVSDK_NGX_FAILED(r))return false;
  initialized=true;
  r=NVSDK_NGX_D3D12_GetCapabilityParameters(&caps);
  int available=0;if(caps)caps->Get(NVSDK_NGX_Parameter_SuperSampling_Available,&available);
  return !NVSDK_NGX_FAILED(r)&&available&&!NVSDK_NGX_FAILED(NVSDK_NGX_D3D12_AllocateParameters(&params));
 }
};
void* WINAPI create(ID3D12Device* dev){auto* x=new(std::nothrow) Context;if(x)x->device=dev;return x;}
void WINAPI destroy(void* v){delete static_cast<Context*>(v);}
BOOL WINAPI enabled(){return active.load();}
UINT WINAPI sharpening(){return UINT(sharp.load());}
BOOL WINAPI ensure(void* v,ID3D12CommandQueue* queue,void (STDMETHODCALLTYPE* execute)(ID3D12CommandQueue*,UINT,ID3D12CommandList* const*),UINT iw,UINT ih,UINT ow,UINT oh,BOOL idle){
 auto& x=*static_cast<Context*>(v);
 if(!active.load()||x.failed||!iw||!ih||iw>ow||ih>oh)return FALSE;
 int m=preset.load();
 if(x.feature&&x.iw==iw&&x.ih==ih&&x.ow==ow&&x.oh==oh&&x.model==m)return TRUE;
 if(!idle)return FALSE;
 if(!x.init()){x.failed=true;log("[Dirt5DLSSCompanion] NGX unavailable; stock TAA retained.");return FALSE;}
 using Q=NVSDK_NGX_PerfQuality_Value;
 Q quality=NVSDK_NGX_PerfQuality_Value_DLAA;
 const char* key=NVSDK_NGX_Parameter_DLSS_Hint_Render_Preset_DLAA;
 if(iw!=ow||ih!=oh){
  struct Mode{Q q;const char* key;};
  const Mode modes[]={{NVSDK_NGX_PerfQuality_Value_MaxQuality,NVSDK_NGX_Parameter_DLSS_Hint_Render_Preset_Quality},{NVSDK_NGX_PerfQuality_Value_Balanced,NVSDK_NGX_Parameter_DLSS_Hint_Render_Preset_Balanced},{NVSDK_NGX_PerfQuality_Value_MaxPerf,NVSDK_NGX_Parameter_DLSS_Hint_Render_Preset_Performance},{NVSDK_NGX_PerfQuality_Value_UltraPerformance,NVSDK_NGX_Parameter_DLSS_Hint_Render_Preset_UltraPerformance}};
  double best=1e30;
  for(auto mode:modes){UINT a=0,b=0,c=0,d=0,e=0,f=0;float s=0;
   auto r=NGX_DLSS_GET_OPTIMAL_SETTINGS(x.caps,ow,oh,mode.q,&a,&b,&c,&d,&e,&f,&s);
   if(NVSDK_NGX_FAILED(r)||!a||!b||iw<e||ih<f||iw>c||ih>d)continue;
   double dist=std::abs(double(iw)/a-1)+std::abs(double(ih)/b-1);
   if(dist<best){best=dist;quality=mode.q;key=mode.key;}
  }
  if(quality==NVSDK_NGX_PerfQuality_Value_DLAA){
   if(x.rejected_w!=iw||x.rejected_h!=ih||x.rejected_ow!=ow||x.rejected_oh!=oh||x.rejected_model!=m){
    char line[180];std::snprintf(line,sizeof(line),"[Dirt5DLSSCompanion] NGX unsupported input %ux%u -> %ux%u; standalone blur fallback.",iw,ih,ow,oh);log(line);
    x.rejected_w=iw;x.rejected_h=ih;x.rejected_ow=ow;x.rejected_oh=oh;x.rejected_model=m;
   }
   return FALSE;
  }
 }
 if(x.feature){NVSDK_NGX_D3D12_ReleaseFeature(x.feature);x.feature=nullptr;}
 ComPtr<ID3D12CommandAllocator> alloc;ComPtr<ID3D12GraphicsCommandList> list;ComPtr<ID3D12Fence> fence;
 if(FAILED(x.device->CreateCommandAllocator(D3D12_COMMAND_LIST_TYPE_DIRECT,IID_PPV_ARGS(&alloc)))||
 FAILED(x.device->CreateCommandList(0,D3D12_COMMAND_LIST_TYPE_DIRECT,alloc.Get(),nullptr,IID_PPV_ARGS(&list)))||
 FAILED(x.device->CreateFence(0,D3D12_FENCE_FLAG_NONE,IID_PPV_ARGS(&fence))))return FALSE;
 NVSDK_NGX_DLSS_Create_Params create{};
 create.Feature.InWidth=iw;create.Feature.InHeight=ih;create.Feature.InTargetWidth=ow;create.Feature.InTargetHeight=oh;create.Feature.InPerfQualityValue=quality;
 create.InFeatureCreateFlags=NVSDK_NGX_DLSS_Feature_Flags_IsHDR|NVSDK_NGX_DLSS_Feature_Flags_MVLowRes|NVSDK_NGX_DLSS_Feature_Flags_DepthInverted|NVSDK_NGX_DLSS_Feature_Flags_AutoExposure;
 x.params->Set(key,static_cast<unsigned>(presets[m]));
 auto result=NGX_D3D12_CREATE_DLSS_EXT(list.Get(),1,1,&x.feature,x.params,&create);
 if(NVSDK_NGX_FAILED(result)||FAILED(list->Close())){
  char line[160];std::snprintf(line,sizeof(line),"[Dirt5DLSSCompanion] NGX creation failed (0x%08X); stock TAA fallback.",unsigned(result));log(line);
  x.failed=true;return FALSE;
 }
 // Creation is rare; wait once so temporary allocator/list cannot retire early.
 HANDLE event=CreateEventW(nullptr,FALSE,FALSE,nullptr);
 if(!event){x.failed=true;return FALSE;}
 ID3D12CommandList* lists[]={list.Get()};execute(queue,1,lists);
 if(FAILED(queue->Signal(fence.Get(),1))||FAILED(fence->SetEventOnCompletion(1,event))){
  CloseHandle(event);x.failed=true;return FALSE;
 }
 WaitForSingleObject(event,INFINITE);CloseHandle(event);
 x.iw=iw;x.ih=ih;x.ow=ow;x.oh=oh;x.model=m;x.reset=true;
 char line[180];std::snprintf(line,sizeof(line),"[Dirt5DLSSCompanion] %s ready %ux%u -> %ux%u preset=%d.",iw==ow&&ih==oh?"DLAA":"DLSS",iw,ih,ow,oh,m);log(line);return TRUE;
}
BOOL WINAPI evaluate(void* v,ID3D12GraphicsCommandList* list,ID3D12Resource* color,ID3D12Resource* depth,ID3D12Resource* motion,ID3D12Resource* output,UINT w,UINT h,float jx,float jy,BOOL reset){
 auto& x=*static_cast<Context*>(v);if(!x.feature||x.failed)return FALSE;
 NVSDK_NGX_D3D12_DLSS_Eval_Params e{};e.Feature.pInColor=color;e.Feature.pInOutput=output;e.pInDepth=depth;e.pInMotionVectors=motion;
 e.InRenderSubrectDimensions={w,h};e.InJitterOffsetX=jx;e.InJitterOffsetY=jy;e.InMVScaleX=1;e.InMVScaleY=1;e.InPreExposure=1;e.InExposureScale=1;e.InReset=(reset||x.reset)?1:0;
 auto r=NGX_D3D12_EVALUATE_DLSS_EXT(list,x.feature,x.params,&e);
 if(NVSDK_NGX_FAILED(r)){x.failed=true;log("[Dirt5DLSSCompanion] evaluation rejected; returning to stock TAA.");return FALSE;}
 x.reset=false;return TRUE;
}
void overlay(reshade::api::effect_runtime*){
 bool a=active.load();if(ImGui::Checkbox("DLSS / DLAA (live)",&a)){active.store(a);reshade::set_config_value(nullptr,section,"Enabled",a);}
 int p=preset.load();if(ImGui::Combo("Model preset",&p,"Default\0J\0K\0L\0M\0F\0")){preset.store(p);reshade::set_config_value(nullptr,section,"Preset",p);}
 int s=sharp.load();if(ImGui::SliderInt("Sharpening",&s,0,100,"%d%%")){sharp.store(s);reshade::set_config_value(nullptr,section,"Sharpening",s);}
 ImGui::TextUnformatted("Native render scale = DLAA; lower supported scale = DLSS. Requires companion-compatible motion blur core.");
}
const Dirt5DlssApiV1 api{sizeof(Dirt5DlssApiV1),1,create,destroy,enabled,ensure,evaluate,sharpening};
}
extern "C" __declspec(dllexport) const char* NAME="DIRT 5 DLSS Companion";
extern "C" __declspec(dllexport) const char* DESCRIPTION="Optional NGX reconstruction for Dirt5MotionBlur";
extern "C" __declspec(dllexport) const Dirt5DlssApiV1* WINAPI Dirt5GetDlssApiV1(){return &api;}
extern "C" __declspec(dllexport) bool AddonInit(HMODULE addon,HMODULE reshade_module){
 if(!reshade::register_addon(addon,reshade_module))return false;
 wchar_t path[32768]{};GetModuleFileNameW(addon,path,32768);directory=path;auto slash=directory.find_last_of(L'\\');if(slash!=std::wstring::npos)directory.resize(slash);
 bool a=true;int p=0,s=0;reshade::get_config_value(nullptr,section,"Enabled",a);reshade::get_config_value(nullptr,section,"Preset",p);reshade::get_config_value(nullptr,section,"Sharpening",s);
 active.store(a);preset.store(std::clamp(p,0,5));sharp.store(std::clamp(s,0,100));
 reshade::register_overlay("DIRT 5 DLSS Companion",overlay);log("[Dirt5DLSSCompanion] v0.2 loaded; no game hooks.");return true;
}
extern "C" __declspec(dllexport) void AddonUninit(HMODULE addon,HMODULE reshade_module){active.store(false);reshade::unregister_overlay("DIRT 5 DLSS Companion",overlay);reshade::unregister_addon(addon,reshade_module);}
