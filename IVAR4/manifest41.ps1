$manifest=Get-Content "$base/AndroidManifest.xml" -Raw
if(!$manifest.Contains('fit.ivar.tracker.Clip')){
$manifest=$manifest.Replace('</application>','<activity android:name="fit.ivar.tracker.Clip" android:exported="true" android:theme="@android:style/Theme.Material.NoActionBar.TranslucentDecor" android:excludeFromRecents="true"><intent-filter><action android:name="android.intent.action.VIEW"/><category android:name="android.intent.category.DEFAULT"/><category android:name="android.intent.category.BROWSABLE"/><data android:scheme="ivarassist" android:host="clip"/></intent-filter></activity></application>')
}
$manifest.Replace('android:label="IVAR"','android:label="Ivar&#8217;s Assistant"').Replace('@android:style/Theme.Material.NoActionBar.TranslucentDecor','@android:style/Theme.Translucent.NoTitleBar') | Set-Content "$base/AndroidManifest.xml"
(Get-Content "$base/apktool.yml" -Raw).Replace('versionCode: 12','versionCode: 13').Replace('versionName: 4.0','versionName: 4.1')|Set-Content "$base/apktool.yml"

