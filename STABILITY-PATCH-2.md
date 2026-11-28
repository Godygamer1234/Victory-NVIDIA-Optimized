# Experimental warm-cache patch 2
Includes patch 1. Shader translator sources, serialization format and cache fingerprint inputs are unchanged from patch 1. No cache deletion required.
- Serialize same-name pipeline loads, misses, creation and storage using existing striped locks. Unrelated names on the same stripe can wait; static-sampler bypass remains unchanged.
- Serialize entire save operation, including publication; background callers skip an active save and forced saves wait.
- Restore dirty flags after save errors so publication and metadata can be retried.
- Delay mapped pipeline library trimming to five minutes when both known physical RAM and known residency headroom permit (at least 8 GiB); original pressure-adaptive behavior otherwise.
- Build-Windows.cmd builds the native Windows release and copies victory.exe to the source root. Requires rustup and MSVC C++ build tools/Windows SDK. Optional manually triggered GitHub Actions workflow builds the same binary.
No Rust compiler or Windows SDK in this environment: source changes are not compiled or gameplay tested. Existing static-sampler correctness workaround is retained. No measured speedup or confirmed leak fix. Test with the same cache directory and compare warm runs, RAM, pipeline made/loaded counts and frame times. Do not run multiple instances against the same cache concurrently.
