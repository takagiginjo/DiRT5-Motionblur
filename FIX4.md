# Fix 4 — activation and thin geometry experiment
Based on runtime-tested Native Sharpening Fix 3. No native composite shader files, preset settings, build scripts, sample budget or wheel algorithm changed.

Activation: accept the latest whole-resource completed transition to NON_PIXEL_SHADER_RESOURCE for motion in the current command list. Reject newer incompatible transitions, pending splits, aliases, wildcard aliasing; do not infer states across command lists. Preserve original batch path when native trace is incomplete. If no motion transition is recorded in the current list, the mod still falls back rather than issuing an unsafe copy. New log message: Motion state recovered from command-list history. This is a candidate fix, not confirmation of the cause across command lists.

Blur: unlabelled non-wheel pixels get additional inverse-view-depth separation in sample weights and a conservative normalization floor for sparse accepted taps. This may reduce cross-layer contamination on fences, grass and cockpit mesh, but does not reconstruct missing transparency layers or velocities. Test both native and reduced resolution at the same blur intensity and length; compare Fix 3. Tagged moving objects and wheels keep original weights. Sharpening stays disabled by default.

Compile via existing Build workflow. Test cold start at 100% with no graphics settings changes. Send ReShade.log and report DLAA status, especially if motion transition (list history) persists. Windows compilation and runtime not tested here.
