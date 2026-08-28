import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/letter_template.dart';
import '../../models/page_setup.dart';
import '../../providers/template_provider.dart';
import '../../core/constants/app_colors.dart';

class TemplateEditorScreen extends StatefulWidget {
  final LetterTemplate? template;

  const TemplateEditorScreen({super.key, this.template});

  @override
  State<TemplateEditorScreen> createState() => _TemplateEditorScreenState();
}

class _TemplateEditorScreenState extends State<TemplateEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _typeCtrl;
  late TextEditingController _subjectPrefixCtrl;
  late TextEditingController _headerRightCtrl;
  late TextEditingController _headerCenterCtrl;
  late TextEditingController _headerLeftCtrl;

  late PageSetup _pageSetup;
  late bool _showSignature;
  late bool _showStamp;

  final List<String> _typesList = [
    'مذكرة إدارية',
    'خطاب رسمي',
    'تعميم',
    'إفادة',
    'طلب',
    'إشعار',
    'تقرير',
    'محضر',
    'أخرى'
  ];

  @override
  void initState() {
    super.initState();
    final t = widget.template;
    _nameCtrl = TextEditingController(text: t?.name ?? '');
    _typeCtrl = TextEditingController(text: t?.type ?? 'خطاب رسمي');
    _subjectPrefixCtrl = TextEditingController(text: t?.defaultSubjectPrefix ?? 'الموضوع/');
    _headerRightCtrl = TextEditingController(text: t?.headerRightText ?? '');
    _headerCenterCtrl = TextEditingController(text: t?.headerCenterText ?? '');
    _headerLeftCtrl = TextEditingController(text: t?.headerLeftText ?? '');

    _pageSetup = t?.pageSetup ?? PageSetup();
    _showSignature = t?.showSignature ?? true;
    _showStamp = t?.showStamp ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _typeCtrl.dispose();
    _subjectPrefixCtrl.dispose();
    _headerRightCtrl.dispose();
    _headerCenterCtrl.dispose();
    _headerLeftCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<TemplateProvider>(context, listen: false);

      final newTemplate = LetterTemplate(
        id: widget.template?.id,
        name: _nameCtrl.text.trim(),
        type: _typeCtrl.text.trim(),
        pageSetup: _pageSetup,
        headerRightText: _headerRightCtrl.text.trim(),
        headerCenterText: _headerCenterCtrl.text.trim(),
        headerLeftText: _headerLeftCtrl.text.trim(),
        defaultSubjectPrefix: _subjectPrefixCtrl.text.trim(),
        showSignature: _showSignature,
        showStamp: _showStamp,
        isDefault: widget.template?.isDefault ?? false,
      );

      if (widget.template?.id != null) {
        await provider.updateTemplate(newTemplate);
      } else {
        await provider.addTemplate(newTemplate);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ بيانات القالب بنجاح')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.template == null ? 'إضافة قالب جديد' : 'تعديل القالب'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _save,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'البيانات الأساسية للقالب',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'اسم القالب (مثال: خطاب رسمي عام)',
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'يرجى إدخال اسم القالب' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _typesList.contains(_typeCtrl.text) ? _typeCtrl.text : 'خطاب رسمي',
                        decoration: const InputDecoration(labelText: 'نوع المراسلة'),
                        items: _typesList.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _typeCtrl.text = val);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _subjectPrefixCtrl,
                        decoration: const InputDecoration(
                          labelText: 'صيغة بداية الموضوع (مثال: الموضوع/ أو الموضوع:)',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إعدادات الصفحة والبرواز',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _pageSetup.paperSize,
                              decoration: const InputDecoration(labelText: 'حجم الورق'),
                              items: const [
                                DropdownMenuItem(value: 'A4', child: Text('A4')),
                                DropdownMenuItem(value: 'Letter', child: Text('Letter')),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _pageSetup = _pageSetup.copyWith(paperSize: val));
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _pageSetup.orientation,
                              decoration: const InputDecoration(labelText: 'الاتجاه'),
                              items: const [
                                DropdownMenuItem(value: 'Portrait', child: Text('عمودي (Portrait)')),
                                DropdownMenuItem(value: 'Landscape', child: Text('أفقي (Landscape)')),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _pageSetup = _pageSetup.copyWith(orientation: val));
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile(
                        title: const Text('تفعيل إظهار التوقيع في القالب'),
                        value: _showSignature,
                        onChanged: (val) => setState(() => _showSignature = val),
                      ),
                      SwitchListTile(
                        title: const Text('تفعيل إظهار الختم في القالب'),
                        value: _showStamp,
                        onChanged: (val) => setState(() => _showStamp = val),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('حفظ القالب'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
