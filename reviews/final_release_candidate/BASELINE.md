# The Last Shift · First complete playable baseline

The creator completed the original Windows standalone game and approved **1.0.0-rc1** as the starting point for further creative review. No itemized creator checks or external opinions are recorded. See [creative feedback](../../docs/CREATIVE_REVIEW.md) and the [release report](../../docs/RELEASE_CANDIDATE.md).

## Preserved release

The original folder is `builds/windows/release_candidate/`. Keep all 14 files together. It totals 198,037,009 bytes. The executable is unsigned, Windows x86-64, Godot 4.8.stable.official.6b1d9928d, Mobile / Direct3D 12. No re-export was performed. The local tag `v1.0.0-rc1` identifies the preservation commit. Run `git rev-parse "v1.0.0-rc1^{commit}"` to resolve the full hash locally. The parent is the D checkpoint `deabe7a80aa94128c0140b57e55fe57d066628d5`.

| File | SHA-256 |
| --- | --- |
| The Last Shift.exe | `65dd3d346771e6f6dd548742673a061a9ab1cc884bfbac7f45e1934db64660b3` |
| The Last Shift.pck | `fc972166cc5ac6fff6bec4031f59429280b0527475120b9c29671243f3a24e8b` |
| SHA256SUMS.txt | `d712e76a7b3074c764ad9f4cb76cbf51ab22396b8c5cf4afb81310109ff82aef` |

All 13 listed files and the manifest matched the [original verification ledger](verification.txt). That ledger and the [E inventory](files.txt) describe the period before approval. They include local-only artifacts. The earlier candidate used a separate startup configuration. Promotion changed the project default. Existing local serialization of J and Tab is excluded from the checkpoint. The tag identifies source, with no claim of a byte-identical rebuild.

## Verification at preservation

- A fresh checkout of the staged runtime imported successfully. The controller parsed. F5 ran for 120 frames headless and another 120 on Intel Iris Xe via D3D12 Mobile. The engine reported no errors or warnings.
- The staged story harness passed 400 assertions covering duties, caller, blackout, evidence, keys, electricity, manifestations, capture, retry, hiding, escape, final call and credits. The menu passed 21 assertions, preference reload passed one and departure restore passed nine in separate processes.
- The C encounter suite passed 96 assertions, including 12 staged encounter types and checks for the E default and C/D fallbacks. D also started headless for 120 frames.
- Godot used an isolated application-data directory. The story and encounter tests used scripted inputs, simulated focus, headless WASAPI and fixed time steps. These are functional results. The [performance figures](../../docs/PERFORMANCE.md) come from the earlier measured runs.
- J and Tab worked with correct physical input events. Desktop automation supplied the same incorrect physical code for both. Neither key has a separate physical-keyboard confirmation from the creator.

## Selected evidence

[Original Windows menu](windows_home.jpg) · [Restored campaign](windows_restored.jpg). The full local gallery, other captures and departure video remain on disk outside the checkpoint. The original release and all media remain private. Visitor V2 generation and reference redistribution rights are unresolved.
