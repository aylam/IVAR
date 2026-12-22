 . ./IVAR4/env.ps1
$root=$env:FLUTTER_ROOT
Set-Location IVAR4
dartaotruntime.exe "$root/bin/cache/dart-sdk/bin/snapshots/frontend_server_aot.dart.snapshot" --sdk-root "$root/bin/cache/artifacts/engine/common/flutter_patched_sdk/" --target=flutter --packages .dart_tool/package_config.json --output-dill ../build/home43.dill package:gymmane/home43.dart *> ../build/testcompile43.log
if($LASTEXITCODE){Get-Content ../build/testcompile43.log -First 12;throw "compile"}
& "$root/bin/cache/artifacts/engine/windows-x64/flutter_tester.exe" --disable-vm-service --non-interactive --flutter-assets-dir=../build/phone4/assets/flutter_assets ../build/home43.dill *> ../build/home43.log
Get-Content ../build/home43.log -First 13



