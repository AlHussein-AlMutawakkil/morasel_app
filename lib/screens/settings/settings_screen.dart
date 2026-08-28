import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/settings_provider.dart';
import '../../providers/org_profile_provider.dart';
import '../../providers/document_provider.dart';
import '../../providers/template_provider.dart';
import '../../services/backup_service.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/app_drawer.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nextNumCtrl;

  @override
  void initState() {
    super.initState();
    final settings = Provider.of<SettingsProvider>(context, listen: false).settings;
    _nextNumCtrl = TextEditingController(text: settings.nextDocumentNumber.toString());
  }

  @override
  void dispose() {
    _nextNumCtrl.dispose();
    super.dispose();
  }

  Future<void> _exportBackup() async {
    final path = await BackupService.exportBackup();
    if (mounted) {
      if (path != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم تصدير النسخة الاحتياطية بنجاح إلى:\n$path'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 5),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('فشل تصدير النسخة الاحتياطية'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('تأكيد الاستعادة'),
          content: const Text(
            'ستؤدي عملية الاستعادة إلى تحديث واستبدال البيانات الحالية بالبيانات الموجودة في ملف النسخة الاحتياطية.\nهل تريد الاستمرار؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () async {
                Navigator.pop(ctx);
                final success = await BackupService.restoreBackupFromFile(path);
                if (mounted) {
                  if (success) {
                    // Reload all providers data
                    Provider.of<OrgProfileProvider>(context, listen: false).loadProfile();
                    Provider.of<SettingsProvider>(context, listen: false).loadSettings();
                    Provider.of<DocumentProvider>(context, listen: false).loadDocuments();
                    Provider.of<TemplateProvider>(context, listen: false).loadTemplates();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تمت استعادة النسخة الاحتياطية بنجاح'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تعذر قراءة ملف النسخة الاحتياطية أو عدم صحة الصيغة'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('تأكيد الاستعادة'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProv = Provider.of<SettingsProvider>(context);
    final settings = settingsProv.settings;

    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات والنسخ الاحتياطي'),
      ),
      drawer: const AppDrawer(currentRoute: 'settings'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Theme Mode Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Theme.of(context).brightness == Brightness.dark
                              ? Icons.dark_mode
                              : Icons.light_mode,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'مظهر التطبيق (النهاري / الليلي)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment<String>(
                            value: 'light',
                            label: Text('نهاري'),
                            icon: Icon(Icons.wb_sunny_outlined),
                          ),
                          ButtonSegment<String>(
                            value: 'dark',
                            label: Text('ليلي'),
                            icon: Icon(Icons.dark_mode_outlined),
                          ),
                          ButtonSegment<String>(
                            value: 'system',
                            label: Text('تلقائي'),
                            icon: Icon(Icons.settings_suggest_outlined),
                          ),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (newSelection) {
                          final updated = settings.copyWith(themeMode: newSelection.first);
                          settingsProv.updateSettings(updated);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Numbering & Sequence Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إعدادات ترقيم المراسلات',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('تفعيل الترقيم التلقائي للمراسلات'),
                      subtitle: const Text('توليد رقم تسلسلي جديد تلقائياً عند كل مراسلة جديدة'),
                      value: settings.autoIncrementNumber,
                      onChanged: (val) {
                        final updated = settings.copyWith(autoIncrementNumber: val);
                        settingsProv.updateSettings(updated);
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _nextNumCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'الرقم التسلسلي التالي',
                              hintText: 'مثال: 101',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            final val = int.tryParse(_nextNumCtrl.text.trim()) ?? 1;
                            final updated = settings.copyWith(nextDocumentNumber: val);
                            settingsProv.updateSettings(updated);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم تحديث الرقم التسلسلي')),
                            );
                          },
                          child: const Text('حفظ الرقم'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Document Defaults Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'إعدادات المستند العامة',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('دعم التاريخ الهجري'),
                      subtitle: const Text('إظهار حقل التاريخ الهجري مع التاريخ الميلادي'),
                      value: settings.enableHijriDate,
                      onChanged: (val) {
                        final updated = settings.copyWith(enableHijriDate: val);
                        settingsProv.updateSettings(updated);
                      },
                    ),
                    SwitchListTile(
                      title: const Text('الحفظ التلقائي للمسودات'),
                      subtitle: const Text('حفظ المحتوى تلقائياً أثناء التحرير'),
                      value: settings.autoSaveDrafts,
                      onChanged: (val) {
                        final updated = settings.copyWith(autoSaveDrafts: val);
                        settingsProv.updateSettings(updated);
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Backup & Restore Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'النسخ الاحتياطي والاستعادة (Offline Backup)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'احفظ نسخة احتياطية من جميع بياناتك وقوالبك ومراسلاتك في ملف واحد واستعادتها في أي وقت.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _exportBackup,
                            icon: const Icon(Icons.download),
                            label: const Text('تصدير نسخة احتياطية'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _importBackup,
                            icon: const Icon(Icons.upload),
                            label: const Text('استعادة نسخة احتياطية'),
                          ),
                        ),
                      ],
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
}
