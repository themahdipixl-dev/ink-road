# راهنمای خروجی اندروید

## ۱. نصب‌ها (یک‌بار)
1. OpenJDK 17.
2. Android Studio، سپس در SDK Manager: Platform-Tools، Command-line Tools، Platform 35 و 36، Build-Tools 35.0.1 و 36.1.0، NDK `28.1.13356709`، CMake `3.10.2.4988404`.
   - این نسخه‌ها از مستندات Godot و منابع مربوط به 4.7 است و برای 4.8 جداگانه تأیید نشده. اگر Godot نسخه‌ی دیگری خواست، همان را نصب کن.
3. در Godot: `Editor > Manage Export Templates > Download`.
4. `Editor Settings > Export > Android`: مسیر Java SDK و Android SDK.

## ۲. آماده‌سازی پروژه
```
sh tools/fetch_font.sh
godot --headless --path . --import
godot --headless --path . -s tools/make_store_art.gd
```
- فونت را کامیت کن.
- `Project Settings > Application > Boot Splash > Image` را روی `res://assets/icon/splash.png` بگذار.
- `CONTACT_EMAIL` را در `core/constants.gd` پر کن.
- `package/unique_name` برابر `ir.themahdipixl.inkroad` است. **بعد از اولین انتشار قابل تغییر نیست.**

## ۳. APK آزمایشی
`Project > Export > Android APK > Export Project` با تیک `Export With Debug`، یا:
```
godot --headless --path . --export-debug "Android APK" build/ink-road-debug.apk
adb install -r build/ink-road-debug.apk
```

## ۴. keystore انتشار
```
keytool -genkeypair -v -keystore inkroad-release.keystore -alias inkroad -keyalg RSA -keysize 2048 -validity 10000
```
- آن را **بیرون از ریپو** نگه دار و در دو جای امن پشتیبان بگیر. رمز را در password manager بگذار.
- مسیر، alias و رمز را در تب Release هر دو preset وارد کن (Godot آن‌ها را در `.godot/` نگه می‌دارد که کامیت نمی‌شود).

## ۵. خروجی انتشار
- APK (بازار/مایکت): preset اول، بدون `Export With Debug`، با مسیر `build/ink-road.apk`.
- AAB (Google Play): اول `Project > Install Android Build Template`، بعد preset دوم بدون Debug.
- در هر انتشار `version/code` را در هر دو preset یکی بالا ببر.
