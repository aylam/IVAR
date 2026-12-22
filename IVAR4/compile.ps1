$ErrorActionPreference='Stop'
. ./IVAR4/env.ps1
$root=$env:FLUTTER_ROOT
Set-Location IVAR4
dartaotruntime.exe "$root/bin/cache/dart-sdk/bin/snapshots/frontend_server_aot.dart.snapshot" --sdk-root "$root/bin/cache/artifacts/engine/common/flutter_patched_sdk_product/" --target=flutter --aot --tfa --target-os android "-Ddart.vm.product=true" "-Ddart.vm.profile=false" "-DFLUTTER_VERSION=3.41.9" --packages .dart_tool/package_config.json --output-dill ../build/ivar4.dill package:gymmane/main.dart *> ../build/compiler4.log
if($LASTEXITCODE){Get-Content ../build/compiler4.log -First 18;throw "Dart compilation failed"}
../build/aot/gen_snapshot.exe --deterministic --snapshot_kind=app-aot-elf --elf=../build/phone4/lib/arm64-v8a/libapp.so --strip ../build/ivar4.dill
if($LASTEXITCODE){throw "AOT failed"}
Set-Location ..


