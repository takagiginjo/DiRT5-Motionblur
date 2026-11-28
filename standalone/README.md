# DiRT 5 Standalone Motion Blur v0.6

Experimental independent ReShade DX12 add-on. Requires ReShade 6.8.0 full addon support and stock DiRT 5 TAA. Does **not** use or link NVIDIA NGX, DLSS, DLAA, or RenoDX. The existing DLSS addon remains unchanged.

## First test

Remove the existing Dirt5DLSS.addon64 from the game directory for this test (keep it as backup). Download Dirt5MotionBlur-Standalone-v0.6 from the standalone GitHub Actions workflow, install Dirt5MotionBlur.addon64, and start the game with its normal TAA. Open ReShade's DIRT 5 Motion Blur tab. Start with shutter 1/150 s, intensity 150%, length 100%, 32 samples, depth rejection 50%. All five settings are live. Try 48–64 taps only after confirming performance.

Do not install the standalone and DLSS addons together yet: both use D3D12 queue/barrier hooks, so simultaneous operation is not verified or supported. A guard checks the standard DLSS module filename. This version experimentally restores the existing motion-vector surface-ID shader and guarded instance-pose wheel recognition. Recognized wheels use a 35% rotational exposure and an independent 0.8%-of-height span cap, plus same-ID tap rejection. If instance data is unavailable or recognition fails, the ordinary Remake path remains. Native per-pixel camera/object velocity is reconstructed from the game's motion/depth/camera inputs.

## Rendering and fallback

The verified TAA dispatch supplies motion, depth, camera constants and native history. At a submission with the composite as its first list with verified resource states, save the clean history rectangle, prepare native motion/depth, render a centered jittered bilinear shutter into history, run the original composite, then restore the clean history. Both extra command lists are recorded before submission, then inserted before and immediately after the first composite list within a single ExecuteCommandLists call. Remaining game lists retain their order. The composite must be first and TAA must remain in a preceding submission. Other state guards remain. Logs include the batch count when falling back. Unsupported frame or resource-state layouts retain the game's original output. Logs report guarded fallbacks and successful command submissions. The original TAA dispatch is not replaced. Resource-state assumptions, copy/restore ordering, frame coverage, actual image quality and compilation require in-game/CI verification.

The kernel follows the archived [FF7 Remake reference](https://github.com/takagiginjo/Shader-References/blob/main/FF7-Remake-DX11/blur.hlsl), source blob ce2e16463111f89def9232f49b80b4b7439f67e5. DiRT 5's native depth and velocity encoding replace UE-specific decoding; stable spatial noise avoids additional temporal flicker after TAA. Normalized depth and motion rejection is experimental.

## Build

Run Build DiRT 5 Standalone Motion Blur in GitHub Actions. Dependencies: ReShade 6.8.0, MinHook 1.3.4, Windows SDK and DXC. No NVIDIA SDK or runtime is needed. Original project third-party notices apply.

Supports both DIRT5.exe and game_release.exe (Xbox/UWP). Initialization diagnostics distinguish executable rejection from DLSS addon conflicts. This change addresses startup only; gameplay rendering remains to be verified.

V0.2 logs showed repeated isolated-submission rejection and successful staging in later gameplay. V0.3 permits multi-list batches when the composite is first; does not relax the verified history/depth guards. Compilation and in-game validation pending.

V0.4 retains the v0.3 scenery sampling and submission guards. The VRS activation workaround is still required; the precise failing staging condition has not been established. Wheel classification and build remain unverified. v0.3 rollback commit 53937127e72cacc7edb645c134c134de27a2f775.

V0.5: continuous confidence blends wheel rotational sampling, span cap and surface rejection with the ordinary renderer. Removes the high-angle cutoff and softens motion residual rejection. This is spatial confidence blending, not temporal tracking; missing instance data can still produce a hard fallback. Adds exact input-stage rejection and relevant barrier diagnostics before/after VRS workaround without relaxing safety checks. V0.4 rollback 53961df7dcc5b1644163e0a6a2cfde51069f50cf. Build and gameplay pending.

V0.6: accepts a completed whole-resource transition to NON_PIXEL_SHADER_RESOURCE anywhere in the recorded TAA list, not only the final barrier call. Rejects unknown, split-begin, aliased or incomplete states. Adds submitted-list barrier diagnostics; cross-list state is not yet used to authorize copies. No shader changes. Cold-start activation and compilation unverified. v0.5 rollback 1678f88910ac644efa6c703f2bc43dcf234647c2.

V0.7: restores the exact v0.5 motion barrier acceptance path before testing the v0.6 full-list alternative. Removes verbose per-submission diagnostic collection and limits rejection logs. No HLSL changes. This is a regression recovery build, not a proven cold-start fix: if neither local transition is observed it still skips capture safely. V0.5 rollback 1678f88910ac644efa6c703f2bc43dcf234647c2. Build and runtime pending.

## v0.10 experimental: capture at TAA dispatch
Separate branch based on v0.7. Preferred legacy copy is unchanged. Fallback snapshots the native motion SRV immediately before the native TAA dispatch using the game's already-bound descriptor heap and an add-on-owned root UAV buffer. Converts four half-float channels into a row-pitched byte buffer, copies into the existing staging texture and restores the temporary buffer state. Native compute root signature, PSO, descriptor tables, CBVs and constants must be tracked and restorable; unknown layouts fall back. No descriptor heap changes or motion-source barriers. Original game motion resource retained until frame retirement. Existing Remake and wheel shaders unchanged. Assumes valid native TAA SRV binding and standard game synchronization. Extra hooks and dispatch/copy overhead are experimental; compile and runtime unverified. Main remains v0.7. Log: TAA capture rejected, Motion snapshot recorded at TAA, motion=TAA-shader-capture or motion=staged-copy.

## v0.11 anti-trailing experiment
Based on cold-start verified v0.10 (392f4e9). Only pack.hlsl sampling changed: soft shutter weighting, symmetric depth and velocity edge rejection, boundary-aware point/linear blending and stronger low-coverage center fallback, driven by existing rejection slider. At rejection 0 the original sampling is preserved except rounding. Wheel pose and capture hooks unchanged. Suggested comparison: identical track/camera, 200% intensity, 65% length, 48 or 64 samples, 50% then 75% rejection. Extra color fetch may cost GPU time. Compile and gameplay unverified. Golden branch untouched.
