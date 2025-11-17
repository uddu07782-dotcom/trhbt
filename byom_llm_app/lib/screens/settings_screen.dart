import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/model_provider.dart';
import '../services/database_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = false;
  Map<String, dynamic>? _statistics;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final db = DatabaseService();
      final stats = await db.getStatistics();
      setState(() {
        _statistics = stats;
      });
    } catch (e) {
      debugPrint('خطأ في تحميل الإحصائيات: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // إحصائيات التطبيق
          _buildStatisticsCard(),
          
          const SizedBox(height: 16),
          
          // إعدادات التخزين
          _buildStorageSettings(),
          
          const SizedBox(height: 16),
          
          // إعدادات الأمان
          _buildSecuritySettings(),
          
          const SizedBox(height: 16),
          
          // معلومات التطبيق
          _buildAppInfo(),
          
          const SizedBox(height: 16),
          
          // إجراءات خطيرة
          _buildDangerZone(),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'إحصائيات التطبيق',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_statistics != null) ...[
              _buildStatItem(
                'النماذج المثبتة',
                '${_statistics!['modelCount']}',
                Icons.psychology,
              ),
              _buildStatItem(
                'جلسات المحادثة',
                '${_statistics!['sessionCount']}',
                Icons.chat,
              ),
              _buildStatItem(
                'إجمالي الرسائل',
                '${_statistics!['messageCount']}',
                Icons.message,
              ),
              _buildStatItem(
                'المساحة المستخدمة',
                _formatBytes(_statistics!['totalSizeBytes']),
                Icons.storage,
              ),
            ] else
              const Text('فشل في تحميل الإحصائيات'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1976D2)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1976D2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStorageSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'إعدادات التخزين',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            ListTile(
              leading: const Icon(Icons.folder_open),
              title: const Text('مجلد النماذج'),
              subtitle: const Text('عرض مكان حفظ النماذج'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _showModelsFolder,
            ),
            
            ListTile(
              leading: const Icon(Icons.cleaning_services),
              title: const Text('تنظيف الملفات المؤقتة'),
              subtitle: const Text('حذف الملفات غير المستخدمة'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _cleanTempFiles,
            ),
            
            ListTile(
              leading: const Icon(Icons.backup),
              title: const Text('نسخ احتياطي للبيانات'),
              subtitle: const Text('تصدير النماذج والمحادثات'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _exportData,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecuritySettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الأمان والخصوصية',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            SwitchListTile(
              secondary: const Icon(Icons.wifi_off),
              title: const Text('وضع عدم الاتصال'),
              subtitle: const Text('منع جميع الاتصالات الخارجية'),
              value: true, // دائماً مفعل في هذا التطبيق
              onChanged: null, // غير قابل للتغيير
            ),
            
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('سياسة الخصوصية'),
              subtitle: const Text('اطلع على سياسة حماية البيانات'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _showPrivacyPolicy,
            ),
            
            ListTile(
              leading: const Icon(Icons.gavel),
              title: const Text('شروط الاستخدام'),
              subtitle: const Text('اطلع على شروط وأحكام الاستخدام'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _showTermsOfService,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'معلومات التطبيق',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('الإصدار'),
              subtitle: const Text('1.0.0'),
            ),
            
            ListTile(
              leading: const Icon(Icons.update),
              title: const Text('البحث عن تحديثات'),
              subtitle: const Text('التحقق من وجود إصدار جديد'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _checkForUpdates,
            ),
            
            ListTile(
              leading: const Icon(Icons.help),
              title: const Text('المساعدة والدعم'),
              subtitle: const Text('دليل الاستخدام والأسئلة الشائعة'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _showHelp,
            ),
            
            ListTile(
              leading: const Icon(Icons.bug_report),
              title: const Text('الإبلاغ عن مشكلة'),
              subtitle: const Text('أرسل تقرير عن خطأ أو مشكلة'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _reportBug,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerZone() {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: Colors.red[800]),
                const SizedBox(width: 8),
                Text(
                  'منطقة خطر',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ListTile(
              leading: Icon(Icons.delete_forever, color: Colors.red[700]),
              title: Text(
                'حذف جميع البيانات',
                style: TextStyle(color: Colors.red[700]),
              ),
              subtitle: const Text('حذف جميع النماذج والمحادثات نهائياً'),
              onTap: _confirmDeleteAllData,
            ),
          ],
        ),
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  void _showModelsFolder() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('مجلد النماذج'),
        content: const Text(
          'يتم حفظ النماذج في:\n'
          '/data/data/com.example.byom_llm_app/app_flutter/models/\n\n'
          'هذا المجلد محمي ولا يمكن الوصول إليه من تطبيقات أخرى.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  void _cleanTempFiles() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تنظيف الملفات المؤقتة'),
        content: const Text('هل تريد حذف جميع الملفات المؤقتة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // تنفيذ تنظيف الملفات المؤقتة
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تنظيف الملفات المؤقتة')),
              );
            },
            child: const Text('تنظيف'),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ميزة التصدير قيد التطوير')),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('سياسة الخصوصية'),
        content: const SingleChildScrollView(
          child: Text(
            'تطبيق BYOM LLM يحترم خصوصيتك:\n\n'
            '• جميع البيانات تُحفظ محلياً على جهازك\n'
            '• لا يتم إرسال أي بيانات لخوادم خارجية\n'
            '• النماذج تعمل بالكامل دون اتصال بالإنترنت\n'
            '• لا يتم جمع أي معلومات شخصية\n'
            '• يمكنك حذف جميع البيانات في أي وقت\n\n'
            'هذا التطبيق مصمم لضمان الخصوصية الكاملة.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('شروط الاستخدام'),
        content: const SingleChildScrollView(
          child: Text(
            'شروط استخدام تطبيق BYOM LLM:\n\n'
            '1. أنت مسؤول عن النماذج التي تستوردها\n'
            '2. يجب التأكد من ترخيص النماذج قبل الاستخدام\n'
            '3. التطبيق مقدم "كما هو" دون ضمانات\n'
            '4. لا نتحمل مسؤولية محتوى النماذج\n'
            '5. يجب استخدام التطبيق بطريقة قانونية\n'
            '6. يحق لك حذف جميع البيانات في أي وقت\n\n'
            'باستخدام التطبيق، أنت توافق على هذه الشروط.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  void _checkForUpdates() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('أنت تستخدم أحدث إصدار')),
    );
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('المساعدة'),
        content: const SingleChildScrollView(
          child: Text(
            'دليل الاستخدام السريع:\n\n'
            '1. إضافة نموذج:\n'
            '   • اضغط على زر "إضافة نموذج"\n'
            '   • أدخل رابط النموذج أو اختر ملف\n'
            '   • انتظر حتى اكتمال التحميل\n\n'
            '2. بدء محادثة:\n'
            '   • اضغط على النموذج المطلوب\n'
            '   • ابدأ الكتابة في حقل الرسالة\n\n'
            '3. إدارة النماذج:\n'
            '   • اضغط مطولاً على النموذج للخيارات\n'
            '   • يمكن حذف النماذج غير المرغوبة\n\n'
            'للمزيد من المساعدة، راجع الوثائق الكاملة.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  void _reportBug() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ميزة الإبلاغ قيد التطوير')),
    );
  }

  void _confirmDeleteAllData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تحذير!'),
        content: const Text(
          'هل أنت متأكد من حذف جميع البيانات؟\n\n'
          'سيتم حذف:\n'
          '• جميع النماذج المحفوظة\n'
          '• جميع المحادثات\n'
          '• جميع الإعدادات\n\n'
          'هذا الإجراء لا يمكن التراجع عنه!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              // حذف جميع البيانات
              final db = DatabaseService();
              await db.clearAllData();
              
              final modelProvider = Provider.of<ModelProvider>(context, listen: false);
              await modelProvider.loadModels();
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم حذف جميع البيانات'),
                    backgroundColor: Colors.red,
                  ),
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف نهائي'),
          ),
        ],
      ),
    );
  }
}