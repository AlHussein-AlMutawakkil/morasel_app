import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/letter_template.dart';
import '../../models/letter_document.dart';
import '../../providers/document_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/org_profile_provider.dart';
import '../../core/constants/app_colors.dart';
import 'letter_preview_screen.dart';

class LetterEditorScreen extends StatefulWidget {
  final LetterTemplate template;
  final LetterDocument? initialDocument;

  const LetterEditorScreen({
    super.key,
    required this.template,
    this.initialDocument,
  });

  @override
  State<LetterEditorScreen> createState() => _LetterEditorScreenState();
}

class _LetterEditorScreenState extends State<LetterEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _docNumberCtrl;
  late TextEditingController _docDateCtrl;
  late TextEditingController _hijriDateCtrl;
  late TextEditingController _senderCtrl;
  late TextEditingController _recipientCtrl;
  late TextEditingController _subjectCtrl;
  late TextEditingController _bodyCtrl;
  late TextEditingController _attachmentsCtrl;

  String _priority = 'عادية';
  int? _documentId;
  String _status = 'draft';

  final List<String> _priorities = ['عادية', 'عاجلة', 'عاجلة جداً', 'سرية'];

  @override
  void initState() {
    super.initState();
    final doc = widget.initialDocument;
    _documentId = doc?.id;
    _status = doc?.status ?? 'draft';

    final nowStr = DateFormat('yyyy/MM/dd').format(DateTime.now());

    final orgProv = Provider.of<OrgProfileProvider>(context, listen: false);
    final defaultSender = orgProv.profile.deptName.isNotEmpty
        ? orgProv.profile.deptName
        : orgProv.profile.orgName;

    _docNumberCtrl = TextEditingController(text: doc?.documentNumber ?? '');
    _docDateCtrl = TextEditingController(text: doc?.documentDate ?? nowStr);
    _hijriDateCtrl = TextEditingController(text: doc?.hijriDate ?? '');
    _senderCtrl = TextEditingController(text: doc?.sender ?? defaultSender);
    _recipientCtrl = TextEditingController(text: doc?.recipient ?? '');
    _subjectCtrl = TextEditingController(text: doc?.subject ?? '');
    _bodyCtrl = TextEditingController(text: doc?.body ?? '');
    _attachmentsCtrl = TextEditingController(text: doc?.attachmentsText ?? '');
    _priority = doc?.priority ?? 'عادية';

    if (doc == null) {
      _initAutoDocNumber();
    }
  }

  Future<void> _initAutoDocNumber() async {
    final settingsProv = Provider.of<SettingsProvider>(context, listen: false);
    if (settingsProv.settings.autoIncrementNumber) {
      final numVal = settingsProv.settings.nextDocumentNumber;
      _docNumberCtrl.text = numVal.toString();
    }
  }

  @override
  void dispose() {
    _docNumberCtrl.dispose();
    _docDateCtrl.dispose();
    _hijriDateCtrl.dispose();
    _senderCtrl.dispose();
    _recipientCtrl.dispose();
    _subjectCtrl.dispose();
    _bodyCtrl.dispose();
    _attachmentsCtrl.dispose();
    super.dispose();
  }

  LetterDocument _buildCurrentDocument(String newStatus) {
    return LetterDocument(
      id: _documentId,
      templateId: widget.template.id ?? 0,
      templateName: widget.template.name,
      documentNumber: _docNumberCtrl.text.trim(),
      documentDate: _docDateCtrl.text.trim(),
      hijriDate: _hijriDateCtrl.text.trim(),
      recipient: _recipientCtrl.text.trim(),
      sender: _senderCtrl.text.trim(),
      subject: _subjectCtrl.text.trim(),
      body: _bodyCtrl.text.trim(),
      priority: _priority,
      attachmentsText: _attachmentsCtrl.text.trim(),
      status: newStatus,
    );
  }

  Future<void> _save(String newStatus) async {
    if (_formKey.currentState!.validate()) {
      final docProv = Provider.of<DocumentProvider>(context, listen: false);
      final settingsProv = Provider.of<SettingsProvider>(context, listen: false);

      final doc = _buildCurrentDocument(newStatus);
      final savedId = await docProv.saveDocument(doc);
      setState(() {
        _documentId = savedId;
        _status = newStatus;
      });

      if (_documentId == null && settingsProv.settings.autoIncrementNumber) {
        await settingsProv.consumeNextDocNumber();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(newStatus == 'draft'
                ? 'تم حفظ المسودة بنجاح'
                : 'تم حفظ المراسلة بنجاح'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  void _preview() {
    if (_formKey.currentState!.validate()) {
      final doc = _buildCurrentDocument(_status);
      final orgProv = Provider.of<OrgProfileProvider>(context, listen: false);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LetterPreviewScreen(
            document: doc,
            template: widget.template,
            orgProfile: orgProv.profile,
            signatureInfo: orgProv.signature,
          ),
        ),
      );
    }
  }

  void _insertFormatting(String symbol) {
    final text = _bodyCtrl.text;
    final selection = _bodyCtrl.selection;
    if (selection.isValid) {
      final newText = text.replaceRange(selection.start, selection.end, '$symbol${selection.textInside(text)}$symbol');
      _bodyCtrl.text = newText;
    } else {
      _bodyCtrl.text = '$text $symbol';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMemo = widget.template.type == 'مذكرة إدارية' ||
        widget.template.name.contains('مذكرة');

    return Scaffold(
      appBar: AppBar(
        title: Text('تحرير ${widget.template.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.remove_red_eye_outlined),
            tooltip: 'معاينة',
            onPressed: _preview,
          ),
          IconButton(
            icon: const Icon(Icons.save_outlined),
            tooltip: 'حفظ',
            onPressed: () => _save('saved'),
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
              // Meta Details Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _docNumberCtrl,
                              decoration: const InputDecoration(
                                labelText: 'رقم المراسلة',
                                prefixIcon: Icon(Icons.numbers),
                              ),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'يرجى إدخال رقم المراسلة'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _priority,
                              decoration: const InputDecoration(
                                labelText: 'درجة الأهمية',
                              ),
                              items: _priorities
                                  .map((p) => DropdownMenuItem(
                                      value: p, child: Text(p)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _priority = val);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _docDateCtrl,
                              decoration: InputDecoration(
                                labelText: 'التاريخ الميلادي',
                                prefixIcon: const Icon(Icons.calendar_today),
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.date_range),
                                  onPressed: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime(2000),
                                      lastDate: DateTime(2100),
                                    );
                                    if (picked != null) {
                                      setState(() {
                                        _docDateCtrl.text = DateFormat('yyyy/MM/dd').format(picked);
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _hijriDateCtrl,
                              decoration: const InputDecoration(
                                labelText: 'التاريخ الهجري (اختياري)',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Subject & Sender/Recipient Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      if (isMemo) ...[
                        TextFormField(
                          controller: _senderCtrl,
                          decoration: const InputDecoration(
                            labelText: 'الجهة المراسِلة (من)',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _recipientCtrl,
                        decoration: InputDecoration(
                          labelText: isMemo
                              ? 'الجهة المرسَل إليها (إلى)'
                              : 'الجهة المرسل إليها (إلى الأخ / ... المحترم)',
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _subjectCtrl,
                        decoration: InputDecoration(
                          labelText: 'الموضوع',
                          prefixText: widget.template.defaultSubjectPrefix.isNotEmpty
                              ? '${widget.template.defaultSubjectPrefix} '
                              : null,
                          prefixIcon: const Icon(Icons.subtitles_outlined),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'يرجى إدخال موضوع المراسلة'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Body Text Editor Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'نص ومحتوى المراسلة',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          // Text Editor Toolbar Quick Helpers
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.format_bold),
                                tooltip: 'عريض',
                                onPressed: () => _insertFormatting('**'),
                              ),
                              IconButton(
                                icon: const Icon(Icons.format_italic),
                                tooltip: 'مائل',
                                onPressed: () => _insertFormatting('*'),
                              ),
                              IconButton(
                                icon: const Icon(Icons.format_list_bulleted),
                                tooltip: 'قائمة',
                                onPressed: () => _insertFormatting('\n- '),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _bodyCtrl,
                        maxLines: 12,
                        keyboardType: TextInputType.multiline,
                        decoration: const InputDecoration(
                          hintText: 'اكتب نص المراسلة هنا...',
                          alignLabelWithHint: true,
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'يرجى كتابة نص المراسلة'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Attachments Input
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextFormField(
                    controller: _attachmentsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'المرفقات (اختياري)',
                      hintText: 'مثال: 1. صورة كشف الحساب \n2. تقرير المعاينة',
                    ),
                    maxLines: 2,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Bottom Action Buttons Row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => _save('draft'),
                      icon: const Icon(Icons.drafts_outlined),
                      label: const Text('حفظ كمسودة'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: _preview,
                      icon: const Icon(Icons.visibility_outlined),
                      label: const Text('معاينة المراسلة'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
