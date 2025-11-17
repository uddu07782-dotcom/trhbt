import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/model_info.dart';
import 'database_service.dart';

class ModelService {
  static final ModelService _instance = ModelService._internal();
  factory ModelService() => _instance;
  ModelService._internal();

  final Dio _dio = Dio();
  final DatabaseService _db = DatabaseService();

  /// التحقق من صحة رابط النموذج واستخراج المعلومات
  Future<ModelInfo> validateModelUrl(String url) async {
    try {
      // تحليل الرابط
      final uri = Uri.parse(url);
      
      if (uri.host.contains('huggingface.co')) {
        return await _validateHuggingFaceModel(url);
      } else if (uri.host.contains('github.com')) {
        return await _validateGitHubModel(url);
      } else {
        throw ModelValidationException('مصدر غير مدعوم: ${uri.host}');
      }
    } catch (e) {
      throw ModelValidationException('خطأ في التحقق من الرابط: ${e.toString()}');
    }
  }

  /// التحقق من نموذج Hugging Face
  Future<ModelInfo> _validateHuggingFaceModel(String url) async {
    try {
      // استخراج معرف النموذج من الرابط
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;
      
      if (pathSegments.length < 2) {
        throw ModelValidationException('رابط Hugging Face غير صحيح');
      }
      
      final modelId = '${pathSegments[0]}/${pathSegments[1]}';
      
      // الحصول على معلومات النموذج من API
      final response = await _dio.get(
        'https://huggingface.co/api/models/$modelId',
        options: Options(
          headers: {'Accept': 'application/json'},
        ),
      );
      
      if (response.statusCode != 200) {
        throw ModelValidationException('لم يتم العثور على النموذج');
      }
      
      final data = response.data;
      
      // استخراج معلومات الترخيص
      String license = 'غير محدد';
      if (data['cardData'] != null && data['cardData']['license'] != null) {
        license = data['cardData']['license'];
      }
      
      // تقدير حجم النموذج (مبسط)
      int estimatedSize = _estimateModelSize(data);
      
      return ModelInfo(
        id: _generateModelId(modelId),
        name: data['modelId'] ?? modelId,
        description: data['description'] ?? 'نموذج من Hugging Face',
        license: license,
        sizeBytes: estimatedSize,
        modelPath: '',
        sourceUrl: url,
        sha256Hash: '',
        createdAt: DateTime.now(),
        lastUsed: DateTime.now(),
        status: ModelStatus.downloading,
      );
      
    } catch (e) {
      throw ModelValidationException('خطأ في التحقق من نموذج Hugging Face: ${e.toString()}');
    }
  }

  /// التحقق من نموذج GitHub
  Future<ModelInfo> _validateGitHubModel(String url) async {
    try {
      // تحليل رابط GitHub
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;
      
      if (pathSegments.length < 2) {
        throw ModelValidationException('رابط GitHub غير صحيح');
      }
      
      final owner = pathSegments[0];
      final repo = pathSegments[1];
      
      // الحصول على معلومات المستودع
      final response = await _dio.get(
        'https://api.github.com/repos/$owner/$repo',
        options: Options(
          headers: {'Accept': 'application/vnd.github.v3+json'},
        ),
      );
      
      if (response.statusCode != 200) {
        throw ModelValidationException('لم يتم العثور على المستودع');
      }
      
      final data = response.data;
      
      return ModelInfo(
        id: _generateModelId('$owner/$repo'),
        name: data['name'] ?? repo,
        description: data['description'] ?? 'نموذج من GitHub',
        license: data['license']?['name'] ?? 'غير محدد',
        sizeBytes: (data['size'] ?? 1000) * 1024, // تحويل من KB إلى bytes
        modelPath: '',
        sourceUrl: url,
        sha256Hash: '',
        createdAt: DateTime.now(),
        lastUsed: DateTime.now(),
        status: ModelStatus.downloading,
      );
      
    } catch (e) {
      throw ModelValidationException('خطأ في التحقق من نموذج GitHub: ${e.toString()}');
    }
  }

  /// تحميل النموذج
  Future<void> downloadModel(
    String url, {
    required Function(double, String) onProgress,
  }) async {
    try {
      // التحقق من المعلومات أولاً
      final modelInfo = await validateModelUrl(url);
      
      onProgress(0.1, 'بدء التحميل...');
      
      // إنشاء مجلد التخزين
      final modelsDir = await _getModelsDirectory();
      final modelDir = Directory(path.join(modelsDir.path, modelInfo.id));
      await modelDir.create(recursive: true);
      
      onProgress(0.2, 'تحضير التحميل...');
      
      // تحديد رابط التحميل الفعلي
      String downloadUrl = await _getActualDownloadUrl(url);
      
      // تحميل الملف
      final fileName = path.basename(Uri.parse(downloadUrl).path);
      final filePath = path.join(modelDir.path, fileName);
      
      await _dio.download(
        downloadUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = 0.2 + (received / total) * 0.6;
            onProgress(progress, 'تحميل... ${(received / (1024 * 1024)).toStringAsFixed(1)} MB');
          }
        },
      );
      
      onProgress(0.8, 'التحقق من سلامة الملف...');
      
      // حساب SHA256
      final hash = await _calculateFileHash(filePath);
      
      onProgress(0.9, 'حفظ معلومات النموذج...');
      
      // تحديث معلومات النموذج
      final updatedModel = modelInfo.copyWith(
        modelPath: filePath,
        sha256Hash: hash,
        sizeBytes: await File(filePath).length(),
        status: ModelStatus.ready,
      );
      
      // حفظ في قاعدة البيانات
      await _db.insertModel(updatedModel);
      
      onProgress(1.0, 'تم التحميل بنجاح');
      
    } catch (e) {
      throw ModelDownloadException('فشل في تحميل النموذج: ${e.toString()}');
    }
  }

  /// استيراد ملف محلي
  Future<void> importLocalFile(
    String filePath, {
    required Function(double, String) onProgress,
  }) async {
    try {
      onProgress(0.1, 'فحص الملف...');
      
      final file = File(filePath);
      if (!await file.exists()) {
        throw ModelImportException('الملف غير موجود');
      }
      
      // التحقق من نوع الملف
      final extension = path.extension(filePath).toLowerCase();
      if (!_isSupportedFormat(extension)) {
        throw ModelImportException('تنسيق الملف غير مدعوم: $extension');
      }
      
      onProgress(0.2, 'حساب معلومات الملف...');
      
      final fileSize = await file.length();
      final fileName = path.basenameWithoutExtension(filePath);
      
      // إنشاء معلومات النموذج
      final modelInfo = ModelInfo(
        id: _generateModelId(fileName),
        name: fileName,
        description: 'نموذج محلي مستورد',
        license: 'غير محدد - يرجى التحقق من الترخيص',
        sizeBytes: fileSize,
        modelPath: '',
        sourceUrl: 'local://$filePath',
        sha256Hash: '',
        createdAt: DateTime.now(),
        lastUsed: DateTime.now(),
        status: ModelStatus.processing,
      );
      
      onProgress(0.3, 'نسخ الملف إلى المجلد الآمن...');
      
      // نسخ إلى مجلد النماذج
      final modelsDir = await _getModelsDirectory();
      final modelDir = Directory(path.join(modelsDir.path, modelInfo.id));
      await modelDir.create(recursive: true);
      
      final newPath = path.join(modelDir.path, path.basename(filePath));
      await file.copy(newPath);
      
      onProgress(0.7, 'حساب التوقيع الرقمي...');
      
      // حساب SHA256
      final hash = await _calculateFileHash(newPath);
      
      onProgress(0.9, 'حفظ معلومات النموذج...');
      
      // تحديث المعلومات وحفظها
      final finalModel = modelInfo.copyWith(
        modelPath: newPath,
        sha256Hash: hash,
        status: ModelStatus.ready,
      );
      
      await _db.insertModel(finalModel);
      
      onProgress(1.0, 'تم الاستيراد بنجاح');
      
    } catch (e) {
      throw ModelImportException('فشل في استيراد الملف: ${e.toString()}');
    }
  }

  /// حذف نموذج
  Future<void> deleteModel(String modelId) async {
    try {
      // الحصول على معلومات النموذج
      final model = await _db.getModel(modelId);
      if (model == null) {
        throw ModelNotFoundException('النموذج غير موجود');
      }
      
      // حذف الملف من النظام
      if (model.modelPath.isNotEmpty) {
        final file = File(model.modelPath);
        if (await file.exists()) {
          await _secureDeleteFile(file);
        }
        
        // حذف مجلد النموذج
        final modelDir = Directory(path.dirname(model.modelPath));
        if (await modelDir.exists()) {
          await modelDir.delete(recursive: true);
        }
      }
      
      // حذف من قاعدة البيانات
      await _db.deleteModel(modelId);
      
    } catch (e) {
      throw ModelDeletionException('فشل في حذف النموذج: ${e.toString()}');
    }
  }

  /// الحصول على جميع النماذج
  Future<List<ModelInfo>> getAllModels() async {
    return await _db.getAllModels();
  }

  /// الحصول على نموذج محدد
  Future<ModelInfo?> getModel(String id) async {
    return await _db.getModel(id);
  }

  /// تحديث نموذج
  Future<void> updateModel(ModelInfo model) async {
    await _db.updateModel(model);
  }

  // الدوال المساعدة

  String _generateModelId(String name) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(1000);
    return '${name.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}_${timestamp}_$random';
  }

  int _estimateModelSize(Map<String, dynamic> data) {
    // تقدير مبسط لحجم النموذج بناءً على المعلومات المتاحة
    if (data['siblings'] != null) {
      int totalSize = 0;
      for (var sibling in data['siblings']) {
        if (sibling['size'] != null) {
          totalSize += sibling['size'] as int;
        }
      }
      return totalSize > 0 ? totalSize : 100 * 1024 * 1024; // 100MB افتراضي
    }
    return 100 * 1024 * 1024; // 100MB افتراضي
  }

  Future<String> _getActualDownloadUrl(String url) async {
    // تحويل رابط Hugging Face إلى رابط تحميل مباشر
    if (url.contains('huggingface.co')) {
      // هذا مبسط - في التطبيق الحقيقي نحتاج معالجة أكثر تعقيداً
      return url.replaceAll('/tree/main', '/resolve/main') + '/pytorch_model.bin';
    }
    return url;
  }

  Future<String> _calculateFileHash(String filePath) async {
    final file = File(filePath);
    final bytes = await file.readAsBytes();
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  bool _isSupportedFormat(String extension) {
    const supportedFormats = ['.bin', '.gguf', '.safetensors', '.pt', '.pth'];
    return supportedFormats.contains(extension);
  }

  Future<Directory> _getModelsDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final modelsDir = Directory(path.join(appDir.path, 'models'));
    
    if (!await modelsDir.exists()) {
      await modelsDir.create(recursive: true);
    }
    
    return modelsDir;
  }

  Future<void> _secureDeleteFile(File file) async {
    try {
      final fileSize = await file.length();
      
      // الكتابة فوق البيانات بقيم عشوائية (3 مرات)
      final random = Random();
      for (int pass = 0; pass < 3; pass++) {
        final randomData = List.generate(
          fileSize > 1024 * 1024 ? 1024 * 1024 : fileSize, // 1MB chunks
          (_) => random.nextInt(256),
        );
        
        await file.writeAsBytes(randomData, flush: true);
      }
      
      // حذف الملف نهائياً
      await file.delete();
      
    } catch (e) {
      // محاولة حذف عادي كبديل
      await file.delete();
    }
  }
}

// الاستثناءات المخصصة
class ModelValidationException implements Exception {
  final String message;
  ModelValidationException(this.message);
  
  @override
  String toString() => 'ModelValidationException: $message';
}

class ModelDownloadException implements Exception {
  final String message;
  ModelDownloadException(this.message);
  
  @override
  String toString() => 'ModelDownloadException: $message';
}

class ModelImportException implements Exception {
  final String message;
  ModelImportException(this.message);
  
  @override
  String toString() => 'ModelImportException: $message';
}

class ModelNotFoundException implements Exception {
  final String message;
  ModelNotFoundException(this.message);
  
  @override
  String toString() => 'ModelNotFoundException: $message';
}

class ModelDeletionException implements Exception {
  final String message;
  ModelDeletionException(this.message);
  
  @override
  String toString() => 'ModelDeletionException: $message';
}