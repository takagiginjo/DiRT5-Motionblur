# DiRT 5 Enhanced

## Introduction

PC camera and per-object motion blur alongside an optional independent DLSS/DLAA companion.

| Supported game | Graphics enhancements |
| --- | --- |
| [DiRT 5](https://github.com/takagiginjo/DiRT5-Motionblur/tree/experiment/adaptive-vmb2-dirt5) | Adaptive VMB, wheel and vehicle-boundary protection, native CAS bypass, lens experiments and optional DLSS/DLAA. |

Features vary by branch and build; successful compilation does not imply in-game validation. Experimental effects may need adjustment or fallback to native rendering.

## How to install

1. Back up your existing mod files and configuration. Close the game.
2. Download the package for your exact game and branch from [Releases](../../releases) or a successful [Actions build](../../actions). Extract the archive; do not install probe/debug artifacts.
3. Install [ReShade 6.8 with full add-on support](https://github.com/crosire/reshade/releases/tag/v6.8.0), where the selected package requires it. Only use add-ons where permitted (offline/single-player recommended).
4. Follow the game's package instructions for the exact directory. Remove previous versions of the same addon; preserve any required companion folders and DLLs. Only install the game-specific binary.
5. Launch and open the ReShade overlay (Home by default). Verify that the mod's panel appears before enabling effects.

An RTX GPU and a compatible separately obtained NVIDIA runtime are required for DLSS/DLAA, where offered; they are not requirements for standalone effects unless the selected build specifically says so.

Use the matching `Dirt5MotionBlur.addon64` beside the executable; remove `Dirt5DLSS.addon64`. For optional temporal reconstruction, install the matching `Dirt5DLSSCompanion.addon64` and separately supplied NVIDIA runtime. Standalone blur works with stock TAA. See historical notes for exact companion requirements.

## Menus and sliders

Motion blur: shutter, intensity, blur length, depth rejection and sample quality depending on build. Companion: DLAA at equal render/output dimensions, DLSS at supported reduced internal resolutions, model preset and sharpening. Start with neutral lens settings and the lower sample preset where offered.

## Acknowledgements

Special thanks to **RokkuDayo** for the original DiRT 5 DLSS/motion blur project, and to RenoDX, MinHook, NVIDIA DLSS SDK and Driveclub Recomp contributors.

Thanks to [crosire and the ReShade contributors](https://github.com/crosire/reshade) and the maintainers of the underlying SDKs. Custom rendering and testing by the Enhanced project, with AI-assisted development. All upstream credits and license notices remain applicable. Unofficial community mods.

---

## Previous build notes

# DiRT 5 — Vector Motion Blur + DLSS

Modern camera and per-object motion blur, with optional NVIDIA DLSS Super Resolution and DLAA. Two independent ReShade add-ons, one compatible build.

## Features

- **Vector Motion Blur:** centered velocity-based shutter, adjustable intensity, length, 32 fixed samples, and depth/motion rejection. Uses native motion vectors, depth and camera data; includes guarded wheel handling and experimental thin-geometry recovery.
- **Standalone blur:** works with stock TAA, without NVIDIA NGX or an RTX GPU.
- **Optional DLSS/DLAA companion:** native render resolution selects DLAA; supported lower render resolutions select DLSS. Live model preset selection (Default, J, K, L, M, F) and sharpening. Preset availability depends on the NVIDIA runtime.
- **Native CAS bypass:** optional removal of the game's sharpening passes (restart required).

## Download and install

1. Download the latest successful [main build](https://github.com/takagiginjo/DiRT5-Motionblur/actions/workflows/dlss-companion.yml).
2. Install [ReShade 6.8.0 with full add-on support](https://github.com/crosire/reshade/releases/tag/v6.8.0) for DirectX 10/11/12.
3. Remove the legacy `Dirt5DLSS.addon64`. Copy `Dirt5MotionBlur.addon64` beside the game executable (`DIRT5.exe` or `game_release.exe`).
4. For DLSS/DLAA only, also copy `Dirt5DLSSCompanion.addon64` from the same artifact and [NVIDIA's nvngx_dlss.dll (310.9.16)](https://github.com/NVIDIA/DLSS/blob/v310.9.16/lib/Windows_x86_64/rel/nvngx_dlss.dll) beside the executable. An RTX GPU is required for DLSS/DLAA, not standalone blur.
5. Open ReShade (Home) and configure the motion blur and DLSS companion panels.

## Settings

| Setting | Suggested starting point |
|---|---|
| Shutter | 1/150 s (long) or 1/300 s (short) |
| Intensity | 150% |
| Maximum blur length (multiplier) | 65–100% |
| Samples | 32 (fixed) |
| Depth rejection | 50–75% |
| Native sharpening | Off (restart) |

For DLAA, set Render, History and Final to the same resolution. For DLSS, lower Render while keeping History and Final at the target resolution (e.g. 1280×720 to 1920×1080). Disable dynamic resolution for initial testing. Unsupported layouts fall back to stock TAA. Keep the blur core installed even when using only the companion.

## What changed

The original implementation inspired this project. The earlier integrated blur/DLSS path could require a graphics setting or VRS toggle before blur activated. The new core captures the native motion SRV at TAA dispatch when a verified copy is unavailable, eliminating that workaround in maintainer testing. The optional companion runs reconstruction before blur without replacing the native TAA dispatch; the core restores clean native history after composition. This avoids feeding blurred frames back into the game's TAA. We also fixed a resource retirement/resize issue in our own companion that prevented blur and DLSS from resuming at reduced render resolution.

## Status

Core v0.14 + companion v0.2 is the tested CAS baseline; current core v0.15 adds thin-geometry rejection refinements. Maintainer reports high stability; the main packaging build must still pass CI. Some particles, crowds or thin surfaces may lack usable velocity; very strong blur can expose artifacts. Check ReShade.log for capture, reconstruction and fallback messages.

## Credits

Thank you to **RokkuDayo** for the original DiRT 5 DLSS/motion blur implementation and inspiration. Thanks also to the RenoDX, ReShade, MinHook, NVIDIA DLSS SDK and Driveclub Recomp contributors. Vector Motion Blur is our evolving cross-game sampling implementation, adapted from our earlier FF7 motion blur work; it is not a claim of ownership over third-party code. See [third-party notices](licenses/).

Built with AI-assisted development (ChatGPT/Codex). Unofficial community modification; not affiliated with the game developer or NVIDIA.

## Build

Use [GitHub Actions](https://github.com/takagiginjo/DiRT5-Motionblur/actions/workflows/dlss-companion.yml). The workflow builds both x64 add-ons with pinned dependencies. Legacy implementations are preserved in Git history and the archive branch.

## v0.16 experimental grass recovery
Thin-geometry eligibility now uses verified wheel spin confidence instead of excluding all instance-tagged pixels. Recovery fades out by confidence 0.25. Slightly lower thin foreground depth/direction thresholds and increase coherent farther-tap relaxation from 65% to 72%. Wheel cross-instance surface rejection reduced by 10% of confidence (full confidence retains 10% surface weight before existing depth/motion rejection). Wheel angular exposure 35%, wheel cap 0.8% height, global depth/motion rejection, 32 samples, DLSS companion and native sharpening bypass otherwise unchanged. Hypothesis: some sharp grass is excluded by the broad instance-tag gate. Not confirmed; test for grass/fence improvement and wheel halos/trailing. Build and runtime unverified. Rollback branch known-good/v0.15-before-grass-recovery.

## v0.17 experimental independent wheel protection
Split filtering by validated rotational confidence, not generic instance tags. Scenery uses 35% of the existing rejection slider, a soft 20% minimum boundary weight before rejection blending, mostly bilinear color sampling, stronger thin-geometry relaxation, and lower coverage fallback threshold. A separate foreground guard retains some protection against nearer occluders. High-confidence spinning wheels keep same-instance protection and at least 75% depth/motion rejection independently of the slider, with stronger boundary point sampling. Wheel angle exposure 35%, cap 0.8% of output height, 32 samples, source vectors, DLSS companion and sharpening bypass unchanged. This is not an explicit grass/crowd material classifier; all non-wheel geometry gets the softer filter. Zero or missing motion vectors still cannot create blur; a separate diagnostic would be needed if grass remains sharp. Some non-wheel silhouette bleeding or trailing may return. Build and runtime unverified. Rollback: known-good/v0.16-before-wheel-split (source snapshot, not independently certified stable).

## v0.18 experimental vehicle protection
Extend the strong rejection path to moving rigid instance surfaces with matching pose-derived displacement and bounded local position. Body confidence is separate from wheel spin confidence; only the existing wheel path uses rotational exposure and the short wheel length cap. High-confidence body pixels use at least 75% motion/depth rejection, 85% cross-instance rejection, stronger boundary point sampling, and reduced thin-geometry relaxation. Nonqualifying scenery keeps v0.17 soft rejection. This is a heuristic, not a verified vehicle material/mesh mask: stationary cars, untagged parts, slow vehicles and incorrect instance transforms may escape it; other moving rigid props may qualify. Does not repair trails already baked into source TAA/DLSS history. Wheel settings, 32 samples, DLSS companion and sharpening bypass unchanged. Compile and runtime unverified. Rollback branch known-good/v0.17-before-body-protection.

## v0.19 experimental bidirectional vehicle boundaries
Reuse v0.18 rigid body and wheel confidence at mismatched shutter taps. Reject car-to-world and world-to-car samples up to 98% (wheel protection can remain 100%); retain same-instance sampling. A one-render-pixel center neighborhood provides soft boundary support, and a four-corner render-space footprint check switches towards point color sampling near classified vehicle boundaries. General scenery rejection, thin geometry relaxation, shutter length and wheel rotational exposure/cap remain v0.18. No new resource or dispatch; extra tag/pose reads may increase GPU cost. This is still a heuristic, not a verified car mask, and render-space footprint checking is approximate under upscaling. Cannot remove trails already present in source history or unclassified car parts. Compile/runtime unverified. Rollback branch known-good/v0.18-before-bidirectional.

## v0.20 experimental vehicle light protection
Preserve v0.19 shutter, geometry rejection, wheel spin exposure, and scene filtering. Add exposure-relative HDR peak/color contrast weighting only around heuristic vehicle surfaces and boundaries. Detect local bright center highlights and bright incoming taps, including same-instance transitions, and attenuate conflicting taps by up to 92% with more point sampling. Intended for headlight/taillight bleeding, not a verified emissive material mask; bright paint or reflective vehicle details may qualify, and scenery immediately adjacent to the vehicle may be affected. Cannot remove trails already present in source TAA/DLSS history or glow generated downstream. No new UI setting or resource/dispatch. Extra local color reads may increase GPU cost. Compile and runtime unverified. Rollback: known-good/v0.19-before-light-protection.

## v0.21 experimental glass and light guard
Local depth-compatible vehicle-neighbor recovery for uncertain tags, reduced shutter displacement for those pixels, stronger lamp rejection with coverage fallback, and reconstructed-color footprint checks. Wheel and global scenery settings unchanged. No explicit glass/material mask; source TAA/DLSS artifacts may remain. Compare with shutter speed zero and native AA/DLAA if needed. Rollback: known-good/v0.20-before-glass-guard. Compile/runtime unverified.
