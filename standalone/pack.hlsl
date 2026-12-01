// Centered shutter adapted from Shader-References/FF7-Remake-DX11/blur.hlsl.
// Source blob ce2e16463111f89def9232f49b80b4b7439f67e5.
// Stock TAA history is copied to a separate SRV before this pass.
#include "reprojection.hlsli"
Texture2D<float3> CleanHistory : register(t0);
Texture2D<float2> MotionPixels : register(t1);
Texture2D<float> SceneDepth : register(t2);
Texture2D<float4> TaggedMotion : register(t3);
struct InstancePose {
    float4 currentX, currentY, currentZ;
    float4 previousX, previousY, previousZ;
    float4 unused0, unused1;
    float2 unused2;
};
StructuredBuffer<InstancePose> InstancePoses : register(t4);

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
struct WheelSpin {
    float3 radial;
    float3 tangent;
    float angle;
    float confidence;
};

WheelSpin FindWheelSpin(float id, float3 position, float3 motion) {
    WheelSpin spin = (WheelSpin)0;
    if (abs(id) < 2.0) return spin;

    uint count, stride;
    InstancePoses.GetDimensions(count, stride);
    const uint halfId = f32tof16(id);
    const uint instance = ((halfId & 0x7fff) - 0x4000) * 2 + (halfId >> 15);
    if (count <= 1 || instance >= count) return spin;

    const InstancePose pose = InstancePoses[instance];
    const float3 currentCenter = float3(pose.currentX.w, pose.currentY.w, pose.currentZ.w);
    const float3 previousCenter = float3(pose.previousX.w, pose.previousY.w, pose.previousZ.w);
    const float3x3 currentBasis = float3x3(pose.currentX.xyz, pose.currentY.xyz, pose.currentZ.xyz);
    const float3x3 previousBasis = float3x3(pose.previousX.xyz, pose.previousY.xyz, pose.previousZ.xyz);
    const float3 axle = mul(currentBasis, float3(1, 0, 0));
    const float3 previousAxle = mul(previousBasis, float3(1, 0, 0));
    const float3 up = mul(currentBasis, float3(0, 1, 0));
    const float3 previousUp = mul(previousBasis, float3(0, 1, 0));
    const float3 forward = mul(currentBasis, float3(0, 0, 1));
    const float3 lengths = float3(dot(axle, axle), dot(up, up), dot(forward, forward));
    if (!all(abs(lengths - 1.0) < 0.05) || dot(axle, previousAxle) < 0.985) return spin;

    const float sine = dot(previousUp, forward);
    const float cosine = dot(previousUp, up);
    const float angle = atan2(sine, cosine);
    if (!isfinite(angle)) return spin;

    // Reject unrelated draws and mismatched base-instance tags. The wheel
    // mesh is centered on the X axis of a rigid transform at this scale.
    const float3 local = mul(position - (currentCenter - WorldOrigin.xyz), currentBasis);
    const float radiusSquared = dot(local.yz, local.yz);
    if (!(abs(local.x) < 0.45 && radiusSquared < 0.64)) return spin;
    const float3 predictedMotion = (currentCenter - previousCenter) +
        mul(currentBasis, local) - mul(previousBasis, local);
    const float3 error = predictedMotion - motion;
    const float residual=length(error);
    const float confidence=(1.0-smoothstep(0.04,0.12,residual))*smoothstep(0.025,0.15,abs(angle));
    if (!(confidence>0.0)) return spin;

    spin.radial = mul(currentBasis, float3(0, local.y, local.z));
    spin.tangent = mul(currentBasis, float3(0, -local.z, local.y));
    spin.angle = angle;
    spin.confidence = confidence;
    return spin;
}

float2 SpinUV(float3 current, float2 currentNdc, WheelSpin spin, float angle) {
    float sine, cosine;
    sincos(angle, sine, cosine);
    const float3 offset = spin.radial * (cosine - 1.0) + spin.tangent * sine;
    const float3 clip = current + ProjectCurrentOffset(offset);
    return (clip.xy / clip.z - currentNdc) * float2(0.5, -0.5);
}

float DistanceAt(int2 p) {
    float iz=InverseViewZ(SceneDepth.Load(int3(p,0)));
    return isfinite(iz) && abs(iz)>1e-8 ? min(abs(1.0/iz),1e8) : 1e8;
}
float VectorNoise(uint2 p) {
    return frac(52.9829189 * frac(dot(float2(p),float2(0.06711056,0.00583715))));
}
[numthreads(16,8,1)]
void main(uint3 thread : SV_DispatchThreadID) {
    const uint2 historySize=uint2(HistoryWidth,HistoryHeight);
    if(any(thread.xy>=historySize))return;
    const uint2 renderSize=uint2(RenderWidth,RenderHeight);
    const uint2 target=thread.xy+uint2(HistoryX,HistoryY);
    const float2 uv=(float2(thread.xy)+0.5)/float2(historySize);
    float3 center=CleanHistory.Load(int3(thread.xy,0));
    // Optional bounded sharpening on the reconstructed source. Zero is identical to v0.11.
    if(Reserved0>0u){
        const int2 cp=int2(thread.xy),hi=int2(historySize)-1;
        const float3 l=CleanHistory.Load(int3(max(cp-int2(1,0),0),0));
        const float3 r=CleanHistory.Load(int3(min(cp+int2(1,0),hi),0));
        const float3 u=CleanHistory.Load(int3(max(cp-int2(0,1),0),0));
        const float3 d=CleanHistory.Load(int3(min(cp+int2(0,1),hi),0));
        const float3 lo=min(center,min(min(l,r),min(u,d)));
        const float3 high=max(center,max(max(l,r),max(u,d)));
        center=clamp(center+(float(Reserved0)*0.01)*(center-(l+r+u+d)*0.25),lo,high);
    }
    const int2 rp=min(int2(uv*float2(renderSize)),int2(renderSize)-1);
    const float2 motion=MotionPixels.Load(int3(rp,0));
    float2 delta=motion/float2(renderSize)*BlurScale;
    const float4 tagged=TaggedMotion.Load(int3(rp+int2(RenderOrigin),0));
    const float inverseZ=InverseViewZ(SceneDepth.Load(int3(rp,0)));
    const float2 renderUV=(float2(rp)+0.5)/float2(renderSize);
    const float2 ndc=CurrentNdc(renderUV);
    const float3 current=float3(ndc,1.0)/max(-inverseZ,1e-8);
    WheelSpin spin=(WheelSpin)0;
    if(inverseZ<0.0 && isfinite(inverseZ) && abs(tagged.w)>=2.0)
        spin=FindWheelSpin(tagged.w,CameraOrigin.xyz+ViewOffset(renderUV,inverseZ),tagged.xyz);
    const bool wheel=spin.confidence>0.0;
    // A shorter rotational exposure, independent of scenery length.
    const float angle=spin.angle*BlurScale*0.35;
    const float2 linearDelta=delta;
    if(wheel) delta=lerp(linearDelta,SpinUV(current,ndc,spin,angle),spin.confidence);
    float span=length(delta*float2(historySize));
    if(!all(isfinite(delta))||!isfinite(span)||span<1.0){HistoryColor[target]=center;return;}
    const float cap=0.035*float(HistoryHeight)*clamp(BlurLength,0.25,4.0);
    const float limit=lerp(cap,min(cap,0.008*float(HistoryHeight)),spin.confidence);
    const float spanScale=min(1.0,limit/max(span,1e-6));
    delta*=spanScale;
    const int n=clamp(int(SampleLimit),8,64);
    const float jitter=VectorNoise(thread.xy)-0.5;
    const float centerDepth=DistanceAt(rp);
    float3 sum=0.0;float total=0.0;float nominal=0.0;
    const float userRejection=saturate(float(RejectionPercent)/100.0);
    // Wheel-specific protection is separate from the scenery shutter.
    // A continuous confidence transition avoids a hard wheel/scenery seam.
    const float wheelProtection=smoothstep(0.10,0.65,spin.confidence);
    const float sceneryRejection=userRejection*0.35;
    const float wheelRejection=max(0.75,userRejection);
    const float rejection=lerp(sceneryRejection,wheelRejection,wheelProtection);
    // Thin foreground: both opposite neighbors are farther away, while
    // moving in a compatible direction. Avoid relaxing broad silhouettes.
    float thin=0.0;
    // Some scenery shares instance tags with wheels. Use verified spin confidence
    // rather than tag magnitude alone to gate thin-geometry recovery.
    if(rejection>0.0 && spin.confidence<0.25 && length(motion)>1.0){
        const int2 hi=int2(renderSize)-1;
        [unroll] for(int axis=0;axis<2;++axis){
            const int2 stepPixel=axis==0?int2(1,0):int2(0,1);
            const int2 a=clamp(rp-stepPixel,int2(0,0),hi);
            const int2 b=clamp(rp+stepPixel,int2(0,0),hi);
            const float da=DistanceAt(a),db=DistanceAt(b);
            const float2 va=MotionPixels.Load(int3(a,0)),vb=MotionPixels.Load(int3(b,0));
            const float depthGap=min(da,db)/max(centerDepth,1e-4)-1.0;
            const float agreement=1.0-smoothstep(0.25,0.75,length(va-vb)/max(2.0,max(length(va),length(vb))));
            const float aligned=saturate(dot(normalize(motion), (va+vb)/max(length(va+vb),1e-4)));
            thin=max(thin,smoothstep(0.09,0.55,depthGap)*agreement*smoothstep(0.40,0.85,aligned));
        }
    }
    thin*=1.0-smoothstep(0.0,0.25,spin.confidence);
    [loop] for(int i=0;i<n;++i) {
        const float t=(float(i)+0.5+jitter)/float(n)-0.5;
        // Smooth shutter tails; keep the original uniform shutter at rejection=0.
        const float shutter=lerp(1.0,0.55+0.45*cos(3.14159265*t),rejection);
        nominal+=shutter;
        const float2 tap=uv+(wheel?lerp(linearDelta*spanScale*t,SpinUV(current,ndc,spin,angle*spanScale*t),spin.confidence):delta*t);
        if(any(tap<0.0)||any(tap>=1.0))continue;
        if(!all(isfinite(tap)))continue;
        float surfaceWeight=1.0;
        if(wheel){
            const int2 q=min(int2(tap*float2(renderSize)),int2(renderSize)-1);
            if(TaggedMotion.Load(int3(q+int2(RenderOrigin),0)).w!=tagged.w)surfaceWeight=1.0-wheelProtection;
        }
        float weight=1.0;
        float boundary=0.0;
        [branch] if(rejection>0.0){
            const int2 q=min(int2(tap*float2(renderSize)),int2(renderSize)-1);
            const float d=DistanceAt(q);
            const float2 v=MotionPixels.Load(int3(q,0));
            const float foreground=smoothstep(0.05,0.30,max(0.0,(centerDepth-d)/max(centerDepth,1e-4)));
            const float depthEdge=smoothstep(0.08,0.45,abs(d-centerDepth)/max(max(d,centerDepth),1e-4));
            const float motionEdge=smoothstep(0.30,0.95,length(v-motion)/max(2.0,max(length(v),length(motion))));
            // Reject moving silhouettes even when their depth is similar.
            // Near and far disocclusions both matter, not only foreground.
            boundary=max(foreground,max(depthEdge*0.75,motionEdge*0.85));
            const float joint=max(boundary,depthEdge*motionEdge);
            // Only relax farther taps on thin, coherently moving geometry.
            // Nearer occluders and conflicting directions keep full rejection.
            const float farther=smoothstep(0.05,0.30,max(0.0,(d-centerDepth)/max(centerDepth,1e-4)));
            const float direction=saturate(dot(motion,v)/max(length(motion)*length(v),1e-4));
            const float relax=thin*farther*smoothstep(0.45,0.9,direction);
            const float keep=1.0-saturate(joint);
            // Non-wheel samples retain a soft contribution even at silhouettes;
            // keep nearer occluder rejection stronger to limit vehicle halos.
            const float sceneryWeight=lerp(1.0,max(0.20,keep),sceneryRejection*(1.0-0.80*relax));
            const float nearGuard=lerp(1.0,0.55,foreground*userRejection);
            const float wheelWeight=lerp(1.0,max(0.005,keep*keep),wheelRejection);
            weight=lerp(sceneryWeight*nearGuard,wheelWeight,wheelProtection);
            boundary*=1.0-0.80*relax;
        }
        weight*=surfaceWeight*shutter;
        // Avoid interpolating a rejected surface into an accepted one near
        // motion/depth boundaries. Interior scenery keeps bilinear sampling.
        const int2 hp=clamp(int2(tap*float2(historySize)),int2(0,0),int2(historySize)-1);
        const float3 linearColor=CleanHistory.SampleLevel(LinearClamp,tap,0.0);
        const float3 pointColor=CleanHistory.Load(int3(hp,0));
        // Bilinear scenery taps maintain continuous thin detail; use point
        // sampling near boundaries primarily for validated spinning wheels.
        const float pointMix=lerp(0.10*userRejection,wheelRejection,wheelProtection)*smoothstep(0.15,0.65,boundary);
        sum+=lerp(linearColor,pointColor,pointMix)*weight;
        total+=weight;
    }
    const float3 filtered=total>1e-5?sum/total:center;
    const float coverageThreshold=lerp(0.12,lerp(0.15,0.30,wheelRejection),wheelProtection);
    const float coverage=saturate(total/max(2.0,nominal*coverageThreshold));
    HistoryColor[target]=clamp(lerp(center,filtered,coverage),0.0,65000.0);
}
