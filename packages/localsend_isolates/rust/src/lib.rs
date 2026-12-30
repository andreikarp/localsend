pub mod api;
mod frb_generated;
mod util;

/// Compiler version baked into the Rust library at build time.
#[unsafe(no_mangle)]
pub extern "C" fn localsend_rustc_version() -> *const std::ffi::c_char {
    concat!(env!("LOCALSEND_RUSTC_VERSION"), "\0")
        .as_ptr()
        .cast()
}
