 . ./IVAR4/env.ps1
$root=$env:FLUTTER_ROOT
Set-Location IVAR4
dartaotruntime.exe "$root/bin/cache/dart-sdk/bin/snapshots/frontend_server_aot.dart.snapshot" --sdk-root "$root/bin/cache/artifacts/engine/common/flutter_patched_sdk/" --target=flutter --packages .dart_tool/package_config.json --output-dill ../build/summary41.dill package:gymmane/summary41.dart *> ../build/testcompile41.log
if($LASTEXITCODE){Get-Content ../build/testcompile41.log -First 12;throw "compile"}
& "$root/bin/cache/artifacts/engine/windows-x64/flutter_tester.exe" --disable-vm-service --non-interactive --flutter-assets-dir=../build/phone4/assets/flutter_assets ../build/summary41.dill *> ../build/summary41.log
Get-Content ../build/summary41.log -First 13


