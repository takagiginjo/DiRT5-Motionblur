# Fix 6 — queue-state / surface-ID experiment

Built from Fix 5. Native sharpening patches, crowd and wheel blur algorithms, sample budget and preset configuration unchanged. The remaining visual issue is not yet corrected: this version adds a diagnostic view to identify whether bad surfaces lack IDs or velocities.

## Activation
All observed direct command-list submissions now contribute explicit native transition records, including lists without a TAA or composite pass. For the selected direct queue, retain the latest explicit, whole-resource completed shader-readable state of live RGBA16F textures, keyed by resource generation and queue identity. Invalidate on incomplete batches/traces, alias barriers, pending splits, resource destruction, other observed queues and unknown submissions. Exclude simultaneous-access textures and resources with observed transitions on non-direct queues from the new history path. Deferred copies can accept exact NON_PIXEL_SHADER_RESOURCE or combined PIXEL/NON_PIXEL_SHADER_RESOURCE, restoring the actual recorded state after copying. Existing working immediate copy path stays intact. Still requires consecutive TAA/composite submissions, preserved motion, and first-list composite. No inference from implicit promotion or COMMON. This is a bounded same-direct-queue tracker, not a full multi-queue fence/ownership tracker; unobserved cross-queue access and enhanced barriers are not comprehensively handled. If the evidence is insufficient, fall back. Windows build and runtime not verified.

## Diagnostics
* Overlay: custom blur submitted / OFF or bypassed (CPU submission indication, not GPU completion).
* Show surface IDs: dark gray = zero ID, amber = 1 (unlabelled), varying colors = abs(ID) >= 2, purple = other ID, magenta = non-finite. Colors are approximate after the game's display transform and can collide. Existing motion-vector view remains available. Both views require successful reconstruction submission; they cannot show data while the mod is falling back. Disable both to restore normal rendering.
* Failure now distinguishes submission gap, TAA changed motion, incomplete composite trace, composite alias, incompatible entry transition and no verified queue state. Fallback logs recur every 600 failures.

## Shader inventory
Scanned entry-point definitions in the existing CAS disassembly archive: ps_739041E8_6255.asm contains RenderParticlesMotionVectorsPS_EntryPoint; two compute entries are VelocityAlignedEvolveCS and ConstantVelocityEvolveCS (particle evolution). The currently patched MotionVectors_PS CRC 9FA3C08F is not present by that filename in this archive. These names alone do not prove a fence/crowd velocity writer; no additional native shader replacements made. Existing crowd heuristics retained for controlled comparison.

## Test
Cold launch at 100% without settings changes. Look for Motion state recovered from executed queue history. If it fails, send log with exact new failure reason. Then perform the usual settings workaround if needed and take two screenshots of the same fence/crowd scene: Show surface IDs and Show DLSS motion vectors (range 16 px, adjust if saturated). Disable both after testing. Compare blur at identical settings against Fix 5. No new shader dump required initially.
