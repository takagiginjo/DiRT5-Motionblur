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
; shader hash: 39910e26f7994592698f54d98b47900b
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
;                                   cbuffer      NA          NA     CB0     cb4,space1     1
;                                   cbuffer      NA          NA     CB1            cb1     1
;                                   sampler      NA          NA      S0             s0    14
;                                   texture     f32          3d      T0      t0,space2    11
;                                   texture     f32          2d      T1     t0,space79    18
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
%"class.Texture3D<vector<float, 4> >" = type { <4 x float>, %"class.Texture3D<vector<float, 4> >::mips_type" }
%"class.Texture3D<vector<float, 4> >::mips_type" = type { i32 }
%"class.Texture2D<vector<float, 4> >" = type { <4 x float>, %"class.Texture2D<vector<float, 4> >::mips_type" }
%"class.Texture2D<vector<float, 4> >::mips_type" = type { i32 }
%Global_eParams = type { %struct.gooGlobalParams }
%struct.gooGlobalParams = type { i32, float, i32, float, float, i32, float, i32, %struct.gooAtmosphericsParams, float, float, float, i32, i32, i32, <2 x float>, <2 x float>, <2 x float>, i32, i32, i32, i32 }
%struct.gooAtmosphericsParams = type { float, <3 x float>, float, float, float, float }
%gBatchConstants = type { %struct.PostEffectsBatchConstants }
%struct.PostEffectsBatchConstants = type { %struct.PostEffectsSettings, <2 x i32>, <2 x float>, <2 x float>, <2 x float>, float, i32, i32, float, float, float, i32, float, <2 x i32>, float, float, i32, float, float, i32 }
%struct.PostEffectsSettings = type { i32, float, float, float, float, float, float, float }
%struct.SamplerState = type { i32 }

define void @HistoryToBackBufferPSMain_HDR() {
  %1 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 2, i32 1, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %2 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 2, i32 0, i32 4, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %3 = call float @dx.op.loadInput.f32(i32 4, i32 1, i32 0, i8 0, i32 undef)  ; LoadInput(inputSigId,rowIndex,colIndex,gsVertexAxis)
  %4 = call float @dx.op.loadInput.f32(i32 4, i32 1, i32 0, i8 1, i32 undef)  ; LoadInput(inputSigId,rowIndex,colIndex,gsVertexAxis)
  %5 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 3)  ; CBufferLoadLegacy(handle,regIndex)
  %6 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %7 = extractvalue %dx.types.CBufRet.f32 %6, 0
  %8 = extractvalue %dx.types.CBufRet.f32 %5, 0
  %9 = extractvalue %dx.types.CBufRet.f32 %5, 1
  %10 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %1, i32 4)  ; CBufferLoadLegacy(handle,regIndex)
  %11 = extractvalue %dx.types.CBufRet.i32 %10, 1
  %12 = add i32 %11, 4
  %13 = fcmp fast ogt float %7, %7
  %14 = add i32 %12, 0
  %15 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 1, i32 %14, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  br i1 %13, label %16, label %113

; <label>:16                                      ; preds = %0
  %17 = extractvalue %dx.types.CBufRet.f32 %5, 3
  %18 = extractvalue %dx.types.CBufRet.f32 %5, 2
  %19 = fsub fast float %4, %9
  %20 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %21 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %15, %dx.types.Handle %20, float %3, float %19, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %22 = extractvalue %dx.types.ResRet.f32 %21, 0
  %23 = extractvalue %dx.types.ResRet.f32 %21, 1
  %24 = extractvalue %dx.types.ResRet.f32 %21, 2
  %25 = fsub fast float %3, %8
  %26 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %15, %dx.types.Handle %20, float %25, float %4, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %27 = extractvalue %dx.types.ResRet.f32 %26, 0
  %28 = extractvalue %dx.types.ResRet.f32 %26, 1
  %29 = extractvalue %dx.types.ResRet.f32 %26, 2
  %30 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %15, %dx.types.Handle %20, float %3, float %4, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %31 = extractvalue %dx.types.ResRet.f32 %30, 0
  %32 = extractvalue %dx.types.ResRet.f32 %30, 1
  %33 = extractvalue %dx.types.ResRet.f32 %30, 2
  %34 = fadd fast float %8, %3
  %35 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %15, %dx.types.Handle %20, float %34, float %4, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %36 = extractvalue %dx.types.ResRet.f32 %35, 0
  %37 = extractvalue %dx.types.ResRet.f32 %35, 1
  %38 = extractvalue %dx.types.ResRet.f32 %35, 2
  %39 = fadd fast float %9, %4
  %40 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %15, %dx.types.Handle %20, float %3, float %39, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %41 = extractvalue %dx.types.ResRet.f32 %40, 0
  %42 = extractvalue %dx.types.ResRet.f32 %40, 1
  %43 = extractvalue %dx.types.ResRet.f32 %40, 2
  %44 = add i32 %11, 10
  %45 = add i32 %44, 0
  %46 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 1, i32 %45, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %47 = call %dx.types.ResRet.f32 @dx.op.textureGather.f32(i32 73, %dx.types.Handle %46, %dx.types.Handle %20, float %3, float %4, float undef, float undef, i32 0, i32 0, i32 0)  ; TextureGather(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,channel)
  %48 = extractvalue %dx.types.ResRet.f32 %47, 0
  %49 = extractvalue %dx.types.ResRet.f32 %47, 1
  %50 = extractvalue %dx.types.ResRet.f32 %47, 2
  %51 = extractvalue %dx.types.ResRet.f32 %47, 3
  %52 = call float @dx.op.binary.f32(i32 36, float %50, float %51)  ; FMin(a,b)
  %53 = call float @dx.op.binary.f32(i32 36, float %49, float %52)  ; FMin(a,b)
  %54 = call float @dx.op.binary.f32(i32 36, float %48, float %53)  ; FMin(a,b)
  %55 = call float @dx.op.tertiary.f32(i32 46, float %54, float %18, float %17)  ; FMad(a,b,c)
  %56 = call float @dx.op.binary.f32(i32 35, float %37, float %42)  ; FMax(a,b)
  %57 = call float @dx.op.binary.f32(i32 35, float %28, float %56)  ; FMax(a,b)
  %58 = call float @dx.op.binary.f32(i32 35, float %23, float %57)  ; FMax(a,b)
  %59 = call float @dx.op.binary.f32(i32 36, float %37, float %42)  ; FMin(a,b)
  %60 = call float @dx.op.binary.f32(i32 36, float %28, float %59)  ; FMin(a,b)
  %61 = call float @dx.op.binary.f32(i32 36, float %23, float %60)  ; FMin(a,b)
  %62 = fcmp fast ole float %32, 1.000000e+00
  %63 = call float @dx.op.unary.f32(i32 23, float %32)  ; Log(value)
  %64 = fmul fast float %63, 0x3FDD1745E0000000
  %65 = call float @dx.op.unary.f32(i32 21, float %64)  ; Exp(value)
  %66 = select i1 %62, float %65, float %32
  %67 = fmul fast float %55, %7
  %68 = fcmp fast ogt float %55, 0.000000e+00
  br i1 %68, label %69, label %91, !dx.controlflow.hints !25

; <label>:69                                      ; preds = %16
  %70 = fcmp fast ole float %58, 1.000000e+00
  %71 = call float @dx.op.unary.f32(i32 23, float %58)  ; Log(value)
  %72 = fmul fast float %71, 0x3FDD1745E0000000
  %73 = call float @dx.op.unary.f32(i32 21, float %72)  ; Exp(value)
  %74 = select i1 %70, float %73, float %58
  %75 = fsub fast float %74, %66
  %76 = call float @dx.op.unary.f32(i32 6, float %75)  ; FAbs(value)
  %77 = fcmp fast ole float %61, 1.000000e+00
  %78 = call float @dx.op.unary.f32(i32 23, float %61)  ; Log(value)
  %79 = fmul fast float %78, 0x3FDD1745E0000000
  %80 = call float @dx.op.unary.f32(i32 21, float %79)  ; Exp(value)
  %81 = select i1 %77, float %80, float %61
  %82 = fsub fast float %81, %66
  %83 = call float @dx.op.unary.f32(i32 6, float %82)  ; FAbs(value)
  %84 = call float @dx.op.binary.f32(i32 35, float %76, float %83)  ; FMax(a,b)
  %85 = fmul fast float %84, 3.000000e+00
  %86 = fadd fast float %85, 1.000000e+00
  %87 = fdiv fast float 1.250000e+00, %86
  %88 = fadd fast float %87, -2.500000e-01
  %89 = call float @dx.op.unary.f32(i32 7, float %88)  ; Saturate(value)
  %90 = fmul fast float %89, %67
  br label %91

; <label>:91                                      ; preds = %69, %16
  %92 = phi float [ %90, %69 ], [ %67, %16 ]
  %93 = fadd fast float %92, 1.000000e+00
  %94 = fmul fast float %92, -2.500000e-01
  %95 = fmul fast float %93, %31
  %96 = fmul fast float %93, %32
  %97 = fmul fast float %93, %33
  %98 = fadd fast float %27, %22
  %99 = fadd fast float %98, %36
  %100 = fadd fast float %99, %41
  %101 = fmul fast float %94, %100
  %102 = fadd fast float %101, %95
  %103 = fadd fast float %28, %23
  %104 = fadd fast float %103, %37
  %105 = fadd fast float %104, %42
  %106 = fmul fast float %94, %105
  %107 = fadd fast float %106, %96
  %108 = fadd fast float %29, %24
  %109 = fadd fast float %108, %38
  %110 = fadd fast float %109, %43
  %111 = fmul fast float %94, %110
  %112 = fadd fast float %111, %97
  br label %119

; <label>:113                                     ; preds = %0
  %114 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %115 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %15, %dx.types.Handle %114, float %3, float %4, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %116 = extractvalue %dx.types.ResRet.f32 %115, 0
  %117 = extractvalue %dx.types.ResRet.f32 %115, 1
  %118 = extractvalue %dx.types.ResRet.f32 %115, 2
  br label %119

; <label>:119                                     ; preds = %113, %91
  %120 = phi float [ %102, %91 ], [ %116, %113 ]
  %121 = phi float [ %107, %91 ], [ %117, %113 ]
  %122 = phi float [ %112, %91 ], [ %118, %113 ]
  %123 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 1, i32 16, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %124 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %125 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %123, %dx.types.Handle %124, float %3, float %4, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %126 = extractvalue %dx.types.ResRet.f32 %125, 0
  %127 = extractvalue %dx.types.ResRet.f32 %125, 1
  %128 = extractvalue %dx.types.ResRet.f32 %125, 2
  %129 = extractvalue %dx.types.ResRet.f32 %125, 3
  %130 = fsub fast float 1.000000e+00, %129
  %131 = fmul fast float %130, %120
  %132 = fmul fast float %130, %121
  %133 = fmul fast float %130, %122
  %134 = fadd fast float %131, %126
  %135 = fadd fast float %132, %127
  %136 = fadd fast float %133, %128
  %137 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %138 = extractvalue %dx.types.CBufRet.f32 %137, 3
  %139 = call %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32 59, %dx.types.Handle %2, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %140 = extractvalue %dx.types.CBufRet.i32 %139, 1
  %141 = icmp eq i32 %140, 0
  br i1 %141, label %142, label %149

; <label>:142                                     ; preds = %119
  %143 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 1, i32 1, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %144 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %145 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %143, %dx.types.Handle %144, float %3, float %4, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %146 = extractvalue %dx.types.ResRet.f32 %145, 0
  %147 = extractvalue %dx.types.ResRet.f32 %145, 1
  %148 = extractvalue %dx.types.ResRet.f32 %145, 2
  br label %149

; <label>:149                                     ; preds = %142, %119
  %150 = phi float [ %146, %142 ], [ 0.000000e+00, %119 ]
  %151 = phi float [ %147, %142 ], [ 0.000000e+00, %119 ]
  %152 = phi float [ %148, %142 ], [ 0.000000e+00, %119 ]
  %153 = call float @dx.op.tertiary.f32(i32 46, float %134, float %138, float %150)  ; FMad(a,b,c)
  %154 = call float @dx.op.tertiary.f32(i32 46, float %135, float %138, float %151)  ; FMad(a,b,c)
  %155 = call float @dx.op.tertiary.f32(i32 46, float %136, float %138, float %152)  ; FMad(a,b,c)
  %156 = call float @dx.op.binary.f32(i32 35, float 1.000000e+00, float %153)  ; FMax(a,b)
  %157 = call float @dx.op.binary.f32(i32 35, float 1.000000e+00, float %154)  ; FMax(a,b)
  %158 = call float @dx.op.binary.f32(i32 35, float 1.000000e+00, float %155)  ; FMax(a,b)
  %159 = fdiv fast float 1.000000e+00, %156
  %160 = fdiv fast float 1.000000e+00, %157
  %161 = fdiv fast float 1.000000e+00, %158
  %162 = fmul fast float %159, %153
  %163 = fmul fast float %160, %154
  %164 = fmul fast float %161, %155
  %165 = call float @dx.op.tertiary.f32(i32 46, float %162, float 9.687500e-01, float 1.562500e-02)  ; FMad(a,b,c)
  %166 = call float @dx.op.tertiary.f32(i32 46, float %163, float 9.687500e-01, float 1.562500e-02)  ; FMad(a,b,c)
  %167 = call float @dx.op.tertiary.f32(i32 46, float %164, float 9.687500e-01, float 1.562500e-02)  ; FMad(a,b,c)
  %168 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 0, i32 5, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %169 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %170 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %168, %dx.types.Handle %169, float %165, float %166, float %167, float undef, i32 0, i32 0, i32 0, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %171 = extractvalue %dx.types.ResRet.f32 %170, 0
  %172 = extractvalue %dx.types.ResRet.f32 %170, 1
  %173 = extractvalue %dx.types.ResRet.f32 %170, 2
  %174 = fmul fast float %171, %156
  %175 = fmul fast float %172, %157
  %176 = fmul fast float %173, %158
  %177 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 0)  ; CBufferLoadLegacy(handle,regIndex)
  %178 = extractvalue %dx.types.CBufRet.f32 %177, 2
  %179 = call float @dx.op.dot3.f32(i32 55, float %174, float %175, float %176, float 0x3FCB367A00000000, float 0x3FE6E2EB20000000, float 0x3FB27BB300000000)  ; Dot3(ax,ay,az,bx,by,bz)
  %180 = call float @dx.op.binary.f32(i32 35, float 0x3EE4F8B580000000, float %179)  ; FMax(a,b)
  %181 = fdiv fast float %174, %180
  %182 = fdiv fast float %175, %180
  %183 = fdiv fast float %176, %180
  %184 = fdiv fast float %174, %178
  %185 = fdiv fast float %175, %178
  %186 = fdiv fast float %176, %178
  %187 = fdiv fast float %180, %178
  %188 = fmul fast float %184, %184
  %189 = fmul fast float %185, %185
  %190 = fmul fast float %186, %186
  %191 = fmul fast float %187, %187
  %192 = fadd fast float %188, 1.000000e+00
  %193 = fadd fast float %189, 1.000000e+00
  %194 = fadd fast float %190, 1.000000e+00
  %195 = fadd fast float %191, 1.000000e+00
  %196 = fdiv fast float %188, %192
  %197 = fdiv fast float %189, %193
  %198 = fdiv fast float %190, %194
  %199 = fdiv fast float %191, %195
  %200 = call float @dx.op.unary.f32(i32 24, float %196)  ; Sqrt(value)
  %201 = call float @dx.op.unary.f32(i32 24, float %197)  ; Sqrt(value)
  %202 = call float @dx.op.unary.f32(i32 24, float %198)  ; Sqrt(value)
  %203 = call float @dx.op.unary.f32(i32 24, float %199)  ; Sqrt(value)
  %204 = fmul fast float %178, 0x3FF051EB80000000
  %205 = fmul fast float %204, %200
  %206 = fmul fast float %204, %201
  %207 = fmul fast float %204, %202
  %208 = fmul fast float %204, %203
  %209 = fmul fast float %180, 0x3FD3333340000000
  %210 = call float @dx.op.binary.f32(i32 36, float 1.000000e+00, float %209)  ; FMin(a,b)
  %211 = fmul fast float %208, %181
  %212 = fmul fast float %208, %182
  %213 = fmul fast float %208, %183
  %214 = fsub fast float %205, %211
  %215 = fsub fast float %206, %212
  %216 = fsub fast float %207, %213
  %217 = fmul fast float %214, %210
  %218 = fmul fast float %215, %210
  %219 = fmul fast float %216, %210
  %220 = fadd fast float %217, %211
  %221 = fadd fast float %218, %212
  %222 = fadd fast float %219, %213
  %223 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 0, i32 1, i32 17, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %224 = call %dx.types.Handle @dx.op.createHandle(i32 57, i8 3, i32 0, i32 8, i1 false)  ; CreateHandle(resourceClass,rangeId,index,nonUniformIndex)
  %225 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %223, %dx.types.Handle %224, float %3, float %4, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %226 = extractvalue %dx.types.ResRet.f32 %225, 1
  %227 = extractvalue %dx.types.ResRet.f32 %225, 3
  %228 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 2)  ; CBufferLoadLegacy(handle,regIndex)
  %229 = extractvalue %dx.types.CBufRet.f32 %228, 2
  %230 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 5)  ; CBufferLoadLegacy(handle,regIndex)
  %231 = extractvalue %dx.types.CBufRet.f32 %230, 1
  %232 = fmul fast float %231, %229
  %233 = fsub fast float %3, %232
  %234 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %223, %dx.types.Handle %224, float %233, float %4, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %235 = extractvalue %dx.types.ResRet.f32 %234, 0
  %236 = fadd fast float %232, %3
  %237 = call %dx.types.ResRet.f32 @dx.op.sampleLevel.f32(i32 62, %dx.types.Handle %223, %dx.types.Handle %224, float %236, float %4, float undef, float undef, i32 0, i32 0, i32 undef, float 0.000000e+00)  ; SampleLevel(srv,sampler,coord0,coord1,coord2,coord3,offset0,offset1,offset2,LOD)
  %238 = extractvalue %dx.types.ResRet.f32 %237, 2
  %239 = fsub fast float 1.000000e+00, %227
  %240 = fmul fast float %239, %220
  %241 = fmul fast float %239, %221
  %242 = fmul fast float %239, %222
  %243 = extractvalue %dx.types.CBufRet.f32 %230, 3
  %244 = fmul fast float %243, %235
  %245 = fmul fast float %243, %226
  %246 = fmul fast float %243, %238
  %247 = fadd fast float %244, %240
  %248 = fadd fast float %245, %241
  %249 = fadd fast float %246, %242
  %250 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 1)  ; CBufferLoadLegacy(handle,regIndex)
  %251 = extractvalue %dx.types.CBufRet.f32 %250, 0
  %252 = call float @dx.op.unary.f32(i32 23, float %247)  ; Log(value)
  %253 = call float @dx.op.unary.f32(i32 23, float %248)  ; Log(value)
  %254 = call float @dx.op.unary.f32(i32 23, float %249)  ; Log(value)
  %255 = fmul fast float %252, %251
  %256 = fmul fast float %253, %251
  %257 = fmul fast float %254, %251
  %258 = call float @dx.op.unary.f32(i32 21, float %255)  ; Exp(value)
  %259 = call float @dx.op.unary.f32(i32 21, float %256)  ; Exp(value)
  %260 = call float @dx.op.unary.f32(i32 21, float %257)  ; Exp(value)
  %261 = fmul fast float %258, 0x3FE413A920000000
  %262 = call float @dx.op.tertiary.f32(i32 46, float 0x3FD5134040000000, float %259, float %261)  ; FMad(a,b,c)
  %263 = call float @dx.op.tertiary.f32(i32 46, float 0x3FA62B6AE0000000, float %260, float %262)  ; FMad(a,b,c)
  %264 = fmul fast float %258, 0x3FB1B089A0000000
  %265 = call float @dx.op.tertiary.f32(i32 46, float 0x3FED6C8B40000000, float %259, float %264)  ; FMad(a,b,c)
  %266 = call float @dx.op.tertiary.f32(i32 46, float 0x3F8758E220000000, float %260, float %265)  ; FMad(a,b,c)
  %267 = fmul fast float %258, 0x3F90CB2960000000
  %268 = call float @dx.op.tertiary.f32(i32 46, float 0x3FB6872B00000000, float %259, float %267)  ; FMad(a,b,c)
  %269 = call float @dx.op.tertiary.f32(i32 46, float 0x3FECA8C160000000, float %260, float %268)  ; FMad(a,b,c)
  %270 = call %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32 59, %dx.types.Handle %1, i32 6)  ; CBufferLoadLegacy(handle,regIndex)
  %271 = extractvalue %dx.types.CBufRet.f32 %270, 3
  %272 = fmul fast float %271, %263
  %273 = fmul fast float %271, %266
  %274 = fmul fast float %271, %269
  %275 = call float @dx.op.unary.f32(i32 23, float %272)  ; Log(value)
  %276 = call float @dx.op.unary.f32(i32 23, float %273)  ; Log(value)
  %277 = call float @dx.op.unary.f32(i32 23, float %274)  ; Log(value)
  %278 = fmul fast float %275, 0x3FC4640000000000
  %279 = fmul fast float %276, 0x3FC4640000000000
  %280 = fmul fast float %277, 0x3FC4640000000000
  %281 = call float @dx.op.unary.f32(i32 21, float %278)  ; Exp(value)
  %282 = call float @dx.op.unary.f32(i32 21, float %279)  ; Exp(value)
  %283 = call float @dx.op.unary.f32(i32 21, float %280)  ; Exp(value)
  %284 = fmul fast float %281, 0x4032DA0000000000
  %285 = fmul fast float %282, 0x4032DA0000000000
  %286 = fmul fast float %283, 0x4032DA0000000000
  %287 = fadd fast float %284, 8.359375e-01
  %288 = fadd fast float %285, 8.359375e-01
  %289 = fadd fast float %286, 8.359375e-01
  %290 = fmul fast float %281, 1.868750e+01
  %291 = fmul fast float %282, 1.868750e+01
  %292 = fmul fast float %283, 1.868750e+01
  %293 = fadd fast float %290, 1.000000e+00
  %294 = fadd fast float %291, 1.000000e+00
  %295 = fadd fast float %292, 1.000000e+00
  %296 = fdiv fast float %287, %293
  %297 = fdiv fast float %288, %294
  %298 = fdiv fast float %289, %295
  %299 = call float @dx.op.unary.f32(i32 23, float %296)  ; Log(value)
  %300 = call float @dx.op.unary.f32(i32 23, float %297)  ; Log(value)
  %301 = call float @dx.op.unary.f32(i32 23, float %298)  ; Log(value)
  %302 = fmul fast float %299, 7.884375e+01
  %303 = fmul fast float %300, 7.884375e+01
  %304 = fmul fast float %301, 7.884375e+01
  %305 = call float @dx.op.unary.f32(i32 21, float %302)  ; Exp(value)
  %306 = call float @dx.op.unary.f32(i32 21, float %303)  ; Exp(value)
  %307 = call float @dx.op.unary.f32(i32 21, float %304)  ; Exp(value)
  call void @dx.op.storeOutput.f32(i32 5, i32 0, i32 0, i8 0, float %305)  ; StoreOutput(outputSigId,rowIndex,colIndex,value)
  call void @dx.op.storeOutput.f32(i32 5, i32 0, i32 0, i8 1, float %306)  ; StoreOutput(outputSigId,rowIndex,colIndex,value)
  call void @dx.op.storeOutput.f32(i32 5, i32 0, i32 0, i8 2, float %307)  ; StoreOutput(outputSigId,rowIndex,colIndex,value)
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
declare float @dx.op.binary.f32(i32, float, float) #0

; Function Attrs: nounwind readnone
declare float @dx.op.unary.f32(i32, float) #0

; Function Attrs: nounwind readnone
declare float @dx.op.dot3.f32(i32, float, float, float, float, float, float) #0

; Function Attrs: nounwind readonly
declare %dx.types.CBufRet.i32 @dx.op.cbufferLoadLegacy.i32(i32, %dx.types.Handle, i32) #2

; Function Attrs: nounwind readonly
declare %dx.types.CBufRet.f32 @dx.op.cbufferLoadLegacy.f32(i32, %dx.types.Handle, i32) #2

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
!dx.viewIdState = !{!14}
!dx.entryPoints = !{!15}

!0 = !{!"clang version 3.7 (tags/RELEASE_370/final)"}
!1 = !{i32 1, i32 0}
!2 = !{i32 1, i32 6}
!3 = !{!"ps", i32 6, i32 0}
!4 = !{!5, null, !9, !12}
!5 = !{!6, !8}
!6 = !{i32 0, [11 x %"class.Texture3D<vector<float, 4> >"]* undef, !"", i32 2, i32 0, i32 11, i32 4, i32 0, !7}
!7 = !{i32 0, i32 9}
!8 = !{i32 1, [18 x %"class.Texture2D<vector<float, 4> >"]* undef, !"", i32 79, i32 0, i32 18, i32 2, i32 0, !7}
!9 = !{!10, !11}
!10 = !{i32 0, %Global_eParams* undef, !"", i32 1, i32 4, i32 1, i32 128, null}
!11 = !{i32 1, %gBatchConstants* undef, !"", i32 0, i32 1, i32 1, i32 128, null}
!12 = !{!13}
!13 = !{i32 0, [14 x %struct.SamplerState]* undef, !"", i32 0, i32 0, i32 14, i32 0, null}
!14 = !{[8 x i32] [i32 6, i32 4, i32 0, i32 0, i32 0, i32 0, i32 7, i32 7]}
!15 = !{void ()* @HistoryToBackBufferPSMain_HDR, !"HistoryToBackBufferPSMain_HDR", !16, !4, null}
!16 = !{!17, !22, null}
!17 = !{!18, !20}
!18 = !{i32 0, !"SV_Position", i8 9, i8 3, !19, i8 4, i32 1, i8 4, i32 0, i8 0, null}
!19 = !{i32 0}
!20 = !{i32 1, !"TEXCOORD", i8 9, i8 0, !19, i8 2, i32 1, i8 2, i32 1, i8 0, !21}
!21 = !{i32 3, i32 3}
!22 = !{!23}
!23 = !{i32 0, !"SV_Target", i8 9, i8 16, !19, i8 0, i32 1, i8 4, i32 0, i8 0, !24}
!24 = !{i32 3, i32 15}
!25 = distinct !{!25, !"dx.controlflow.hints", i32 2}

