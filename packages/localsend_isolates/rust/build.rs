fn main() {
    let rustc = std::env::var("RUSTC").expect("Cargo must set RUSTC");
    let output = std::process::Command::new(rustc)
        .arg("--version")
        .output()
        .expect("Could not run rustc --version");
    assert!(output.status.success(), "rustc --version failed");

    let version = String::from_utf8(output.stdout).expect("rustc version must be UTF-8");
    let version = version
        .split_whitespace()
        .nth(1)
        .expect("rustc --version did not report a version");
    println!("cargo:rustc-env=LOCALSEND_RUSTC_VERSION={version}");
}
