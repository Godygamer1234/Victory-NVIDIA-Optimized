//! Fingerprints the shader translator, so that cached translations
//! (`src/shader_cache.rs`) last until the translator itself changes and not
//! only until the next build of anything.

use std::path::{Path, PathBuf};

fn files(dir: &Path, out: &mut Vec<PathBuf>) {
    for entry in std::fs::read_dir(dir).into_iter().flatten().flatten() {
        let path = entry.path();
        if path.is_dir() {
            files(&path, out);
        } else {
            out.push(path);
        }
    }
}

fn main() {
    let here = PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").unwrap_or_default());
    let crates = here.join("..");
    let root = crates.join("..");
    // The translator, what it is built from, and the form entries are kept in.
    let mut all = vec![
        crates.join("victory-shader/Cargo.toml"),
        here.join("src/shader_cache.rs"),
        root.join("Cargo.lock"),
        root.join("rust-toolchain.toml"),
    ];
    let source = crates.join("victory-shader/src");
    println!("cargo:rerun-if-changed={}", source.display());
    files(&source, &mut all);
    all.sort();
    let mut hash = blake3::Hasher::new();
    for path in &all {
        println!("cargo:rerun-if-changed={}", path.display());
        // Names and line endings as they are in every checkout.
        let name = path.file_name().unwrap_or_default().to_string_lossy().into_owned();
        let mut bytes: Vec<u8> = std::fs::read(path).unwrap_or_default().into_iter().filter(|&b| b != 13).collect();
        // V3 changes only the transport of identical encoded cache bytes. Keep
        // V2's fingerprint only for the exact audited V3 source; any other
        // change to this file resumes normal source-based invalidation.
        if path == &here.join("src/shader_cache.rs") {
            let baseline_path = here.join("cache-compat/shader_cache-v2.rs");
            println!("cargo:rerun-if-changed={}", baseline_path.display());
            if let Ok(baseline) = std::fs::read_to_string(baseline_path) {
                let baseline = baseline.replace('\r', "");
                let equivalent = baseline.replace(
                    "let path = cache\n            .get_or_convert(&converter, &input)",
                    "let (path, bytes) = cache\n            .read_or_convert(&converter, &input)",
                ).replace("std::fs::read(&path).ok().and_then(|b| decode(&b))", "decode(&bytes)");
                if bytes == equivalent.as_bytes() {
                    bytes = baseline.into_bytes();
                }
            }
        }
        hash.update(name.as_bytes());
        hash.update(&(bytes.len() as u64).to_le_bytes());
        hash.update(&bytes);
    }
    println!("cargo:rerun-if-changed=build.rs");
    println!("cargo:rustc-env=VICTORY_TRANSLATOR={}", hash.finalize().to_hex());
}
