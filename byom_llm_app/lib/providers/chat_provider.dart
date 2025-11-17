import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../models/model_info.dart';
import '../services/database_service.dart';

class ChatProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  
  List<ChatSession> _sessions = [];
  ChatSession? _currentSession;
  List<ChatMessage> _currentMessages = [];
  bool _isLoading = false;
  bool _isGenerating = false;
  String? _error;
  
  // Getters
  List<ChatSession> get sessions => _sessions;
  ChatSession? get currentSession => _currentSession;
  List<ChatMessage> get currentMessages => _currentMessages;
  bool get isLoading => _isLoading;
  bool get isGenerating => _isGenerating;
  String? get error => _error;
  
  bool get hasCurrentSession => _currentSession != null;
  int get totalSessions => _sessions.length;
  
  // تحميل جميع الجلسات
  Future<void> loadSessions({String? modelId}) async {
    _setLoading(true);
    _clearError();
    
    try {
      _sessions = await _db.getChatSessions(modelId: modelId);
      notifyListeners();
    } catch (e) {
      _setError('فشل في تحميل الجلسات: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }
  
  // إنشاء جلسة جديدة
  Future<ChatSession?> createNewSession(ModelInfo model, {String? title}) async {
    _clearError();
    
    try {
      final sessionId = _generateSessionId();
      final sessionTitle = title ?? 'محادثة جديدة مع ${model.name}';
      
      final session = ChatSession(
        id: sessionId,
        title: sessionTitle,
        modelId: model.id,
        createdAt: DateTime.now(),
        lastMessageAt: DateTime.now(),
      );
      
      await _db.insertChatSession(session);
      _sessions.insert(0, session);
      _currentSession = session;
      _currentMessages = [];
      
      notifyListeners();
      return session;
    } catch (e) {
      _setError('فشل في إنشاء جلسة جديدة: ${e.toString()}');
      return null;
    }
  }
  
  // فتح جلسة موجودة
  Future<void> openSession(String sessionId) async {
    _setLoading(true);
    _clearError();
    
    try {
      final session = await _db.getChatSession(sessionId);
      if (session == null) {
        throw Exception('الجلسة غير موجودة');
      }
      
      _currentSession = session;
      _currentMessages = await _db.getMessages(sessionId);
      
      notifyListeners();
    } catch (e) {
      _setError('فشل في فتح الجلسة: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }
  
  // إرسال رسالة
  Future<void> sendMessage(String content) async {
    if (_currentSession == null) {
      _setError('لا توجد جلسة نشطة');
      return;
    }
    
    _clearError();
    
    try {
      // إنشاء رسالة المستخدم
      final userMessage = ChatMessage(
        id: _generateMessageId(),
        content: content,
        type: MessageType.user,
        timestamp: DateTime.now(),
        modelId: _currentSession!.modelId,
        status: MessageStatus.sent,
      );
      
      // إضافة الرسالة للقائمة المحلية
      _currentMessages.add(userMessage);
      notifyListeners();
      
      // حفظ في قاعدة البيانات
      await _db.insertMessage(userMessage, _currentSession!.id);
      
      // بدء توليد الرد
      await _generateResponse(content);
      
      // تحديث وقت آخر رسالة في الجلسة
      await _updateSessionLastMessage();
      
    } catch (e) {
      _setError('فشل في إرسال الرسالة: ${e.toString()}');
    }
  }
  
  // توليد رد من النموذج
  Future<void> _generateResponse(String userMessage) async {
    if (_currentSession == null) return;
    
    _setGenerating(true);
    
    try {
      // إنشاء رسالة المساعد
      final assistantMessage = ChatMessage(
        id: _generateMessageId(),
        content: '',
        type: MessageType.assistant,
        timestamp: DateTime.now(),
        modelId: _currentSession!.modelId,
        status: MessageStatus.generating,
      );
      
      // إضافة الرسالة للقائمة
      _currentMessages.add(assistantMessage);
      notifyListeners();
      
      // محاكاة توليد الرد (في التطبيق الحقيقي سيتم استخدام MLC-LLM)
      await _simulateResponse(assistantMessage, userMessage);
      
    } catch (e) {
      _setError('فشل في توليد الرد: ${e.toString()}');
      
      // تحديث حالة الرسالة إلى خطأ
      if (_currentMessages.isNotEmpty) {
        final lastMessage = _currentMessages.last;
        if (lastMessage.type == MessageType.assistant) {
          final updatedMessage = lastMessage.copyWith(
            status: MessageStatus.error,
            content: 'عذراً، حدث خطأ في توليد الرد.',
          );
          _currentMessages[_currentMessages.length - 1] = updatedMessage;
          await _db.updateMessage(updatedMessage);
        }
      }
    } finally {
      _setGenerating(false);
    }
  }
  
  // محاكاة توليد الرد (مؤقت للاختبار)
  Future<void> _simulateResponse(ChatMessage message, String userMessage) async {
    // ردود تجريبية
    final responses = [
      'مرحباً! كيف يمكنني مساعدتك اليوم؟',
      'هذا سؤال مثير للاهتمام. دعني أفكر في الإجابة...',
      'أفهم ما تقصده. إليك ما أعتقده حول هذا الموضوع...',
      'شكراً لك على هذا السؤال. إليك إجابتي المفصلة...',
      'هذا موضوع معقد، ولكن سأحاول تبسيطه لك...',
    ];
    
    final response = responses[DateTime.now().millisecond % responses.length];
    
    // محاكاة الكتابة التدريجية
    String currentContent = '';
    for (int i = 0; i < response.length; i++) {
      await Future.delayed(const Duration(milliseconds: 50));
      currentContent += response[i];
      
      final updatedMessage = message.copyWith(
        content: currentContent,
        status: i == response.length - 1 ? MessageStatus.completed : MessageStatus.generating,
      );
      
      // تحديث القائمة المحلية
      final index = _currentMessages.indexWhere((m) => m.id == message.id);
      if (index != -1) {
        _currentMessages[index] = updatedMessage;
        notifyListeners();
      }
    }
    
    // حفظ الرسالة النهائية
    final finalMessage = message.copyWith(
      content: response,
      status: MessageStatus.completed,
    );
    
    await _db.insertMessage(finalMessage, _currentSession!.id);
  }
  
  // حذف جلسة
  Future<bool> deleteSession(String sessionId) async {
    _clearError();
    
    try {
      await _db.deleteChatSession(sessionId);
      _sessions.removeWhere((session) => session.id == sessionId);
      
      // إذا كانت الجلسة المحذوفة هي الحالية، قم بإغلاقها
      if (_currentSession?.id == sessionId) {
        _currentSession = null;
        _currentMessages = [];
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError('فشل في حذف الجلسة: ${e.toString()}');
      return false;
    }
  }
  
  // تحديث عنوان الجلسة
  Future<bool> updateSessionTitle(String sessionId, String newTitle) async {
    _clearError();
    
    try {
      final session = _sessions.firstWhere((s) => s.id == sessionId);
      final updatedSession = session.copyWith(title: newTitle);
      
      await _db.updateChatSession(updatedSession);
      
      // تحديث القائمة المحلية
      final index = _sessions.indexWhere((s) => s.id == sessionId);
      if (index != -1) {
        _sessions[index] = updatedSession;
      }
      
      // تحديث الجلسة الحالية إذا كانت نفسها
      if (_currentSession?.id == sessionId) {
        _currentSession = updatedSession;
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError('فشل في تحديث عنوان الجلسة: ${e.toString()}');
      return false;
    }
  }
  
  // مسح المحادثة الحالية
  void clearCurrentSession() {
    _currentSession = null;
    _currentMessages = [];
    notifyListeners();
  }
  
  // البحث في الجلسات
  List<ChatSession> searchSessions(String query) {
    if (query.isEmpty) return _sessions;
    
    final lowerQuery = query.toLowerCase();
    return _sessions.where((session) {
      return session.title.toLowerCase().contains(lowerQuery);
    }).toList();
  }
  
  // الحصول على جلسات نموذج محدد
  List<ChatSession> getSessionsForModel(String modelId) {
    return _sessions.where((session) => session.modelId == modelId).toList();
  }
  
  // تحديث وقت آخر رسالة في الجلسة
  Future<void> _updateSessionLastMessage() async {
    if (_currentSession == null) return;
    
    try {
      final updatedSession = _currentSession!.copyWith(
        lastMessageAt: DateTime.now(),
      );
      
      await _db.updateChatSession(updatedSession);
      _currentSession = updatedSession;
      
      // تحديث القائمة
      final index = _sessions.indexWhere((s) => s.id == _currentSession!.id);
      if (index != -1) {
        _sessions[index] = updatedSession;
      }
    } catch (e) {
      debugPrint('خطأ في تحديث وقت الجلسة: $e');
    }
  }
  
  // الدوال المساعدة
  String _generateSessionId() {
    return 'session_${DateTime.now().millisecondsSinceEpoch}';
  }
  
  String _generateMessageId() {
    return 'msg_${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecond}';
  }
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void _setGenerating(bool generating) {
    _isGenerating = generating;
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
  
  @override
  void dispose() {
    super.dispose();
  }
}