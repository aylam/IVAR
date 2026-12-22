$ErrorActionPreference='Stop'
. ./IVAR4/env.ps1
function VerifyStep {if($LASTEXITCODE){throw "Build failed $LASTEXITCODE"}}
$base='build/phone4'
$path="$base/AndroidManifest.xml"
$s=Get-Content $path -Raw
if(!$s.Contains('fit.ivar.tracker.Legacy')){
$s=$s.Replace('package="com.gymmane.app"','package="fit.ivar.tracker"').Replace('android:authorities="com.gymmane.app.','android:authorities="fit.ivar.tracker.').Replace('com.gymmane.app.DYNAMIC_RECEIVER','fit.ivar.tracker.DYNAMIC_RECEIVER').Replace('android:label="GymMane"','android:label="IVAR"')
$s=$s -replace '(<application [^>]+>)','$1<activity android:name="fit.ivar.tracker.Legacy" android:exported="false" android:theme="@android:style/Theme.Material.NoActionBar" />'
$s=$s -replace '(<activity-alias [^>]*android:name="com.gymmane.app.Icon[^>]*android:targetActivity=")com.gymmane.app.MainActivity','$1fit.ivar.tracker.Legacy'
$s | Set-Content $path
(Get-Content "$base/res/xml/shortcuts.xml" -Raw).Replace('android:targetPackage="com.gymmane.app"','android:targetPackage="fit.ivar.tracker"')|Set-Content "$base/res/xml/shortcuts.xml"
(Get-Content "$base/apktool.yml" -Raw).Replace('versionCode: 202','versionCode: 12').Replace('versionName: 2.9.0','versionName: 4.0').Replace('minSdkVersion: 24','minSdkVersion: 26')|Set-Content "$base/apktool.yml"
}
. ./IVAR4/manifest41.ps1
(Get-Content "$base/apktool.yml" -Raw).Replace('versionCode: 13','versionCode: 14').Replace('versionName: 4.1','versionName: 4.2').Replace('versionCode: 14','versionCode: 15').Replace('versionName: 4.2','versionName: 4.3').Replace('versionCode: 15','versionCode: 17').Replace('versionName: 4.3','versionName: 4.4').Replace('versionCode: 17','versionCode: 18').Replace('versionName: 4.4','versionName: 4.5').Replace('versionCode: 18','versionCode: 19').Replace('versionName: 4.5','versionName: 4.6').Replace('versionCode: 19','versionCode: 20').Replace('versionName: 4.6','versionName: 4.7')|Set-Content "$base/apktool.yml"
Copy-Item build/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf "$base/assets/flutter_assets/fonts/MaterialIcons-Regular.otf"
'<!doctype html><title>IVAR</title>' | Set-Content "$base/assets/index.html"
$media='build/ivarmedia/assets/flutter_assets/ivar'
New-Item -ItemType Directory -Force $media,build/legacyclasses,build/legacydex | Out-Null
if((Get-ChildItem "$media/*.mp4").Count -ne 113){
Copy-Item mobile/assets/clips/*.mp4,mobile/assets/thumbs/*.jpg $media
}
javac.exe -source 8 -target 8 -classpath build/android-35/android.jar -d build/legacyclasses IVAR4/Legacy.java IVAR4/Clip.java
VerifyStep
jar.exe "-J-Djava.io.tmpdir=$pwd\build" cf build/legacy.jar -C build/legacyclasses .
VerifyStep
java.exe -cp build/android-15/lib/d8.jar com.android.tools.r8.D8 --lib build/android-35/android.jar --min-api 26 --output build/legacydex build/legacy.jar
VerifyStep
Copy-Item build/legacydex/classes.dex "$base/classes3.dex"
java.exe "-Djava.io.tmpdir=$pwd\build" -jar build/apktool.jar b -p build/fw $base -o build/phone4.apk
VerifyStep
jar.exe "-J-Djava.io.tmpdir=$pwd\build" uf0 build/phone4.apk -C build/ivarmedia assets
VerifyStep
zipalign.exe -P 16 -f 4 build/phone4.apk build/ready4.apk
VerifyStep
$env:IVARPASS=Get-Content build/keypass
java.exe -jar build/android-15/lib/apksigner.jar sign --ks build/ivar.jks --ks-pass env:IVARPASS --out IVAR-4.7.apk build/ready4.apk
VerifyStep
java.exe -jar build/android-15/lib/apksigner.jar verify --verbose IVAR-4.7.apk
VerifyStep
zipalign.exe -c -P 16 4 IVAR-4.7.apk
VerifyStep



