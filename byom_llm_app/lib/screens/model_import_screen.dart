import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/model_provider.dart';

class ModelImportScreen extends StatefulWidget {
  const ModelImportScreen({super.key});

  @override
  State<ModelImportScreen> createState() => _ModelImportScreenState();
}

class _ModelImportScreenState extends State<ModelImportScreen> {
  final TextEditingController _urlController = TextEditingController();
  bool _isImporting = false;
  double _progress = 0.0;
  String _statusMessage = '';

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة نموذج جديد'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // بطاقة إدخال الرابط
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'رابط النموذج',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _urlController,
                      decoration: const InputDecoration(
                        hintText: 'https://huggingface.co/microsoft/DialoGPT-medium',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.link),
                      ),
                      textDirection: TextDirection.ltr,
                      enabled: !_isImporting,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isImporting ? null : _importFromUrl,
                            icon: const Icon(Icons.download),
                            label: const Text('تحميل من الرابط'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isImporting ? null : _importFromFile,
                            icon: const Icon(Icons.folder),
                            label: const Text('اختيار ملف'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // شريط التقدم
            if (_isImporting) ...[
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      LinearProgressIndicator(
                        value: _progress,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF1976D2),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _statusMessage,
                        style: const TextStyle(fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(_progress * 100).toInt()}%',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            // أمثلة الروابط المدعومة
            const SizedBox(height: 24),
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue[800]),
                        const SizedBox(width: 8),
                        Text(
                          'أمثلة على الروابط المدعومة',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildExampleLink(
                      'Hugging Face',
                      'https://huggingface.co/microsoft/DialoGPT-medium',
                      Icons.hub,
                    ),
                    const SizedBox(height: 8),
                    _buildExampleLink(
                      'GitHub',
                      'https://github.com/user/model-repo',
                      Icons.code,
                    ),
                  ],
                ),
              ),
            ),
            
            // نصائح مهمة
            const SizedBox(height: 16),
            Card(
              color: Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb, color: Colors.orange[800]),
                        const SizedBox(width: 8),
                        Text(
                          'نصائح مهمة',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[800],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• تأكد من وجود مساحة كافية على الجهاز\n'
                      '• النماذج الكبيرة قد تستغرق وقتًا طويلاً للتحميل\n'
                      '• سيتم التحقق من صحة النموذج تلقائيًا\n'
                      '• يمكنك إلغاء التحميل في أي وقت\n'
                      '• تأكد من ترخيص النموذج قبل الاستخدام',
                      style: TextStyle(color: Colors.orange[700]),
                    ),
                  ],
                ),
              ),
            ),
            
            const Spacer(),
            
            // تحذير قانوني
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                border: Border.all(color: Colors.red[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red[800]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'أنت مسؤول عن التأكد من امتلاك الحق في استخدام النموذج والامتثال لشروط ترخيصه.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExampleLink(String title, String url, IconData icon) {
    return InkWell(
      onTap: () {
        _urlController.text = url;
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blue[200]!),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.blue[700]),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.blue[700],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                url,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue[600],
                ),
                textDirection: TextDirection.ltr,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.touch_app, size: 16, color: Colors.blue[600]),
          ],
        ),
      ),
    );
  }

  Future<void> _importFromUrl() async {
    if (_urlController.text.trim().isEmpty) {
      _showErrorDialog('يرجى إدخال رابط النموذج');
      return;
    }

    final url = _urlController.text.trim();
    
    // التحقق من وجود النموذج مسبقاً
    final modelProvider = Provider.of<ModelProvider>(context, listen: false);
    if (modelProvider.hasModelWithUrl(url)) {
      _showErrorDialog('هذا النموذج موجود بالفعل');
      return;
    }

    setState(() {
      _isImporting = true;
      _progress = 0.0;
      _statusMessage = 'بدء التحميل...';
    });

    try {
      final success = await modelProvider.addModelFromUrl(
        url,
        onProgress: (progress, message) {
          setState(() {
            _progress = progress;
            _statusMessage = message;
          });
        },
      );

      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تحميل النموذج بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        _showErrorDialog(modelProvider.error ?? 'فشل في تحميل النموذج');
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('خطأ في التحميل: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
          _progress = 0.0;
          _statusMessage = '';
        });
      }
    }
  }

  Future<void> _importFromFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['bin', 'gguf', 'safetensors', 'pt', 'pth'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _isImporting = true;
          _progress = 0.0;
          _statusMessage = 'بدء الاستيراد...';
        });

        final modelProvider = Provider.of<ModelProvider>(context, listen: false);
        final success = await modelProvider.importModelFromFile(
          result.files.single.path!,
          onProgress: (progress, message) {
            setState(() {
              _progress = progress;
              _statusMessage = message;
            });
          },
        );

        if (success && mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم استيراد النموذج بنجاح'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (mounted) {
          _showErrorDialog(modelProvider.error ?? 'فشل في استيراد النموذج');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('خطأ في اختيار الملف: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
          _progress = 0.0;
          _statusMessage = '';
        });
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خطأ'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }
}