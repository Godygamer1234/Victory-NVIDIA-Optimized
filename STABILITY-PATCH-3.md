# V3 experimental performance audit

Based on V2; no game files or Windows executable included. The workspace has over 217,000 Rust source lines (including fixtures/tests); this is a targeted static audit of the rendering, shader, cache, pipeline scheduling and memory ownership paths, not an exhaustive review of every line or a benchmark.

## Changes
- Direct cache read: removes separate `is_file` lookup from ordinary shader hits and avoids reopening output just produced by a converter. Retains atomic publication and striped conversion locks. Existing decode/retry behavior remains. The exact V2 cache reader snapshot is retained for build fingerprint compatibility only when the V3 source matches the two audited transport substitutions. Other changes to the translator or cache reader still invalidate translations as before. No intentional changes to shader output or serialization formats.
- Pipeline library checkpoint: 120 seconds rather than 20 for libraries >=512 MiB (using last saved or mapped size). Smaller libraries retain 20 seconds. Forced saves remain unchanged. Tradeoff: a crash can lose a longer interval of newly compiled pipelines; an orderly save persists them. Not a guarantee of faster compilation itself.
- Stream known pipeline records using a 64 KiB reader and one reusable record buffer rather than reading the whole history at once. Existing truncated-tail handling retained; allocation checked.
- Reclaim shader objects owned only by the interning table when host memory pressure is detected, at most once every 10 seconds. Pipeline objects and compilation workers retain strong references. Counters decrement on actual object destruction. This can require a cache reload if an unused shader returns; no eviction of referenced shaders.
- Slow speculative compilation cap now uses actual configured worker count instead of theoretical unlimited-memory count. Requested pipelines avoid a needless slow-history lock/lookup. Already-known early keys avoid unnecessary allocation.
- Thin LTO in release profile for cross-crate optimization. Builds may take longer and need more RAM.

## Validation and remaining risks
- Exact shader-reader compatibility transform verified with a source comparison. Cache and streaming reader regression tests added but not executed. No Rust/Windows toolchain or NVIDIA D3D12 runtime available here. Archive integrity checked separately. No measured FPS or memory leak confirmation.
- The static-sampler NVIDIA pipeline library bypass is deliberately retained because the source records rendering corruption. Ordinary 500 ms and critical screen 10 s wait budgets are not shortened because the code drops draws when the budget expires; critical one-time lighting passes can be lost.
- A full cache save still holds a library store lock and can be expensive. Live shaders remain resident as long as their pipelines reference them. GPU driver memory and game allocations need runtime measurement.

## Testing
Build using Build-Windows.cmd. Keep a backup of your current exe and existing cache. Do not run two instances against the same cache. First launch can restart automatically per upstream behavior. Use the same driver, resolution, DLSS/frame-generation settings and route for V2 and V3. Compare a second warm launch and a 20-minute session. Source already emits median/p95/p99 frame times, dropped draws, CPU/GPU times and pipeline counts. Run `powershell -ExecutionPolicy Bypass -File scripts\Compare-FrameLogs.ps1 -Before old.log -After new.log` for a compact comparison (paths can be absolute). This reports per-window statistics, not reconstructed global percentiles. For 40 FPS, target p95 <=25 ms; for 60 FPS, <=16.7 ms. Compare native rendered FPS separately from generated FPS.
