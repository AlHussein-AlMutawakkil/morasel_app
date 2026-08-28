import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/document_provider.dart';
import '../../providers/template_provider.dart';
import '../../providers/org_profile_provider.dart';
import '../../models/letter_document.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/app_drawer.dart';
import '../document/letter_editor_screen.dart';
import '../document/letter_preview_screen.dart';

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final docProvider = Provider.of<DocumentProvider>(context);

    final surfaceColor = Theme.of(context).colorScheme.surface;

    return Scaffold(
      appBar: AppBar(
        title: const Text('أرشيف المراسلات'),
      ),
      drawer: const AppDrawer(currentRoute: 'archive'),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            padding: const EdgeInsets.all(16),
            color: surfaceColor,
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'ابحث برقم المراسلة، الموضوع، الجهة...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              docProvider.setSearchQuery('');
                            },
                          )
                        : null,
                  ),
                  onChanged: (val) {
                    docProvider.setSearchQuery(val);
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(context, docProvider, '', 'جميع المراسلات'),
                      const SizedBox(width: 8),
                      _buildFilterChip(context, docProvider, 'saved', 'محفوظة'),
                      const SizedBox(width: 8),
                      _buildFilterChip(context, docProvider, 'draft', 'مسودات'),
                      const SizedBox(width: 8),
                      _buildFilterChip(context, docProvider, 'pdfGenerated', 'تصدير PDF'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Document List
          Expanded(
            child: docProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : docProvider.documents.isEmpty
                    ? const Center(
                        child: Text(
                          'لا توجد مراسلات محفوظة في الأرشيف',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: docProvider.documents.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final doc = docProvider.documents[index];
                          return _buildDocumentCard(context, doc);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
      BuildContext context, DocumentProvider provider, String status, String label) {
    final isSelected = provider.statusFilter == status;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: primaryColor,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (selected) {
        if (selected) {
          provider.setStatusFilter(status);
        }
      },
    );
  }

  Widget _buildDocumentCard(BuildContext context, LetterDocument doc) {
    Color statusColor = AppColors.primary;
    String statusText = 'محفوظة';
    if (doc.status == 'draft') {
      statusColor = Colors.orange;
      statusText = 'مسودة';
    } else if (doc.status == 'pdfGenerated') {
      statusColor = Colors.green;
      statusText = 'مُصدرة PDF';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${doc.templateName} - رقم: ${doc.documentNumber}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      fontSize: 13,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              doc.subject.isNotEmpty ? doc.subject : 'بدون موضوع',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            if (doc.recipient.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'إلى: ${doc.recipient}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],

            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(Icons.calendar_month, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  doc.documentDate,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                if (doc.priority != 'عادية') ...[
                  const SizedBox(width: 12),
                  Text(
                    'الدرجة: ${doc.priority}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),

            const Divider(height: 20),

            // Card Action Buttons Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_red_eye, color: AppColors.primary),
                  tooltip: 'معاينة',
                  onPressed: () => _previewDoc(context, doc),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  tooltip: 'تعديل',
                  onPressed: () => _editDoc(context, doc),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, color: Colors.teal),
                  tooltip: 'نسخ كمراسلة جديدة',
                  onPressed: () => _duplicateDoc(context, doc),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  tooltip: 'حذف',
                  onPressed: () => _confirmDelete(context, doc),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _previewDoc(BuildContext context, LetterDocument doc) async {
    final tProv = Provider.of<TemplateProvider>(context, listen: false);
    final orgProv = Provider.of<OrgProfileProvider>(context, listen: false);

    var t = tProv.templates.firstWhere(
      (element) => element.id == doc.templateId,
      orElse: () => tProv.templates.first,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LetterPreviewScreen(
          document: doc,
          template: t,
          orgProfile: orgProv.profile,
          signatureInfo: orgProv.signature,
        ),
      ),
    );
  }

  void _editDoc(BuildContext context, LetterDocument doc) {
    final tProv = Provider.of<TemplateProvider>(context, listen: false);
    var t = tProv.templates.firstWhere(
      (element) => element.id == doc.templateId,
      orElse: () => tProv.templates.first,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LetterEditorScreen(
          template: t,
          initialDocument: doc,
        ),
      ),
    );
  }

  void _duplicateDoc(BuildContext context, LetterDocument doc) {
    final tProv = Provider.of<TemplateProvider>(context, listen: false);
    var t = tProv.templates.firstWhere(
      (element) => element.id == doc.templateId,
      orElse: () => tProv.templates.first,
    );

    final copyDoc = LetterDocument(
      templateId: doc.templateId,
      templateName: doc.templateName,
      documentNumber: '${doc.documentNumber}-نسخة',
      documentDate: doc.documentDate,
      hijriDate: doc.hijriDate,
      recipient: doc.recipient,
      sender: doc.sender,
      subject: doc.subject,
      body: doc.body,
      priority: doc.priority,
      attachmentsText: doc.attachmentsText,
      status: 'draft',
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LetterEditorScreen(
          template: t,
          initialDocument: copyDoc,
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, LetterDocument doc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف المراسلة رقم "${doc.documentNumber}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              Provider.of<DocumentProvider>(context, listen: false)
                  .deleteDocument(doc.id!);
            },
            child: const Text('حذف نهائي'),
          ),
        ],
      ),
    );
  }
}
