import 'package:flutter/foundation.dart';
import '../models/model_info.dart';
import '../services/model_service.dart';

class ModelProvider extends ChangeNotifier {
  final ModelService _modelService = ModelService();
  
  List<ModelInfo> _models = [];
  bool _isLoading = false;
  String? _error;
  
  // Getters
  List<ModelInfo> get models => _models;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  List<ModelInfo> get readyModels => 
      _models.where((model) => model.status == ModelStatus.ready).toList();
  
  int get totalModels => _models.length;
  int get readyModelsCount => readyModels.length;
  
  // تحميل جميع النماذج
  Future<void> loadModels() async {
    _setLoading(true);
    _clearError();
    
    try {
      _models = await _modelService.getAllModels();
      notifyListeners();
    } catch (e) {
      _setError('فشل في تحميل النماذج: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }
  
  // إضافة نموذج جديد من رابط
  Future<bool> addModelFromUrl(
    String url, {
    required Function(double, String) onProgress,
  }) async {
    _clearError();
    
    try {
      await _modelService.downloadModel(url, onProgress: onProgress);
      await loadModels(); // إعادة تحميل القائمة
      return true;
    } catch (e) {
      _setError('فشل في تحميل النموذج: ${e.toString()}');
      return false;
    }
  }
  
  // استيراد نموذج من ملف محلي
  Future<bool> importModelFromFile(
    String filePath, {
    required Function(double, String) onProgress,
  }) async {
    _clearError();
    
    try {
      await _modelService.importLocalFile(filePath, onProgress: onProgress);
      await loadModels(); // إعادة تحميل القائمة
      return true;
    } catch (e) {
      _setError('فشل في استيراد النموذج: ${e.toString()}');
      return false;
    }
  }
  
  // حذف نموذج
  Future<bool> deleteModel(String modelId) async {
    _clearError();
    
    try {
      await _modelService.deleteModel(modelId);
      _models.removeWhere((model) => model.id == modelId);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('فشل في حذف النموذج: ${e.toString()}');
      return false;
    }
  }
  
  // الحصول على نموذج محدد
  ModelInfo? getModel(String id) {
    try {
      return _models.firstWhere((model) => model.id == id);
    } catch (e) {
      return null;
    }
  }
  
  // تحديث آخر استخدام للنموذج
  Future<void> updateLastUsed(String modelId) async {
    try {
      final model = getModel(modelId);
      if (model != null) {
        final updatedModel = model.copyWith(lastUsed: DateTime.now());
        await _modelService.updateModel(updatedModel);
        
        // تحديث القائمة المحلية
        final index = _models.indexWhere((m) => m.id == modelId);
        if (index != -1) {
          _models[index] = updatedModel;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('خطأ في تحديث آخر استخدام: $e');
    }
  }
  
  // البحث في النماذج
  List<ModelInfo> searchModels(String query) {
    if (query.isEmpty) return _models;
    
    final lowerQuery = query.toLowerCase();
    return _models.where((model) {
      return model.name.toLowerCase().contains(lowerQuery) ||
             model.description.toLowerCase().contains(lowerQuery) ||
             model.license.toLowerCase().contains(lowerQuery);
    }).toList();
  }
  
  // فلترة النماذج حسب الحالة
  List<ModelInfo> getModelsByStatus(ModelStatus status) {
    return _models.where((model) => model.status == status).toList();
  }
  
  // حساب المساحة المستخدمة
  int get totalSizeBytes {
    return _models.fold(0, (sum, model) => sum + model.sizeBytes);
  }
  
  String get totalSizeFormatted {
    final bytes = totalSizeBytes;
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }
  
  // إحصائيات النماذج
  Map<ModelStatus, int> get statusCounts {
    final counts = <ModelStatus, int>{};
    for (final status in ModelStatus.values) {
      counts[status] = _models.where((m) => m.status == status).length;
    }
    return counts;
  }
  
  // التحقق من وجود نموذج بنفس الرابط
  bool hasModelWithUrl(String url) {
    return _models.any((model) => model.sourceUrl == url);
  }
  
  // الدوال المساعدة
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }
  
  void _clearError() {
    _error = null;
    notifyListeners();
  }
  
  // تنظيف الموارد
  @override
  void dispose() {
    super.dispose();
  }
}