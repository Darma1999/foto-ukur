#!/usr/bin/env bash
# Dipakai GitHub Actions setelah "npx cap add android": pasang logo, splash, izin, dan versi.
set -euo pipefail
RES=android/app/src/main/res
cp -r icons/res/. "$RES/"
cat > "$RES/values/ic_launcher_background.xml" <<X
<?xml version="1.0" encoding="utf-8"?>
<resources><color name="ic_launcher_background">#2B7AD0</color></resources>
X
find "$RES" -name 'splash.png' -delete
cat > "$RES/values/splash_colors.xml" <<X
<?xml version="1.0" encoding="utf-8"?>
<resources><color name="splash_bg">#2B7AD0</color></resources>
X
cat > "$RES/drawable/splash.xml" <<X
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
  <item android:drawable="@color/splash_bg"/>
  <item><bitmap android:gravity="center" android:src="@drawable/splash_logo"/></item>
</layer-list>
X
MAN=android/app/src/main/AndroidManifest.xml
PERMS='    <uses-permission android:name="android.permission.CAMERA"/>\n    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="29"/>\n'
if [ -n "$PERMS" ]; then
  python3 - "$MAN" "$PERMS" <<'PY'
import sys
p,perms=sys.argv[1],sys.argv[2].replace('\\n','\n')
s=open(p).read()
s=s.replace('</manifest>',perms+'</manifest>',1)
open(p,'w').write(s)
PY
fi
VER=$(node -p "require('./package.json').version")
sed -i "s/versionCode [0-9]*/versionCode ${GITHUB_RUN_NUMBER:-1}/; s/versionName \"[^\"]*\"/versionName \"$VER\"/" android/app/build.gradle
echo "Siap: $VER build ${GITHUB_RUN_NUMBER:-1}"
