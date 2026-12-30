param(
    [Parameter(Mandatory)] [string]$NativeDir,
    [Parameter(Mandatory)] [string]$Jna,
    [Parameter(Mandatory)] [string]$Json,
    [Parameter(Mandatory)] [string]$Kotlin
)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path "$PSScriptRoot/.."
$compiled = "$root/android/app/build/tmp/kotlin-classes/release"
$out = "$root/android/app/build/bridge-check"
New-Item -ItemType Directory -Force -Path $out | Out-Null
$cp = "$compiled;$out;$Kotlin;$Jna;$Json"
javac -encoding UTF-8 -cp $cp -d $out "$root/tests/integration/BridgeCheck.java"
if ($LASTEXITCODE) {throw 'Kompilasi pemeriksaan UniFFI gagal'}
java -Xmx192m "-Djna.library.path=$NativeDir" -cp $cp com.jufastore.mobile.BridgeCheck
if ($LASTEXITCODE) {throw 'Uji integrasi UniFFI gagal'}
