import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/model_info.dart';
import '../models/chat_message.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'byom_llm.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // جدول النماذج
    await db.execute('''
      CREATE TABLE models (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        license TEXT,
        sizeBytes INTEGER,
        modelPath TEXT,
        sourceUrl TEXT,
        sha256Hash TEXT,
        createdAt INTEGER,
        lastUsed INTEGER,
        status INTEGER
      )
    ''');

    // جدول جلسات المحادثة
    await db.execute('''
      CREATE TABLE chat_sessions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        modelId TEXT,
        createdAt INTEGER,
        lastMessageAt INTEGER,
        FOREIGN KEY (modelId) REFERENCES models (id)
      )
    ''');

    // جدول الرسائل
    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        sessionId TEXT,
        content TEXT NOT NULL,
        type INTEGER,
        timestamp INTEGER,
        modelId TEXT,
        status INTEGER,
        FOREIGN KEY (sessionId) REFERENCES chat_sessions (id),
        FOREIGN KEY (modelId) REFERENCES models (id)
      )
    ''');

    // فهارس لتحسين الأداء
    await db.execute('CREATE INDEX idx_messages_session ON messages(sessionId)');
    await db.execute('CREATE INDEX idx_messages_timestamp ON messages(timestamp)');
    await db.execute('CREATE INDEX idx_sessions_model ON chat_sessions(modelId)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // معالجة ترقيات قاعدة البيانات في المستقبل
  }

  // عمليات النماذج
  Future<void> insertModel(ModelInfo model) async {
    final db = await database;
    await db.insert(
      'models',
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ModelInfo>> getAllModels() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'models',
      orderBy: 'lastUsed DESC',
    );

    return List.generate(maps.length, (i) {
      return ModelInfo.fromMap(maps[i]);
    });
  }

  Future<ModelInfo?> getModel(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'models',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return ModelInfo.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateModel(ModelInfo model) async {
    final db = await database;
    await db.update(
      'models',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
  }

  Future<void> deleteModel(String id) async {
    final db = await database;
    
    // حذف الرسائل المرتبطة
    await db.delete(
      'messages',
      where: 'modelId = ?',
      whereArgs: [id],
    );
    
    // حذف جلسات المحادثة المرتبطة
    await db.delete(
      'chat_sessions',
      where: 'modelId = ?',
      whereArgs: [id],
    );
    
    // حذف النموذج
    await db.delete(
      'models',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // عمليات جلسات المحادثة
  Future<void> insertChatSession(ChatSession session) async {
    final db = await database;
    await db.insert(
      'chat_sessions',
      session.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ChatSession>> getChatSessions({String? modelId}) async {
    final db = await database;
    
    String whereClause = '';
    List<dynamic> whereArgs = [];
    
    if (modelId != null) {
      whereClause = 'modelId = ?';
      whereArgs = [modelId];
    }
    
    final List<Map<String, dynamic>> maps = await db.query(
      'chat_sessions',
      where: whereClause.isEmpty ? null : whereClause,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'lastMessageAt DESC',
    );

    return List.generate(maps.length, (i) {
      return ChatSession.fromMap(maps[i]);
    });
  }

  Future<ChatSession?> getChatSession(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'chat_sessions',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return ChatSession.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateChatSession(ChatSession session) async {
    final db = await database;
    await db.update(
      'chat_sessions',
      session.toMap(),
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  Future<void> deleteChatSession(String id) async {
    final db = await database;
    
    // حذف الرسائل المرتبطة
    await db.delete(
      'messages',
      where: 'sessionId = ?',
      whereArgs: [id],
    );
    
    // حذف الجلسة
    await db.delete(
      'chat_sessions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // عمليات الرسائل
  Future<void> insertMessage(ChatMessage message, String sessionId) async {
    final db = await database;
    final messageMap = message.toMap();
    messageMap['sessionId'] = sessionId;
    
    await db.insert(
      'messages',
      messageMap,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ChatMessage>> getMessages(String sessionId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'messages',
      where: 'sessionId = ?',
      whereArgs: [sessionId],
      orderBy: 'timestamp ASC',
    );

    return List.generate(maps.length, (i) {
      return ChatMessage.fromMap(maps[i]);
    });
  }

  Future<void> updateMessage(ChatMessage message) async {
    final db = await database;
    await db.update(
      'messages',
      message.toMap(),
      where: 'id = ?',
      whereArgs: [message.id],
    );
  }

  Future<void> deleteMessage(String id) async {
    final db = await database;
    await db.delete(
      'messages',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // إحصائيات
  Future<Map<String, dynamic>> getStatistics() async {
    final db = await database;
    
    final modelCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM models WHERE status = ?', [ModelStatus.ready.index])
    ) ?? 0;
    
    final sessionCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM chat_sessions')
    ) ?? 0;
    
    final messageCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM messages')
    ) ?? 0;
    
    final totalSize = Sqflite.firstIntValue(
      await db.rawQuery('SELECT SUM(sizeBytes) FROM models WHERE status = ?', [ModelStatus.ready.index])
    ) ?? 0;
    
    return {
      'modelCount': modelCount,
      'sessionCount': sessionCount,
      'messageCount': messageCount,
      'totalSizeBytes': totalSize,
    };
  }

  // تنظيف البيانات
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('messages');
    await db.delete('chat_sessions');
    await db.delete('models');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}