# DIRT 5 DLSS

A ReShade add-on for replacing the game's TAA with NVIDIA DLSS/DLAA, based on RenoDX.

An option for enabling a port of the motion blur shader from Driveclub during gameplay is also available.

An NVIDIA GeForce RTX GPU is required.

## Install

1. Install ReShade 6.8.0 with **full add-on support** for `DIRT5.exe`. In the installer, select **DirectX 10/11/12**. [ReShade downloads](https://reshade.me/)
2. Place `DIRT5DLSS.addon64` beside `DIRT5.exe`. You can find it in the Releases page.
3. **Download NVIDIA’s `nvngx_dlss.dll` separately and manually copy it into the DIRT 5 game folder beside `DIRT5.exe` and `Dirt5DLSS.addon64`.** The tested version is **310.9.16**, from `lib/Windows_x86_64/rel/` in NVIDIA’s SDK. Use **Download raw file** on the linked page to get the Windows x64 release DLL. [NVIDIA DLSS runtime 310.9.16](https://github.com/NVIDIA/DLSS/blob/v310.9.16/lib/Windows_x86_64/rel/nvngx_dlss.dll)
4. Launch the game, press **Home** to open ReShade, and select **DIRT 5 DLSS** to confirm it is fully functional. Depending on your ReShade layout, it may first appear as a floating panel that you can dock to the tab bar. ReShade saves your choices automatically.

## Configuration

- **NVIDIA model preset** offers NVIDIA default and presets J, K, L, M, and legacy F. Preset F is deprecated by NVIDIA; actual model selection depends on the loaded DLSS runtime. Changing the preset applies in-game and resets temporal history.
- **Sharpening** applies live. The range is 0–100%, and 0% disables it.
- **Trace jitter** enables diagnostic logging in stock TAA and unfiltered modes after a restart. The automatic mode always verifies jitter.

| In-game resolution settings | Automatic behavior |
| --- | --- |
| Render and History match | DLAA at the selected resolution |
| Render is smaller than History | DLSS Super Resolution for supported ratios |
| Render is larger than History | DLAA at Render Resolution, then downsampling into the history buffer |
| Final differs from History | DIRT 5 handles final scaling and UI composition |

For a first run on a 1080p monitor, set **Render, History, and Final** to **1920 × 1080** and turn off **Dynamic Resolution**. To try upscaling, set **Render** to **1920 × 1080** and **History** and **Final** to **2560 × 1440** if the game offers those options

Check `ReShade.log` beside the game executable. The `NGX DLAA initialized` or `NGX DLSS initialized` line reports the sizes and preset hint. Recurring `DLAA submitted` or `DLSS submitted` lines confirm that the feature is running. Unsupported ratios and unrecognized frame layouts fall back to stock TAA. If NGX fails to initialize, check the NVIDIA DLL filename and location from step 3.

## Gameplay motion blur

In the **DIRT 5 DLSS** tab, choose **DriveClub (1/150 s)** or **Short (1/300 s)** under **Gameplay motion blur**. The setting applies live in automatic DLAA / DLSS mode and defaults to **Off**. The motion-vector debug view takes priority when enabled.

This implementation is based on the one found in the [Driveclub Recomp](https://github.com/OverkillLabs3/driveclub-recomp/pull/216/files).

## Inspect motion vectors

In the **DIRT 5 DLSS** tab, enable **Show DLSS motion vectors** while automatic DLAA / DLSS is active. The view shows the current-to-previous displacement supplied to NGX in render pixels. Gray means zero. Brighter red and green mean right and down, respectively, while darker red and green mean left and up. Blue increases with magnitude. Reduce **Motion range** to see small movements or increase it when the colors saturate. The view passes through the game's compositor and turns off on restart.

## Build from source

Use an x64 Visual Studio Developer PowerShell with MSVC and DXC. The build uses ReShade `v6.8.0` with its Dear ImGui submodule initialized, RenoDX revision `43d58747ef7318392cf9385c95bb0ddfba0df09a`, NVIDIA DLSS SDK `v310.9.16`, and MinHook `v1.3.4`.

```powershell
.\build.ps1 -RenoDX C:\src\renodx -ReShade C:\src\reshade -NGX C:\src\DLSS -MinHook C:\src\minhook
```

The script writes `Dirt5DLSS.addon64` to the source folder. Install it using the steps above, including the separate NVIDIA DLL.

Third-party notices are in [licenses/](licenses/).

# AI Usage Disclosure
Codex was used in this project to create the addon.

## Intensity modification

The live Motion blur intensity slider (0–400%, default 100%) multiplies the selected shutter exposure. Off remains off. The original one-frame clamp remains in place. The new Motion blur length slider (25–400%, default 100%) scales the shader soft rolloff for scenery and moving surfaces together. Longer spans use additional taps (up to 33) to reduce undersampling; default tap counts remain unchanged. Length is saved as MotionBlurLength. Higher settings may increase GPU cost or expose artifacts. The value is saved as MotionBlurIntensity in the existing DIRT5_DLAA settings section. This is an unofficial source modification, not a tested binary.

## HQ experimental revision
Increases adaptive sampling to 9-65 taps, with roughly 1.5 reference pixel spacing before the cap. Mixed upscaled scenery and stock unlabelled geometry footprints now permit up to 50% mismatched coverage with a proportional weight. Tagged moving instances retain strict rejection. This may reduce sharp thin geometry and stepping, but may introduce edge bleeding. Missing or incorrect motion vectors are not fixed. Test DLAA and DLSS separately. Windows compilation and runtime are unverified.


## Experimental hybrid coverage patch
Based on the HQ + Preset F build. The pack shader adds a depth-consistent 3x3 static-neighbour check and camera-only reprojection for unlabelled pixels with invalid or very short projected motion. It also conservatively renormalizes accepted samples on unlabelled scenery. Tagged moving objects and wheel paths retain their previous treatment. This does not change NGX inputs, shader bindings, root signatures, or C++ code. It cannot recover geometry composited after the captured scene or pixels with unusable depth. Existing VRS toggle workaround remains unchanged. Experimental: Windows/DXC compilation and in-game validation are required.

## Experimental crowd coverage
Based on the Hybrid build. Tagged non-wheel dynamic pixels with native motion closely matching camera-only reprojection receive a smoothly increased soft rolloff and modest accepted-tap renormalization. Same-ID/depth rejection and wheel handling are unchanged. This is a heuristic, not semantic crowd identification; some vehicles can also qualify. Windows build and runtime are untested. Keep the Hybrid binary for rollback.

## v1.15 experimental independent blur

This build retains the upstream NGX feature selection, original preparation and motion-ID shader, with the previous hybrid/crowd pack shader and a 32-tap cap. Exposure remains Off / DriveClub / Short; intensity is Default 100%, High 250%, Ultra 400%; length remains 25–400%. Old intensity values are rounded to the nearest preset.

Stock TAA mode now registers the same capture hooks as automatic mode. A separate set of fenced graphics slots can copy the active stock TAA history rectangle and run blur without NGX initialization or evaluation. This is an experimental fallback for matching render/history extents only, and still requires verified jitter, motion/depth, resource states and a matching composite submission. It writes the processed result back into the game's history texture (like upstream DLSS); temporal feedback/ghosting must be tested. It does not yet isolate the history texture from subsequent TAA frames. Native sharpening bypass is not included in this archive. Custom sharpening remains available for DLSS; stock-TAA fallback applies zero custom sharpening. The diagnostic unfiltered mode does not run independent blur.

One conservative staging change accepts a verified full motion render-target-to-read barrier in addition to the original split-barrier END_ONLY form. No claim that this fixes all VRS/startup cases. The previously captured failed startup log had staged=0, so fallback cannot help if capture itself fails. No Windows compilation or in-game validation has been performed for this build.

Test: use equal Render/History/Final, disable dynamic resolution, select stock TAA and restart. Choose DriveClub/High/100% length, check for `Stock TAA + independent motion blur submitted`. Then try automatic mode over repeated cold launches without VRS changes. Send ReShade.log if either path fails. Keep the old addon for rollback; use only one version at a time.


## v1.15b: native sharpening restored

The native sharpening checkbox defaults off (bypass), is restart-only, and is independent of NGX and frame capture. Four known composite PS variants are substituted by exact size and CRC. The recognized SDR composite is tracked in original or replaced form. Custom sharpening remains independent.

Build in the existing takagiginjo/DiRT5-Motionblur repository: the included Build.yml checks out the exact fix-8 commit adf8e9647e949a93a710251ef225f610f97ab0a8 for the four original CSO/modified LL pairs and tools/assemble-native.cpp. Those assets are fetched at build time rather than included in this archive. For a local build from the existing repository, restore them with `git restore --source=adf8e9647e949a93a710251ef225f610f97ab0a8 -- shaders/native tools/assemble-native.cpp` (fetch fix-8 first if necessary). Replace the existing Build.yml rather than keeping a duplicate workflow.

Windows compilation and runtime have not been tested for this merged revision. The existing v1.15 TAA fallback limitations still apply.
