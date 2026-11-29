# Android Release Signing Setup (`mobile/android/`)

Release builds enforce `android:usesCleartextTraffic="false"` in `mobile/android/app/src/main/AndroidManifest.xml`, Android 12+ splash icon/background styling (`#15452E`) in `res/values-v31/styles.xml`, and predictive back navigation (`android:enableOnBackInvokedCallback="true"`).

## 1. Generate an Upload Keystore (run once on build machine)

```powershell
keytool -genkey -v `
  -keystore $env:USERPROFILE\upload-keystore.jks `
  -storetype PKCS12 `
  -keyalg RSA -keysize 2048 -validity 10000 `
  -alias farmerconnect
```

## 2. Configure `mobile/android/key.properties` (never commit to Git)

```properties
storePassword=<keystore-password>
keyPassword=<key-password>
keyAlias=farmerconnect
storeFile=C:/Users/<username>/upload-keystore.jks
```

## 3. Build Signed Release APK / App Bundle (requires Android SDK)

```powershell
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.yourdomain.in
# or APK:
flutter build apk --release --dart-define=API_BASE_URL=https://api.yourdomain.in
```

> **Note**: In this Windows workspace, `ANDROID_HOME` is not installed (`flutter doctor` reports `[X] Android toolchain`), so release APK/AAB compilation must run on CI (`ubuntu-latest`) or a workstation with Android SDK + JDK installed.
