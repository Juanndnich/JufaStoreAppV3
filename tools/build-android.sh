#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../rust"
export ANDROID_NDK_HOME="${ANDROID_NDK_HOME:?Set ANDROID_NDK_HOME}"
bin="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin"
target_dir="${CARGO_TARGET_DIR:-$PWD/target}"
for spec in aarch64-linux-android:arm64-v8a:aarch64-linux-android armv7-linux-androideabi:armeabi-v7a:armv7a-linux-androideabi x86_64-linux-android:x86_64:x86_64-linux-android; do
  IFS=: read -r target abi prefix <<<"$spec"
  rustup target add "$target"
  var="${target//-/_}"
  export "CC_$var=$bin/${prefix}26-clang" "AR_$var=$bin/llvm-ar"
  export "CARGO_TARGET_${var^^}_LINKER=$bin/${prefix}26-clang"
  export "CARGO_TARGET_${var^^}_RUSTFLAGS=-C link-arg=-Wl,-z,max-page-size=16384"
  cargo build --locked -p jufa_bindings --target "$target" --release --lib
  dest="../android/app/src/main/jniLibs/$abi"
  mkdir -p "$dest"
  cp "$target_dir/$target/release/libjufa_bindings.so" "$dest/"
  "$bin/llvm-strip" "$dest/libjufa_bindings.so"
done
cargo run --locked --bin generate -p jufa_bindings --features cli -- generate --library "$target_dir/aarch64-linux-android/release/libjufa_bindings.so" --no-format --language kotlin --out-dir ../android/app/generated
test -s ../android/app/generated/uniffi/jufa_bindings/jufa_bindings.kt
