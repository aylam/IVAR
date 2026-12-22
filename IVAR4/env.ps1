$env:FLUTTER_ROOT="$pwd\build\flutter"
$env:PUB_CACHE="$pwd\build\pub"
$env:FLUTTER_SUPPRESS_ANALYTICS="true"
$env:CI="true"
$env:JAVA_HOME=(Get-ChildItem build/jdk-17* -Directory | Select-Object -First 1).FullName
$env:Path="$env:JAVA_HOME\bin;$pwd\build\android-15;$env:FLUTTER_ROOT\bin\cache\dart-sdk\bin;$env:FLUTTER_ROOT\bin;$env:Path"
