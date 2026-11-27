;
; Input signature:
;
; Name                 Index   Mask Register SysValue  Format   Used
; -------------------- ----- ------ -------- -------- ------- ------
; SV_Position              0   xyzw        0      POS   float       
; TEXCOORD                 0   xy          1     NONE   float   xy  
;
;
; Output signature:
;
; Name                 Index   Mask Register SysValue  Format   Used
; -------------------- ----- ------ -------- -------- ------- ------
; SV_Target                0   xyzw        0   TARGET   float   xyzw
;
; shader hash: 22f3688a79f55b58724fcd8830c9e5ce
;
; Pipeline Runtime Information: 
;
;PSVRuntimeInfo:
; Pixel Shader
; DepthOutput=0
; SampleFrequency=0
; MinimumExpectedWaveLaneCount: 0
; MaximumExpectedWaveLaneCount: 4294967295
; UsesViewID: false
; SigInputElements: 2
; SigOutputElements: 1
; SigPatchConstOrPrimElements: 0
; SigInputVectors: 2
; SigOutputVectors[0]: 1
; SigOutputVectors[1]: 0
; SigOutputVectors[2]: 0
; SigOutputVectors[3]: 0
;
;
; Input signature:
;
; Name                 Index             InterpMode DynIdx
; -------------------- ----- ---------------------- ------
; SV_Position              0          noperspective       
; TEXCOORD                 0                 linear       
;
; Output signature:
;
; Name                 Index             InterpMode DynIdx
; -------------------- ----- ---------------------- ------
; SV_Target                0                              
;
; Buffer Definitions:
;
; cbuffer 
; {
;
;   [3248 x i8] (type annotation not present)
;
; }
;
; cbuffer 
; {
;
;   [128 x i8] (type annotation not present)
;
; }
;
; cbuffer 
; {
;
;   [128 x i8] (type annotation not present)
;
; }
;
;
; Resource Bindings:
;
; Name                                 Type  Format         Dim      ID      HLSL Bind  Count
; ------------------------------ ---------- ------- ----------- ------- -------------- ------
;                                   cbuffer      NA          NA     CB0     cb0,space1     1
;                                   cbuffer      NA          NA     CB1     cb4,space1     1
;                                   cbuffer      NA          NA     CB2            cb1     1
;                                   sampler      NA          NA      S0             s0    14
;                                   texture     f32          2d      T0             t0    33
;                                   texture     f32          3d      T1      t0,space2    11
;                                   texture     f32          2d      T2     t0,space12    14
;                                   texture     f32          2d      T3     t0,space79    18
;
;
; ViewId state:
;
; Number of inputs: 6, outputs: 4
; Outputs dependent on ViewId: {  }
; Inputs contributing to computation of Outputs:
;   output 0 depends on inputs: { 4, 5 }
;   output 1 depends on inputs: { 4, 5 }
;   output 2 depends on inputs: { 4, 5 }
;
target datalayout = "e-m:e-p:32:32-i1:32-i8:32-i16:32-i32:32-i64:64-f16:32-f32:32-f64:64-n8:16:32:64"
target triple = "dxil-ms-dx"

%dx.types.Handle = type { i8* }
%dx.types.CBufRet.f32 = type { float, float, float, float }
%dx.types.CBufRet.i32 = type { i32, i32, i32, i32 }
%dx.types.ResRet.f32 = type { float, float, float, float, i32 }
%"class.Texture2D<vector<float, 4> >" = type { <4 x float>, %"class.Texture2D<vector<float, 4> >::mips_type" }
%"class.Texture2D<vector<float, 4> >::mips_type" = type { i32 }
%"class.Texture3D<vector<float, 4> >" = type { <4 x float>, %"class.Texture3D<vector<float, 4> >::mips_type" }
%"class.Texture3D<vector<float, 4> >::mips_type" = type { i32 }
%dx.alignment.legacy.View_eParams = type { %dx.alignment.legacy.struct.gooViewParams }
%dx.alignment.legacy.struct.gooViewParams = type { [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], [4 x <4 x float>], <4 x float>, <4 x float>, <4 x float>, <4 x float>, <4 x float>, <4 x i32>, <4 x i32>, <4 x i32>, <2 x float>, <2 x float>, <2 x float>, <2 x i32>, <2 x i32>, <2 x i32>, <2 x float>, <2 x float>, <2 x float>, <2 x float>, %struct.gooFrameInterpolationParams, <2 x float>, <2 x float>, <4 x float>, <3 x float>, float, <3 x float>, float, <3 x float>, float, <3 x float>, i32, <3 x float>, float, <3 x float>, i32, <2 x float>, float, float, <3 x float>, float, <3 x float>, float, <3 x float>, float, <3 x float>, float, float, float, i32, i32, i32, i32, i32, float, %dx.alignment.legacy.struct.gooShadowParams, %dx.alignment.legacy.struct.gooShadowParams, %struct.gooLightingParams, %struct.gooGiClipmapParams, %struct.gooCloudDomeParams, %struct.gooGodRaysParams, %struct.gooVolumetricFogParams, %struct.gooVolumetricFogParams }
%struct.gooFrameInterpolationParams = type { float, float, float, i32 }
%dx.alignment.legacy.struct.gooShadowParams = type { <2 x float>, i32, float, [3 x <4 x float>], i32, i32, i32, i32, [4 x %dx.alignment.legacy.struct.gooShadowCascadeParams] }
%dx.alignment.legacy.struct.gooShadowCascadeParams = type { i32, i32, float, float, float, float, float, float, float, float, float, float, float, float, float, float, [3 x <4 x float>] }
%struct.gooLightingParams = type { <3 x i32>, float, float, float, float, float, float, float, float, float, <4 x float>, i32, i32, i32, i32 }
%struct.gooGiClipmapParams = type { [4 x %struct.gooGiClipmapLevelParams], i32, float, float, float }
%struct.gooGiClipmapLevelParams = type { <3 x float>, float, <3 x float>, float, <3 x float>, float, <2 x float>, <2 x float>, <2 x float>, float, float }
%struct.gooCloudDomeParams = type { <3 x float>, i32, <3 x float>, i32, <3 x float>, float, <3 x float>, i32, float, float, float, float }
%struct.gooGodRaysParams = type { <3 x float>, float, <3 x float>, i32, <3 x float>, i32, <3 x float>, float, <2 x float>, float, float }
%struct.gooVolumetricFogParams = type { i32, float, <2 x float>, <4 x float>, <3 x float>, float, float, float, float, float }
%Global_eParams = type { %struct.gooGlobalParams }
%struct.gooGlobalParams = type { i32, float, i32, float, float, i32, float, i32, %struct.gooAtmosphericsParams, float, float, float, i32, i32, i32, <2 x float>, <2 x float>, <2 x float>, i32, i32, i32, i32 }
%struct.gooAtmosphericsParams = type { float, <3 x float>, float, float, float, float }
%gBatchConstants = type { %struct.PostEffectsBatchConstants }
%struct.PostEffectsBatchConstants = type { %struct.PostEffectsSettings, <2 x i32>, <2 x float>, <2 x float>, <2 x float>, float, i32, i32, float, float, float, i32, float, <2 x i32>, float, float, i32, float, float, i32 }
%struct.PostEffectsSettings = type { i32, float, float, float, float, float, float, float }
%struct.SamplerState = type { i32 }

@kernel.i.i.i.hca = internal unnamed_addr constant [3 x float] [float 0x3FD542C3C0000000, float 0x3FD57A7CA0000000, float 0x3FD542C3C0000000]

define void @HistoryToBackBufferWithFilterPSMain_HDR() {
  %1 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 2, i32 2, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %2 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 2, i32 1, i32 4, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %3 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 2, i32 0, i32 0, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %4 = call float @dx.op.loadInput.f32(i32 4, i32 1, i32 0, i8 0, i32 undef)  ; LoadInput(inputSigId,rowIndex,colIndex,gsVertexAxis)
  %5 = call float @dx.op.loadInput.f32(i32 4, i32 1, i32 0, i8 1, i32 undef)  ; LoadInput(inputSigId,rowIndex,colIndex,gsVertexAxis)
  %6 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 3)  ; CBufferLoadLegacy(handle,regIndex)
  %7 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %8 = extractvalue %dx.types.CBufRet.f32 %7, 0
  %9 = extractvalue %dx.types.CBufRet.f32 %6, 0
  %10 = extractvalue %dx.types.CBufRet.f32 %6, 1
  %11 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %12 = extractvalue %dx.types.CBufRet.i32 %11, 1
  %13 = add i32 %12, 4
  %14 = fcmp fast ogt float %8, %8
  %15 = add i32 %13, 0
  %16 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %15, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  br i1 %14, label %17, label %114

; <label>:17                                      ; preds = %0
  %18 = extractvalue %dx.types.CBufRet.f32 %6, 3
  %19 = extractvalue %dx.types.CBufRet.f32 %6, 2
  %20 = fsub fast float %5, %10
  %21 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %22 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %16, %dx.types.Handle %21, float %4, float %20, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %23 = extractvalue %dx.types.ResRet.f32 %22, 0
  %24 = extractvalue %dx.types.ResRet.f32 %22, 1
  %25 = extractvalue %dx.types.ResRet.f32 %22, 2
  %26 = fsub fast float %4, %9
  %27 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %16, %dx.types.Handle %21, float %26, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %28 = extractvalue %dx.types.ResRet.f32 %27, 0
  %29 = extractvalue %dx.types.ResRet.f32 %27, 1
  %30 = extractvalue %dx.types.ResRet.f32 %27, 2
  %31 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %16, %dx.types.Handle %21, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %32 = extractvalue %dx.types.ResRet.f32 %31, 0
  %33 = extractvalue %dx.types.ResRet.f32 %31, 1
  %34 = extractvalue %dx.types.ResRet.f32 %31, 2
  %35 = fadd fast float %9, %4
  %36 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %16, %dx.types.Handle %21, float %35, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %37 = extractvalue %dx.types.ResRet.f32 %36, 0
  %38 = extractvalue %dx.types.ResRet.f32 %36, 1
  %39 = extractvalue %dx.types.ResRet.f32 %36, 2
  %40 = fadd fast float %10, %5
  %41 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %16, %dx.types.Handle %21, float %4, float %40, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %42 = extractvalue %dx.types.ResRet.f32 %41, 0
  %43 = extractvalue %dx.types.ResRet.f32 %41, 1
  %44 = extractvalue %dx.types.ResRet.f32 %41, 2
  %45 = add i32 %12, 10
  %46 = add i32 %45, 0
  %47 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %46, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %48 = call %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32 73, %dx.types.Handle %47, %dx.types.Handle %21, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 0)  ; TextureGather(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,channel)
  %49 = extractvalue %dx.types.ResRet.f32 %48, 0
  %50 = extractvalue %dx.types.ResRet.f32 %48, 1
  %51 = extractvalue %dx.types.ResRet.f32 %48, 2
  %52 = extractvalue %dx.types.ResRet.f32 %48, 3
  %53 = call float @dx.op.binary.f32(i32 36, float %51, float %52)  ; FMin(a,b)
  %54 = call float @dx.op.binary.f32(i32 36, float %50, float %53)  ; FMin(a,b)
  %55 = call float @dx.op.binary.f32(i32 36, float %49, float %54)  ; FMin(a,b)
  %56 = call float @dx.op.tertiary.f32(i32 46, float %55, float %19, float %18)  ; FMad(a,b,c)
  %57 = call float @dx.op.binary.f32(i32 35, float %38, float %43)  ; FMax(a,b)
  %58 = call float @dx.op.binary.f32(i32 35, float %29, float %57)  ; FMax(a,b)
  %59 = call float @dx.op.binary.f32(i32 35, float %24, float %58)  ; FMax(a,b)
  %60 = call float @dx.op.binary.f32(i32 36, float %38, float %43)  ; FMin(a,b)
  %61 = call float @dx.op.binary.f32(i32 36, float %29, float %60)  ; FMin(a,b)
  %62 = call float @dx.op.binary.f32(i32 36, float %24, float %61)  ; FMin(a,b)
  %63 = fcmp fast ole float %33, 1.000000e+00
  %64 = call float @dx.op.unary.f32(i32 23, float %33)  ; Log(value)
  %65 = fmul fast float %64, 0x3FDD1745E0000000
  %66 = call float @dx.op.unary.f32(i32 21, float %65)  ; Exp(value)
  %67 = select i1 %63, float %66, float %33
  %68 = fmul fast float %56, %8
  %69 = fcmp fast ogt float %56, 0.000000e+00
  br i1 %69, label %70, label %92, !dx.controlflow.hints !28

; <label>:70                                      ; preds = %17
  %71 = fcmp fast ole float %59, 1.000000e+00
  %72 = call float @dx.op.unary.f32(i32 23, float %59)  ; Log(value)
  %73 = fmul fast float %72, 0x3FDD1745E0000000
  %74 = call float @dx.op.unary.f32(i32 21, float %73)  ; Exp(value)
  %75 = select i1 %71, float %74, float %59
  %76 = fsub fast float %75, %67
  %77 = call float @dx.op.unary.f32(i32 6, float %76)  ; FAbs(value)
  %78 = fcmp fast ole float %62, 1.000000e+00
  %79 = call float @dx.op.unary.f32(i32 23, float %62)  ; Log(value)
  %80 = fmul fast float %79, 0x3FDD1745E0000000
  %81 = call float @dx.op.unary.f32(i32 21, float %80)  ; Exp(value)
  %82 = select i1 %78, float %81, float %62
  %83 = fsub fast float %82, %67
  %84 = call float @dx.op.unary.f32(i32 6, float %83)  ; FAbs(value)
  %85 = call float @dx.op.binary.f32(i32 35, float %77, float %84)  ; FMax(a,b)
  %86 = fmul fast float %85, 3.000000e+00
  %87 = fadd fast float %86, 1.000000e+00
  %88 = fdiv fast float 1.250000e+00, %87
  %89 = fadd fast float %88, -2.500000e-01
  %90 = call float @dx.op.unary.f32(i32 7, float %89)  ; Saturate(value)
  %91 = fmul fast float %90, %68
  br label %92

; <label>:92                                      ; preds = %70, %17
  %93 = phi float [ %91, %70 ], [ %68, %17 ]
  %94 = fadd fast float %93, 1.000000e+00
  %95 = fmul fast float %93, -2.500000e-01
  %96 = fmul fast float %94, %32
  %97 = fmul fast float %94, %33
  %98 = fmul fast float %94, %34
  %99 = fadd fast float %28, %23
  %100 = fadd fast float %99, %37
  %101 = fadd fast float %100, %42
  %102 = fmul fast float %95, %101
  %103 = fadd fast float %102, %96
  %104 = fadd fast float %29, %24
  %105 = fadd fast float %104, %38
  %106 = fadd fast float %105, %43
  %107 = fmul fast float %95, %106
  %108 = fadd fast float %107, %97
  %109 = fadd fast float %30, %25
  %110 = fadd fast float %109, %39
  %111 = fadd fast float %110, %44
  %112 = fmul fast float %95, %111
  %113 = fadd fast float %112, %98
  br label %120

; <label>:114                                     ; preds = %0
  %115 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %116 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %16, %dx.types.Handle %115, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %117 = extractvalue %dx.types.ResRet.f32 %116, 0
  %118 = extractvalue %dx.types.ResRet.f32 %116, 1
  %119 = extractvalue %dx.types.ResRet.f32 %116, 2
  br label %120

; <label>:120                                     ; preds = %114, %92
  %121 = phi float [ %103, %92 ], [ %117, %114 ]
  %122 = phi float [ %108, %92 ], [ %118, %114 ]
  %123 = phi float [ %113, %92 ], [ %119, %114 ]
  %124 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 16, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %125 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %126 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %124, %dx.types.Handle %125, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %127 = extractvalue %dx.types.ResRet.f32 %126, 0
  %128 = extractvalue %dx.types.ResRet.f32 %126, 1
  %129 = extractvalue %dx.types.ResRet.f32 %126, 2
  %130 = extractvalue %dx.types.ResRet.f32 %126, 3
  %131 = fsub fast float 1.000000e+00, %130
  %132 = fmul fast float %131, %121
  %133 = fmul fast float %131, %122
  %134 = fmul fast float %131, %123
  %135 = fadd fast float %132, %127
  %136 = fadd fast float %133, %128
  %137 = fadd fast float %134, %129
  %138 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %139 = extractvalue %dx.types.CBufRet.f32 %138, 3
  %140 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %2, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %141 = extractvalue %dx.types.CBufRet.i32 %140, 1
  %142 = icmp eq i32 %141, 0
  br i1 %142, label %143, label %150

; <label>:143                                     ; preds = %120
  %144 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %145 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %146 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %144, %dx.types.Handle %145, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %147 = extractvalue %dx.types.ResRet.f32 %146, 0
  %148 = extractvalue %dx.types.ResRet.f32 %146, 1
  %149 = extractvalue %dx.types.ResRet.f32 %146, 2
  br label %150

; <label>:150                                     ; preds = %143, %120
  %151 = phi float [ %147, %143 ], [ 0.000000e+00, %120 ]
  %152 = phi float [ %148, %143 ], [ 0.000000e+00, %120 ]
  %153 = phi float [ %149, %143 ], [ 0.000000e+00, %120 ]
  %154 = call float @dx.op.tertiary.f32(i32 46, float %135, float %139, float %151)  ; FMad(a,b,c)
  %155 = call float @dx.op.tertiary.f32(i32 46, float %136, float %139, float %152)  ; FMad(a,b,c)
  %156 = call float @dx.op.tertiary.f32(i32 46, float %137, float %139, float %153)  ; FMad(a,b,c)
  %157 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 7)  ; CBufferLoadLegacy(handle,regIndex)
  %158 = extractvalue %dx.types.CBufRet.i32 %157, 0
  %159 = icmp eq i32 %158, 0
  br i1 %159, label %160, label %246

; <label>:160                                     ; preds = %150
  %161 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 7)  ; CBufferLoadLegacy(handle,regIndex)
  br label %162

; <label>:162                                     ; preds = %235, %160
  %163 = phi float [ 0.000000e+00, %160 ], [ %231, %235 ]
  %164 = phi float [ 0.000000e+00, %160 ], [ %232, %235 ]
  %165 = phi float [ 0.000000e+00, %160 ], [ %233, %235 ]
  %166 = phi i32 [ -1, %160 ], [ %179, %235 ]
  br label %167

; <label>:167                                     ; preds = %167, %162
  %168 = phi float [ %163, %162 ], [ %231, %167 ]
  %169 = phi float [ %164, %162 ], [ %232, %167 ]
  %170 = phi float [ %165, %162 ], [ %233, %167 ]
  %171 = phi i32 [ -1, %162 ], [ %176, %167 ]
  %172 = sitofp i32 %166 to float
  %173 = sitofp i32 %171 to float
  %174 = fmul fast float %172, 5.000000e-01
  %175 = fmul fast float %173, 5.000000e-01
  %176 = add nsw i32 %171, 1
  %177 = getelementptr inbounds [3 x float], [3 x float]* @kernel.i.i.i.hca, i32 0, i32 %176
  %178 = load float, float* %177, align 4, !tbaa !29
  %179 = add nsw i32 %166, 1
  %180 = getelementptr inbounds [3 x float], [3 x float]* @kernel.i.i.i.hca, i32 0, i32 %179
  %181 = load float, float* %180, align 4, !tbaa !29
  %182 = fmul fast float %181, %178
  %183 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 2)  ; CBufferLoadLegacy(handle,regIndex)
  %184 = extractvalue %dx.types.CBufRet.i32 %183, 0
  %185 = extractvalue %dx.types.CBufRet.i32 %183, 1
  %186 = uitofp i32 %184 to float
  %187 = uitofp i32 %185 to float
  %188 = fmul fast float %186, %4
  %189 = fmul fast float %187, %5
  %190 = fadd fast float %188, %174
  %191 = fadd fast float %189, %175
  %192 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 2)  ; CBufferLoadLegacy(handle,regIndex)
  %193 = extractvalue %dx.types.CBufRet.f32 %192, 2
  %194 = extractvalue %dx.types.CBufRet.f32 %192, 3
  %195 = fmul fast float %190, %193
  %196 = fmul fast float %191, %194
  %197 = fadd fast float %195, 5.000000e-01
  %198 = fadd fast float %196, 5.000000e-01
  %199 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 7)  ; CBufferLoadLegacy(handle,regIndex)
  %200 = extractvalue %dx.types.CBufRet.f32 %199, 2
  %201 = fmul fast float %198, %200
  %202 = fmul fast float %201, %197
  %203 = fmul fast float %202, 0x40289D89E0000000
  %204 = fsub fast float -0.000000e+00, %203
  %205 = fcmp fast oge float %203, %204
  %206 = call float @dx.op.unary.f32(i32 6, float %203)  ; FAbs(value)
  %207 = call float @dx.op.unary.f32(i32 22, float %206)  ; Frc(value)
  %208 = fsub fast float -0.000000e+00, %207
  %209 = select i1 %205, float %207, float %208
  %210 = fmul fast float %209, 1.300000e+01
  %211 = fadd fast float %210, 1.000000e+00
  %212 = fmul fast float %202, 0x3FF4D02140000000
  %213 = fsub fast float -0.000000e+00, %212
  %214 = fcmp fast oge float %212, %213
  %215 = call float @dx.op.unary.f32(i32 6, float %212)  ; FAbs(value)
  %216 = call float @dx.op.unary.f32(i32 22, float %215)  ; Frc(value)
  %217 = fsub fast float -0.000000e+00, %216
  %218 = select i1 %214, float %216, float %217
  %219 = fmul fast float %218, 1.230000e+04
  %220 = fadd fast float %219, 1.000000e+02
  %221 = fmul fast float %220, %211
  %222 = fsub fast float -0.000000e+00, %221
  %223 = fcmp fast oge float %221, %222
  %224 = call float @dx.op.unary.f32(i32 6, float %221)  ; FAbs(value)
  %225 = call float @dx.op.unary.f32(i32 22, float %224)  ; Frc(value)
  %226 = fsub fast float -0.000000e+00, %225
  %227 = select i1 %223, float %225, float %226
  %228 = fmul fast float %227, 0x3F847AE140000000
  %229 = fadd fast float %228, 0xBF747AE140000000
  %230 = fmul fast float %229, %182
  %231 = fadd fast float %230, %168
  %232 = fadd fast float %230, %169
  %233 = fadd fast float %230, %170
  %234 = icmp eq i32 %176, 2
  br i1 %234, label %235, label %167

; <label>:235                                     ; preds = %167
  %236 = icmp eq i32 %179, 2
  br i1 %236, label %237, label %162

; <label>:237                                     ; preds = %235
  %238 = extractvalue %dx.types.CBufRet.f32 %161, 1
  %239 = fmul fast float %238, 0x403FFFFC00000000
  %240 = fmul fast float %239, %231
  %241 = fmul fast float %239, %232
  %242 = fmul fast float %239, %233
  %243 = fadd fast float %240, %154
  %244 = fadd fast float %241, %155
  %245 = fadd fast float %242, %156
  br label %1605

; <label>:246                                     ; preds = %150
  %247 = icmp eq i32 %158, 1
  br i1 %247, label %248, label %686

; <label>:248                                     ; preds = %246
  %249 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 7)  ; CBufferLoadLegacy(handle,regIndex)
  %250 = extractvalue %dx.types.CBufRet.f32 %249, 1
  %251 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 6)  ; CBufferLoadLegacy(handle,regIndex)
  %252 = extractvalue %dx.types.CBufRet.f32 %251, 2
  %253 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 0, i32 0, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %254 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %255 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %253, %dx.types.Handle %254, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %256 = extractvalue %dx.types.ResRet.f32 %255, 0
  %257 = fcmp fast une float %256, 0.000000e+00
  br i1 %257, label %258, label %265

; <label>:258                                     ; preds = %248
  %259 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %3, i32 78)  ; CBufferLoadLegacy(handle,regIndex)
  %260 = extractvalue %dx.types.CBufRet.f32 %259, 0
  %261 = extractvalue %dx.types.CBufRet.f32 %259, 1
  %262 = call float @dx.op.tertiary.f32(i32 46, float %256, float %260, float %261)  ; FMad(a,b,c)
  %263 = fdiv fast float 1.000000e+00, %262
  %264 = fsub fast float -0.000000e+00, %263
  br label %265

; <label>:265                                     ; preds = %258, %248
  %266 = phi float [ %264, %258 ], [ %252, %248 ]
  %267 = call float @dx.op.binary.f32(i32 36, float %252, float 1.000000e+03)  ; FMin(a,b)
  %268 = call float @dx.op.binary.f32(i32 36, float %266, float 1.000000e+03)  ; FMin(a,b)
  %269 = fsub fast float %268, %267
  %270 = call float @dx.op.unary.f32(i32 6, float %269)  ; FAbs(value)
  %271 = fmul fast float %250, 5.000000e+00
  %272 = fmul fast float %271, %270
  %273 = fcmp fast ogt float %272, 1.000000e+02
  %274 = fmul fast float %272, 0x3EE4F8B5A0000000
  %275 = select i1 %273, float %274, float 0.000000e+00
  %276 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 0, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %277 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 2, i32 3, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %278 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 14, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  br label %279

; <label>:279                                     ; preds = %665, %265
  %280 = phi float [ %422, %665 ], [ %154, %265 ]
  %281 = phi float [ %544, %665 ], [ %155, %265 ]
  %282 = phi float [ %673, %665 ], [ %156, %265 ]
  %283 = phi i32 [ %674, %665 ], [ 0, %265 ]
  %284 = mul nuw nsw i32 %283, 50
  %285 = sitofp i32 %284 to float
  %286 = fmul fast float %285, %4
  %287 = fmul fast float %285, %5
  %288 = call %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32 73, %dx.types.Handle %277, %dx.types.Handle %276, float %286, float %287, float undef, float undef, i32 0, i32 0, i32 0)  ; TextureGather(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,channel)
  %289 = extractvalue %dx.types.ResRet.f32 %288, 0
  %290 = extractvalue %dx.types.ResRet.f32 %288, 1
  %291 = fmul fast float %289, %275
  %292 = fadd fast float %291, %4
  %293 = fmul fast float %290, %275
  %294 = fadd fast float %293, %5
  %295 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %296 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %278, %dx.types.Handle %295, float %292, float %294, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %297 = extractvalue %dx.types.ResRet.f32 %296, 0
  %298 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 5)  ; CBufferLoadLegacy(handle,regIndex)
  %299 = extractvalue %dx.types.CBufRet.f32 %298, 0
  %300 = fmul fast float %299, %297
  %301 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 3)  ; CBufferLoadLegacy(handle,regIndex)
  %302 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %303 = extractvalue %dx.types.CBufRet.f32 %302, 0
  %304 = extractvalue %dx.types.CBufRet.f32 %301, 0
  %305 = extractvalue %dx.types.CBufRet.f32 %301, 1
  %306 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %307 = extractvalue %dx.types.CBufRet.i32 %306, 1
  %308 = add i32 %307, 4
  %309 = fcmp fast ogt float %303, 0.000000e+00
  %310 = add i32 %308, 0
  %311 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %310, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %312 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  br i1 %309, label %313, label %392

; <label>:313                                     ; preds = %279
  %314 = extractvalue %dx.types.CBufRet.f32 %301, 3
  %315 = extractvalue %dx.types.CBufRet.f32 %301, 2
  %316 = fsub fast float %294, %305
  %317 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %311, %dx.types.Handle %312, float %292, float %316, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %318 = extractvalue %dx.types.ResRet.f32 %317, 0
  %319 = extractvalue %dx.types.ResRet.f32 %317, 1
  %320 = fsub fast float %292, %304
  %321 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %311, %dx.types.Handle %312, float %320, float %294, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %322 = extractvalue %dx.types.ResRet.f32 %321, 0
  %323 = extractvalue %dx.types.ResRet.f32 %321, 1
  %324 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %311, %dx.types.Handle %312, float %292, float %294, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %325 = extractvalue %dx.types.ResRet.f32 %324, 0
  %326 = extractvalue %dx.types.ResRet.f32 %324, 1
  %327 = fadd fast float %304, %292
  %328 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %311, %dx.types.Handle %312, float %327, float %294, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %329 = extractvalue %dx.types.ResRet.f32 %328, 0
  %330 = extractvalue %dx.types.ResRet.f32 %328, 1
  %331 = fadd fast float %305, %294
  %332 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %311, %dx.types.Handle %312, float %292, float %331, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %333 = extractvalue %dx.types.ResRet.f32 %332, 0
  %334 = extractvalue %dx.types.ResRet.f32 %332, 1
  %335 = add i32 %307, 10
  %336 = add i32 %335, 0
  %337 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %336, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %338 = call %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32 73, %dx.types.Handle %337, %dx.types.Handle %312, float %292, float %294, float undef, float undef, i32 0, i32 0, i32 0)  ; TextureGather(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,channel)
  %339 = extractvalue %dx.types.ResRet.f32 %338, 0
  %340 = extractvalue %dx.types.ResRet.f32 %338, 1
  %341 = extractvalue %dx.types.ResRet.f32 %338, 2
  %342 = extractvalue %dx.types.ResRet.f32 %338, 3
  %343 = call float @dx.op.binary.f32(i32 36, float %341, float %342)  ; FMin(a,b)
  %344 = call float @dx.op.binary.f32(i32 36, float %340, float %343)  ; FMin(a,b)
  %345 = call float @dx.op.binary.f32(i32 36, float %339, float %344)  ; FMin(a,b)
  %346 = call float @dx.op.tertiary.f32(i32 46, float %345, float %315, float %314)  ; FMad(a,b,c)
  %347 = call float @dx.op.binary.f32(i32 35, float %330, float %334)  ; FMax(a,b)
  %348 = call float @dx.op.binary.f32(i32 35, float %323, float %347)  ; FMax(a,b)
  %349 = call float @dx.op.binary.f32(i32 35, float %319, float %348)  ; FMax(a,b)
  %350 = call float @dx.op.binary.f32(i32 36, float %330, float %334)  ; FMin(a,b)
  %351 = call float @dx.op.binary.f32(i32 36, float %323, float %350)  ; FMin(a,b)
  %352 = call float @dx.op.binary.f32(i32 36, float %319, float %351)  ; FMin(a,b)
  %353 = fcmp fast ole float %326, 1.000000e+00
  %354 = call float @dx.op.unary.f32(i32 23, float %326)  ; Log(value)
  %355 = fmul fast float %354, 0x3FDD1745E0000000
  %356 = call float @dx.op.unary.f32(i32 21, float %355)  ; Exp(value)
  %357 = select i1 %353, float %356, float %326
  %358 = fmul fast float %346, %303
  %359 = fcmp fast ogt float %346, 0.000000e+00
  br i1 %359, label %360, label %382, !dx.controlflow.hints !28

; <label>:360                                     ; preds = %313
  %361 = fcmp fast ole float %349, 1.000000e+00
  %362 = call float @dx.op.unary.f32(i32 23, float %349)  ; Log(value)
  %363 = fmul fast float %362, 0x3FDD1745E0000000
  %364 = call float @dx.op.unary.f32(i32 21, float %363)  ; Exp(value)
  %365 = select i1 %361, float %364, float %349
  %366 = fsub fast float %365, %357
  %367 = call float @dx.op.unary.f32(i32 6, float %366)  ; FAbs(value)
  %368 = fcmp fast ole float %352, 1.000000e+00
  %369 = call float @dx.op.unary.f32(i32 23, float %352)  ; Log(value)
  %370 = fmul fast float %369, 0x3FDD1745E0000000
  %371 = call float @dx.op.unary.f32(i32 21, float %370)  ; Exp(value)
  %372 = select i1 %368, float %371, float %352
  %373 = fsub fast float %372, %357
  %374 = call float @dx.op.unary.f32(i32 6, float %373)  ; FAbs(value)
  %375 = call float @dx.op.binary.f32(i32 35, float %367, float %374)  ; FMax(a,b)
  %376 = fmul fast float %375, 3.000000e+00
  %377 = fadd fast float %376, 1.000000e+00
  %378 = fdiv fast float 1.250000e+00, %377
  %379 = fadd fast float %378, -2.500000e-01
  %380 = call float @dx.op.unary.f32(i32 7, float %379)  ; Saturate(value)
  %381 = fmul fast float %380, %358
  br label %382

; <label>:382                                     ; preds = %360, %313
  %383 = phi float [ %381, %360 ], [ %358, %313 ]
  %384 = fadd fast float %383, 1.000000e+00
  %385 = fmul fast float %384, %325
  %386 = fadd fast float %322, %318
  %387 = fadd fast float %386, %329
  %388 = fadd fast float %387, %333
  %389 = fmul fast float %388, -2.500000e-01
  %390 = fmul fast float %389, %383
  %391 = fadd fast float %390, %385
  br label %395

; <label>:392                                     ; preds = %279
  %393 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %311, %dx.types.Handle %312, float %292, float %294, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %394 = extractvalue %dx.types.ResRet.f32 %393, 0
  br label %395

; <label>:395                                     ; preds = %392, %382
  %396 = phi float [ %391, %382 ], [ %394, %392 ]
  %397 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %398 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %124, %dx.types.Handle %397, float %292, float %294, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %399 = extractvalue %dx.types.ResRet.f32 %398, 0
  %400 = extractvalue %dx.types.ResRet.f32 %398, 3
  %401 = fsub fast float 1.000000e+00, %400
  %402 = fmul fast float %401, %396
  %403 = fadd fast float %402, %399
  %404 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %405 = extractvalue %dx.types.CBufRet.f32 %404, 3
  %406 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %2, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %407 = extractvalue %dx.types.CBufRet.i32 %406, 1
  %408 = icmp eq i32 %407, 0
  br i1 %408, label %409, label %414

; <label>:409                                     ; preds = %395
  %410 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %411 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %412 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %410, %dx.types.Handle %411, float %292, float %294, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %413 = extractvalue %dx.types.ResRet.f32 %412, 0
  br label %414

; <label>:414                                     ; preds = %409, %395
  %415 = phi float [ %413, %409 ], [ 0.000000e+00, %395 ]
  %416 = call float @dx.op.tertiary.f32(i32 46, float %403, float %405, float %415)  ; FMad(a,b,c)
  %417 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %418 = extractvalue %dx.types.CBufRet.f32 %417, 3
  %419 = fsub fast float %300, %416
  %420 = fmul fast float %418, %419
  %421 = fadd fast float %416, %280
  %422 = fadd fast float %421, %420
  %423 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %424 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %278, %dx.types.Handle %423, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %425 = extractvalue %dx.types.ResRet.f32 %424, 1
  %426 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 5)  ; CBufferLoadLegacy(handle,regIndex)
  %427 = extractvalue %dx.types.CBufRet.f32 %426, 0
  %428 = fmul fast float %427, %425
  %429 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 3)  ; CBufferLoadLegacy(handle,regIndex)
  %430 = extractvalue %dx.types.CBufRet.f32 %417, 0
  %431 = extractvalue %dx.types.CBufRet.f32 %429, 0
  %432 = extractvalue %dx.types.CBufRet.f32 %429, 1
  %433 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %434 = extractvalue %dx.types.CBufRet.i32 %433, 1
  %435 = add i32 %434, 4
  %436 = fcmp fast ogt float %430, 0.000000e+00
  %437 = add i32 %435, 0
  %438 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %437, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %439 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  br i1 %436, label %440, label %514

; <label>:440                                     ; preds = %414
  %441 = extractvalue %dx.types.CBufRet.f32 %429, 3
  %442 = extractvalue %dx.types.CBufRet.f32 %429, 2
  %443 = fsub fast float %5, %432
  %444 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %438, %dx.types.Handle %439, float %4, float %443, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %445 = extractvalue %dx.types.ResRet.f32 %444, 1
  %446 = fsub fast float %4, %431
  %447 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %438, %dx.types.Handle %439, float %446, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %448 = extractvalue %dx.types.ResRet.f32 %447, 1
  %449 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %438, %dx.types.Handle %439, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %450 = extractvalue %dx.types.ResRet.f32 %449, 1
  %451 = fadd fast float %431, %4
  %452 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %438, %dx.types.Handle %439, float %451, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %453 = extractvalue %dx.types.ResRet.f32 %452, 1
  %454 = fadd fast float %432, %5
  %455 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %438, %dx.types.Handle %439, float %4, float %454, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %456 = extractvalue %dx.types.ResRet.f32 %455, 1
  %457 = add i32 %434, 10
  %458 = add i32 %457, 0
  %459 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %458, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %460 = call %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32 73, %dx.types.Handle %459, %dx.types.Handle %439, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 0)  ; TextureGather(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,channel)
  %461 = extractvalue %dx.types.ResRet.f32 %460, 0
  %462 = extractvalue %dx.types.ResRet.f32 %460, 1
  %463 = extractvalue %dx.types.ResRet.f32 %460, 2
  %464 = extractvalue %dx.types.ResRet.f32 %460, 3
  %465 = call float @dx.op.binary.f32(i32 36, float %463, float %464)  ; FMin(a,b)
  %466 = call float @dx.op.binary.f32(i32 36, float %462, float %465)  ; FMin(a,b)
  %467 = call float @dx.op.binary.f32(i32 36, float %461, float %466)  ; FMin(a,b)
  %468 = call float @dx.op.tertiary.f32(i32 46, float %467, float %442, float %441)  ; FMad(a,b,c)
  %469 = call float @dx.op.binary.f32(i32 35, float %453, float %456)  ; FMax(a,b)
  %470 = call float @dx.op.binary.f32(i32 35, float %448, float %469)  ; FMax(a,b)
  %471 = call float @dx.op.binary.f32(i32 35, float %445, float %470)  ; FMax(a,b)
  %472 = call float @dx.op.binary.f32(i32 36, float %453, float %456)  ; FMin(a,b)
  %473 = call float @dx.op.binary.f32(i32 36, float %448, float %472)  ; FMin(a,b)
  %474 = call float @dx.op.binary.f32(i32 36, float %445, float %473)  ; FMin(a,b)
  %475 = fcmp fast ole float %450, 1.000000e+00
  %476 = call float @dx.op.unary.f32(i32 23, float %450)  ; Log(value)
  %477 = fmul fast float %476, 0x3FDD1745E0000000
  %478 = call float @dx.op.unary.f32(i32 21, float %477)  ; Exp(value)
  %479 = select i1 %475, float %478, float %450
  %480 = fmul fast float %468, %430
  %481 = fcmp fast ogt float %468, 0.000000e+00
  br i1 %481, label %482, label %504, !dx.controlflow.hints !28

; <label>:482                                     ; preds = %440
  %483 = fcmp fast ole float %471, 1.000000e+00
  %484 = call float @dx.op.unary.f32(i32 23, float %471)  ; Log(value)
  %485 = fmul fast float %484, 0x3FDD1745E0000000
  %486 = call float @dx.op.unary.f32(i32 21, float %485)  ; Exp(value)
  %487 = select i1 %483, float %486, float %471
  %488 = fsub fast float %487, %479
  %489 = call float @dx.op.unary.f32(i32 6, float %488)  ; FAbs(value)
  %490 = fcmp fast ole float %474, 1.000000e+00
  %491 = call float @dx.op.unary.f32(i32 23, float %474)  ; Log(value)
  %492 = fmul fast float %491, 0x3FDD1745E0000000
  %493 = call float @dx.op.unary.f32(i32 21, float %492)  ; Exp(value)
  %494 = select i1 %490, float %493, float %474
  %495 = fsub fast float %494, %479
  %496 = call float @dx.op.unary.f32(i32 6, float %495)  ; FAbs(value)
  %497 = call float @dx.op.binary.f32(i32 35, float %489, float %496)  ; FMax(a,b)
  %498 = fmul fast float %497, 3.000000e+00
  %499 = fadd fast float %498, 1.000000e+00
  %500 = fdiv fast float 1.250000e+00, %499
  %501 = fadd fast float %500, -2.500000e-01
  %502 = call float @dx.op.unary.f32(i32 7, float %501)  ; Saturate(value)
  %503 = fmul fast float %502, %480
  br label %504

; <label>:504                                     ; preds = %482, %440
  %505 = phi float [ %503, %482 ], [ %480, %440 ]
  %506 = fadd fast float %505, 1.000000e+00
  %507 = fmul fast float %506, %450
  %508 = fadd fast float %448, %445
  %509 = fadd fast float %508, %453
  %510 = fadd fast float %509, %456
  %511 = fmul fast float %510, -2.500000e-01
  %512 = fmul fast float %511, %505
  %513 = fadd fast float %512, %507
  br label %517

; <label>:514                                     ; preds = %414
  %515 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %438, %dx.types.Handle %439, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %516 = extractvalue %dx.types.ResRet.f32 %515, 1
  br label %517

; <label>:517                                     ; preds = %514, %504
  %518 = phi float [ %513, %504 ], [ %516, %514 ]
  %519 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %520 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %124, %dx.types.Handle %519, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %521 = extractvalue %dx.types.ResRet.f32 %520, 1
  %522 = extractvalue %dx.types.ResRet.f32 %520, 3
  %523 = fsub fast float 1.000000e+00, %522
  %524 = fmul fast float %523, %518
  %525 = fadd fast float %524, %521
  %526 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %527 = extractvalue %dx.types.CBufRet.f32 %526, 3
  %528 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %2, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %529 = extractvalue %dx.types.CBufRet.i32 %528, 1
  %530 = icmp eq i32 %529, 0
  br i1 %530, label %531, label %536

; <label>:531                                     ; preds = %517
  %532 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %533 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %534 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %532, %dx.types.Handle %533, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %535 = extractvalue %dx.types.ResRet.f32 %534, 1
  br label %536

; <label>:536                                     ; preds = %531, %517
  %537 = phi float [ %535, %531 ], [ 0.000000e+00, %517 ]
  %538 = call float @dx.op.tertiary.f32(i32 46, float %525, float %527, float %537)  ; FMad(a,b,c)
  %539 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %540 = extractvalue %dx.types.CBufRet.f32 %539, 3
  %541 = fsub fast float %428, %538
  %542 = fmul fast float %540, %541
  %543 = fadd fast float %538, %281
  %544 = fadd fast float %543, %542
  %545 = fsub fast float %4, %291
  %546 = fsub fast float %5, %293
  %547 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %548 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %278, %dx.types.Handle %547, float %545, float %546, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %549 = extractvalue %dx.types.ResRet.f32 %548, 2
  %550 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 5)  ; CBufferLoadLegacy(handle,regIndex)
  %551 = extractvalue %dx.types.CBufRet.f32 %550, 0
  %552 = fmul fast float %551, %549
  %553 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 3)  ; CBufferLoadLegacy(handle,regIndex)
  %554 = extractvalue %dx.types.CBufRet.f32 %539, 0
  %555 = extractvalue %dx.types.CBufRet.f32 %553, 0
  %556 = extractvalue %dx.types.CBufRet.f32 %553, 1
  %557 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %558 = extractvalue %dx.types.CBufRet.i32 %557, 1
  %559 = add i32 %558, 4
  %560 = fcmp fast ogt float %554, 0.000000e+00
  %561 = add i32 %559, 0
  %562 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %561, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %563 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  br i1 %560, label %564, label %643

; <label>:564                                     ; preds = %536
  %565 = extractvalue %dx.types.CBufRet.f32 %553, 3
  %566 = extractvalue %dx.types.CBufRet.f32 %553, 2
  %567 = fsub fast float %546, %556
  %568 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %562, %dx.types.Handle %563, float %545, float %567, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %569 = extractvalue %dx.types.ResRet.f32 %568, 1
  %570 = extractvalue %dx.types.ResRet.f32 %568, 2
  %571 = fsub fast float %545, %555
  %572 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %562, %dx.types.Handle %563, float %571, float %546, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %573 = extractvalue %dx.types.ResRet.f32 %572, 1
  %574 = extractvalue %dx.types.ResRet.f32 %572, 2
  %575 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %562, %dx.types.Handle %563, float %545, float %546, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %576 = extractvalue %dx.types.ResRet.f32 %575, 1
  %577 = extractvalue %dx.types.ResRet.f32 %575, 2
  %578 = fadd fast float %555, %545
  %579 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %562, %dx.types.Handle %563, float %578, float %546, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %580 = extractvalue %dx.types.ResRet.f32 %579, 1
  %581 = extractvalue %dx.types.ResRet.f32 %579, 2
  %582 = fadd fast float %556, %546
  %583 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %562, %dx.types.Handle %563, float %545, float %582, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %584 = extractvalue %dx.types.ResRet.f32 %583, 1
  %585 = extractvalue %dx.types.ResRet.f32 %583, 2
  %586 = add i32 %558, 10
  %587 = add i32 %586, 0
  %588 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %587, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %589 = call %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32 73, %dx.types.Handle %588, %dx.types.Handle %563, float %545, float %546, float undef, float undef, i32 0, i32 0, i32 0)  ; TextureGather(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,channel)
  %590 = extractvalue %dx.types.ResRet.f32 %589, 0
  %591 = extractvalue %dx.types.ResRet.f32 %589, 1
  %592 = extractvalue %dx.types.ResRet.f32 %589, 2
  %593 = extractvalue %dx.types.ResRet.f32 %589, 3
  %594 = call float @dx.op.binary.f32(i32 36, float %592, float %593)  ; FMin(a,b)
  %595 = call float @dx.op.binary.f32(i32 36, float %591, float %594)  ; FMin(a,b)
  %596 = call float @dx.op.binary.f32(i32 36, float %590, float %595)  ; FMin(a,b)
  %597 = call float @dx.op.tertiary.f32(i32 46, float %596, float %566, float %565)  ; FMad(a,b,c)
  %598 = call float @dx.op.binary.f32(i32 35, float %580, float %584)  ; FMax(a,b)
  %599 = call float @dx.op.binary.f32(i32 35, float %573, float %598)  ; FMax(a,b)
  %600 = call float @dx.op.binary.f32(i32 35, float %569, float %599)  ; FMax(a,b)
  %601 = call float @dx.op.binary.f32(i32 36, float %580, float %584)  ; FMin(a,b)
  %602 = call float @dx.op.binary.f32(i32 36, float %573, float %601)  ; FMin(a,b)
  %603 = call float @dx.op.binary.f32(i32 36, float %569, float %602)  ; FMin(a,b)
  %604 = fcmp fast ole float %576, 1.000000e+00
  %605 = call float @dx.op.unary.f32(i32 23, float %576)  ; Log(value)
  %606 = fmul fast float %605, 0x3FDD1745E0000000
  %607 = call float @dx.op.unary.f32(i32 21, float %606)  ; Exp(value)
  %608 = select i1 %604, float %607, float %576
  %609 = fmul fast float %597, %554
  %610 = fcmp fast ogt float %597, 0.000000e+00
  br i1 %610, label %611, label %633, !dx.controlflow.hints !28

; <label>:611                                     ; preds = %564
  %612 = fcmp fast ole float %600, 1.000000e+00
  %613 = call float @dx.op.unary.f32(i32 23, float %600)  ; Log(value)
  %614 = fmul fast float %613, 0x3FDD1745E0000000
  %615 = call float @dx.op.unary.f32(i32 21, float %614)  ; Exp(value)
  %616 = select i1 %612, float %615, float %600
  %617 = fsub fast float %616, %608
  %618 = call float @dx.op.unary.f32(i32 6, float %617)  ; FAbs(value)
  %619 = fcmp fast ole float %603, 1.000000e+00
  %620 = call float @dx.op.unary.f32(i32 23, float %603)  ; Log(value)
  %621 = fmul fast float %620, 0x3FDD1745E0000000
  %622 = call float @dx.op.unary.f32(i32 21, float %621)  ; Exp(value)
  %623 = select i1 %619, float %622, float %603
  %624 = fsub fast float %623, %608
  %625 = call float @dx.op.unary.f32(i32 6, float %624)  ; FAbs(value)
  %626 = call float @dx.op.binary.f32(i32 35, float %618, float %625)  ; FMax(a,b)
  %627 = fmul fast float %626, 3.000000e+00
  %628 = fadd fast float %627, 1.000000e+00
  %629 = fdiv fast float 1.250000e+00, %628
  %630 = fadd fast float %629, -2.500000e-01
  %631 = call float @dx.op.unary.f32(i32 7, float %630)  ; Saturate(value)
  %632 = fmul fast float %631, %609
  br label %633

; <label>:633                                     ; preds = %611, %564
  %634 = phi float [ %632, %611 ], [ %609, %564 ]
  %635 = fadd fast float %634, 1.000000e+00
  %636 = fmul fast float %635, %577
  %637 = fadd fast float %574, %570
  %638 = fadd fast float %637, %581
  %639 = fadd fast float %638, %585
  %640 = fmul fast float %639, -2.500000e-01
  %641 = fmul fast float %640, %634
  %642 = fadd fast float %641, %636
  br label %646

; <label>:643                                     ; preds = %536
  %644 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %562, %dx.types.Handle %563, float %545, float %546, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %645 = extractvalue %dx.types.ResRet.f32 %644, 2
  br label %646

; <label>:646                                     ; preds = %643, %633
  %647 = phi float [ %642, %633 ], [ %645, %643 ]
  %648 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %649 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %124, %dx.types.Handle %648, float %545, float %546, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %650 = extractvalue %dx.types.ResRet.f32 %649, 2
  %651 = extractvalue %dx.types.ResRet.f32 %649, 3
  %652 = fsub fast float 1.000000e+00, %651
  %653 = fmul fast float %652, %647
  %654 = fadd fast float %653, %650
  %655 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %656 = extractvalue %dx.types.CBufRet.f32 %655, 3
  %657 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %2, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %658 = extractvalue %dx.types.CBufRet.i32 %657, 1
  %659 = icmp eq i32 %658, 0
  br i1 %659, label %660, label %665

; <label>:660                                     ; preds = %646
  %661 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %662 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %663 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %661, %dx.types.Handle %662, float %545, float %546, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %664 = extractvalue %dx.types.ResRet.f32 %663, 2
  br label %665

; <label>:665                                     ; preds = %660, %646
  %666 = phi float [ %664, %660 ], [ 0.000000e+00, %646 ]
  %667 = call float @dx.op.tertiary.f32(i32 46, float %654, float %656, float %666)  ; FMad(a,b,c)
  %668 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %669 = extractvalue %dx.types.CBufRet.f32 %668, 3
  %670 = fsub fast float %552, %667
  %671 = fmul fast float %669, %670
  %672 = fadd fast float %667, %282
  %673 = fadd fast float %672, %671
  %674 = add nuw nsw i32 %283, 1
  %675 = icmp eq i32 %674, 10
  br i1 %675, label %676, label %279

; <label>:676                                     ; preds = %665
  %677 = fmul fast float %422, 0x3FB745D180000000
  %678 = fmul fast float %544, 0x3FB745D180000000
  %679 = fmul fast float %673, 0x3FB745D180000000
  %680 = call float @dx.op.binary.f32(i32 35, float %677, float 0.000000e+00)  ; FMax(a,b)
  %681 = call float @dx.op.binary.f32(i32 36, float 1.000000e+00, float %680)  ; FMin(a,b)
  %682 = call float @dx.op.binary.f32(i32 35, float %678, float 0.000000e+00)  ; FMax(a,b)
  %683 = call float @dx.op.binary.f32(i32 36, float 1.000000e+00, float %682)  ; FMin(a,b)
  %684 = call float @dx.op.binary.f32(i32 35, float %679, float 0.000000e+00)  ; FMax(a,b)
  %685 = call float @dx.op.binary.f32(i32 36, float 1.000000e+00, float %684)  ; FMin(a,b)
  br label %1605

; <label>:686                                     ; preds = %246
  %687 = icmp eq i32 %158, 2
  br i1 %687, label %688, label %704

; <label>:688                                     ; preds = %686
  %689 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 7)  ; CBufferLoadLegacy(handle,regIndex)
  %690 = extractvalue %dx.types.CBufRet.f32 %689, 1
  %691 = fsub fast float 1.000000e+00, %5
  %692 = fsub fast float 1.000000e+00, %4
  %693 = fmul fast float %4, 1.500000e+01
  %694 = fmul fast float %693, %692
  %695 = fmul fast float %694, %5
  %696 = fmul fast float %695, %691
  %697 = fmul fast float %690, 5.000000e+00
  %698 = call float @dx.op.unary.f32(i32 23, float %696)  ; Log(value)
  %699 = fmul fast float %697, %698
  %700 = call float @dx.op.unary.f32(i32 21, float %699)  ; Exp(value)
  %701 = fmul fast float %700, %154
  %702 = fmul fast float %700, %155
  %703 = fmul fast float %700, %156
  br label %1605

; <label>:704                                     ; preds = %686
  %705 = icmp eq i32 %158, 3
  br i1 %705, label %706, label %1605

; <label>:706                                     ; preds = %704
  %707 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 7)  ; CBufferLoadLegacy(handle,regIndex)
  %708 = extractvalue %dx.types.CBufRet.f32 %707, 1
  %709 = fmul fast float %708, 2.000000e+00
  %710 = call float @dx.op.binary.f32(i32 36, float %709, float 1.000000e+00)  ; FMin(a,b)
  %711 = fadd fast float %709, -1.000000e+00
  %712 = call float @dx.op.binary.f32(i32 35, float %711, float 0.000000e+00)  ; FMax(a,b)
  %713 = fmul fast float %4, 2.000000e+00
  %714 = fmul fast float %5, 2.000000e+00
  %715 = fadd fast float %713, -1.000000e+00
  %716 = fadd fast float %714, -1.000000e+00
  %717 = call float @dx.op.unary.f32(i32 6, float %715)  ; FAbs(value)
  %718 = call float @dx.op.unary.f32(i32 6, float %716)  ; FAbs(value)
  %719 = call float @dx.op.unary.f32(i32 22, float %717)  ; Frc(value)
  %720 = call float @dx.op.unary.f32(i32 22, float %718)  ; Frc(value)
  %721 = fmul fast float %719, %719
  %722 = fmul fast float %721, %719
  %723 = fmul fast float %720, %720
  %724 = fmul fast float %723, %720
  %725 = fadd fast float %722, 0xBFECCCCCC0000000
  %726 = fadd fast float %725, %724
  %727 = call float @dx.op.binary.f32(i32 35, float %726, float 0.000000e+00)  ; FMax(a,b)
  %728 = fmul fast float %727, %727
  %729 = fadd fast float %728, 1.000000e+00
  %730 = fadd fast float %4, -5.000000e-01
  %731 = fadd fast float %5, -5.000000e-01
  %732 = fmul fast float %729, %730
  %733 = fmul fast float %729, %731
  %734 = fsub fast float 5.000000e-01, %4
  %735 = fadd fast float %734, %732
  %736 = fsub fast float 5.000000e-01, %5
  %737 = fadd fast float %736, %733
  %738 = fmul fast float %735, %712
  %739 = fmul fast float %737, %712
  %740 = fadd fast float %738, %4
  %741 = fadd fast float %739, %5
  %742 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 14, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %743 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %744 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %742, %dx.types.Handle %743, float %740, float %741, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %745 = extractvalue %dx.types.ResRet.f32 %744, 0
  %746 = extractvalue %dx.types.ResRet.f32 %744, 1
  %747 = extractvalue %dx.types.ResRet.f32 %744, 2
  %748 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 5)  ; CBufferLoadLegacy(handle,regIndex)
  %749 = extractvalue %dx.types.CBufRet.f32 %748, 0
  %750 = fmul fast float %749, %745
  %751 = fmul fast float %749, %746
  %752 = fmul fast float %749, %747
  %753 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 3)  ; CBufferLoadLegacy(handle,regIndex)
  %754 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %755 = extractvalue %dx.types.CBufRet.f32 %754, 0
  %756 = extractvalue %dx.types.CBufRet.f32 %753, 0
  %757 = extractvalue %dx.types.CBufRet.f32 %753, 1
  %758 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %759 = extractvalue %dx.types.CBufRet.i32 %758, 1
  %760 = add i32 %759, 4
  %761 = fcmp fast ogt float %755, 0.000000e+00
  %762 = add i32 %760, 0
  %763 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %762, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %764 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  br i1 %761, label %765, label %861

; <label>:765                                     ; preds = %706
  %766 = extractvalue %dx.types.CBufRet.f32 %753, 3
  %767 = extractvalue %dx.types.CBufRet.f32 %753, 2
  %768 = fsub fast float %741, %757
  %769 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %763, %dx.types.Handle %764, float %740, float %768, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %770 = extractvalue %dx.types.ResRet.f32 %769, 0
  %771 = extractvalue %dx.types.ResRet.f32 %769, 1
  %772 = extractvalue %dx.types.ResRet.f32 %769, 2
  %773 = fsub fast float %740, %756
  %774 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %763, %dx.types.Handle %764, float %773, float %741, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %775 = extractvalue %dx.types.ResRet.f32 %774, 0
  %776 = extractvalue %dx.types.ResRet.f32 %774, 1
  %777 = extractvalue %dx.types.ResRet.f32 %774, 2
  %778 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %763, %dx.types.Handle %764, float %740, float %741, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %779 = extractvalue %dx.types.ResRet.f32 %778, 0
  %780 = extractvalue %dx.types.ResRet.f32 %778, 1
  %781 = extractvalue %dx.types.ResRet.f32 %778, 2
  %782 = fadd fast float %756, %740
  %783 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %763, %dx.types.Handle %764, float %782, float %741, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %784 = extractvalue %dx.types.ResRet.f32 %783, 0
  %785 = extractvalue %dx.types.ResRet.f32 %783, 1
  %786 = extractvalue %dx.types.ResRet.f32 %783, 2
  %787 = fadd fast float %757, %741
  %788 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %763, %dx.types.Handle %764, float %740, float %787, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %789 = extractvalue %dx.types.ResRet.f32 %788, 0
  %790 = extractvalue %dx.types.ResRet.f32 %788, 1
  %791 = extractvalue %dx.types.ResRet.f32 %788, 2
  %792 = add i32 %759, 10
  %793 = add i32 %792, 0
  %794 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %793, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %795 = call %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32 73, %dx.types.Handle %794, %dx.types.Handle %764, float %740, float %741, float undef, float undef, i32 0, i32 0, i32 0)  ; TextureGather(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,channel)
  %796 = extractvalue %dx.types.ResRet.f32 %795, 0
  %797 = extractvalue %dx.types.ResRet.f32 %795, 1
  %798 = extractvalue %dx.types.ResRet.f32 %795, 2
  %799 = extractvalue %dx.types.ResRet.f32 %795, 3
  %800 = call float @dx.op.binary.f32(i32 36, float %798, float %799)  ; FMin(a,b)
  %801 = call float @dx.op.binary.f32(i32 36, float %797, float %800)  ; FMin(a,b)
  %802 = call float @dx.op.binary.f32(i32 36, float %796, float %801)  ; FMin(a,b)
  %803 = call float @dx.op.tertiary.f32(i32 46, float %802, float %767, float %766)  ; FMad(a,b,c)
  %804 = call float @dx.op.binary.f32(i32 35, float %785, float %790)  ; FMax(a,b)
  %805 = call float @dx.op.binary.f32(i32 35, float %776, float %804)  ; FMax(a,b)
  %806 = call float @dx.op.binary.f32(i32 35, float %771, float %805)  ; FMax(a,b)
  %807 = call float @dx.op.binary.f32(i32 36, float %785, float %790)  ; FMin(a,b)
  %808 = call float @dx.op.binary.f32(i32 36, float %776, float %807)  ; FMin(a,b)
  %809 = call float @dx.op.binary.f32(i32 36, float %771, float %808)  ; FMin(a,b)
  %810 = fcmp fast ole float %780, 1.000000e+00
  %811 = call float @dx.op.unary.f32(i32 23, float %780)  ; Log(value)
  %812 = fmul fast float %811, 0x3FDD1745E0000000
  %813 = call float @dx.op.unary.f32(i32 21, float %812)  ; Exp(value)
  %814 = select i1 %810, float %813, float %780
  %815 = fmul fast float %803, %755
  %816 = fcmp fast ogt float %803, 0.000000e+00
  br i1 %816, label %817, label %839, !dx.controlflow.hints !28

; <label>:817                                     ; preds = %765
  %818 = fcmp fast ole float %806, 1.000000e+00
  %819 = call float @dx.op.unary.f32(i32 23, float %806)  ; Log(value)
  %820 = fmul fast float %819, 0x3FDD1745E0000000
  %821 = call float @dx.op.unary.f32(i32 21, float %820)  ; Exp(value)
  %822 = select i1 %818, float %821, float %806
  %823 = fsub fast float %822, %814
  %824 = call float @dx.op.unary.f32(i32 6, float %823)  ; FAbs(value)
  %825 = fcmp fast ole float %809, 1.000000e+00
  %826 = call float @dx.op.unary.f32(i32 23, float %809)  ; Log(value)
  %827 = fmul fast float %826, 0x3FDD1745E0000000
  %828 = call float @dx.op.unary.f32(i32 21, float %827)  ; Exp(value)
  %829 = select i1 %825, float %828, float %809
  %830 = fsub fast float %829, %814
  %831 = call float @dx.op.unary.f32(i32 6, float %830)  ; FAbs(value)
  %832 = call float @dx.op.binary.f32(i32 35, float %824, float %831)  ; FMax(a,b)
  %833 = fmul fast float %832, 3.000000e+00
  %834 = fadd fast float %833, 1.000000e+00
  %835 = fdiv fast float 1.250000e+00, %834
  %836 = fadd fast float %835, -2.500000e-01
  %837 = call float @dx.op.unary.f32(i32 7, float %836)  ; Saturate(value)
  %838 = fmul fast float %837, %815
  br label %839

; <label>:839                                     ; preds = %817, %765
  %840 = phi float [ %838, %817 ], [ %815, %765 ]
  %841 = fadd fast float %840, 1.000000e+00
  %842 = fmul fast float %840, -2.500000e-01
  %843 = fmul fast float %841, %779
  %844 = fmul fast float %841, %780
  %845 = fmul fast float %841, %781
  %846 = fadd fast float %775, %770
  %847 = fadd fast float %846, %784
  %848 = fadd fast float %847, %789
  %849 = fmul fast float %842, %848
  %850 = fadd fast float %849, %843
  %851 = fadd fast float %776, %771
  %852 = fadd fast float %851, %785
  %853 = fadd fast float %852, %790
  %854 = fmul fast float %842, %853
  %855 = fadd fast float %854, %844
  %856 = fadd fast float %777, %772
  %857 = fadd fast float %856, %786
  %858 = fadd fast float %857, %791
  %859 = fmul fast float %842, %858
  %860 = fadd fast float %859, %845
  br label %866

; <label>:861                                     ; preds = %706
  %862 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %763, %dx.types.Handle %764, float %740, float %741, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %863 = extractvalue %dx.types.ResRet.f32 %862, 0
  %864 = extractvalue %dx.types.ResRet.f32 %862, 1
  %865 = extractvalue %dx.types.ResRet.f32 %862, 2
  br label %866

; <label>:866                                     ; preds = %861, %839
  %867 = phi float [ %850, %839 ], [ %863, %861 ]
  %868 = phi float [ %855, %839 ], [ %864, %861 ]
  %869 = phi float [ %860, %839 ], [ %865, %861 ]
  %870 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %871 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %124, %dx.types.Handle %870, float %740, float %741, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %872 = extractvalue %dx.types.ResRet.f32 %871, 0
  %873 = extractvalue %dx.types.ResRet.f32 %871, 1
  %874 = extractvalue %dx.types.ResRet.f32 %871, 2
  %875 = extractvalue %dx.types.ResRet.f32 %871, 3
  %876 = fsub fast float 1.000000e+00, %875
  %877 = fmul fast float %876, %867
  %878 = fmul fast float %876, %868
  %879 = fmul fast float %876, %869
  %880 = fadd fast float %877, %872
  %881 = fadd fast float %878, %873
  %882 = fadd fast float %879, %874
  %883 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %884 = extractvalue %dx.types.CBufRet.f32 %883, 3
  %885 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %2, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %886 = extractvalue %dx.types.CBufRet.i32 %885, 1
  %887 = icmp eq i32 %886, 0
  br i1 %887, label %888, label %895

; <label>:888                                     ; preds = %866
  %889 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %890 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %891 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %889, %dx.types.Handle %890, float %740, float %741, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %892 = extractvalue %dx.types.ResRet.f32 %891, 0
  %893 = extractvalue %dx.types.ResRet.f32 %891, 1
  %894 = extractvalue %dx.types.ResRet.f32 %891, 2
  br label %895

; <label>:895                                     ; preds = %888, %866
  %896 = phi float [ %892, %888 ], [ 0.000000e+00, %866 ]
  %897 = phi float [ %893, %888 ], [ 0.000000e+00, %866 ]
  %898 = phi float [ %894, %888 ], [ 0.000000e+00, %866 ]
  %899 = call float @dx.op.tertiary.f32(i32 46, float %880, float %884, float %896)  ; FMad(a,b,c)
  %900 = call float @dx.op.tertiary.f32(i32 46, float %881, float %884, float %897)  ; FMad(a,b,c)
  %901 = call float @dx.op.tertiary.f32(i32 46, float %882, float %884, float %898)  ; FMad(a,b,c)
  %902 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %903 = extractvalue %dx.types.CBufRet.f32 %902, 3
  %904 = fsub fast float %750, %899
  %905 = fsub fast float %751, %900
  %906 = fsub fast float %752, %901
  %907 = fmul fast float %903, %904
  %908 = fmul fast float %903, %905
  %909 = fmul fast float %903, %906
  %910 = fadd fast float %907, %899
  %911 = fadd fast float %908, %900
  %912 = fadd fast float %909, %901
  %913 = fcmp fast une float %708, 0.000000e+00
  br i1 %913, label %914, label %1605

; <label>:914                                     ; preds = %895
  %915 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 7)  ; CBufferLoadLegacy(handle,regIndex)
  %916 = extractvalue %dx.types.CBufRet.f32 %915, 2
  %917 = fmul fast float %740, 1.920000e+03
  %918 = fmul fast float %741, 1.080000e+03
  %919 = call float @dx.op.unary.f32(i32 27, float %917)  ; Round_ni(value)
  %920 = call float @dx.op.unary.f32(i32 27, float %918)  ; Round_ni(value)
  %921 = fmul fast float %919, 0x3F41111120000000
  %922 = fmul fast float %920, 0x3F4E573AC0000000
  %923 = fmul fast float %916, 0x3FD3333340000000
  %924 = fmul fast float %920, 0x3F93E93E80000000
  %925 = fadd fast float %924, %923
  %926 = call float @dx.op.unary.f32(i32 13, float %925)  ; Sin(value)
  %927 = fmul fast float %916, 0x3FE6666660000000
  %928 = fmul fast float %920, 0x3F9B7F0D40000000
  %929 = fadd fast float %928, %927
  %930 = call float @dx.op.unary.f32(i32 13, float %929)  ; Sin(value)
  %931 = fmul fast float %916, 0x3FD51EB860000000
  %932 = fadd fast float %931, 0x3FD3333340000000
  %933 = fmul fast float %920, 0x3F9D6480E0000000
  %934 = fadd fast float %932, %933
  %935 = call float @dx.op.unary.f32(i32 13, float %934)  ; Sin(value)
  %936 = fmul fast float %926, 0x3F5BDA5120000000
  %937 = fmul fast float %936, %930
  %938 = fmul fast float %937, %935
  %939 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %940 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %742, %dx.types.Handle %939, float %921, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %941 = extractvalue %dx.types.ResRet.f32 %940, 0
  %942 = extractvalue %dx.types.ResRet.f32 %940, 1
  %943 = extractvalue %dx.types.ResRet.f32 %940, 2
  %944 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 5)  ; CBufferLoadLegacy(handle,regIndex)
  %945 = extractvalue %dx.types.CBufRet.f32 %944, 0
  %946 = fmul fast float %945, %941
  %947 = fmul fast float %945, %942
  %948 = fmul fast float %945, %943
  %949 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 3)  ; CBufferLoadLegacy(handle,regIndex)
  %950 = extractvalue %dx.types.CBufRet.f32 %902, 0
  %951 = extractvalue %dx.types.CBufRet.f32 %949, 0
  %952 = extractvalue %dx.types.CBufRet.f32 %949, 1
  %953 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %954 = extractvalue %dx.types.CBufRet.i32 %953, 1
  %955 = add i32 %954, 4
  %956 = fcmp fast ogt float %950, 0.000000e+00
  %957 = add i32 %955, 0
  %958 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %957, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %959 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  br i1 %956, label %960, label %1056

; <label>:960                                     ; preds = %914
  %961 = extractvalue %dx.types.CBufRet.f32 %949, 3
  %962 = extractvalue %dx.types.CBufRet.f32 %949, 2
  %963 = fsub fast float %922, %952
  %964 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %958, %dx.types.Handle %959, float %921, float %963, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %965 = extractvalue %dx.types.ResRet.f32 %964, 0
  %966 = extractvalue %dx.types.ResRet.f32 %964, 1
  %967 = extractvalue %dx.types.ResRet.f32 %964, 2
  %968 = fsub fast float %921, %951
  %969 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %958, %dx.types.Handle %959, float %968, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %970 = extractvalue %dx.types.ResRet.f32 %969, 0
  %971 = extractvalue %dx.types.ResRet.f32 %969, 1
  %972 = extractvalue %dx.types.ResRet.f32 %969, 2
  %973 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %958, %dx.types.Handle %959, float %921, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %974 = extractvalue %dx.types.ResRet.f32 %973, 0
  %975 = extractvalue %dx.types.ResRet.f32 %973, 1
  %976 = extractvalue %dx.types.ResRet.f32 %973, 2
  %977 = fadd fast float %951, %921
  %978 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %958, %dx.types.Handle %959, float %977, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %979 = extractvalue %dx.types.ResRet.f32 %978, 0
  %980 = extractvalue %dx.types.ResRet.f32 %978, 1
  %981 = extractvalue %dx.types.ResRet.f32 %978, 2
  %982 = fadd fast float %952, %922
  %983 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %958, %dx.types.Handle %959, float %921, float %982, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %984 = extractvalue %dx.types.ResRet.f32 %983, 0
  %985 = extractvalue %dx.types.ResRet.f32 %983, 1
  %986 = extractvalue %dx.types.ResRet.f32 %983, 2
  %987 = add i32 %954, 10
  %988 = add i32 %987, 0
  %989 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %988, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %990 = call %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32 73, %dx.types.Handle %989, %dx.types.Handle %959, float %921, float %922, float undef, float undef, i32 0, i32 0, i32 0)  ; TextureGather(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,channel)
  %991 = extractvalue %dx.types.ResRet.f32 %990, 0
  %992 = extractvalue %dx.types.ResRet.f32 %990, 1
  %993 = extractvalue %dx.types.ResRet.f32 %990, 2
  %994 = extractvalue %dx.types.ResRet.f32 %990, 3
  %995 = call float @dx.op.binary.f32(i32 36, float %993, float %994)  ; FMin(a,b)
  %996 = call float @dx.op.binary.f32(i32 36, float %992, float %995)  ; FMin(a,b)
  %997 = call float @dx.op.binary.f32(i32 36, float %991, float %996)  ; FMin(a,b)
  %998 = call float @dx.op.tertiary.f32(i32 46, float %997, float %962, float %961)  ; FMad(a,b,c)
  %999 = call float @dx.op.binary.f32(i32 35, float %980, float %985)  ; FMax(a,b)
  %1000 = call float @dx.op.binary.f32(i32 35, float %971, float %999)  ; FMax(a,b)
  %1001 = call float @dx.op.binary.f32(i32 35, float %966, float %1000)  ; FMax(a,b)
  %1002 = call float @dx.op.binary.f32(i32 36, float %980, float %985)  ; FMin(a,b)
  %1003 = call float @dx.op.binary.f32(i32 36, float %971, float %1002)  ; FMin(a,b)
  %1004 = call float @dx.op.binary.f32(i32 36, float %966, float %1003)  ; FMin(a,b)
  %1005 = fcmp fast ole float %975, 1.000000e+00
  %1006 = call float @dx.op.unary.f32(i32 23, float %975)  ; Log(value)
  %1007 = fmul fast float %1006, 0x3FDD1745E0000000
  %1008 = call float @dx.op.unary.f32(i32 21, float %1007)  ; Exp(value)
  %1009 = select i1 %1005, float %1008, float %975
  %1010 = fmul fast float %998, %950
  %1011 = fcmp fast ogt float %998, 0.000000e+00
  br i1 %1011, label %1012, label %1034, !dx.controlflow.hints !28

; <label>:1012                                    ; preds = %960
  %1013 = fcmp fast ole float %1001, 1.000000e+00
  %1014 = call float @dx.op.unary.f32(i32 23, float %1001)  ; Log(value)
  %1015 = fmul fast float %1014, 0x3FDD1745E0000000
  %1016 = call float @dx.op.unary.f32(i32 21, float %1015)  ; Exp(value)
  %1017 = select i1 %1013, float %1016, float %1001
  %1018 = fsub fast float %1017, %1009
  %1019 = call float @dx.op.unary.f32(i32 6, float %1018)  ; FAbs(value)
  %1020 = fcmp fast ole float %1004, 1.000000e+00
  %1021 = call float @dx.op.unary.f32(i32 23, float %1004)  ; Log(value)
  %1022 = fmul fast float %1021, 0x3FDD1745E0000000
  %1023 = call float @dx.op.unary.f32(i32 21, float %1022)  ; Exp(value)
  %1024 = select i1 %1020, float %1023, float %1004
  %1025 = fsub fast float %1024, %1009
  %1026 = call float @dx.op.unary.f32(i32 6, float %1025)  ; FAbs(value)
  %1027 = call float @dx.op.binary.f32(i32 35, float %1019, float %1026)  ; FMax(a,b)
  %1028 = fmul fast float %1027, 3.000000e+00
  %1029 = fadd fast float %1028, 1.000000e+00
  %1030 = fdiv fast float 1.250000e+00, %1029
  %1031 = fadd fast float %1030, -2.500000e-01
  %1032 = call float @dx.op.unary.f32(i32 7, float %1031)  ; Saturate(value)
  %1033 = fmul fast float %1032, %1010
  br label %1034

; <label>:1034                                    ; preds = %1012, %960
  %1035 = phi float [ %1033, %1012 ], [ %1010, %960 ]
  %1036 = fadd fast float %1035, 1.000000e+00
  %1037 = fmul fast float %1035, -2.500000e-01
  %1038 = fmul fast float %1036, %974
  %1039 = fmul fast float %1036, %975
  %1040 = fmul fast float %1036, %976
  %1041 = fadd fast float %970, %965
  %1042 = fadd fast float %1041, %979
  %1043 = fadd fast float %1042, %984
  %1044 = fmul fast float %1037, %1043
  %1045 = fadd fast float %1044, %1038
  %1046 = fadd fast float %971, %966
  %1047 = fadd fast float %1046, %980
  %1048 = fadd fast float %1047, %985
  %1049 = fmul fast float %1037, %1048
  %1050 = fadd fast float %1049, %1039
  %1051 = fadd fast float %972, %967
  %1052 = fadd fast float %1051, %981
  %1053 = fadd fast float %1052, %986
  %1054 = fmul fast float %1037, %1053
  %1055 = fadd fast float %1054, %1040
  br label %1061

; <label>:1056                                    ; preds = %914
  %1057 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %958, %dx.types.Handle %959, float %921, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1058 = extractvalue %dx.types.ResRet.f32 %1057, 0
  %1059 = extractvalue %dx.types.ResRet.f32 %1057, 1
  %1060 = extractvalue %dx.types.ResRet.f32 %1057, 2
  br label %1061

; <label>:1061                                    ; preds = %1056, %1034
  %1062 = phi float [ %1045, %1034 ], [ %1058, %1056 ]
  %1063 = phi float [ %1050, %1034 ], [ %1059, %1056 ]
  %1064 = phi float [ %1055, %1034 ], [ %1060, %1056 ]
  %1065 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1066 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %124, %dx.types.Handle %1065, float %921, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1067 = extractvalue %dx.types.ResRet.f32 %1066, 0
  %1068 = extractvalue %dx.types.ResRet.f32 %1066, 1
  %1069 = extractvalue %dx.types.ResRet.f32 %1066, 2
  %1070 = extractvalue %dx.types.ResRet.f32 %1066, 3
  %1071 = fsub fast float 1.000000e+00, %1070
  %1072 = fmul fast float %1071, %1062
  %1073 = fmul fast float %1071, %1063
  %1074 = fmul fast float %1071, %1064
  %1075 = fadd fast float %1072, %1067
  %1076 = fadd fast float %1073, %1068
  %1077 = fadd fast float %1074, %1069
  %1078 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %1079 = extractvalue %dx.types.CBufRet.f32 %1078, 3
  %1080 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %2, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %1081 = extractvalue %dx.types.CBufRet.i32 %1080, 1
  %1082 = icmp eq i32 %1081, 0
  br i1 %1082, label %1083, label %1090

; <label>:1083                                    ; preds = %1061
  %1084 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1085 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1086 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1084, %dx.types.Handle %1085, float %921, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1087 = extractvalue %dx.types.ResRet.f32 %1086, 0
  %1088 = extractvalue %dx.types.ResRet.f32 %1086, 1
  %1089 = extractvalue %dx.types.ResRet.f32 %1086, 2
  br label %1090

; <label>:1090                                    ; preds = %1083, %1061
  %1091 = phi float [ %1087, %1083 ], [ 0.000000e+00, %1061 ]
  %1092 = phi float [ %1088, %1083 ], [ 0.000000e+00, %1061 ]
  %1093 = phi float [ %1089, %1083 ], [ 0.000000e+00, %1061 ]
  %1094 = call float @dx.op.tertiary.f32(i32 46, float %1075, float %1079, float %1091)  ; FMad(a,b,c)
  %1095 = call float @dx.op.tertiary.f32(i32 46, float %1076, float %1079, float %1092)  ; FMad(a,b,c)
  %1096 = call float @dx.op.tertiary.f32(i32 46, float %1077, float %1079, float %1093)  ; FMad(a,b,c)
  %1097 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %1098 = extractvalue %dx.types.CBufRet.f32 %1097, 3
  %1099 = fsub fast float %946, %1094
  %1100 = fsub fast float %947, %1095
  %1101 = fsub fast float %948, %1096
  %1102 = fmul fast float %1098, %1099
  %1103 = fmul fast float %1098, %1100
  %1104 = fmul fast float %1098, %1101
  %1105 = fadd fast float %1102, %1094
  %1106 = fadd fast float %1103, %1095
  %1107 = fadd fast float %1104, %1096
  %1108 = fadd fast float %921, 0x3F5205BC00000000
  %1109 = fadd fast float %1108, %938
  %1110 = fadd fast float %922, 0x3F53A92A40000000
  %1111 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1112 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %742, %dx.types.Handle %1111, float %1109, float %1110, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1113 = extractvalue %dx.types.ResRet.f32 %1112, 0
  %1114 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 5)  ; CBufferLoadLegacy(handle,regIndex)
  %1115 = extractvalue %dx.types.CBufRet.f32 %1114, 0
  %1116 = fmul fast float %1115, %1113
  %1117 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 3)  ; CBufferLoadLegacy(handle,regIndex)
  %1118 = extractvalue %dx.types.CBufRet.f32 %1097, 0
  %1119 = extractvalue %dx.types.CBufRet.f32 %1117, 0
  %1120 = extractvalue %dx.types.CBufRet.f32 %1117, 1
  %1121 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %1122 = extractvalue %dx.types.CBufRet.i32 %1121, 1
  %1123 = add i32 %1122, 4
  %1124 = fcmp fast ogt float %1118, 0.000000e+00
  %1125 = add i32 %1123, 0
  %1126 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %1125, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1127 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  br i1 %1124, label %1128, label %1207

; <label>:1128                                    ; preds = %1090
  %1129 = extractvalue %dx.types.CBufRet.f32 %1117, 3
  %1130 = extractvalue %dx.types.CBufRet.f32 %1117, 2
  %1131 = fsub fast float %1110, %1120
  %1132 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1126, %dx.types.Handle %1127, float %1109, float %1131, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1133 = extractvalue %dx.types.ResRet.f32 %1132, 0
  %1134 = extractvalue %dx.types.ResRet.f32 %1132, 1
  %1135 = fsub fast float %1109, %1119
  %1136 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1126, %dx.types.Handle %1127, float %1135, float %1110, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1137 = extractvalue %dx.types.ResRet.f32 %1136, 0
  %1138 = extractvalue %dx.types.ResRet.f32 %1136, 1
  %1139 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1126, %dx.types.Handle %1127, float %1109, float %1110, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1140 = extractvalue %dx.types.ResRet.f32 %1139, 0
  %1141 = extractvalue %dx.types.ResRet.f32 %1139, 1
  %1142 = fadd fast float %1119, %1109
  %1143 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1126, %dx.types.Handle %1127, float %1142, float %1110, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1144 = extractvalue %dx.types.ResRet.f32 %1143, 0
  %1145 = extractvalue %dx.types.ResRet.f32 %1143, 1
  %1146 = fadd fast float %1120, %1110
  %1147 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1126, %dx.types.Handle %1127, float %1109, float %1146, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1148 = extractvalue %dx.types.ResRet.f32 %1147, 0
  %1149 = extractvalue %dx.types.ResRet.f32 %1147, 1
  %1150 = add i32 %1122, 10
  %1151 = add i32 %1150, 0
  %1152 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %1151, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1153 = call %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32 73, %dx.types.Handle %1152, %dx.types.Handle %1127, float %1109, float %1110, float undef, float undef, i32 0, i32 0, i32 0)  ; TextureGather(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,channel)
  %1154 = extractvalue %dx.types.ResRet.f32 %1153, 0
  %1155 = extractvalue %dx.types.ResRet.f32 %1153, 1
  %1156 = extractvalue %dx.types.ResRet.f32 %1153, 2
  %1157 = extractvalue %dx.types.ResRet.f32 %1153, 3
  %1158 = call float @dx.op.binary.f32(i32 36, float %1156, float %1157)  ; FMin(a,b)
  %1159 = call float @dx.op.binary.f32(i32 36, float %1155, float %1158)  ; FMin(a,b)
  %1160 = call float @dx.op.binary.f32(i32 36, float %1154, float %1159)  ; FMin(a,b)
  %1161 = call float @dx.op.tertiary.f32(i32 46, float %1160, float %1130, float %1129)  ; FMad(a,b,c)
  %1162 = call float @dx.op.binary.f32(i32 35, float %1145, float %1149)  ; FMax(a,b)
  %1163 = call float @dx.op.binary.f32(i32 35, float %1138, float %1162)  ; FMax(a,b)
  %1164 = call float @dx.op.binary.f32(i32 35, float %1134, float %1163)  ; FMax(a,b)
  %1165 = call float @dx.op.binary.f32(i32 36, float %1145, float %1149)  ; FMin(a,b)
  %1166 = call float @dx.op.binary.f32(i32 36, float %1138, float %1165)  ; FMin(a,b)
  %1167 = call float @dx.op.binary.f32(i32 36, float %1134, float %1166)  ; FMin(a,b)
  %1168 = fcmp fast ole float %1141, 1.000000e+00
  %1169 = call float @dx.op.unary.f32(i32 23, float %1141)  ; Log(value)
  %1170 = fmul fast float %1169, 0x3FDD1745E0000000
  %1171 = call float @dx.op.unary.f32(i32 21, float %1170)  ; Exp(value)
  %1172 = select i1 %1168, float %1171, float %1141
  %1173 = fmul fast float %1161, %1118
  %1174 = fcmp fast ogt float %1161, 0.000000e+00
  br i1 %1174, label %1175, label %1197, !dx.controlflow.hints !28

; <label>:1175                                    ; preds = %1128
  %1176 = fcmp fast ole float %1164, 1.000000e+00
  %1177 = call float @dx.op.unary.f32(i32 23, float %1164)  ; Log(value)
  %1178 = fmul fast float %1177, 0x3FDD1745E0000000
  %1179 = call float @dx.op.unary.f32(i32 21, float %1178)  ; Exp(value)
  %1180 = select i1 %1176, float %1179, float %1164
  %1181 = fsub fast float %1180, %1172
  %1182 = call float @dx.op.unary.f32(i32 6, float %1181)  ; FAbs(value)
  %1183 = fcmp fast ole float %1167, 1.000000e+00
  %1184 = call float @dx.op.unary.f32(i32 23, float %1167)  ; Log(value)
  %1185 = fmul fast float %1184, 0x3FDD1745E0000000
  %1186 = call float @dx.op.unary.f32(i32 21, float %1185)  ; Exp(value)
  %1187 = select i1 %1183, float %1186, float %1167
  %1188 = fsub fast float %1187, %1172
  %1189 = call float @dx.op.unary.f32(i32 6, float %1188)  ; FAbs(value)
  %1190 = call float @dx.op.binary.f32(i32 35, float %1182, float %1189)  ; FMax(a,b)
  %1191 = fmul fast float %1190, 3.000000e+00
  %1192 = fadd fast float %1191, 1.000000e+00
  %1193 = fdiv fast float 1.250000e+00, %1192
  %1194 = fadd fast float %1193, -2.500000e-01
  %1195 = call float @dx.op.unary.f32(i32 7, float %1194)  ; Saturate(value)
  %1196 = fmul fast float %1195, %1173
  br label %1197

; <label>:1197                                    ; preds = %1175, %1128
  %1198 = phi float [ %1196, %1175 ], [ %1173, %1128 ]
  %1199 = fadd fast float %1198, 1.000000e+00
  %1200 = fmul fast float %1199, %1140
  %1201 = fadd fast float %1137, %1133
  %1202 = fadd fast float %1201, %1144
  %1203 = fadd fast float %1202, %1148
  %1204 = fmul fast float %1203, -2.500000e-01
  %1205 = fmul fast float %1204, %1198
  %1206 = fadd fast float %1205, %1200
  br label %1210

; <label>:1207                                    ; preds = %1090
  %1208 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1126, %dx.types.Handle %1127, float %1109, float %1110, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1209 = extractvalue %dx.types.ResRet.f32 %1208, 0
  br label %1210

; <label>:1210                                    ; preds = %1207, %1197
  %1211 = phi float [ %1206, %1197 ], [ %1209, %1207 ]
  %1212 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1213 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %124, %dx.types.Handle %1212, float %1109, float %1110, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1214 = extractvalue %dx.types.ResRet.f32 %1213, 0
  %1215 = extractvalue %dx.types.ResRet.f32 %1213, 3
  %1216 = fsub fast float 1.000000e+00, %1215
  %1217 = fmul fast float %1216, %1211
  %1218 = fadd fast float %1217, %1214
  %1219 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %1220 = extractvalue %dx.types.CBufRet.f32 %1219, 3
  %1221 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %2, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %1222 = extractvalue %dx.types.CBufRet.i32 %1221, 1
  %1223 = icmp eq i32 %1222, 0
  br i1 %1223, label %1224, label %1229

; <label>:1224                                    ; preds = %1210
  %1225 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1226 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1227 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1225, %dx.types.Handle %1226, float %1109, float %1110, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1228 = extractvalue %dx.types.ResRet.f32 %1227, 0
  br label %1229

; <label>:1229                                    ; preds = %1224, %1210
  %1230 = phi float [ %1228, %1224 ], [ 0.000000e+00, %1210 ]
  %1231 = call float @dx.op.tertiary.f32(i32 46, float %1218, float %1220, float %1230)  ; FMad(a,b,c)
  %1232 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %1233 = extractvalue %dx.types.CBufRet.f32 %1232, 3
  %1234 = fsub fast float %1116, %1231
  %1235 = fmul fast float %1233, %1234
  %1236 = fadd fast float %938, %921
  %1237 = fadd fast float %922, 0xBF613404E0000000
  %1238 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1239 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %742, %dx.types.Handle %1238, float %1236, float %1237, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1240 = extractvalue %dx.types.ResRet.f32 %1239, 1
  %1241 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 5)  ; CBufferLoadLegacy(handle,regIndex)
  %1242 = extractvalue %dx.types.CBufRet.f32 %1241, 0
  %1243 = fmul fast float %1242, %1240
  %1244 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 3)  ; CBufferLoadLegacy(handle,regIndex)
  %1245 = extractvalue %dx.types.CBufRet.f32 %1232, 0
  %1246 = extractvalue %dx.types.CBufRet.f32 %1244, 0
  %1247 = extractvalue %dx.types.CBufRet.f32 %1244, 1
  %1248 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %1249 = extractvalue %dx.types.CBufRet.i32 %1248, 1
  %1250 = add i32 %1249, 4
  %1251 = fcmp fast ogt float %1245, 0.000000e+00
  %1252 = add i32 %1250, 0
  %1253 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %1252, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1254 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  br i1 %1251, label %1255, label %1329

; <label>:1255                                    ; preds = %1229
  %1256 = extractvalue %dx.types.CBufRet.f32 %1244, 3
  %1257 = extractvalue %dx.types.CBufRet.f32 %1244, 2
  %1258 = fsub fast float %1237, %1247
  %1259 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1253, %dx.types.Handle %1254, float %1236, float %1258, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1260 = extractvalue %dx.types.ResRet.f32 %1259, 1
  %1261 = fsub fast float %1236, %1246
  %1262 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1253, %dx.types.Handle %1254, float %1261, float %1237, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1263 = extractvalue %dx.types.ResRet.f32 %1262, 1
  %1264 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1253, %dx.types.Handle %1254, float %1236, float %1237, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1265 = extractvalue %dx.types.ResRet.f32 %1264, 1
  %1266 = fadd fast float %1246, %1236
  %1267 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1253, %dx.types.Handle %1254, float %1266, float %1237, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1268 = extractvalue %dx.types.ResRet.f32 %1267, 1
  %1269 = fadd fast float %1247, %1237
  %1270 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1253, %dx.types.Handle %1254, float %1236, float %1269, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1271 = extractvalue %dx.types.ResRet.f32 %1270, 1
  %1272 = add i32 %1249, 10
  %1273 = add i32 %1272, 0
  %1274 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %1273, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1275 = call %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32 73, %dx.types.Handle %1274, %dx.types.Handle %1254, float %1236, float %1237, float undef, float undef, i32 0, i32 0, i32 0)  ; TextureGather(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,channel)
  %1276 = extractvalue %dx.types.ResRet.f32 %1275, 0
  %1277 = extractvalue %dx.types.ResRet.f32 %1275, 1
  %1278 = extractvalue %dx.types.ResRet.f32 %1275, 2
  %1279 = extractvalue %dx.types.ResRet.f32 %1275, 3
  %1280 = call float @dx.op.binary.f32(i32 36, float %1278, float %1279)  ; FMin(a,b)
  %1281 = call float @dx.op.binary.f32(i32 36, float %1277, float %1280)  ; FMin(a,b)
  %1282 = call float @dx.op.binary.f32(i32 36, float %1276, float %1281)  ; FMin(a,b)
  %1283 = call float @dx.op.tertiary.f32(i32 46, float %1282, float %1257, float %1256)  ; FMad(a,b,c)
  %1284 = call float @dx.op.binary.f32(i32 35, float %1268, float %1271)  ; FMax(a,b)
  %1285 = call float @dx.op.binary.f32(i32 35, float %1263, float %1284)  ; FMax(a,b)
  %1286 = call float @dx.op.binary.f32(i32 35, float %1260, float %1285)  ; FMax(a,b)
  %1287 = call float @dx.op.binary.f32(i32 36, float %1268, float %1271)  ; FMin(a,b)
  %1288 = call float @dx.op.binary.f32(i32 36, float %1263, float %1287)  ; FMin(a,b)
  %1289 = call float @dx.op.binary.f32(i32 36, float %1260, float %1288)  ; FMin(a,b)
  %1290 = fcmp fast ole float %1265, 1.000000e+00
  %1291 = call float @dx.op.unary.f32(i32 23, float %1265)  ; Log(value)
  %1292 = fmul fast float %1291, 0x3FDD1745E0000000
  %1293 = call float @dx.op.unary.f32(i32 21, float %1292)  ; Exp(value)
  %1294 = select i1 %1290, float %1293, float %1265
  %1295 = fmul fast float %1283, %1245
  %1296 = fcmp fast ogt float %1283, 0.000000e+00
  br i1 %1296, label %1297, label %1319, !dx.controlflow.hints !28

; <label>:1297                                    ; preds = %1255
  %1298 = fcmp fast ole float %1286, 1.000000e+00
  %1299 = call float @dx.op.unary.f32(i32 23, float %1286)  ; Log(value)
  %1300 = fmul fast float %1299, 0x3FDD1745E0000000
  %1301 = call float @dx.op.unary.f32(i32 21, float %1300)  ; Exp(value)
  %1302 = select i1 %1298, float %1301, float %1286
  %1303 = fsub fast float %1302, %1294
  %1304 = call float @dx.op.unary.f32(i32 6, float %1303)  ; FAbs(value)
  %1305 = fcmp fast ole float %1289, 1.000000e+00
  %1306 = call float @dx.op.unary.f32(i32 23, float %1289)  ; Log(value)
  %1307 = fmul fast float %1306, 0x3FDD1745E0000000
  %1308 = call float @dx.op.unary.f32(i32 21, float %1307)  ; Exp(value)
  %1309 = select i1 %1305, float %1308, float %1289
  %1310 = fsub fast float %1309, %1294
  %1311 = call float @dx.op.unary.f32(i32 6, float %1310)  ; FAbs(value)
  %1312 = call float @dx.op.binary.f32(i32 35, float %1304, float %1311)  ; FMax(a,b)
  %1313 = fmul fast float %1312, 3.000000e+00
  %1314 = fadd fast float %1313, 1.000000e+00
  %1315 = fdiv fast float 1.250000e+00, %1314
  %1316 = fadd fast float %1315, -2.500000e-01
  %1317 = call float @dx.op.unary.f32(i32 7, float %1316)  ; Saturate(value)
  %1318 = fmul fast float %1317, %1295
  br label %1319

; <label>:1319                                    ; preds = %1297, %1255
  %1320 = phi float [ %1318, %1297 ], [ %1295, %1255 ]
  %1321 = fadd fast float %1320, 1.000000e+00
  %1322 = fmul fast float %1321, %1265
  %1323 = fadd fast float %1263, %1260
  %1324 = fadd fast float %1323, %1268
  %1325 = fadd fast float %1324, %1271
  %1326 = fmul fast float %1325, -2.500000e-01
  %1327 = fmul fast float %1326, %1320
  %1328 = fadd fast float %1327, %1322
  br label %1332

; <label>:1329                                    ; preds = %1229
  %1330 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1253, %dx.types.Handle %1254, float %1236, float %1237, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1331 = extractvalue %dx.types.ResRet.f32 %1330, 1
  br label %1332

; <label>:1332                                    ; preds = %1329, %1319
  %1333 = phi float [ %1328, %1319 ], [ %1331, %1329 ]
  %1334 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1335 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %124, %dx.types.Handle %1334, float %1236, float %1237, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1336 = extractvalue %dx.types.ResRet.f32 %1335, 1
  %1337 = extractvalue %dx.types.ResRet.f32 %1335, 3
  %1338 = fsub fast float 1.000000e+00, %1337
  %1339 = fmul fast float %1338, %1333
  %1340 = fadd fast float %1339, %1336
  %1341 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %1342 = extractvalue %dx.types.CBufRet.f32 %1341, 3
  %1343 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %2, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %1344 = extractvalue %dx.types.CBufRet.i32 %1343, 1
  %1345 = icmp eq i32 %1344, 0
  br i1 %1345, label %1346, label %1351

; <label>:1346                                    ; preds = %1332
  %1347 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1348 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1349 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1347, %dx.types.Handle %1348, float %1236, float %1237, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1350 = extractvalue %dx.types.ResRet.f32 %1349, 1
  br label %1351

; <label>:1351                                    ; preds = %1346, %1332
  %1352 = phi float [ %1350, %1346 ], [ 0.000000e+00, %1332 ]
  %1353 = call float @dx.op.tertiary.f32(i32 46, float %1340, float %1342, float %1352)  ; FMad(a,b,c)
  %1354 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %1355 = extractvalue %dx.types.CBufRet.f32 %1354, 3
  %1356 = fsub fast float %1243, %1353
  %1357 = fmul fast float %1355, %1356
  %1358 = fadd fast float %921, 0xBF613404E0000000
  %1359 = fadd fast float %1358, %938
  %1360 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1361 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %742, %dx.types.Handle %1360, float %1359, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1362 = extractvalue %dx.types.ResRet.f32 %1361, 2
  %1363 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 5)  ; CBufferLoadLegacy(handle,regIndex)
  %1364 = extractvalue %dx.types.CBufRet.f32 %1363, 0
  %1365 = fmul fast float %1364, %1362
  %1366 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 3)  ; CBufferLoadLegacy(handle,regIndex)
  %1367 = extractvalue %dx.types.CBufRet.f32 %1354, 0
  %1368 = extractvalue %dx.types.CBufRet.f32 %1366, 0
  %1369 = extractvalue %dx.types.CBufRet.f32 %1366, 1
  %1370 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %1371 = extractvalue %dx.types.CBufRet.i32 %1370, 1
  %1372 = add i32 %1371, 4
  %1373 = fcmp fast ogt float %1367, 0.000000e+00
  %1374 = add i32 %1372, 0
  %1375 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %1374, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1376 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  br i1 %1373, label %1377, label %1456

; <label>:1377                                    ; preds = %1351
  %1378 = extractvalue %dx.types.CBufRet.f32 %1366, 3
  %1379 = extractvalue %dx.types.CBufRet.f32 %1366, 2
  %1380 = fsub fast float %922, %1369
  %1381 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1375, %dx.types.Handle %1376, float %1359, float %1380, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1382 = extractvalue %dx.types.ResRet.f32 %1381, 1
  %1383 = extractvalue %dx.types.ResRet.f32 %1381, 2
  %1384 = fsub fast float %1359, %1368
  %1385 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1375, %dx.types.Handle %1376, float %1384, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1386 = extractvalue %dx.types.ResRet.f32 %1385, 1
  %1387 = extractvalue %dx.types.ResRet.f32 %1385, 2
  %1388 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1375, %dx.types.Handle %1376, float %1359, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1389 = extractvalue %dx.types.ResRet.f32 %1388, 1
  %1390 = extractvalue %dx.types.ResRet.f32 %1388, 2
  %1391 = fadd fast float %1368, %1359
  %1392 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1375, %dx.types.Handle %1376, float %1391, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1393 = extractvalue %dx.types.ResRet.f32 %1392, 1
  %1394 = extractvalue %dx.types.ResRet.f32 %1392, 2
  %1395 = fadd fast float %1369, %922
  %1396 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1375, %dx.types.Handle %1376, float %1359, float %1395, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1397 = extractvalue %dx.types.ResRet.f32 %1396, 1
  %1398 = extractvalue %dx.types.ResRet.f32 %1396, 2
  %1399 = add i32 %1371, 10
  %1400 = add i32 %1399, 0
  %1401 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 %1400, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1402 = call %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32 73, %dx.types.Handle %1401, %dx.types.Handle %1376, float %1359, float %922, float undef, float undef, i32 0, i32 0, i32 0)  ; TextureGather(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,channel)
  %1403 = extractvalue %dx.types.ResRet.f32 %1402, 0
  %1404 = extractvalue %dx.types.ResRet.f32 %1402, 1
  %1405 = extractvalue %dx.types.ResRet.f32 %1402, 2
  %1406 = extractvalue %dx.types.ResRet.f32 %1402, 3
  %1407 = call float @dx.op.binary.f32(i32 36, float %1405, float %1406)  ; FMin(a,b)
  %1408 = call float @dx.op.binary.f32(i32 36, float %1404, float %1407)  ; FMin(a,b)
  %1409 = call float @dx.op.binary.f32(i32 36, float %1403, float %1408)  ; FMin(a,b)
  %1410 = call float @dx.op.tertiary.f32(i32 46, float %1409, float %1379, float %1378)  ; FMad(a,b,c)
  %1411 = call float @dx.op.binary.f32(i32 35, float %1393, float %1397)  ; FMax(a,b)
  %1412 = call float @dx.op.binary.f32(i32 35, float %1386, float %1411)  ; FMax(a,b)
  %1413 = call float @dx.op.binary.f32(i32 35, float %1382, float %1412)  ; FMax(a,b)
  %1414 = call float @dx.op.binary.f32(i32 36, float %1393, float %1397)  ; FMin(a,b)
  %1415 = call float @dx.op.binary.f32(i32 36, float %1386, float %1414)  ; FMin(a,b)
  %1416 = call float @dx.op.binary.f32(i32 36, float %1382, float %1415)  ; FMin(a,b)
  %1417 = fcmp fast ole float %1389, 1.000000e+00
  %1418 = call float @dx.op.unary.f32(i32 23, float %1389)  ; Log(value)
  %1419 = fmul fast float %1418, 0x3FDD1745E0000000
  %1420 = call float @dx.op.unary.f32(i32 21, float %1419)  ; Exp(value)
  %1421 = select i1 %1417, float %1420, float %1389
  %1422 = fmul fast float %1410, %1367
  %1423 = fcmp fast ogt float %1410, 0.000000e+00
  br i1 %1423, label %1424, label %1446, !dx.controlflow.hints !28

; <label>:1424                                    ; preds = %1377
  %1425 = fcmp fast ole float %1413, 1.000000e+00
  %1426 = call float @dx.op.unary.f32(i32 23, float %1413)  ; Log(value)
  %1427 = fmul fast float %1426, 0x3FDD1745E0000000
  %1428 = call float @dx.op.unary.f32(i32 21, float %1427)  ; Exp(value)
  %1429 = select i1 %1425, float %1428, float %1413
  %1430 = fsub fast float %1429, %1421
  %1431 = call float @dx.op.unary.f32(i32 6, float %1430)  ; FAbs(value)
  %1432 = fcmp fast ole float %1416, 1.000000e+00
  %1433 = call float @dx.op.unary.f32(i32 23, float %1416)  ; Log(value)
  %1434 = fmul fast float %1433, 0x3FDD1745E0000000
  %1435 = call float @dx.op.unary.f32(i32 21, float %1434)  ; Exp(value)
  %1436 = select i1 %1432, float %1435, float %1416
  %1437 = fsub fast float %1436, %1421
  %1438 = call float @dx.op.unary.f32(i32 6, float %1437)  ; FAbs(value)
  %1439 = call float @dx.op.binary.f32(i32 35, float %1431, float %1438)  ; FMax(a,b)
  %1440 = fmul fast float %1439, 3.000000e+00
  %1441 = fadd fast float %1440, 1.000000e+00
  %1442 = fdiv fast float 1.250000e+00, %1441
  %1443 = fadd fast float %1442, -2.500000e-01
  %1444 = call float @dx.op.unary.f32(i32 7, float %1443)  ; Saturate(value)
  %1445 = fmul fast float %1444, %1422
  br label %1446

; <label>:1446                                    ; preds = %1424, %1377
  %1447 = phi float [ %1445, %1424 ], [ %1422, %1377 ]
  %1448 = fadd fast float %1447, 1.000000e+00
  %1449 = fmul fast float %1448, %1390
  %1450 = fadd fast float %1387, %1383
  %1451 = fadd fast float %1450, %1394
  %1452 = fadd fast float %1451, %1398
  %1453 = fmul fast float %1452, -2.500000e-01
  %1454 = fmul fast float %1453, %1447
  %1455 = fadd fast float %1454, %1449
  br label %1459

; <label>:1456                                    ; preds = %1351
  %1457 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1375, %dx.types.Handle %1376, float %1359, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1458 = extractvalue %dx.types.ResRet.f32 %1457, 2
  br label %1459

; <label>:1459                                    ; preds = %1456, %1446
  %1460 = phi float [ %1455, %1446 ], [ %1458, %1456 ]
  %1461 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1462 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %124, %dx.types.Handle %1461, float %1359, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1463 = extractvalue %dx.types.ResRet.f32 %1462, 2
  %1464 = extractvalue %dx.types.ResRet.f32 %1462, 3
  %1465 = fsub fast float 1.000000e+00, %1464
  %1466 = fmul fast float %1465, %1460
  %1467 = fadd fast float %1466, %1463
  %1468 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %1469 = extractvalue %dx.types.CBufRet.f32 %1468, 3
  %1470 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %2, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %1471 = extractvalue %dx.types.CBufRet.i32 %1470, 1
  %1472 = icmp eq i32 %1471, 0
  br i1 %1472, label %1473, label %1478

; <label>:1473                                    ; preds = %1459
  %1474 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1475 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1476 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1474, %dx.types.Handle %1475, float %1359, float %922, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1477 = extractvalue %dx.types.ResRet.f32 %1476, 2
  br label %1478

; <label>:1478                                    ; preds = %1473, %1459
  %1479 = phi float [ %1477, %1473 ], [ 0.000000e+00, %1459 ]
  %1480 = call float @dx.op.tertiary.f32(i32 46, float %1467, float %1469, float %1479)  ; FMad(a,b,c)
  %1481 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %1482 = extractvalue %dx.types.CBufRet.f32 %1481, 3
  %1483 = fsub fast float %1365, %1480
  %1484 = fmul fast float %1482, %1483
  %1485 = fsub fast float %1231, %1105
  %1486 = fadd fast float %1485, %1235
  %1487 = fsub fast float %1353, %1106
  %1488 = fadd fast float %1487, %1357
  %1489 = fsub fast float %1480, %1107
  %1490 = fadd fast float %1489, %1484
  %1491 = fmul fast float %1486, %712
  %1492 = fmul fast float %1488, %712
  %1493 = fmul fast float %1490, %712
  %1494 = fadd fast float %1491, %1105
  %1495 = fadd fast float %1492, %1106
  %1496 = fadd fast float %1493, %1107
  %1497 = fptosi float %919 to i32
  %1498 = srem i32 %1497, 6
  %1499 = icmp eq i32 %1498, 0
  br i1 %1499, label %1500, label %1502

; <label>:1500                                    ; preds = %1478
  %1501 = fmul fast float %1495, 5.000000e-01
  br label %1523

; <label>:1502                                    ; preds = %1478
  %1503 = icmp eq i32 %1498, 1
  br i1 %1503, label %1504, label %1507

; <label>:1504                                    ; preds = %1502
  %1505 = fmul fast float %1494, 2.500000e-01
  %1506 = fmul fast float %1495, 1.250000e-01
  br label %1523

; <label>:1507                                    ; preds = %1502
  %1508 = icmp eq i32 %1498, 2
  br i1 %1508, label %1509, label %1511

; <label>:1509                                    ; preds = %1507
  %1510 = fmul fast float %1496, 5.000000e-01
  br label %1523

; <label>:1511                                    ; preds = %1507
  %1512 = icmp eq i32 %1498, 3
  br i1 %1512, label %1513, label %1516

; <label>:1513                                    ; preds = %1511
  %1514 = fmul fast float %1495, 2.500000e-01
  %1515 = fmul fast float %1496, 1.250000e-01
  br label %1523

; <label>:1516                                    ; preds = %1511
  %1517 = icmp eq i32 %1498, 4
  br i1 %1517, label %1518, label %1520

; <label>:1518                                    ; preds = %1516
  %1519 = fmul fast float %1494, 5.000000e-01
  br label %1523

; <label>:1520                                    ; preds = %1516
  %1521 = fmul fast float %1494, 1.250000e-01
  %1522 = fmul fast float %1496, 2.500000e-01
  br label %1523

; <label>:1523                                    ; preds = %1520, %1518, %1513, %1509, %1504, %1500
  %1524 = phi float [ %1494, %1500 ], [ %1505, %1504 ], [ 0.000000e+00, %1509 ], [ 0.000000e+00, %1513 ], [ %1519, %1518 ], [ %1521, %1520 ]
  %1525 = phi float [ %1501, %1500 ], [ %1506, %1504 ], [ %1495, %1509 ], [ %1514, %1513 ], [ 0.000000e+00, %1518 ], [ 0.000000e+00, %1520 ]
  %1526 = phi float [ 0.000000e+00, %1500 ], [ 0.000000e+00, %1504 ], [ %1510, %1509 ], [ %1515, %1513 ], [ %1496, %1518 ], [ %1522, %1520 ]
  %1527 = fmul fast float %1524, 4.000000e+00
  %1528 = fmul fast float %1525, 4.000000e+00
  %1529 = fmul fast float %1526, 4.000000e+00
  %1530 = fptosi float %920 to i32
  %1531 = srem i32 %1530, 6
  %1532 = icmp eq i32 %1531, 0
  br i1 %1532, label %1553, label %1533

; <label>:1533                                    ; preds = %1523
  %1534 = icmp eq i32 %1531, 1
  br i1 %1534, label %1535, label %1538

; <label>:1535                                    ; preds = %1533
  %1536 = fmul fast float %1524, 6.000000e+00
  %1537 = fmul fast float %1525, 6.000000e+00
  br label %1553

; <label>:1538                                    ; preds = %1533
  %1539 = icmp eq i32 %1531, 2
  br i1 %1539, label %1540, label %1543

; <label>:1540                                    ; preds = %1538
  %1541 = fmul fast float %1524, 8.000000e+00
  %1542 = fmul fast float %1525, 8.000000e+00
  br label %1553

; <label>:1543                                    ; preds = %1538
  %1544 = icmp eq i32 %1531, 3
  br i1 %1544, label %1545, label %1548

; <label>:1545                                    ; preds = %1543
  %1546 = fmul fast float %1524, 6.000000e+00
  %1547 = fmul fast float %1525, 6.000000e+00
  br label %1553

; <label>:1548                                    ; preds = %1543
  %1549 = icmp eq i32 %1531, 4
  %1550 = select i1 %1549, float %1527, float %1524
  %1551 = select i1 %1549, float %1528, float %1525
  %1552 = select i1 %1549, float %1529, float %1526
  br label %1553

; <label>:1553                                    ; preds = %1548, %1545, %1540, %1535, %1523
  %1554 = phi float [ %1527, %1523 ], [ %1536, %1535 ], [ %1541, %1540 ], [ %1546, %1545 ], [ %1550, %1548 ]
  %1555 = phi float [ %1528, %1523 ], [ %1537, %1535 ], [ %1542, %1540 ], [ %1547, %1545 ], [ %1551, %1548 ]
  %1556 = phi float [ %1529, %1523 ], [ %1529, %1535 ], [ %1529, %1540 ], [ %1529, %1545 ], [ %1552, %1548 ]
  %1557 = fsub fast float %1554, %910
  %1558 = fsub fast float %1555, %911
  %1559 = fsub fast float %1556, %912
  %1560 = fmul fast float %1557, %710
  %1561 = fmul fast float %1558, %710
  %1562 = fmul fast float %1559, %710
  %1563 = fadd fast float %1560, %910
  %1564 = fadd fast float %1561, %911
  %1565 = fadd fast float %1562, %912
  %1566 = fmul fast float %708, 5.000000e-01
  %1567 = fmul fast float %1566, %1563
  %1568 = fmul fast float %708, 0x3FE3333340000000
  %1569 = fmul fast float %1568, %1564
  %1570 = fmul fast float %1568, %1565
  %1571 = fadd fast float %1567, %1563
  %1572 = fadd fast float %1569, %1564
  %1573 = fadd fast float %1570, %1565
  %1574 = fsub fast float %1105, %1571
  %1575 = fsub fast float %1106, %1572
  %1576 = fsub fast float %1107, %1573
  %1577 = fmul fast float %1574, 5.000000e-01
  %1578 = fmul fast float %1575, 5.000000e-01
  %1579 = fmul fast float %1576, 5.000000e-01
  %1580 = fadd fast float %1577, %1571
  %1581 = fadd fast float %1578, %1572
  %1582 = fadd fast float %1579, %1573
  %1583 = fsub fast float 1.000000e+00, %922
  %1584 = fsub fast float 1.000000e+00, %921
  %1585 = fmul fast float %919, 7.812500e-03
  %1586 = fmul fast float %1585, %1584
  %1587 = fmul fast float %1586, %922
  %1588 = fmul fast float %1587, %1583
  %1589 = call float @dx.op.unary.f32(i32 23, float %1588)  ; Log(value)
  %1590 = fmul fast float %1589, %708
  %1591 = call float @dx.op.unary.f32(i32 21, float %1590)  ; Exp(value)
  %1592 = fmul fast float %1580, %1591
  %1593 = fmul fast float %1581, %1591
  %1594 = fmul fast float %1582, %1591
  %1595 = fcmp fast olt float %921, 0.000000e+00
  %1596 = fcmp fast ogt float %921, 1.000000e+00
  %1597 = or i1 %1595, %1596
  %1598 = fcmp fast olt float %922, 0.000000e+00
  %1599 = fcmp fast ogt float %922, 1.000000e+00
  %1600 = or i1 %1598, %1599
  %1601 = or i1 %1597, %1600
  %1602 = select i1 %1601, float 0.000000e+00, float %1592
  %1603 = select i1 %1601, float 0.000000e+00, float %1593
  %1604 = select i1 %1601, float 0.000000e+00, float %1594
  br label %1605

; <label>:1605                                    ; preds = %1553, %895, %704, %688, %676, %237
  %1606 = phi float [ %243, %237 ], [ %681, %676 ], [ %701, %688 ], [ %154, %704 ], [ %910, %895 ], [ %1602, %1553 ]
  %1607 = phi float [ %244, %237 ], [ %683, %676 ], [ %702, %688 ], [ %155, %704 ], [ %911, %895 ], [ %1603, %1553 ]
  %1608 = phi float [ %245, %237 ], [ %685, %676 ], [ %703, %688 ], [ %156, %704 ], [ %912, %895 ], [ %1604, %1553 ]
  %1609 = call float @dx.op.binary.f32(i32 35, float 1.000000e+00, float %1606)  ; FMax(a,b)
  %1610 = call float @dx.op.binary.f32(i32 35, float 1.000000e+00, float %1607)  ; FMax(a,b)
  %1611 = call float @dx.op.binary.f32(i32 35, float 1.000000e+00, float %1608)  ; FMax(a,b)
  %1612 = fdiv fast float 1.000000e+00, %1609
  %1613 = fdiv fast float 1.000000e+00, %1610
  %1614 = fdiv fast float 1.000000e+00, %1611
  %1615 = fmul fast float %1612, %1606
  %1616 = fmul fast float %1613, %1607
  %1617 = fmul fast float %1614, %1608
  %1618 = call float @dx.op.tertiary.f32(i32 46, float %1615, float 9.687500e-01, float 1.562500e-02)  ; FMad(a,b,c)
  %1619 = call float @dx.op.tertiary.f32(i32 46, float %1616, float 9.687500e-01, float 1.562500e-02)  ; FMad(a,b,c)
  %1620 = call float @dx.op.tertiary.f32(i32 46, float %1617, float 9.687500e-01, float 1.562500e-02)  ; FMad(a,b,c)
  %1621 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 1, i32 5, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1622 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1623 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1621, %dx.types.Handle %1622, float %1618, float %1619, float %1620, float undef, i32 0, i32 0, i32 0, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1624 = extractvalue %dx.types.ResRet.f32 %1623, 0
  %1625 = extractvalue %dx.types.ResRet.f32 %1623, 1
  %1626 = extractvalue %dx.types.ResRet.f32 %1623, 2
  %1627 = fmul fast float %1624, %1609
  %1628 = fmul fast float %1625, %1610
  %1629 = fmul fast float %1626, %1611
  %1630 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %1631 = extractvalue %dx.types.CBufRet.f32 %1630, 2
  %1632 = call float @dx.op.dot3.f32(i32 55, float %1627, float %1628, float %1629, float 0x3FCB367A00000000, float 0x3FE6E2EB20000000, float 0x3FB27BB300000000)  ; Dot3(ax,ay,az,bx,by,bz)
  %1633 = call float @dx.op.binary.f32(i32 35, float 0x3EE4F8B580000000, float %1632)  ; FMax(a,b)
  %1634 = fdiv fast float %1627, %1633
  %1635 = fdiv fast float %1628, %1633
  %1636 = fdiv fast float %1629, %1633
  %1637 = fdiv fast float %1627, %1631
  %1638 = fdiv fast float %1628, %1631
  %1639 = fdiv fast float %1629, %1631
  %1640 = fdiv fast float %1633, %1631
  %1641 = fmul fast float %1637, %1637
  %1642 = fmul fast float %1638, %1638
  %1643 = fmul fast float %1639, %1639
  %1644 = fmul fast float %1640, %1640
  %1645 = fadd fast float %1641, 1.000000e+00
  %1646 = fadd fast float %1642, 1.000000e+00
  %1647 = fadd fast float %1643, 1.000000e+00
  %1648 = fadd fast float %1644, 1.000000e+00
  %1649 = fdiv fast float %1641, %1645
  %1650 = fdiv fast float %1642, %1646
  %1651 = fdiv fast float %1643, %1647
  %1652 = fdiv fast float %1644, %1648
  %1653 = call float @dx.op.unary.f32(i32 24, float %1649)  ; Sqrt(value)
  %1654 = call float @dx.op.unary.f32(i32 24, float %1650)  ; Sqrt(value)
  %1655 = call float @dx.op.unary.f32(i32 24, float %1651)  ; Sqrt(value)
  %1656 = call float @dx.op.unary.f32(i32 24, float %1652)  ; Sqrt(value)
  %1657 = fmul fast float %1631, 0x3FF051EB80000000
  %1658 = fmul fast float %1657, %1653
  %1659 = fmul fast float %1657, %1654
  %1660 = fmul fast float %1657, %1655
  %1661 = fmul fast float %1657, %1656
  %1662 = fmul fast float %1633, 0x3FD3333340000000
  %1663 = call float @dx.op.binary.f32(i32 36, float 1.000000e+00, float %1662)  ; FMin(a,b)
  %1664 = fmul fast float %1661, %1634
  %1665 = fmul fast float %1661, %1635
  %1666 = fmul fast float %1661, %1636
  %1667 = fsub fast float %1658, %1664
  %1668 = fsub fast float %1659, %1665
  %1669 = fsub fast float %1660, %1666
  %1670 = fmul fast float %1667, %1663
  %1671 = fmul fast float %1668, %1663
  %1672 = fmul fast float %1669, %1663
  %1673 = fadd fast float %1670, %1664
  %1674 = fadd fast float %1671, %1665
  %1675 = fadd fast float %1672, %1666
  %1676 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 3, i32 17, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1677 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %1678 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1676, %dx.types.Handle %1677, float %4, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1679 = extractvalue %dx.types.ResRet.f32 %1678, 1
  %1680 = extractvalue %dx.types.ResRet.f32 %1678, 3
  %1681 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 2)  ; CBufferLoadLegacy(handle,regIndex)
  %1682 = extractvalue %dx.types.CBufRet.f32 %1681, 2
  %1683 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 5)  ; CBufferLoadLegacy(handle,regIndex)
  %1684 = extractvalue %dx.types.CBufRet.f32 %1683, 1
  %1685 = fmul fast float %1684, %1682
  %1686 = fsub fast float %4, %1685
  %1687 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1676, %dx.types.Handle %1677, float %1686, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1688 = extractvalue %dx.types.ResRet.f32 %1687, 0
  %1689 = fadd fast float %1685, %4
  %1690 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %1676, %dx.types.Handle %1677, float %1689, float %5, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %1691 = extractvalue %dx.types.ResRet.f32 %1690, 2
  %1692 = fsub fast float 1.000000e+00, %1680
  %1693 = fmul fast float %1692, %1673
  %1694 = fmul fast float %1692, %1674
  %1695 = fmul fast float %1692, %1675
  %1696 = extractvalue %dx.types.CBufRet.f32 %1683, 3
  %1697 = fmul fast float %1696, %1688
  %1698 = fmul fast float %1696, %1679
  %1699 = fmul fast float %1696, %1691
  %1700 = fadd fast float %1697, %1693
  %1701 = fadd fast float %1698, %1694
  %1702 = fadd fast float %1699, %1695
  %1703 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %1704 = extractvalue %dx.types.CBufRet.f32 %1703, 0
  %1705 = call float @dx.op.unary.f32(i32 23, float %1700)  ; Log(value)
  %1706 = call float @dx.op.unary.f32(i32 23, float %1701)  ; Log(value)
  %1707 = call float @dx.op.unary.f32(i32 23, float %1702)  ; Log(value)
  %1708 = fmul fast float %1705, %1704
  %1709 = fmul fast float %1706, %1704
  %1710 = fmul fast float %1707, %1704
  %1711 = call float @dx.op.unary.f32(i32 21, float %1708)  ; Exp(value)
  %1712 = call float @dx.op.unary.f32(i32 21, float %1709)  ; Exp(value)
  %1713 = call float @dx.op.unary.f32(i32 21, float %1710)  ; Exp(value)
  %1714 = fmul fast float %1711, 0x3FE413A920000000
  %1715 = call float @dx.op.tertiary.f32(i32 46, float 0x3FD5134040000000, float %1712, float %1714)  ; FMad(a,b,c)
  %1716 = call float @dx.op.tertiary.f32(i32 46, float 0x3FA62B6AE0000000, float %1713, float %1715)  ; FMad(a,b,c)
  %1717 = fmul fast float %1711, 0x3FB1B089A0000000
  %1718 = call float @dx.op.tertiary.f32(i32 46, float 0x3FED6C8B40000000, float %1712, float %1717)  ; FMad(a,b,c)
  %1719 = call float @dx.op.tertiary.f32(i32 46, float 0x3F8758E220000000, float %1713, float %1718)  ; FMad(a,b,c)
  %1720 = fmul fast float %1711, 0x3F90CB2960000000
  %1721 = call float @dx.op.tertiary.f32(i32 46, float 0x3FB6872B00000000, float %1712, float %1720)  ; FMad(a,b,c)
  %1722 = call float @dx.op.tertiary.f32(i32 46, float 0x3FECA8C160000000, float %1713, float %1721)  ; FMad(a,b,c)
  %1723 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 6)  ; CBufferLoadLegacy(handle,regIndex)
  %1724 = extractvalue %dx.types.CBufRet.f32 %1723, 3
  %1725 = fmul fast float %1724, %1716
  %1726 = fmul fast float %1724, %1719
  %1727 = fmul fast float %1724, %1722
  %1728 = call float @dx.op.unary.f32(i32 23, float %1725)  ; Log(value)
  %1729 = call float @dx.op.unary.f32(i32 23, float %1726)  ; Log(value)
  %1730 = call float @dx.op.unary.f32(i32 23, float %1727)  ; Log(value)
  %1731 = fmul fast float %1728, 0x3FC4640000000000
  %1732 = fmul fast float %1729, 0x3FC4640000000000
  %1733 = fmul fast float %1730, 0x3FC4640000000000
  %1734 = call float @dx.op.unary.f32(i32 21, float %1731)  ; Exp(value)
  %1735 = call float @dx.op.unary.f32(i32 21, float %1732)  ; Exp(value)
  %1736 = call float @dx.op.unary.f32(i32 21, float %1733)  ; Exp(value)
  %1737 = fmul fast float %1734, 0x4032DA0000000000
  %1738 = fmul fast float %1735, 0x4032DA0000000000
  %1739 = fmul fast float %1736, 0x4032DA0000000000
  %1740 = fadd fast float %1737, 8.359375e-01
  %1741 = fadd fast float %1738, 8.359375e-01
  %1742 = fadd fast float %1739, 8.359375e-01
  %1743 = fmul fast float %1734, 1.868750e+01
  %1744 = fmul fast float %1735, 1.868750e+01
  %1745 = fmul fast float %1736, 1.868750e+01
  %1746 = fadd fast float %1743, 1.000000e+00
  %1747 = fadd fast float %1744, 1.000000e+00
  %1748 = fadd fast float %1745, 1.000000e+00
  %1749 = fdiv fast float %1740, %1746
  %1750 = fdiv fast float %1741, %1747
  %1751 = fdiv fast float %1742, %1748
  %1752 = call float @dx.op.unary.f32(i32 23, float %1749)  ; Log(value)
  %1753 = call float @dx.op.unary.f32(i32 23, float %1750)  ; Log(value)
  %1754 = call float @dx.op.unary.f32(i32 23, float %1751)  ; Log(value)
  %1755 = fmul fast float %1752, 7.884375e+01
  %1756 = fmul fast float %1753, 7.884375e+01
  %1757 = fmul fast float %1754, 7.884375e+01
  %1758 = call float @dx.op.unary.f32(i32 21, float %1755)  ; Exp(value)
  %1759 = call float @dx.op.unary.f32(i32 21, float %1756)  ; Exp(value)
  %1760 = call float @dx.op.unary.f32(i32 21, float %1757)  ; Exp(value)
  call void @dx.op.storeOutput.f32(i32 5, i32 0, i32 0, i8 0, float %1758)  ; StoreOutput(outputSigId,rowIndex,colIndex,value)
  call void @dx.op.storeOutput.f32(i32 5, i32 0, i32 0, i8 1, float %1759)  ; StoreOutput(outputSigId,rowIndex,colIndex,value)
  call void @dx.op.storeOutput.f32(i32 5, i32 0, i32 0, i8 2, float %1760)  ; StoreOutput(outputSigId,rowIndex,colIndex,value)
  call void @dx.op.storeOutput.f32(i32 5, i32 0, i32 0, i8 3, float 1.000000e+00)  ; StoreOutput(outputSigId,rowIndex,colIndex,value)
  ret void
}

; Function Attrs: nounwind readnone
declare float @dx.op.loadInput.f32(i32, i32, i32, i8, i32) #0

; Function Attrs: nounwind
declare void @dx.op.storeOutput.f32(i32, i32, i32, i8, float) #1

; Function Attrs: nounwind readonly
declare %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32, %dx.types.Handle, %dx.types.Handle, float, float, float, float, i32, i32, i32, float) #2

; Function Attrs: nounwind readnone
declare float @dx.op.tertiary.f32(i32, float, float, float) #0

; Function Attrs: nounwind readnone
declare float @dx.op.unary.f32(i32, float) #0

; Function Attrs: nounwind readnone
declare float @dx.op.binary.f32(i32, float, float) #0

; Function Attrs: nounwind readnone
declare float @dx.op.dot3.f32(i32, float, float, float, float, float, float) #0

; Function Attrs: nounwind readonly
declare %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32, %dx.types.Handle, i32) #2

; Function Attrs: nounwind readonly
declare %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32, %dx.types.Handle, i32) #2

; Function Attrs: nounwind readonly
declare %dx.types.Handle @dx.op.createHandle(i32, i8, i32, i32, i1) #2

; Function Attrs: nounwind readonly
declare %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32, %dx.types.Handle, %dx.types.Handle, float, float, float, float, i32, i32, i32) #2

attributes #0 = { nounwind readnone }
attributes #1 = { nounwind }
attributes #2 = { nounwind readonly }

!llvm.ident = !{!0}
!dx.version = !{!1}
!dx.valver = !{!2}
!dx.shaderModel = !{!3}
!dx.resources = !{!4}
!dx.viewIdState = !{!17}
!dx.entryPoints = !{!18}

!0 = !{!"clang version 3.7 (tags/RELEASE_370/final)"}
!1 = !{i32 1, i32 0}
!2 = !{i32 1, i32 6}
!3 = !{!"ps", i32 6, i32 0}
!4 = !{!5, null, !11, !15}
!5 = !{!6, !8, !9, !10}
!6 = !{i32 0, [33 x %"class.Texture2D<vector<float, 4> >"]* undef, !"", i32 0, i32 0, i32 33, i32 2, i32 0, !7}
!7 = !{i32 0, i32 9}
!8 = !{i32 1, [11 x %"class.Texture3D<vector<float, 4> >"]* undef, !"", i32 2, i32 0, i32 11, i32 4, i32 0, !7}
!9 = !{i32 2, [14 x %"class.Texture2D<vector<float, 4> >"]* undef, !"", i32 12, i32 0, i32 14, i32 2, i32 0, !7}
!10 = !{i32 3, [18 x %"class.Texture2D<vector<float, 4> >"]* undef, !"", i32 79, i32 0, i32 18, i32 2, i32 0, !7}
!11 = !{!12, !13, !14}
!12 = !{i32 0, %dx.alignment.legacy.View_eParams* undef, !"", i32 1, i32 0, i32 1, i32 3248, null}
!13 = !{i32 1, %Global_eParams* undef, !"", i32 1, i32 4, i32 1, i32 128, null}
!14 = !{i32 2, %gBatchConstants* undef, !"", i32 0, i32 1, i32 1, i32 128, null}
!15 = !{!16}
!16 = !{i32 0, [14 x %struct.SamplerState]* undef, !"", i32 0, i32 0, i32 14, i32 0, null}
!17 = !{[8 x i32] [i32 6, i32 4, i32 0, i32 0, i32 0, i32 0, i32 7, i32 7]}
!18 = !{void ()* @HistoryToBackBufferWithFilterPSMain_HDR, !"HistoryToBackBufferWithFilterPSMain_HDR", !19, !4, null}
!19 = !{!20, !25, null}
!20 = !{!21, !23}
!21 = !{i32 0, !"SV_Position", i8 9, i8 3, !22, i8 4, i32 1, i8 4, i32 0, i8 0, null}
!22 = !{i32 0}
!23 = !{i32 1, !"TEXCOORD", i8 9, i8 0, !22, i8 2, i32 1, i8 2, i32 1, i8 0, !24}
!24 = !{i32 3, i32 3}
!25 = !{!26}
!26 = !{i32 0, !"SV_Target", i8 9, i8 16, !22, i8 0, i32 1, i8 4, i32 0, i8 0, !27}
!27 = !{i32 3, i32 15}
!28 = distinct !{!28, !"dx.controlflow.hints", i32 2}
!29 = !{!30, !30, i64 0}
!30 = !{!"float", !31, i64 0}
!31 = !{!"omnipotent char", !32, i64 0}
!32 = !{!"Simple C/C++ TBAA"}

