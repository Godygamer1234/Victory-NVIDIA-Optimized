# Experimental stability patch 1

Source-only changes against 2026.11.28.03. Not compiled or runtime-tested in this environment.

- Shader disk cache: fixed-size striped mutex table and second cache lookup prevent duplicate same-key conversions within one process. Existing disk keys and format unchanged. Separate processes can still duplicate work.
- Runtime pipeline workers: on hosts detected as <=32 GiB RAM, default regular workers capped at two and dedicated screen workers at one; explicit regular worker override remains. May slow cold compilation, but reduces concurrent compiler allocations.
- Preload command defaults to two jobs; explicit --jobs or VICTORY_PRELOAD_JOBS still overrides. This trades peak memory for potentially longer offline preload.
- Submission upload pool: retain at most 128 MiB of idle host upload buffers on <=32 GiB systems rather than 768 MiB; under detected pressure release returned buffers and existing idle entries on the next return. GPU resources still in flight are untouched. This is retention reduction, not proof of a leak fix.
- Added concurrent cache regression test and updated worker-count assertions.

Build using the original README's Windows Rust/MSVC instructions. Run `cargo test -p victory-pipeline` and the relevant victory-gpu tests before gameplay. Preserve caches and saves. Use F1 PRELOAD SHADERS or --preload with identical settings for warm-cache testing. Compare process private bytes, system commit, pipeline counts and frame times over the same save/route before and after; report both logs. Unknown pipelines may still compile in game. No shaders are deliberately skipped by this patch.
