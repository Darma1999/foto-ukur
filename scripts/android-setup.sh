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
APPDIR=android/app/src/main
# Android 10: izinkan simpan ke folder Documents publik
sed -i 's/<application/<application android:requestLegacyExternalStorage="true"/' "$APPDIR/AndroidManifest.xml"

# Login Google dengan izin Drive butuh MainActivity yang meneruskan hasil otorisasi ke plugin SocialLogin
MAIN=$(find "$APPDIR/java" -name MainActivity.java | head -1)
PKG=$(sed -n 's/^package \(.*\);/\1/p' "$MAIN")
cat > "$MAIN" <<JAVA
package $PKG;

import android.content.Intent;
import android.os.Bundle;
import android.util.Log;
import com.getcapacitor.BridgeActivity;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginHandle;
import ee.forgr.capacitor.social.login.GoogleProvider;
import ee.forgr.capacitor.social.login.ModifiedMainActivityForSocialLoginPlugin;
import ee.forgr.capacitor.social.login.SocialLoginPlugin;

public class MainActivity extends BridgeActivity implements ModifiedMainActivityForSocialLoginPlugin {
    @Override
    public void onCreate(Bundle savedInstanceState) {
        registerPlugin(DriveTokenPlugin.class);
        super.onCreate(savedInstanceState);
    }

    @Override
    public void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode == DriveTokenPlugin.REQ_CONSENT) { DriveTokenPlugin.onConsentResult(this, resultCode, data); return; }
        if (requestCode >= GoogleProvider.REQUEST_AUTHORIZE_GOOGLE_MIN && requestCode < GoogleProvider.REQUEST_AUTHORIZE_GOOGLE_MAX) {
            PluginHandle handle = getBridge().getPlugin("SocialLogin");
            if (handle == null) { Log.i("SMC", "SocialLogin handle null"); return; }
            Plugin plugin = handle.getInstance();
            if (plugin instanceof SocialLoginPlugin) ((SocialLoginPlugin) plugin).handleGoogleLoginIntent(requestCode, data);
        }
    }

    @Override
    public void IHaveModifiedTheMainActivityForTheUseWithSocialLoginPlugin() {}
}
JAVA

# Token Drive diam-diam untuk akun yang sudah login (tanpa pemilih akun Credential Manager)
cat > "$(dirname "$MAIN")/DriveTokenPlugin.java" <<JAVA
package $PKG;

import android.accounts.Account;
import android.app.Activity;
import android.content.Intent;
import com.getcapacitor.JSArray;
import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import com.google.android.gms.auth.api.identity.AuthorizationRequest;
import com.google.android.gms.auth.api.identity.AuthorizationResult;
import com.google.android.gms.auth.api.identity.Identity;
import com.google.android.gms.common.api.Scope;
import java.util.ArrayList;
import java.util.List;

@CapacitorPlugin(name = "DriveToken")
public class DriveTokenPlugin extends Plugin {
    public static final int REQ_CONSENT = 47321;
    private static PluginCall pending;

    @PluginMethod
    public void get(PluginCall call) {
        String email = call.getString("email");
        if (email == null || email.isEmpty()) { call.reject("NO_EMAIL"); return; }
        boolean interactive = Boolean.TRUE.equals(call.getBoolean("interactive", false));
        List<Scope> scopes = new ArrayList<>();
        try {
            JSArray arr = call.getArray("scopes");
            if (arr != null) for (Object o : arr.toList()) scopes.add(new Scope(String.valueOf(o)));
        } catch (Exception e) { call.reject("BAD_SCOPES " + e.getMessage()); return; }
        if (scopes.isEmpty()) scopes.add(new Scope("https://www.googleapis.com/auth/drive.file"));
        AuthorizationRequest req = AuthorizationRequest.builder()
            .setRequestedScopes(scopes)
            .setAccount(new Account(email, "com.google"))
            .build();
        Activity act = getActivity();
        Identity.getAuthorizationClient(act).authorize(req)
            .addOnSuccessListener(res -> {
                if (res.hasResolution()) {
                    if (!interactive || res.getPendingIntent() == null) { call.reject("NEED_CONSENT"); return; }
                    try {
                        pending = call;
                        act.startIntentSenderForResult(res.getPendingIntent().getIntentSender(), REQ_CONSENT, null, 0, 0, 0, null);
                    } catch (Exception e) { pending = null; call.reject("CONSENT_UI " + e.getMessage()); }
                    return;
                }
                done(call, res);
            })
            .addOnFailureListener(e -> call.reject("AUTH_FAIL " + e.getMessage()));
    }

    static void done(PluginCall call, AuthorizationResult res) {
        String tok = res.getAccessToken();
        if (tok == null || tok.isEmpty()) { call.reject("NO_TOKEN"); return; }
        JSObject o = new JSObject();
        o.put("accessToken", tok);
        call.resolve(o);
    }

    public static void onConsentResult(Activity act, int resultCode, Intent data) {
        PluginCall call = pending; pending = null;
        if (call == null) return;
        if (resultCode != Activity.RESULT_OK || data == null) { call.reject("CONSENT_CANCELLED"); return; }
        try { done(call, Identity.getAuthorizationClient(act).getAuthorizationResultFromIntent(data)); }
        catch (Exception e) { call.reject("CONSENT_FAIL " + e.getMessage()); }
    }
}
JAVA

grep -q "play-services-auth" android/app/build.gradle || cat >> android/app/build.gradle <<'GRADLE'

dependencies {
    implementation 'com.google.android.gms:play-services-auth:21.3.0'
}
GRADLE

# Tanda tangan tetap (SHA-1 sama tiap build: syarat login Google, dan APK baru bisa menimpa versi lama)
if [ -n "${ANDROID_KEYSTORE_PASSWORD:-}" ]; then
  cat >> android/app/build.gradle <<'GRADLE'

android {
    signingConfigs {
        smc {
            storeFile file("../../signing/release.p12")
            storeType "pkcs12"
            storePassword System.getenv("ANDROID_KEYSTORE_PASSWORD")
            keyAlias "smc"
            keyPassword System.getenv("ANDROID_KEYSTORE_PASSWORD")
        }
    }
    buildTypes {
        release { signingConfig signingConfigs.smc }
    }
    lint {
        checkReleaseBuilds false
        abortOnError false
    }
}
GRADLE
  echo "Tanda tangan: signing/release.p12"
else
  echo "PERINGATAN: secret ANDROID_KEYSTORE_PASSWORD belum ada, APK memakai kunci debug acak (login Google tidak akan jalan)."
fi

VER=$(node -p "require('./package.json').version")
sed -i "s/versionCode [0-9]*/versionCode ${GITHUB_RUN_NUMBER:-1}/; s/versionName \"[^\"]*\"/versionName \"$VER\"/" android/app/build.gradle
echo "Siap: $VER build ${GITHUB_RUN_NUMBER:-1}"
