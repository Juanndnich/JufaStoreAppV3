#!/usr/bin/env bash
set -euo pipefail
apk="${1:?Expected APK}"
tag="${2:?Expected version tag}"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
test "$apk" = "jufa-store-$tag.apk"
tools="$ANDROID_HOME/build-tools/35.0.0"
"$tools/zipalign" -c -P 16 4 "$apk"
cert="$("$tools/apksigner" verify --print-certs "$apk" | awk '/^Signer #[0-9]+ certificate SHA-256 digest:/ {print $NF}')"
test "$cert" = "b5688758f2281661f8e0cea29ab025dbfb79c9f290fbad81d8caaf01fe06e3f8"
metadata="$("$tools/aapt" dump badging "$apk")"
grep -Fq "package: name='com.jufastore.app' " <<<"$metadata"
code="$(sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p" <<<"$metadata" | head -1)"
test "$code" -gt 5
grep -Fq "versionName='${tag#v}'" <<<"$metadata"
if grep -q '^application-debuggable' <<<"$metadata"; then exit 1; fi
for abi in arm64-v8a armeabi-v7a x86_64; do
  unzip -tqq "$apk" "lib/$abi/libjufa_bindings.so" "lib/$abi/libjnidispatch.so"
done
sha256sum "$apk" > "$apk.sha256"
