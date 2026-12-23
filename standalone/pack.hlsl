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
    uint DisableLegacyGuards;
    uint RenderWidth;
    uint RenderHeight;
    float BlurScale;
    uint2 RenderOrigin;
    float BlurLength;
    uint SampleLimit;
    uint RejectionPercent;
    uint ChromaticAberration;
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

// Approximate moving rigid vehicle surfaces, NOT a generic instance-tag mask.
// A valid rigid pose, matching local displacement, proximity to its pivot,
// and meaningful translation are required. No wheel-size restriction here.
float VehicleConfidence(float id,float3 position,float3 motion) {
    if(abs(id)<2.0 || !all(isfinite(position)) || !all(isfinite(motion))) return 0.0;
    uint count,stride; InstancePoses.GetDimensions(count,stride);
    uint h=f32tof16(id),instance=((h&0x7fff)-0x4000)*2+(h>>15);
    if(count<=1 || instance>=count) return 0.0;
    InstancePose p=InstancePoses[instance];
    float3 cc=float3(p.currentX.w,p.currentY.w,p.currentZ.w);
    float3 pc=float3(p.previousX.w,p.previousY.w,p.previousZ.w);
    float3x3 cb=float3x3(p.currentX.xyz,p.currentY.xyz,p.currentZ.xyz);
    float3x3 pb=float3x3(p.previousX.xyz,p.previousY.xyz,p.previousZ.xyz);
    float3 x=mul(cb,float3(1,0,0)),y=mul(cb,float3(0,1,0)),z=mul(cb,float3(0,0,1));
    if(!all(abs(float3(dot(x,x),dot(y,y),dot(z,z))-1.0)<0.08))return 0.0;
    if(max(abs(dot(x,y)),max(abs(dot(y,z)),abs(dot(z,x))))>0.08)return 0.0;
    float3 local=mul(position-(cc-WorldOrigin.xyz),cb);
    if(!all(isfinite(local))||any(abs(local)>float3(4.0,4.0,4.0)))return 0.0;
    float3 translation=cc-pc;
    float3 predicted=translation+mul(cb,local)-mul(pb,local);
    float residual=length(predicted-motion);
    float travel=length(translation);
    if(!isfinite(residual)||!isfinite(travel))return 0.0;
    // Moving rigid objects (including some props) may qualify; foliage with
    // stationary pivots should not. Smooth thresholds avoid abrupt switching.
    return smoothstep(0.025,0.12,travel)*(1.0-smoothstep(0.04,0.16,residual));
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
// Classify candidate taps only at instance boundaries, using the same
// rigid-pose evidence as the center. Avoid a second full-screen pass.
float TapVehicle(int2 p,uint2 renderSize,float4 tag) {
    if(abs(tag.w)<2.0)return 0.0;
    float iz=InverseViewZ(SceneDepth.Load(int3(p,0)));
    if(!isfinite(iz)||iz>=0.0)return 0.0;
    float2 u=(float2(p)+0.5)/float2(renderSize);
    float3 pos=CameraOrigin.xyz+ViewOffset(u,iz);
    float body=VehicleConfidence(tag.w,pos,tag.xyz);
    WheelSpin spin=FindWheelSpin(tag.w,pos,tag.xyz);
    return max(smoothstep(0.15,0.65,body),smoothstep(0.10,0.65,spin.confidence));
}
// Relative HDR peak contrast rather than an absolute brightness threshold:
 // exposure changes should not turn ordinary sunlit scenery into a light mask.
float LightContrast(float3 a,float3 b) {
    a=max(a,0.0); b=max(b,0.0);
    float pa=max(a.r,max(a.g,a.b)),pb=max(b.r,max(b.g,b.b));
    float peak=max(pa,pb);
    if(peak<1e-5)return 0.0;
    float relative=abs(pa-pb)/peak;
    float chroma=max(abs(a.r-b.r),max(abs(a.g-b.g),abs(a.b-b.b)))/peak;
    return smoothstep(0.45,0.90,max(relative,chroma*0.8));
}
float3 Disperse(float2 uv, float3 c, float pointMix=0.0, float protection=0.0) {
    if((ChromaticAberration&65535u)==0u)return c;
    float2 sizePx=float2(HistoryWidth,HistoryHeight);
    float2 r=uv-0.5;
    float k=smoothstep(.30,.70,length(r))*(1-saturate(protection))*(1-saturate(pointMix));
    if(k<=0)return c;
    float2 dir=r*sizePx;
    dir=dir/max(length(dir),.001)/sizePx;
    float caPx=float(ChromaticAberration&255u)*.0125;
    float blurPx=float((ChromaticAberration>>8)&255u)*.1;
    float2 off=dir*(caPx*k);
    float3 a=CleanHistory.SampleLevel(LinearClamp,saturate(uv+off),0).rgb;
    float3 b=CleanHistory.SampleLevel(LinearClamp,saturate(uv-off),0).rgb;
    float3 soft=c;float2 lensD=.70710678*blurPx*k/sizePx;
    if(blurPx>0)soft=lerp(c,.25*(CleanHistory.SampleLevel(LinearClamp,saturate(uv+(lensD)),0).rgb+CleanHistory.SampleLevel(LinearClamp,saturate(uv+(-lensD)),0).rgb+CleanHistory.SampleLevel(LinearClamp,saturate(uv+(float2(lensD.x,-lensD.y))),0).rgb+CleanHistory.SampleLevel(LinearClamp,saturate(uv+(float2(-lensD.x,lensD.y))),0).rgb),.7*k);
    float3 shift=float3(a.r-b.r,0,b.b-a.b)*.5;
    return max(0.0,soft+clamp(shift,-.18*max(c,.01),.18*max(c,.01))*k*saturate(caPx*100));
}
float3 MountainMorningInspired(float3 c) {
  c=saturate(c);
  float y=dot(c,float3(.2126,.7152,.0722));
  float shaped=saturate(y+.14*(y-.5)*4*y*(1-y));
  float3 g=c*(shaped/max(y,.0001));
  g*=lerp(float3(.91,.97,1.045),float3(1.035,1.015,.965),smoothstep(.2,.78,y));
  float l=dot(g,float3(.2126,.7152,.0722));
  float green=smoothstep(.015,.25,c.g-max(c.r,c.b));
  return saturate(lerp(l.xxx,g,.91-.13*green));
}
float3 DirtGrade(float3 c,float2 uv){
 uint g=RejectionPercent>>8, h=ChromaticAberration>>16;
 uint opts=DisableLegacyGuards>>1;
 float mountain=float(opts&127u)*.01,rivals=float((opts>>7)&127u)*.01;
 float bloomAmt=float((opts>>14)&255u)*.01;
 if(bloomAmt>0){
 float thresholdD=float((opts>>22)&63u)*.025;
 float radiusD=1+float((opts>>28)&7u);
 float3 glowD=0;
 [unroll]for(int j=0;j<8;j++){float angleD=j*.78539816;
 float3 tapD=CleanHistory.SampleLevel(LinearClamp,saturate(uv+float2(cos(angleD),sin(angleD))*radiusD/float2(HistoryWidth,HistoryHeight)),0);
 float lumD=dot(tapD,float3(.2126,.7152,.0722));glowD+=tapD*saturate((lumD-thresholdD)/max(.001,lumD));}
 c+=glowD*(bloomAmt*.125);}
 if(mountain>0)c=lerp(c,MountainMorningInspired(c)+max(c-1,0),mountain);
 if(rivals>0){float yr=dot(c,float3(.2126,.7152,.0722));float3 rcol=max(0,(lerp(yr.xxx,c,.83)-.4)*1.13+.4)*lerp(float3(.76,.98,1.16),float3(1.12,1.03,.87),smoothstep(.15,.85,yr));c=lerp(c,rcol,rivals);}
 if(g==0x514514u && h==0u)return clamp(c,0,65000);
 float4 f=float4(g&63u,(g>>6)&63u,(g>>12)&63u,g>>18)-20.0;
 c=max(c,0.0)*exp2(f.x*.1);
 c*=float3(1+f.w*.009,1,1-f.w*.009);
 float y=dot(c,float3(.2126,.7152,.0722));
 c=max(lerp(y.xxx,c,1+f.z*.025),0.0);
 c*=pow(clamp(y/.18,.01,16.0),f.y*.012);
 float peak=max(c.x,max(c.y,c.z));
 float excess=max(0.0,peak-.65);
 c*=1.0/(1.0+float(h&31u)*.022*excess);
 float haze=float((h>>5)&31u)*.006*(1-smoothstep(.25,.95,uv.y));
 c=lerp(c,float3(.47,.56,.68),haze);
 float2 r=uv-.5;
 return clamp(c*(1-float((h>>10)&31u)*.018*smoothstep(.08,.50,dot(r,r))),0,65000);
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
    if(!all(isfinite(delta))||!isfinite(span)||span<1.0){HistoryColor[target]=DirtGrade(Disperse(uv,center),uv);return;}
    const float cap=0.035*float(HistoryHeight)*clamp(BlurLength,0.25,4.0);
    const float limit=lerp(cap,min(cap,0.008*float(HistoryHeight)),spin.confidence);
    const float spanScale=min(1.0,limit/max(span,1e-6));
    delta*=spanScale;
    const int n=clamp(int(SampleLimit),8,16);
    const float jitter=VectorNoise(thread.xy)-0.5;
    const float centerDepth=DistanceAt(rp);
    float3 sum=0.0;float total=0.0;float nominal=0.0;
    const float userRejection=saturate(float(RejectionPercent&255u)/100.0);
    // Wheel-specific protection is separate from the scenery shutter.
    // A continuous confidence transition avoids a hard wheel/scenery seam.
    const float wheelProtection=smoothstep(0.10,0.65,spin.confidence);
    float bodyConfidence=0.0;
    if(inverseZ<0.0 && isfinite(inverseZ) && abs(tagged.w)>=2.0)
        bodyConfidence=VehicleConfidence(tagged.w,CameraOrigin.xyz+ViewOffset(renderUV,inverseZ),tagged.xyz);
    const float bodyProtection=smoothstep(0.15,0.65,bodyConfidence);
    const float vehicleProtection=(DisableLegacyGuards&1u)==0u?max(wheelProtection,bodyProtection):0.0;
    const float sceneryRejection=userRejection*0.35;
    const float wheelRejection=max(0.75,userRejection);
    const float rejection=lerp(sceneryRejection,wheelRejection,vehicleProtection);
    // Use a one-render-pixel neighborhood for a soft silhouette guard.
    // Do not promote the background center to a vehicle: only restrict
    // cross-surface taps, never shorten its exposure or change its filter.
    float edgeProtection=vehicleProtection;
    if((DisableLegacyGuards&1u)==0u && vehicleProtection<0.95){
        const int2 hi=int2(renderSize)-1;
        [unroll] for(int j=0;j<4;++j){
            int2 off=j==0?int2(1,0):j==1?int2(-1,0):j==2?int2(0,1):int2(0,-1);
            int2 p=clamp(rp+off,int2(0,0),hi);
            float4 tag=TaggedMotion.Load(int3(p+int2(RenderOrigin),0));
            if(tag.w!=tagged.w && abs(tag.w)>=2.0)
                edgeProtection=max(edgeProtection,0.65*TapVehicle(p,renderSize,tag));
        }
    }
    // Recover uncertain vehicle pixels near a confirmed rigid body. This is
    // deliberately local and depth-compatible, not a full-screen bright mask.
    float adjacentBody=0.0;
    if((DisableLegacyGuards&1u)==0u && vehicleProtection<0.85 && spin.confidence<0.25 && centerDepth<25.0){
        const int2 hi=int2(renderSize)-1;
        [unroll] for(int j=0;j<8;++j){
            int2 off=int2((j%3)-1,(j/3)-1);
            if(j>=4) off=int2(((j+1)%3)-1,((j+1)/3)-1);
            int2 p=clamp(rp+off*2,int2(0,0),hi);
            float4 tag=TaggedMotion.Load(int3(p+int2(RenderOrigin),0));
            float d=DistanceAt(p);
            float depthMatch=1.0-smoothstep(0.035,0.15,abs(d-centerDepth)/max(centerDepth,1e-4));
            adjacentBody=max(adjacentBody,TapVehicle(p,renderSize,tag)*depthMatch);
        }
    }
    // A missing or inconsistent glass tag can otherwise select scenery blur.
    // Shorten only uncertain, nearby vehicle-associated motion.
    float uncertainSurface=saturate(adjacentBody*(1.0-vehicleProtection))*(1.0-wheelProtection);
    float surfaceScale=lerp(1.0,0.22,uncertainSurface);
    delta*=surfaceScale;
    // Separate lamp-like highlights from general rigid body blur. Relative
    // local peak contrast catches red tail lamps as well as white headlights.
    // Only vehicle-associated pixels qualify; no global brightness rejection.
    float centerLight=0.0;
    if(edgeProtection>0.15){
        const int2 hp=int2(thread.xy),hi=int2(historySize)-1;
        float3 c0=max(center,0.0);
        float peak=max(c0.r,max(c0.g,c0.b));
        float surround=0.0;
        [unroll] for(int j=0;j<4;++j){
            int2 off=j==0?int2(2,0):j==1?int2(-2,0):j==2?int2(0,2):int2(0,-2);
            float3 nc=max(CleanHistory.Load(int3(clamp(hp+off,int2(0,0),hi),0)),0.0);
            surround+=max(nc.r,max(nc.g,nc.b))*0.25;
        }
        centerLight=edgeProtection*smoothstep(0.20,0.65,max(0.0,peak-surround)/max(peak,1e-5));
    }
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
    thin*= (1.0-smoothstep(0.0,0.25,spin.confidence))*(1.0-((DisableLegacyGuards&1u)==0u?bodyProtection:0.0));
    [loop] for(int i=0;i<n;++i) {
        const float t=(float(i)+0.5+jitter)/float(n)-0.5;
        // Smooth shutter tails; keep the original uniform shutter at rejection=0.
        const float shutter=lerp(1.0,0.55+0.45*cos(3.14159265*t),rejection);
        nominal+=shutter;
        const float2 tap=uv+(wheel?lerp(linearDelta*spanScale*t,SpinUV(current,ndc,spin,angle*spanScale*t),spin.confidence):delta*t);
        if(any(tap<0.0)||any(tap>=1.0))continue;
        if(!all(isfinite(tap)))continue;
        float surfaceWeight=1.0;
        float vehicleBoundary=0.0;
        const int2 tapPixel=min(int2(tap*float2(renderSize)),int2(renderSize)-1);
        const float4 tapTag=TaggedMotion.Load(int3(tapPixel+int2(RenderOrigin),0));
        if((DisableLegacyGuards&1u)==0u && tapTag.w!=tagged.w){
            const float tapVehicle=TapVehicle(tapPixel,renderSize,tapTag);
            // Strong protection in BOTH directions. Preserve same-instance
            // motion; a different moving vehicle is also a separate surface.
            vehicleBoundary=max(vehicleProtection,tapVehicle);
            surfaceWeight=1.0-max(wheelProtection,0.98*vehicleBoundary);
        }
        // Reject bilinear footprints that straddle a classified car even
        // when the nearest render pixel is scenery. Only inspect nearby
        // tags on potentially mixed footprints.
        float footprintGuard=0.0;
        if((DisableLegacyGuards&1u)==0u && vehicleBoundary<0.95){
            int2 lo=int2(floor(tap*float2(renderSize)-0.5));
            int2 hi=int2(renderSize)-1;
            [unroll] for(int k=0;k<4;++k){
                int2 p=clamp(lo+int2(k&1,k>>1),int2(0,0),hi);
                float4 tag=TaggedMotion.Load(int3(p+int2(RenderOrigin),0));
                if(tag.w!=tagged.w && tag.w!=tapTag.w){
                    footprintGuard=max(footprintGuard, max(vehicleProtection,TapVehicle(p,renderSize,tag)));
                }
            }
        }
        // Soft edge expansion affects only mismatched taps, not scenery
        // blur length or the general depth/motion rejection coefficient.
        if(tapTag.w!=tagged.w && edgeProtection>vehicleProtection && vehicleBoundary>0.0)
            vehicleBoundary=max(vehicleBoundary,edgeProtection);
        surfaceWeight=min(surfaceWeight,1.0-0.98*vehicleBoundary);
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
            weight=lerp(sceneryWeight*nearGuard,wheelWeight,vehicleProtection);
            boundary*=1.0-0.80*relax;
        }
        // Adaptive vector compatibility in output pixels. This is active even
        // when the older user rejection slider is at zero, like the HPR test.
        // Preserve validated wheel motion: its rotational reconstruction is not
        // directly comparable to the ordinary velocity buffer.
        const float2 tapMotion=MotionPixels.Load(int3(tapPixel,0));
        const float2 toOutput=float2(historySize)/float2(renderSize);
        const float2 centerPx=motion*toOutput;
        const float2 tapPx=tapMotion*toOutput;
        float adaptive=1.0;
        if(all(isfinite(centerPx)) && all(isfinite(tapPx))){
            const float tolerance=1.5+0.20*max(length(centerPx),length(tapPx));
            adaptive=1.0-smoothstep(tolerance,3.0*tolerance,length(tapPx-centerPx));
        }
        adaptive=lerp(adaptive,1.0,wheelProtection);
        const float taperedShutter=1.0-0.9*abs(t);
        weight*=surfaceWeight*shutter*taperedShutter*adaptive;
        // Avoid interpolating a rejected surface into an accepted one near
        // motion/depth boundaries. Interior scenery keeps bilinear sampling.
        const int2 hp=clamp(int2(tap*float2(historySize)),int2(0,0),int2(historySize)-1);
        const float3 linearColor=CleanHistory.SampleLevel(LinearClamp,tap,0.0);
        const float3 pointColor=CleanHistory.Load(int3(hp,0));
        // Bilinear scenery taps maintain continuous thin detail; use point
        // sampling near boundaries primarily for validated spinning wheels.
        const float pointMix=max(max(lerp(0.10*userRejection,wheelRejection,vehicleProtection)*smoothstep(0.15,0.65,boundary),1.0-surfaceWeight),footprintGuard);
        // Lamp-edge guard: suppress strong color/brightness discontinuities
        // in both directions only at a classified vehicle or its boundary.
        // This also catches same-instance lamp/body transitions missed by
        // the instance boundary test. Leave low-contrast body motion intact.
        float lampGuard=0.0;
        const float lightContext=max(max(vehicleProtection,vehicleBoundary),max(max(edgeProtection,footprintGuard),adjacentBody));
        if(lightContext>0.15){
            float contrast=LightContrast(center,pointColor);
            float3 tc=max(pointColor,0.0),cc=max(center,0.0);
            float tp=max(tc.r,max(tc.g,tc.b)),cp=max(cc.r,max(cc.g,cc.b));
            float brightTap=smoothstep(0.45,0.90,max(0.0,tp-cp)/max(tp,1e-5));
            // A bright incoming sample must be vehicle-associated, not just
            // an arbitrary bright patch of scenery near a vehicle.
            float tapAssociation=max(tapTag.w==tagged.w?vehicleProtection:vehicleBoundary,adjacentBody*0.8);
            float incoming=brightTap*tapAssociation;
            lampGuard=saturate(max(centerLight,incoming)*contrast);
            weight*=1.0-smoothstep(0.08,0.55,lampGuard);
        }
        // Test the actual reconstructed-color bilinear footprint instead of
        // assuming it is identical to the lower-resolution geometry footprint.
        float historyGuard=0.0;
        if(lightContext>0.25 && wheelProtection<0.8){
            int2 lo=int2(floor(tap*float2(historySize)-0.5));
            int2 hi=int2(historySize)-1;
            [unroll] for(int k=0;k<4;++k){
                int2 hp2=clamp(lo+int2(k&1,k>>1),int2(0,0),hi);
                float3 c2=CleanHistory.Load(int3(hp2,0));
                historyGuard=max(historyGuard,LightContrast(pointColor,c2)*lightContext);
            }
            float contrast=LightContrast(center,pointColor);
            weight*=1.0-smoothstep(0.35,0.85,contrast*uncertainSurface);
        }
        const float mixWeight=max(max(pointMix,lampGuard),historyGuard);
        const float3 tapColor=lerp(linearColor,pointColor,mixWeight);
        sum+=Disperse(tap,tapColor,mixWeight,saturate(max(max(lampGuard,historyGuard),footprintGuard)))*weight;
        total+=weight;
    }
    const float3 dispersedCenter=Disperse(uv,center,0.0,saturate(centerLight));
    const float3 filtered=total>1e-5?sum/total:dispersedCenter;
    const float coverageThreshold=lerp(0.12,lerp(0.15,0.30,wheelRejection),vehicleProtection);
    const float coverage=saturate(total/max(2.0,nominal*max(coverageThreshold,0.65*max(centerLight,uncertainSurface))));
    // Both branches already contain CA; never add sharp-scene RGB after blur.
    HistoryColor[target]=DirtGrade(clamp(lerp(dispersedCenter,filtered,coverage),0.0,65000.0),uv);
}
