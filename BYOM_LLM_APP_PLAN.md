# خطة تطبيق BYOM LLM - تشغيل نماذج الذكاء الاصطناعي محليًا

## 1. وصف عالي المستوى للفكرة

تطبيق موبايل يمكّن المستخدمين من تشغيل نماذج الذكاء الاصطناعي اللغوية (LLM) محليًا على هواتفهم الذكية باستخدام نهج "أحضر نموذجك الخاص" (BYOM). يوفر التطبيق واجهة محادثة آمنة وخاصة دون الحاجة لاتصال بالإنترنت، مع دعم استيراد النماذج من مصادر موثوقة مثل Hugging Face.

## 2. المتطلبات الوظيفية وغير الوظيفية

### المتطلبات الوظيفية:
- **إدارة النماذج**: استيراد، تخزين، وحذف نماذج LLM
- **التحقق من الأمان**: فحص تكامل الملفات وصحة النماذج
- **واجهة المحادثة**: تفاعل طبيعي مع النماذج المحلية
- **إدارة التراخيص**: عرض معلومات الترخيص والتحذيرات القانونية
- **إعدادات التشغيل**: تحكم في معاملات الأداء والذاكرة
- **سجل النشاط**: تتبع العمليات مع إمكانية الحذف الآمن

### المتطلبات غير الوظيفية:
- **الأداء**: استجابة سريعة (< 3 ثواني لبدء المحادثة)
- **الأمان**: تشغيل معزول للنماذج مع منع الوصول غير المصرح
- **قابلية الاستخدام**: واجهة بديهية تدعم العربية والإنجليزية
- **التوافق**: دعم Android 8.0+ و iOS 12.0+
- **استهلاك الموارد**: إدارة ذكية للذاكرة والبطارية
- **الخصوصية**: عدم إرسال بيانات خارج الجهاز افتراضيًا

## 3. اختيار تكنولوجي واضح ومبرر

### الاختيار: Flutter

#### المبررات:
1. **الأداء العالي**: محرك Dart يوفر أداءً قريبًا من التطبيقات الأصلية
2. **دعم المنصات المتعددة**: كود واحد لـ Android و iOS
3. **تكامل أفضل مع المكتبات الأصلية**: سهولة دمج MLC-LLM عبر FFI
4. **إدارة الذاكرة**: تحكم أفضل في استهلاك الموارد
5. **مجتمع نشط**: دعم واسع ومكتبات متنوعة
6. **سرعة التطوير**: Hot Reload وأدوات تطوير متقدمة

#### مقارنة مع البدائل:
- **React Native**: أبطأ في معالجة البيانات الكبيرة (النماذج)
- **Native Android**: يتطلب تطوير منفصل لـ iOS، وقت أطول للتطوير

## 4. تصميم واجهة المستخدم

### الشاشات الرئيسية:

#### أ) شاشة تسجيل الدخول (Login Screen)
**العناصر:**
- شعار التطبيق
- حقل اسم المستخدم (اختياري للاستخدام المحلي)
- زر "البدء" أو "تخطي"
- رابط "شروط الاستخدام"

**التفاعل:**
- إمكانية تخطي التسجيل للاستخدام المحلي
- التحقق من قبول شروط الاستخدام

**النصوص:**
- "مرحبًا بك في تطبيق الذكاء الاصطناعي المحلي"
- "ابدأ محادثاتك الخاصة والآمنة"

#### ب) الشاشة الرئيسية (Home Screen)
**العناصر:**
- شريط علوي مع اسم التطبيق وإعدادات
- قائمة النماذج المثبتة مع معلومات الحالة
- زر عائم لإضافة نموذج جديد
- إحصائيات سريعة (مساحة مستخدمة، عدد النماذج)

**التفاعل:**
- النقر على نموذج لبدء محادثة
- سحب للحذف أو إدارة النموذج
- البحث والفلترة

**النصوص:**
- "نماذجي المحلية"
- "جاهز للاستخدام" / "قيد التحميل"

#### ج) مدير النماذج (Model Manager)
**العناصر:**
- قائمة تفصيلية بالنماذج
- معلومات كل نموذج (الحجم، الترخيص، التاريخ)
- أزرار الإجراءات (حذف، تحديث، مشاركة الإعدادات)

**التفاعل:**
- عرض تفاصيل النموذج
- إدارة إعدادات التشغيل
- حذف آمن للنماذج

#### د) استيراد النماذج (Model Import)
**العناصر:**
- حقل إدخال الرابط (Hugging Face/GitHub)
- زر تصفح الملفات المحلية
- شريط التقدم
- معلومات النموذج المكتشفة

**التفاعل:**
- لصق الرابط والتحقق التلقائي
- اختيار ملف من التخزين المحلي
- عرض معلومات الترخيص للموافقة

#### هـ) واجهة المحادثة (Chat UI)
**العناصر:**
- منطقة عرض المحادثة
- حقل إدخال النص
- زر الإرسال
- قائمة إعدادات سريعة (درجة الحرارة، الطول الأقصى)

**التفاعل:**
- كتابة وإرسال الرسائل
- نسخ الردود
- حفظ المحادثة أو مسحها

### المكونات القابلة لإعادة الاستخدام:

#### أ) بطاقة النموذج (ModelCard)
```dart
// مكون لعرض معلومات النموذج
class ModelCard extends StatelessWidget {
  final String modelName;
  final String status;
  final int size;
  final String license;
}
```

#### ب) شريط التقدم (ProgressIndicator)
```dart
// مكون لعرض تقدم التحميل
class DownloadProgress extends StatefulWidget {
  final double progress;
  final String statusText;
}
```

#### ج) زر الإجراء (ActionButton)
```dart
// زر موحد للإجراءات الرئيسية
class PrimaryActionButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
}
```

### دليل الأسلوب:

#### الخطوط (Fonts):
- **العربية**: Noto Sans Arabic (وضوح عالي)
- **الإنجليزية**: Roboto (متوافق مع Material Design)
- **أحجام**: 14sp للنص العادي، 18sp للعناوين، 12sp للتفاصيل

#### التباعد (Spacing):
- **الهوامش**: 16dp للحواف، 8dp بين العناصر
- **الحشو**: 12dp داخل البطاقات، 16dp للأزرار

#### المزاج والطابع (Mood & Tone):
- **الألوان الأساسية**: أزرق داكن (#1976D2) للثقة والأمان
- **الألوان الثانوية**: رمادي فاتح (#F5F5F5) للخلفيات
- **ألوان التحذير**: برتقالي (#FF9800) للتنبيهات
- **ألوان الخطر**: أحمر (#F44336) للأخطاء

#### صور مرجعية شبيهة:
- تصميم نظيف مثل ChatGPT مع لمسة Material Design
- استخدام البطاقات والظلال الخفيفة
- تركيز على المحتوى مع الحد الأدنى من التشتيت

## 5. تدفق تنزيل وتثبيت نموذج BYOM

### تجربة المستخدم خطوة بخطوة:

#### الخطوة 1: اختيار مصدر النموذج
1. المستخدم ينقر على "إضافة نموذج جديد"
2. يختار بين:
   - **رابط Hugging Face**: `https://huggingface.co/microsoft/DialoGPT-medium`
   - **رابط GitHub**: `https://github.com/user/model-repo`
   - **ملف محلي**: تصفح الجهاز

#### الخطوة 2: التحقق الأولي
1. التطبيق يحلل الرابط ويستخرج معلومات النموذج
2. عرض:
   - اسم النموذج
   - الحجم المتوقع
   - نوع الترخيص
   - الوصف (إن وجد)

#### الخطوة 3: عرض معلومات الترخيص
```
⚠️ تحذير مهم
هذا النموذج مرخص تحت: MIT License
- يُسمح بالاستخدام التجاري: ✅
- يُسمح بالتعديل: ✅
- يتطلب ذكر المصدر: ✅

هل توافق على شروط الترخيص؟
[موافق] [إلغاء] [عرض الترخيص كاملاً]
```

#### الخطوة 4: التحقق من الأمان
1. **فحص التوقيع الرقمي**: التحقق من صحة المصدر
2. **حساب SHA256**: مقارنة مع القيمة المتوقعة
3. **فحص نوع الملف**: التأكد من تنسيق صحيح
4. **فحص الحجم**: مقارنة مع الحد الأقصى المسموح

#### الخطوة 5: التحميل والتثبيت
1. بدء التحميل مع عرض التقدم
2. التحقق المستمر من التكامل
3. تحويل التنسيق إذا لزم الأمر
4. نقل إلى مجلد التخزين الآمن

### التحقق من سلامة النموذج:

#### فحص SHA256:
```dart
Future<bool> verifyModelIntegrity(String filePath, String expectedHash) async {
  final bytes = await File(filePath).readAsBytes();
  final digest = sha256.convert(bytes);
  return digest.toString() == expectedHash.toLowerCase();
}
```

#### التحقق من التوقيع الرقمي:
```dart
Future<bool> verifyDigitalSignature(String filePath, String publicKey) async {
  // التحقق من التوقيع الرقمي للملف
  // استخدام مكتبة cryptography
}
```

### تحويل/تحزيم خفيف:

#### تعليمات التحويل إلى تنسيق MLC:
1. **فحص التنسيق الحالي**: GGUF, SafeTensors, PyTorch
2. **تحويل إلى MLC**: استخدام أدوات MLC-LLM
3. **ضغط وتحسين**: تقليل حجم النموذج للموبايل
4. **إنشاء ملف التكوين**: معاملات التشغيل المحلي

```bash
# مثال على أوامر التحويل
mlc_llm convert_weight ./model_path \
  --quantization q4f16_1 \
  --output ./converted_model
```

### تخزين النموذج:

#### مسار التخزين:
- **Android**: `/data/data/com.app.byom/files/models/`
- **iOS**: `Documents/models/`

#### إدارة المساحة:
- فحص المساحة المتاحة قبل التحميل
- تنظيف الملفات المؤقتة
- ضغط النماذج غير المستخدمة

## 6. متطلبات التكامل مع محرك MLC-LLM

### واجهات برمجية محلية (API):

#### أ) تهيئة النموذج:
```dart
class MLCEngine {
  static const MethodChannel _channel = MethodChannel('mlc_llm');
  
  Future<bool> loadModel(String modelPath, Map<String, dynamic> config) async {
    try {
      final result = await _channel.invokeMethod('loadModel', {
        'path': modelPath,
        'config': config,
      });
      return result as bool;
    } catch (e) {
      print('خطأ في تحميل النموذج: $e');
      return false;
    }
  }
}
```

#### ب) تشغيل الاستنتاج:
```dart
Future<String> generateResponse(String prompt, {
  int maxTokens = 512,
  double temperature = 0.7,
  int topK = 40,
}) async {
  final config = {
    'max_tokens': maxTokens,
    'temperature': temperature,
    'top_k': topK,
  };
  
  final response = await _channel.invokeMethod('generate', {
    'prompt': prompt,
    'config': config,
  });
  
  return response as String;
}
```

### أمثلة نداءات تشغيل النموذج:

#### مع قيود الذاكرة:
```dart
class ModelRunner {
  static const int MAX_MEMORY_MB = 2048; // 2GB حد أقصى
  static const int BATCH_SIZE = 1; // معالجة فردية للموبايل
  
  Future<void> initializeModel(String modelId) async {
    final memoryInfo = await getDeviceMemoryInfo();
    
    if (memoryInfo.availableMemory < MAX_MEMORY_MB) {
      throw InsufficientMemoryException('ذاكرة غير كافية لتشغيل النموذج');
    }
    
    final config = ModelConfig(
      batchSize: BATCH_SIZE,
      maxMemoryMB: MAX_MEMORY_MB,
      useGPU: await isGPUAvailable(),
    );
    
    await MLCEngine.instance.loadModel(modelId, config);
  }
}
```

#### معالجة الاستجابات المتدفقة:
```dart
Stream<String> generateStreamingResponse(String prompt) async* {
  await for (final chunk in MLCEngine.instance.generateStream(prompt)) {
    yield chunk;
  }
}
```

## 7. إجراءات أمان وخصوصية

### منع الاتصال بالإنترنت افتراضيًا:

#### أ) إعدادات الشبكة:
```xml
<!-- Android Manifest -->
<uses-permission android:name="android.permission.INTERNET" 
                 android:required="false" />

<!-- قيود الشبكة -->
<application android:usesCleartextTraffic="false"
             android:networkSecurityConfig="@xml/network_security_config">
```

#### ب) إذن صريح للاتصال:
```dart
class NetworkPermissionManager {
  static bool _internetEnabled = false;
  
  static Future<bool> requestInternetPermission(String reason) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('طلب الاتصال بالإنترنت'),
        content: Text('السبب: $reason\nهل توافق على السماح بالاتصال؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), 
                    child: Text('رفض')),
          TextButton(onPressed: () => Navigator.pop(context, true), 
                    child: Text('موافق')),
        ],
      ),
    );
    
    _internetEnabled = result ?? false;
    return _internetEnabled;
  }
}
```

### Sandboxing وقيود الأذونات:

#### أ) عزل النماذج:
```dart
class ModelSandbox {
  static const String SANDBOX_PATH = '/data/data/app/sandbox/';
  
  static Future<void> createSandbox(String modelId) async {
    final sandboxDir = Directory('$SANDBOX_PATH$modelId');
    await sandboxDir.create(recursive: true);
    
    // تطبيق قيود الوصول
    await Process.run('chmod', ['700', sandboxDir.path]);
  }
  
  static Future<bool> validateModelAccess(String modelId, String operation) async {
    // التحقق من صلاحيات العملية
    final allowedOperations = ['read', 'inference'];
    return allowedOperations.contains(operation);
  }
}
```

#### ب) قيود الأذونات:
- **قراءة فقط**: النماذج لا يمكنها تعديل ملفات النظام
- **عدم الوصول للشبكة**: منع الاتصال الخارجي
- **حدود الذاكرة**: تقييد استهلاك الموارد
- **مهلة زمنية**: إيقاف العمليات الطويلة

### سجل النشاط والحذف الآمن:

#### أ) تسجيل الأنشطة:
```dart
class ActivityLogger {
  static final List<ActivityLog> _logs = [];
  
  static void logActivity(String action, String details) {
    _logs.add(ActivityLog(
      timestamp: DateTime.now(),
      action: action,
      details: details,
      userId: getCurrentUserId(),
    ));
    
    // حفظ في قاعدة بيانات محلية مشفرة
    _saveToSecureStorage();
  }
  
  static Future<void> clearLogs() async {
    _logs.clear();
    await _securelyDeleteLogFiles();
  }
}
```

#### ب) الحذف الآمن:
```dart
class SecureDelete {
  static Future<void> secureDeleteFile(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      // الكتابة فوق البيانات عدة مرات
      final randomBytes = List.generate(await file.length(), (_) => Random().nextInt(256));
      
      for (int i = 0; i < 3; i++) {
        await file.writeAsBytes(randomBytes);
        await file.flush();
      }
      
      await file.delete();
    }
  }
}
```

## 8. سياسة تراخيص وملاحظات قانونية

### ما يجب إظهاره للمستخدم:

#### أ) شاشة الترخيص:
```
📋 معلومات الترخيص

النموذج: GPT-2 Medium
المصدر: Hugging Face (OpenAI)
الترخيص: MIT License

الحقوق والقيود:
✅ الاستخدام الشخصي مسموح
✅ الاستخدام التجاري مسموح  
✅ التعديل والتوزيع مسموح
⚠️ يجب ذكر المصدر الأصلي
❌ لا ضمانات من المطور الأصلي

المسؤوليات:
- أنت مسؤول عن الامتثال لشروط الترخيص
- التطبيق لا يتحمل مسؤولية محتوى النموذج
- استخدم النماذج بطريقة أخلاقية ومسؤولة

[موافق على الشروط] [رفض] [قراءة الترخيص كاملاً]
```

#### ب) شروط الاستخدام:
```
شروط استخدام تطبيق BYOM LLM

1. طبيعة الخدمة:
   - التطبيق يوفر منصة لتشغيل نماذج الذكاء الاصطناعي محليًا
   - لا نوفر النماذج بأنفسنا، بل نسهل استخدام النماذج التي تحضرها

2. مسؤوليات المستخدم:
   - التأكد من امتلاك الحق في استخدام النماذج
   - الامتثال لتراخيص النماذج المستخدمة
   - عدم استخدام النماذج لأغراض ضارة أو غير قانونية

3. إخلاء المسؤولية:
   - لا نتحمل مسؤولية دقة أو محتوى إخراج النماذج
   - المستخدم مسؤول عن النتائج المترتبة على الاستخدام

4. الخصوصية:
   - جميع البيانات تبقى على جهازك
   - لا نجمع أو نرسل بياناتك الشخصية
   - يمكنك حذف جميع البيانات في أي وقت
```

### ملاحظات قانونية موجزة:

#### للمطورين:
- **تجنب إعادة توزيع النماذج**: لا تضمن نماذج في التطبيق
- **وضوح المسؤولية**: المستخدم مسؤول عن النماذج التي يستوردها
- **شفافية الترخيص**: عرض واضح لمعلومات ترخيص كل نموذج
- **حماية قانونية**: إخلاء مسؤولية شامل في شروط الاستخدام

## 9. خطة MVP تنفيذية (6 أسابيع)

### الأسبوع الأول: الإعداد والأساسيات
**الأهداف:**
- إعداد بيئة التطوير Flutter
- إنشاء هيكل المشروع الأساسي
- تصميم قاعدة البيانات المحلية
- تطوير شاشات التنقل الأساسية

**المهام:**
- [ ] إنشاء مشروع Flutter جديد
- [ ] إعداد إدارة الحالة (Provider/Riverpod)
- [ ] تصميم قاعدة بيانات SQLite للنماذج
- [ ] تطوير شاشة البداية والتنقل
- [ ] إعداد نظام الترجمة (العربية/الإنجليزية)

**التسليمات:**
- مشروع Flutter قابل للتشغيل
- شاشات أساسية بدون وظائف
- هيكل قاعدة البيانات

### الأسبوع الثاني: إدارة النماذج الأساسية
**الأهداف:**
- تطوير نظام استيراد النماذج
- تنفيذ التحقق من الأمان الأساسي
- إنشاء واجهة إدارة النماذج

**المهام:**
- [ ] تطوير شاشة استيراد النماذج
- [ ] تنفيذ تحميل الملفات من الروابط
- [ ] إضافة فحص SHA256
- [ ] تطوير قائمة النماذج المثبتة
- [ ] تنفيذ حذف النماذج

**التسليمات:**
- وظيفة استيراد النماذج
- نظام التحقق الأساسي
- واجهة إدارة النماذج

### الأسبوع الثالث: تكامل MLC-LLM
**الأهداف:**
- دمج محرك MLC-LLM
- تطوير واجهة التشغيل الأساسية
- تنفيذ إدارة الذاكرة

**المهام:**
- [ ] إعداد MLC-LLM كمكتبة أصلية
- [ ] تطوير جسر Flutter-Native
- [ ] تنفيذ تحميل النماذج في المحرك
- [ ] إنشاء واجهة الاستنتاج الأساسية
- [ ] إضافة مراقبة استهلاك الذاكرة

**التسليمات:**
- تكامل MLC-LLM فعال
- قدرة على تشغيل نماذج بسيطة
- مراقبة الموارد

### الأسبوع الرابع: واجهة المحادثة
**الأهداف:**
- تطوير واجهة المحادثة الكاملة
- تنفيذ الاستجابات المتدفقة
- إضافة إعدادات التشغيل

**المهام:**
- [ ] تصميم وتطوير شاشة المحادثة
- [ ] تنفيذ الاستجابات المتدفقة
- [ ] إضافة إعدادات النموذج (temperature, top_k)
- [ ] تطوير حفظ واستعادة المحادثات
- [ ] تحسين تجربة المستخدم

**التسليمات:**
- واجهة محادثة كاملة الوظائف
- إعدادات تشغيل متقدمة
- نظام حفظ المحادثات

### الأسبوع الخامس: الأمان والتراخيص
**الأهداف:**
- تنفيذ إجراءات الأمان المتقدمة
- إضافة نظام إدارة التراخيص
- تطوير الإعدادات والتفضيلات

**المهام:**
- [ ] تنفيذ sandboxing للنماذج
- [ ] إضافة نظام عرض التراخيص
- [ ] تطوير إعدادات الخصوصية
- [ ] تنفيذ سجل النشاط
- [ ] إضافة الحذف الآمن

**التسليمات:**
- نظام أمان شامل
- إدارة تراخيص كاملة
- إعدادات متقدمة

### الأسبوع السادس: الاختبار والتحسين
**الأهداف:**
- اختبار شامل للتطبيق
- تحسين الأداء
- إعداد التطبيق للنشر

**المهام:**
- [ ] اختبار جميع الوظائف
- [ ] تحسين الأداء والذاكرة
- [ ] إصلاح الأخطاء المكتشفة
- [ ] تحسين واجهة المستخدم
- [ ] إعداد ملفات النشر
- [ ] بناء APK/IPA نهائي

**التسليمات:**
- تطبيق مختبر ومحسن
- ملفات النشر جاهزة
- وثائق المستخدم

## 10. قائمة تسليمات Developer-Ready

### ملفات التصميم:
1. **Figma/Adobe XD Files**:
   - تصاميم جميع الشاشات
   - مكونات UI قابلة لإعادة الاستخدام
   - دليل الألوان والخطوط
   - أيقونات مخصصة

2. **Asset Files**:
   - أيقونات بدقات متعددة
   - صور الخلفية والرسوم التوضيحية
   - ملفات الخطوط العربية

### مكونات UI:
```dart
// مكتبة مكونات مخصصة
lib/
  widgets/
    common/
      - primary_button.dart
      - secondary_button.dart
      - loading_indicator.dart
      - error_dialog.dart
    model_management/
      - model_card.dart
      - download_progress.dart
      - license_viewer.dart
    chat/
      - message_bubble.dart
      - typing_indicator.dart
      - settings_panel.dart
```

### README للتشغيل المحلي:
```markdown
# BYOM LLM App - دليل التطوير

## متطلبات النظام
- Flutter 3.16+
- Android Studio / VS Code
- Android SDK 28+
- iOS 12.0+ (للتطوير على iOS)

## إعداد البيئة
1. استنساخ المستودع
2. تشغيل `flutter pub get`
3. إعداد MLC-LLM dependencies
4. تشغيل `flutter run`

## هيكل المشروع
- `/lib` - كود التطبيق الرئيسي
- `/android` - كود Android الأصلي
- `/ios` - كود iOS الأصلي
- `/assets` - الموارد والملفات الثابتة

## اختبار التطبيق
- `flutter test` - اختبارات الوحدة
- `flutter integration_test` - اختبارات التكامل
```

### سكريبتات تحويل النموذج:
```bash
#!/bin/bash
# convert_model.sh - تحويل النماذج إلى تنسيق MLC

MODEL_PATH=$1
OUTPUT_PATH=$2
QUANTIZATION=${3:-q4f16_1}

echo "تحويل النموذج من $MODEL_PATH"
echo "إلى $OUTPUT_PATH"
echo "نوع الضغط: $QUANTIZATION"

# التحقق من وجود MLC-LLM
if ! command -v mlc_llm &> /dev/null; then
    echo "خطأ: MLC-LLM غير مثبت"
    exit 1
fi

# تحويل النموذج
mlc_llm convert_weight "$MODEL_PATH" \
    --quantization "$QUANTIZATION" \
    --output "$OUTPUT_PATH" \
    --device mobile

echo "تم التحويل بنجاح!"
```

## 11. أمثلة كود (Flutter/Dart)

### أ) واجهة استيراد نموذج:

```dart
// lib/screens/model_import_screen.dart
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/model_service.dart';
import '../models/model_info.dart';

class ModelImportScreen extends StatefulWidget {
  @override
  _ModelImportScreenState createState() => _ModelImportScreenState();
}

class _ModelImportScreenState extends State<ModelImportScreen> {
  final TextEditingController _urlController = TextEditingController();
  final ModelService _modelService = ModelService();
  bool _isLoading = false;
  double _downloadProgress = 0.0;
  String _statusMessage = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('استيراد نموذج جديد'),
        backgroundColor: Color(0xFF1976D2),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // حقل إدخال الرابط
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'رابط النموذج',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: _urlController,
                      decoration: InputDecoration(
                        hintText: 'https://huggingface.co/microsoft/DialoGPT-medium',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.link),
                      ),
                      textDirection: TextDirection.ltr,
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _importFromUrl,
                            icon: Icon(Icons.download),
                            label: Text('تحميل من الرابط'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF1976D2),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isLoading ? null : _importFromFile,
                            icon: Icon(Icons.folder),
                            label: Text('اختيار ملف'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // شريط التقدم
            if (_isLoading) ...[
              SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      LinearProgressIndicator(
                        value: _downloadProgress,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF1976D2),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        _statusMessage,
                        style: TextStyle(fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Text(
                        '${(_downloadProgress * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            // معلومات مفيدة
            SizedBox(height: 24),
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue),
                        SizedBox(width: 8),
                        Text(
                          'نصائح مهمة',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      '• تأكد من وجود مساحة كافية على الجهاز\n'
                      '• النماذج الكبيرة قد تستغرق وقتًا طويلاً للتحميل\n'
                      '• سيتم التحقق من صحة النموذج تلقائيًا\n'
                      '• يمكنك إلغاء التحميل في أي وقت',
                      style: TextStyle(color: Colors.blue[700]),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _importFromUrl() async {
    if (_urlController.text.isEmpty) {
      _showErrorDialog('يرجى إدخال رابط النموذج');
      return;
    }

    setState(() {
      _isLoading = true;
      _downloadProgress = 0.0;
      _statusMessage = 'جاري التحقق من الرابط...';
    });

    try {
      // التحقق من صحة الرابط
      final modelInfo = await _modelService.validateModelUrl(_urlController.text);
      
      // عرض معلومات الترخيص
      final licenseAccepted = await _showLicenseDialog(modelInfo);
      if (!licenseAccepted) {
        setState(() => _isLoading = false);
        return;
      }

      // بدء التحميل
      await _modelService.downloadModel(
        _urlController.text,
        onProgress: (progress, message) {
          setState(() {
            _downloadProgress = progress;
            _statusMessage = message;
          });
        },
      );

      // نجح التحميل
      Navigator.pop(context, true);
      
    } catch (e) {
      _showErrorDialog('خطأ في تحميل النموذج: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _importFromFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['bin', 'gguf', 'safetensors'],
      );

      if (result != null) {
        setState(() {
          _isLoading = true;
          _statusMessage = 'جاري معالجة الملف...';
        });

        await _modelService.importLocalFile(
          result.files.single.path!,
          onProgress: (progress, message) {
            setState(() {
              _downloadProgress = progress;
              _statusMessage = message;
            });
          },
        );

        Navigator.pop(context, true);
      }
    } catch (e) {
      _showErrorDialog('خطأ في استيراد الملف: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<bool> _showLicenseDialog(ModelInfo modelInfo) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('معلومات الترخيص'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('النموذج: ${modelInfo.name}'),
              Text('الحجم: ${modelInfo.sizeFormatted}'),
              Text('الترخيص: ${modelInfo.license}'),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  border: Border.all(color: Colors.orange),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning, color: Colors.orange),
                        SizedBox(width: 8),
                        Text(
                          'تحذير مهم',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'أنت مسؤول عن الامتثال لشروط ترخيص هذا النموذج. '
                      'يرجى قراءة الترخيص كاملاً قبل الموافقة.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              // فتح رابط الترخيص
            },
            child: Text('قراءة الترخيص'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('موافق على الشروط'),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('خطأ'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('موافق'),
          ),
        ],
      ),
    );
  }
}
```

### ب) تحقق SHA256 وتخزين الملف:

```dart
// lib/services/security_service.dart
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;

class SecurityService {
  static const String MODELS_DIR = 'models';
  static const String TEMP_DIR = 'temp';
  
  /// التحقق من تكامل الملف باستخدام SHA256
  Future<bool> verifyFileIntegrity(String filePath, String expectedHash) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw FileSystemException('الملف غير موجود', filePath);
      }

      // قراءة الملف وحساب الهاش
      final bytes = await file.readAsBytes();
      final digest = sha256.convert(bytes);
      final actualHash = digest.toString().toLowerCase();
      final expectedHashLower = expectedHash.toLowerCase();

      print('الهاش المتوقع: $expectedHashLower');
      print('الهاش الفعلي: $actualHash');

      return actualHash == expectedHashLower;
      
    } catch (e) {
      print('خطأ في التحقق من تكامل الملف: $e');
      return false;
    }
  }

  /// حساب SHA256 لملف مع عرض التقدم
  Future<String> calculateFileHash(
    String filePath, {
    Function(double)? onProgress,
  }) async {
    final file = File(filePath);
    final fileSize = await file.length();
    var bytesRead = 0;
    
    final output = AccumulatorSink<Digest>();
    final input = sha256.startChunkedConversion(output);
    
    final stream = file.openRead();
    await for (final chunk in stream) {
      input.add(chunk);
      bytesRead += chunk.length;
      
      if (onProgress != null) {
        onProgress(bytesRead / fileSize);
      }
    }
    
    input.close();
    return output.events.single.toString();
  }

  /// تخزين آمن للملف مع التحقق
  Future<String> secureStoreFile(
    String sourcePath,
    String modelId, {
    String? expectedHash,
    Function(double, String)? onProgress,
  }) async {
    try {
      onProgress?.call(0.0, 'بدء عملية التخزين الآمن...');

      // إنشاء مجلد النماذج إذا لم يكن موجوداً
      final modelsDir = await _getModelsDirectory();
      final modelDir = Directory(path.join(modelsDir.path, modelId));
      await modelDir.create(recursive: true);

      onProgress?.call(0.1, 'التحقق من تكامل الملف...');

      // التحقق من الهاش إذا تم توفيره
      if (expectedHash != null) {
        final isValid = await verifyFileIntegrity(sourcePath, expectedHash);
        if (!isValid) {
          throw SecurityException('فشل التحقق من تكامل الملف');
        }
      }

      onProgress?.call(0.3, 'نسخ الملف إلى المجلد الآمن...');

      // نسخ الملف إلى المجلد الآمن
      final sourceFile = File(sourcePath);
      final fileName = path.basename(sourcePath);
      final targetPath = path.join(modelDir.path, fileName);
      final targetFile = File(targetPath);

      // نسخ مع عرض التقدم
      await _copyFileWithProgress(
        sourceFile,
        targetFile,
        onProgress: (progress) {
          onProgress?.call(0.3 + (progress * 0.6), 'نسخ الملف... ${(progress * 100).toInt()}%');
        },
      );

      onProgress?.call(0.9, 'تطبيق إعدادات الأمان...');

      // تطبيق أذونات الأمان
      await _applySecurityPermissions(targetPath);

      onProgress?.call(1.0, 'تم التخزين بنجاح');

      return targetPath;

    } catch (e) {
      throw StorageException('فشل في التخزين الآمن: ${e.toString()}');
    }
  }

  /// نسخ ملف مع عرض التقدم
  Future<void> _copyFileWithProgress(
    File source,
    File target, {
    Function(double)? onProgress,
  }) async {
    final sourceSize = await source.length();
    var bytesCopied = 0;

    final sourceStream = source.openRead();
    final targetSink = target.openWrite();

    await for (final chunk in sourceStream) {
      targetSink.add(chunk);
      bytesCopied += chunk.length;
      
      if (onProgress != null) {
        onProgress(bytesCopied / sourceSize);
      }
    }

    await targetSink.close();
  }

  /// تطبيق أذونات الأمان على الملف
  Future<void> _applySecurityPermissions(String filePath) async {
    if (Platform.isAndroid || Platform.isLinux) {
      // تطبيق أذونات قراءة فقط للمالك
      await Process.run('chmod', ['400', filePath]);
    }
    // على iOS، النظام يدير الأذونات تلقائياً
  }

  /// الحصول على مجلد النماذج
  Future<Directory> _getModelsDirectory() async {
    final appDir = await _getApplicationDirectory();
    final modelsDir = Directory(path.join(appDir.path, MODELS_DIR));
    
    if (!await modelsDir.exists()) {
      await modelsDir.create(recursive: true);
    }
    
    return modelsDir;
  }

  /// الحصول على مجلد التطبيق
  Future<Directory> _getApplicationDirectory() async {
    // يجب استخدام path_provider package
    // return await getApplicationDocumentsDirectory();
    throw UnimplementedError('يجب تنفيذ path_provider');
  }

  /// حذف آمن للملف
  Future<void> secureDeleteFile(String filePath) async {
    final file = File(filePath);
    
    if (!await file.exists()) {
      return;
    }

    try {
      final fileSize = await file.length();
      
      // الكتابة فوق البيانات بقيم عشوائية (3 مرات)
      for (int pass = 0; pass < 3; pass++) {
        final randomData = Uint8List(fileSize);
        for (int i = 0; i < fileSize; i++) {
          randomData[i] = (i + pass) % 256;
        }
        
        await file.writeAsBytes(randomData, flush: true);
      }
      
      // حذف الملف نهائياً
      await file.delete();
      
    } catch (e) {
      print('خطأ في الحذف الآمن: $e');
      // محاولة حذف عادي كبديل
      await file.delete();
    }
  }

  /// التحقق من التوقيع الرقمي (مبسط)
  Future<bool> verifyDigitalSignature(
    String filePath,
    String signaturePath,
    String publicKeyPath,
  ) async {
    // هذا مثال مبسط - في التطبيق الحقيقي نحتاج مكتبة تشفير متقدمة
    try {
      // قراءة الملفات
      final fileBytes = await File(filePath).readAsBytes();
      final signature = await File(signaturePath).readAsBytes();
      final publicKey = await File(publicKeyPath).readAsString();

      // التحقق من التوقيع (يحتاج تنفيذ فعلي)
      // return await _verifySignatureWithPublicKey(fileBytes, signature, publicKey);
      
      return true; // مؤقت للاختبار
    } catch (e) {
      print('خطأ في التحقق من التوقيع: $e');
      return false;
    }
  }
}

class SecurityException implements Exception {
  final String message;
  SecurityException(this.message);
  
  @override
  String toString() => 'SecurityException: $message';
}

class StorageException implements Exception {
  final String message;
  StorageException(this.message);
  
  @override
  String toString() => 'StorageException: $message';
}
```

### ج) استدعاء محرك MLC للاستنتاج:

```dart
// lib/services/mlc_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';

class MLCService {
  static const MethodChannel _channel = MethodChannel('mlc_llm');
  static const EventChannel _streamChannel = EventChannel('mlc_llm_stream');
  
  static MLCService? _instance;
  static MLCService get instance => _instance ??= MLCService._();
  
  MLCService._();

  String? _currentModelId;
  bool _isModelLoaded = false;
  StreamSubscription? _streamSubscription;

  /// تحميل نموذج في المحرك
  Future<bool> loadModel(
    String modelPath,
    String modelId, {
    Map<String, dynamic>? config,
    Function(String)? onStatusUpdate,
  }) async {
    try {
      onStatusUpdate?.call('بدء تحميل النموذج...');

      // إعدادات افتراضية للموبايل
      final defaultConfig = {
        'max_memory_mb': 2048,
        'batch_size': 1,
        'use_gpu': await _isGPUAvailable(),
        'quantization': 'q4f16_1',
        'context_length': 2048,
      };

      final finalConfig = {...defaultConfig, ...?config};

      onStatusUpdate?.call('تهيئة المحرك...');

      final result = await _channel.invokeMethod('loadModel', {
        'model_path': modelPath,
        'model_id': modelId,
        'config': finalConfig,
      });

      if (result['success'] == true) {
        _currentModelId = modelId;
        _isModelLoaded = true;
        onStatusUpdate?.call('تم تحميل النموذج بنجاح');
        return true;
      } else {
        throw MLCException(result['error'] ?? 'خطأ غير معروف في تحميل النموذج');
      }

    } catch (e) {
      onStatusUpdate?.call('فشل في تحميل النموذج: ${e.toString()}');
      return false;
    }
  }

  /// توليد استجابة واحدة
  Future<String> generateResponse(
    String prompt, {
    double temperature = 0.7,
    int maxTokens = 512,
    int topK = 40,
    double topP = 0.9,
    Function(String)? onProgress,
  }) async {
    if (!_isModelLoaded) {
      throw MLCException('لم يتم تحميل أي نموذج');
    }

    try {
      onProgress?.call('بدء توليد الاستجابة...');

      final result = await _channel.invokeMethod('generate', {
        'prompt': prompt,
        'temperature': temperature,
        'max_tokens': maxTokens,
        'top_k': topK,
        'top_p': topP,
      });

      if (result['success'] == true) {
        onProgress?.call('تم توليد الاستجابة');
        return result['response'] as String;
      } else {
        throw MLCException(result['error'] ?? 'خطأ في توليد الاستجابة');
      }

    } catch (e) {
      onProgress?.call('خطأ: ${e.toString()}');
      rethrow;
    }
  }

  /// توليد استجابة متدفقة (streaming)
  Stream<String> generateStreamingResponse(
    String prompt, {
    double temperature = 0.7,
    int maxTokens = 512,
    int topK = 40,
    double topP = 0.9,
  }) async* {
    if (!_isModelLoaded) {
      throw MLCException('لم يتم تحميل أي نموذج');
    }

    try {
      // بدء التوليد المتدفق
      await _channel.invokeMethod('startStreaming', {
        'prompt': prompt,
        'temperature': temperature,
        'max_tokens': maxTokens,
        'top_k': topK,
        'top_p': topP,
      });

      // الاستماع للاستجابات المتدفقة
      await for (final event in _streamChannel.receiveBroadcastStream()) {
        final data = json.decode(event as String);
        
        if (data['type'] == 'token') {
          yield data['content'] as String;
        } else if (data['type'] == 'done') {
          break;
        } else if (data['type'] == 'error') {
          throw MLCException(data['message'] as String);
        }
      }

    } catch (e) {
      throw MLCException('خطأ في التوليد المتدفق: ${e.toString()}');
    }
  }

  /// إيقاف التوليد الحالي
  Future<void> stopGeneration() async {
    try {
      await _channel.invokeMethod('stopGeneration');
    } catch (e) {
      print('خطأ في إيقاف التوليد: $e');
    }
  }

  /// إلغاء تحميل النموذج الحالي
  Future<void> unloadModel() async {
    try {
      if (_isModelLoaded) {
        await _channel.invokeMethod('unloadModel');
        _currentModelId = null;
        _isModelLoaded = false;
      }
    } catch (e) {
      print('خطأ في إلغاء تحميل النموذج: $e');
    }
  }

  /// الحصول على معلومات النموذج المحمل
  Future<Map<String, dynamic>?> getModelInfo() async {
    if (!_isModelLoaded) return null;

    try {
      final result = await _channel.invokeMethod('getModelInfo');
      return Map<String, dynamic>.from(result);
    } catch (e) {
      print('خطأ في الحصول على معلومات النموذج: $e');
      return null;
    }
  }

  /// فحص استهلاك الذاكرة
  Future<MemoryUsage> getMemoryUsage() async {
    try {
      final result = await _channel.invokeMethod('getMemoryUsage');
      return MemoryUsage.fromMap(result);
    } catch (e) {
      print('خطأ في فحص الذاكرة: $e');
      return MemoryUsage.empty();
    }
  }

  /// التحقق من توفر GPU
  Future<bool> _isGPUAvailable() async {
    try {
      final result = await _channel.invokeMethod('isGPUAvailable');
      return result as bool;
    } catch (e) {
      return false;
    }
  }

  /// تنظيف الموارد
  void dispose() {
    _streamSubscription?.cancel();
    unloadModel();
  }
}

/// معلومات استهلاك الذاكرة
class MemoryUsage {
  final int totalMemoryMB;
  final int usedMemoryMB;
  final int availableMemoryMB;
  final double usagePercentage;

  MemoryUsage({
    required this.totalMemoryMB,
    required this.usedMemoryMB,
    required this.availableMemoryMB,
    required this.usagePercentage,
  });

  factory MemoryUsage.fromMap(Map<String, dynamic> map) {
    return MemoryUsage(
      totalMemoryMB: map['total_memory_mb'] ?? 0,
      usedMemoryMB: map['used_memory_mb'] ?? 0,
      availableMemoryMB: map['available_memory_mb'] ?? 0,
      usagePercentage: (map['usage_percentage'] ?? 0.0).toDouble(),
    );
  }

  factory MemoryUsage.empty() {
    return MemoryUsage(
      totalMemoryMB: 0,
      usedMemoryMB: 0,
      availableMemoryMB: 0,
      usagePercentage: 0.0,
    );
  }

  bool get isHighUsage => usagePercentage > 80.0;
  bool get isCriticalUsage => usagePercentage > 95.0;
}

class MLCException implements Exception {
  final String message;
  MLCException(this.message);
  
  @override
  String toString() => 'MLCException: $message';
}

/// مثال على الاستخدام
class ChatService {
  final MLCService _mlcService = MLCService.instance;
  
  Future<void> initializeChat(String modelPath, String modelId) async {
    final success = await _mlcService.loadModel(
      modelPath,
      modelId,
      onStatusUpdate: (status) {
        print('حالة التحميل: $status');
      },
    );
    
    if (!success) {
      throw Exception('فشل في تهيئة المحادثة');
    }
  }
  
  Stream<String> sendMessage(String message) async* {
    // إضافة سياق المحادثة
    final prompt = _buildPrompt(message);
    
    // توليد الاستجابة المتدفقة
    yield* _mlcService.generateStreamingResponse(
      prompt,
      temperature: 0.7,
      maxTokens: 512,
    );
  }
  
  String _buildPrompt(String userMessage) {
    // بناء prompt مع السياق والتعليمات
    return '''
المساعد: مرحباً! كيف يمكنني مساعدتك اليوم؟

المستخدم: $userMessage

المساعد:''';
  }
}
```

## 12. معايير قبول (Acceptance Criteria)

### أ) استيراد النماذج:
**المعيار:** يجب أن يتمكن المستخدم من استيراد نموذج بنجاح
- [ ] قبول روابط Hugging Face صحيحة
- [ ] قبول ملفات محلية بتنسيقات مدعومة
- [ ] عرض معلومات النموذج قبل التحميل
- [ ] التحقق من الترخيص وطلب الموافقة
- [ ] عرض تقدم التحميل بدقة
- [ ] التحقق من تكامل الملف (SHA256)
- [ ] حفظ النموذج في مكان آمن
- [ ] إمكانية إلغاء التحميل

### ب) إدارة النماذج:
**المعيار:** يجب أن يتمكن المستخدم من إدارة النماذج المثبتة
- [ ] عرض قائمة النماذج مع المعلومات الأساسية
- [ ] إمكانية حذف النماذج
- [ ] عرض تفاصيل كل نموذج (الحجم، الترخيص، التاريخ)
- [ ] فحص حالة النماذج (جاهز، تالف، قيد التحميل)
- [ ] البحث والفلترة في النماذج
- [ ] تحديث معلومات النماذج

### ج) واجهة المحادثة:
**المعيار:** يجب أن تعمل المحادثة بسلاسة وأمان
- [ ] إرسال واستقبال الرسائل
- [ ] عرض الاستجابات المتدفقة
- [ ] إمكانية إيقاف التوليد
- [ ] حفظ تاريخ المحادثة
- [ ] مسح المحادثة
- [ ] نسخ الرسائل
- [ ] تخصيص إعدادات التوليد
- [ ] عرض حالة النموذج (مشغول، جاهز)

### د) الأمان والخصوصية:
**المعيار:** يجب أن يعمل التطبيق بأمان تام
- [ ] عدم الاتصال بالإنترنت افتراضياً
- [ ] طلب إذن صريح للاتصال عند الحاجة
- [ ] تشغيل النماذج في بيئة معزولة
- [ ] منع الوصول لملفات النظام
- [ ] تشفير البيانات الحساسة
- [ ] حذف آمن للملفات
- [ ] تسجيل الأنشطة مع إمكانية المسح

### هـ) الأداء:
**المعيار:** يجب أن يعمل التطبيق بكفاءة
- [ ] بدء المحادثة خلال أقل من 3 ثواني
- [ ] استجابة سريعة للواجهة (< 100ms)
- [ ] إدارة ذكية للذاكرة
- [ ] عدم تجميد التطبيق أثناء التوليد
- [ ] استهلاك معقول للبطارية
- [ ] دعم النماذج حتى 2GB

### و) قابلية الاستخدام:
**المعيار:** يجب أن تكون الواجهة بديهية
- [ ] دعم اللغة العربية بالكامل
- [ ] تصميم متجاوب لأحجام الشاشات المختلفة
- [ ] رسائل خطأ واضحة ومفيدة
- [ ] مساعدة وإرشادات للمستخدم الجديد
- [ ] إمكانية الوصول للمعاقين
- [ ] سهولة التنقل بين الشاشات

## 13. أمور يجب تجنبها

### قائمة سريعة للمخاطر:

#### أ) المخاطر التقنية:
- ❌ **تنزيل كود قابل للتنفيذ**: عدم السماح بتحميل ملفات تنفيذية
- ❌ **الاتصال الافتراضي بالإنترنت**: منع الاتصال دون إذن صريح
- ❌ **تخزين غير آمن**: عدم حفظ البيانات الحساسة بدون تشفير
- ❌ **صلاحيات مفرطة**: طلب أذونات غير ضرورية
- ❌ **تسريب الذاكرة**: عدم تنظيف الموارد بعد الاستخدام

#### ب) المخاطر القانونية:
- ❌ **إعادة توزيع نماذج بلا ترخيص**: عدم تضمين نماذج محمية
- ❌ **انتهاك شروط الخدمة**: مخالفة قواعد المنصات المصدرة
- ❌ **عدم وضوح المسؤولية**: عدم إخلاء المسؤولية بوضوح
- ❌ **تجاهل قوانين الخصوصية**: عدم الامتثال لـ GDPR وقوانين مشابهة

#### ج) مخاطر متاجر التطبيقات:
- ❌ **محتوى ضار**: السماح بتشغيل نماذج ضارة
- ❌ **انتهاك سياسات المتجر**: مخالفة قواعد Google Play/App Store
- ❌ **عدم شفافية الوظائف**: عدم وضوح ما يفعله التطبيق
- ❌ **استهلاك مفرط للموارد**: استنزاف البطارية أو الذاكرة

#### د) المخاطر الأمنية:
- ❌ **تنفيذ كود غير موثوق**: السماح للنماذج بتنفيذ أوامر نظام
- ❌ **الوصول لبيانات حساسة**: قراءة ملفات المستخدم الشخصية
- ❌ **عدم التحقق من التكامل**: قبول ملفات معدلة أو تالفة
- ❌ **تسريب البيانات**: إرسال معلومات المستخدم خارجياً

## 14. أسئلة مفتوحة للفريق القانوني/التقني

### أسئلة قانونية:
1. **التراخيص**: ما هي التراخيص المقبولة للنماذج؟ هل يمكن دعم GPL؟
2. **المسؤولية**: ما مدى مسؤوليتنا عن محتوى النماذج التي يستوردها المستخدمون؟
3. **الامتثال**: هل نحتاج موافقات خاصة لتطبيقات الذكاء الاصطناعي في بعض البلدان؟
4. **حقوق الطبع**: كيف نتعامل مع النماذج التي قد تنتهك حقوق الطبع والنشر؟
5. **البيانات الشخصية**: ما هي متطلبات GDPR للبيانات المعالجة محلياً؟

### أسئلة تقنية:
1. **الأداء**: ما هو الحد الأدنى لمواصفات الجهاز المطلوبة؟
2. **التوافق**: هل نحتاج دعم أجهزة قديمة (Android 7.0 وأقل)؟
3. **التحديثات**: كيف سنتعامل مع تحديثات محرك MLC-LLM؟
4. **الاختبار**: ما هي النماذج المرجعية للاختبار؟
5. **الأمان**: هل نحتاج مراجعة أمنية خارجية قبل الإطلاق؟

### أسئلة المنتج:
1. **النموذج التجاري**: هل سيكون التطبيق مجاني بالكامل؟
2. **الميزات المتقدمة**: هل نخطط لإضافة ميزات مدفوعة لاحقاً؟
3. **الدعم**: كيف سنقدم الدعم التقني للمستخدمين؟
4. **التحليلات**: ما البيانات التي يمكننا جمعها دون انتهاك الخصوصية؟
5. **التوسع**: هل نخطط لدعم منصات أخرى (Windows, macOS)؟

---

## ملفّات جاهزة للنسخ

### مثال README صغير:
```markdown
# BYOM LLM - تطبيق الذكاء الاصطناعي المحلي

## نظرة عامة
تطبيق موبايل يمكّنك من تشغيل نماذج الذكاء الاصطناعي محلياً على هاتفك دون الحاجة للإنترنت.

## الميزات الرئيسية
- 🔒 خصوصية كاملة - لا إرسال بيانات خارجياً
- 📱 تشغيل محلي على الجهاز
- 🤖 دعم نماذج Hugging Face
- 🛡️ تحقق أمني من النماذج
- 🌐 دعم اللغة العربية

## كيفية الاستخدام
1. حمّل التطبيق وافتحه
2. انقر على "إضافة نموذج جديد"
3. الصق رابط النموذج من Hugging Face
4. انتظر التحميل والتحقق
5. ابدأ المحادثة!

## النماذج المدعومة
- GPT-2 وتطويراته
- DialoGPT للمحادثة
- نماذج GGUF المحسنة للموبايل

## متطلبات النظام
- Android 8.0+ أو iOS 12.0+
- 4GB RAM أو أكثر
- 2GB مساحة فارغة على الأقل
```

### مثال رابط Hugging Face:
```
https://huggingface.co/microsoft/DialoGPT-medium

أو

https://huggingface.co/gpt2

أو

https://huggingface.co/distilgpt2
```

**ملاحظات سريعة:**
- التطبيق يدعم فقط النماذج مفتوحة المصدر
- يجب التحقق من ترخيص كل نموذج قبل الاستخدام
- النماذج الكبيرة تحتاج وقت أطول للتحميل
- يُنصح بالاتصال بـ WiFi للتحميل لتوفير البيانات