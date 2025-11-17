# تعليمات بناء التطبيق - BYOM LLM

## المتطلبات الأساسية

### 1. Flutter SDK
```bash
# تحميل وتثبيت Flutter
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.9-stable.tar.xz
tar xf flutter_linux_3.16.9-stable.tar.xz
export PATH="$PATH:`pwd`/flutter/bin"

# التحقق من التثبيت
flutter doctor
```

### 2. Java Development Kit
```bash
# تثبيت Java 17 (مطلوب لـ Android)
sudo apt update
sudo apt install openjdk-17-jdk

# تعيين JAVA_HOME
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export PATH=$PATH:$JAVA_HOME/bin
```

### 3. Android SDK
```bash
# تحميل Android Command Line Tools
wget https://dl.google.com/android/repository/commandlinetools-linux-9477386_latest.zip
unzip commandlinetools-linux-9477386_latest.zip
mkdir -p android-sdk/cmdline-tools
mv cmdline-tools android-sdk/cmdline-tools/latest

# تعيين متغيرات البيئة
export ANDROID_SDK_ROOT=$HOME/android-sdk
export PATH=$PATH:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin
export PATH=$PATH:$ANDROID_SDK_ROOT/platform-tools

# قبول التراخيص وتثبيت المكونات
yes | sdkmanager --licenses
sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"
```

## خطوات البناء

### 1. إعداد المشروع
```bash
cd byom_llm_app
flutter clean
flutter pub get
```

### 2. التحقق من الأخطاء
```bash
flutter analyze
flutter test
```

### 3. بناء APK للاختبار
```bash
flutter build apk --debug
```

### 4. بناء APK للإنتاج
```bash
flutter build apk --release
```

## حل المشاكل الشائعة

### مشكلة Java Version
```bash
# إذا كان هناك تعارض في إصدار Java
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
flutter clean
flutter build apk --release
```

### مشكلة Android SDK
```bash
# إذا لم يتم العثور على Android SDK
export ANDROID_SDK_ROOT=/path/to/your/android-sdk
export PATH=$PATH:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin
```

### مشكلة Gradle
```bash
# تنظيف cache الـ Gradle
rm -rf ~/.gradle/caches
flutter clean
flutter build apk --release
```

### مشكلة الأذونات
```bash
# إعطاء أذونات للملفات
chmod +x android/gradlew
```

## إعدادات متقدمة

### تخصيص إعدادات البناء
في ملف `android/app/build.gradle`:
```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
    
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
}
```

### تحسين حجم APK
```bash
# بناء APK مع تحسين الحجم
flutter build apk --release --shrink --obfuscate --split-debug-info=build/debug-info
```

### بناء App Bundle (للنشر على Google Play)
```bash
flutter build appbundle --release
```

## اختبار التطبيق

### على المحاكي
```bash
# تشغيل المحاكي
flutter emulators --launch <emulator_id>

# تشغيل التطبيق
flutter run
```

### على جهاز فعلي
```bash
# تفعيل وضع المطور على الجهاز
# تفعيل USB Debugging
# توصيل الجهاز

# التحقق من الاتصال
adb devices

# تشغيل التطبيق
flutter run
```

## ملاحظات مهمة

### للبيئة الإنتاجية
1. استخدم Java 17 (ليس 21)
2. تأكد من تثبيت Android SDK 34
3. استخدم Gradle 8.4 أو أحدث
4. نظف cache بانتظام

### للأمان
1. لا تضع مفاتيح API في الكود
2. استخدم ProGuard للحماية
3. اختبر على أجهزة مختلفة
4. راجع الأذونات المطلوبة

### للأداء
1. استخدم --release للإنتاج
2. فعل tree-shaking للأيقونات
3. ضغط الصور والموارد
4. اختبر على أجهزة ضعيفة

## الملفات المهمة

### ملفات التكوين
- `pubspec.yaml` - تبعيات Flutter
- `android/app/build.gradle` - إعدادات Android
- `android/gradle.properties` - خصائص Gradle
- `android/app/src/main/AndroidManifest.xml` - أذونات Android

### ملفات الإخراج
- `build/app/outputs/flutter-apk/app-release.apk` - APK الإنتاج
- `build/app/outputs/flutter-apk/app-debug.apk` - APK الاختبار
- `build/app/outputs/bundle/release/app-release.aab` - App Bundle

## الدعم
في حالة مواجهة مشاكل:
1. راجع `flutter doctor` للتأكد من الإعداد
2. تحقق من سجلات الأخطاء
3. نظف المشروع وأعد البناء
4. تأكد من إصدارات الأدوات المطلوبة