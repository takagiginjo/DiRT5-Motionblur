// Centered shutter adapted from Shader-References/FF7-Remake-DX11/blur.hlsl.
// Source blob ce2e16463111f89def9232f49b80b4b7439f67e5.
// Stock TAA history is copied to a separate SRV before this pass.
#include "reprojection.hlsli"
Texture2D<float3> CleanHistory : register(t0);
Texture2D<float2> MotionPixels : register(t1);
Texture2D<float> SceneDepth : register(t2);
RWTexture2D<float3> HistoryColor : register(u0);
SamplerState LinearClamp : register(s0);
cbuffer PackSettings : register(b2) {
    uint Reserved0;
    uint HistoryX;
    uint HistoryY;
    uint HistoryWidth;
    uint HistoryHeight;
    uint Reserved1;
    uint RenderWidth;
    uint RenderHeight;
    float BlurScale;
    uint2 RenderOrigin;
    float BlurLength;
    uint SampleLimit;
    uint RejectionPercent;
};
float DistanceAt(int2 p) {
    float iz=InverseViewZ(SceneDepth.Load(int3(p,0)));
    return isfinite(iz) && abs(iz)>1e-8 ? min(abs(1.0/iz),1e8) : 1e8;
}
float RemakeNoise(uint2 p) {
    return frac(52.9829189 * frac(dot(float2(p),float2(0.06711056,0.00583715))));
}
[numthreads(16,8,1)]
void main(uint3 thread : SV_DispatchThreadID) {
    const uint2 historySize=uint2(HistoryWidth,HistoryHeight);
    if(any(thread.xy>=historySize))return;
    const uint2 renderSize=uint2(RenderWidth,RenderHeight);
    const uint2 target=thread.xy+uint2(HistoryX,HistoryY);
    const float2 uv=(float2(thread.xy)+0.5)/float2(historySize);
    const float3 center=CleanHistory.Load(int3(thread.xy,0));
    const int2 rp=min(int2(uv*float2(renderSize)),int2(renderSize)-1);
    const float2 motion=MotionPixels.Load(int3(rp,0));
    float2 delta=motion/float2(renderSize)*BlurScale;
    float span=length(delta*float2(historySize));
    if(!all(isfinite(delta))||!isfinite(span)||span<1.0){HistoryColor[target]=center;return;}
    const float cap=0.035*float(HistoryHeight)*clamp(BlurLength,0.25,4.0);
    delta*=min(1.0,cap/max(span,1e-6));
    const int n=clamp(int(SampleLimit),8,64);
    const float jitter=RemakeNoise(thread.xy)-0.5;
    const float centerDepth=DistanceAt(rp);
    float3 sum=0.0;float total=0.0;
    [loop] for(int i=0;i<n;++i) {
        const float t=(float(i)+0.5+jitter)/float(n)-0.5;
        const float2 tap=uv+delta*t;
        if(any(tap<0.0)||any(tap>=1.0))continue;
        float weight=1.0;
        [branch] if(RejectionPercent>0u){
            const int2 q=min(int2(tap*float2(renderSize)),int2(renderSize)-1);
            const float d=DistanceAt(q);
            const float2 v=MotionPixels.Load(int3(q,0));
            const float foreground=smoothstep(0.05,0.30,max(0.0,(centerDepth-d)/max(centerDepth,1e-4)));
            const float depthEdge=smoothstep(0.08,0.45,abs(d-centerDepth)/max(max(d,centerDepth),1e-4));
            const float motionEdge=smoothstep(0.30,0.95,length(v-motion)/max(2.0,max(length(v),length(motion))));
            weight=1.0-0.98*saturate(float(RejectionPercent)/100.0)*max(foreground,depthEdge*motionEdge);
        }
        sum+=CleanHistory.SampleLevel(LinearClamp,tap,0.0)*weight;
        total+=weight;
    }
    const float3 filtered=total>1e-5?sum/total:center;
    const float coverage=saturate(total/max(2.0,float(n)*0.15));
    HistoryColor[target]=clamp(lerp(center,filtered,coverage),0.0,65000.0);
}
