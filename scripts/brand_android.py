from pathlib import Path
import re
root=Path("android/app/src/main")
manifest=root/"AndroidManifest.xml"
s=manifest.read_text()
s=re.sub(r'android:label="[^"]+"','android:label="Ikanos MEP ToolBox"',s,count=1)
s=re.sub(r'android:icon="[^"]+"','android:icon="@drawable/ikanos_launcher"',s,count=1)
# Local projects should not silently enter Android's automatic cloud backup.
if 'android:allowBackup=' not in s:
    s=s.replace('<application','<application android:allowBackup="false"',1)
manifest.write_text(s)
res=root/"res"
(res/"drawable").mkdir(parents=True,exist_ok=True)
(res/"drawable"/"ikanos_launcher.xml").write_text("""<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
<path android:fillColor="#153C66" android:pathData="M0,0H108V108H0Z"/>
<path android:fillColor="#FFFFFF" android:pathData="M19,28H29V80H19Z M39,28H49L64,53L79,28H89V80H79V47L64,70L49,47V80H39Z"/>
<path android:fillColor="#29B6F6" android:pathData="M19,89H89V94H19Z"/>
</vector>""")
background="""<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
<item android:drawable="@android:color/white"/>
<item android:width="96dp" android:height="96dp" android:gravity="center" android:drawable="@drawable/ikanos_launcher"/>
</layer-list>"""
for d in ["drawable","drawable-v21"]:
    (res/d).mkdir(parents=True,exist_ok=True)
    (res/d/"launch_background.xml").write_text(background)
for d in ["values-v31","values-night-v31"]:
    (res/d).mkdir(parents=True,exist_ok=True)
    (res/d/"styles.xml").write_text("""<resources>
<style name="LaunchTheme" parent="@android:style/Theme.Material.Light.NoActionBar">
<item name="android:windowSplashScreenBackground">#FFFFFF</item>
<item name="android:windowSplashScreenAnimatedIcon">@drawable/ikanos_launcher</item>
<item name="android:windowBackground">@drawable/launch_background</item>
</style>
<style name="NormalTheme" parent="@android:style/Theme.Material.Light.NoActionBar">
<item name="android:windowBackground">?android:colorBackground</item>
</style>
</resources>""")
