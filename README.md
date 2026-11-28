# DIRT 5 — DLSS & Motion Blur

> **Status: Stable — tested in-game by the maintainer.** Use the tested build; development snapshots and experimental revisions may require separate validation.

## Downloads

- [Releases](https://github.com/takagiginjo/DiRT5-Motionblur/releases) — published packages, when available.
- [Successful GitHub Actions build](https://github.com/takagiginjo/DiRT5-Motionblur/actions/runs/46009023168) — artifact `Dirt5DLSS-Intensity`. Sign in to GitHub to download the ZIP, then extract it before installation. Workflow success confirms compilation, not independent gameplay validation of that exact binary.
- [ReShade 6.8.0](https://github.com/crosire/reshade/releases/tag/v6.8.0) — use the installer with full add-on support.


A ReShade add-on for replacing the game's TAA with NVIDIA DLSS/DLAA, based on RenoDX.

An option for enabling a port of the motion blur shader from Driveclub during gameplay is also available.

An NVIDIA GeForce RTX GPU is required.

## Install

1. Install ReShade 6.8.0 with **full add-on support** for `DIRT5.exe`. In the installer, select **DirectX 10/11/12**. [ReShade downloads](https://reshade.me/)
2. Place `DIRT5DLSS.addon64` beside `DIRT5.exe`. Download it from Releases when published, or from the successful Actions build linked above.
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

## Troubleshooting

Install only one version of this add-on at a time. If the effect does not appear, confirm ReShade was installed with full add-on support and check `ReShade.log`. Include the game version, GPU, add-on build and relevant logs when reporting issues.

## Experimental FF7 Remake sampling comparison (v1.15)
Enable Gameplay motion blur (DriveClub or Short), then toggle **FF7 Remake style sampling (live)** to compare renderers without restarting. Default off preserves the existing DriveClub renderer. The new path adapts the [archived Remake shader](https://github.com/takagiginjo/Shader-References/blob/main/FF7-Remake-DX11/blur.hlsl) (blob ce2e16463111f89def9232f49b80b4b7439f67e5): centered jittered shutter, 32–64 taps, hardware bilinear color sampling and normalized depth/surface weighted accumulation. Uses stable spatial jitter, not Remake's per-frame jitter. DiRT 5's existing reprojection, soft span limit, wheel rotation and surface ID protection remain. Signed BlurLength encodes the renderer selection without changing root constants; magnitude remains the existing length multiplier. No NGX changes. Automatic DLAA/DLSS required as before. The VRS workaround and missing-motion limitations remain. Build and runtime unverified; preserve the existing tested binary.
