import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/template_provider.dart';
import '../../models/letter_template.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/app_drawer.dart';
import 'template_editor_screen.dart';

class TemplateListScreen extends StatelessWidget {
  const TemplateListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final templateProvider = Provider.of<TemplateProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة القوالب'),
      ),
      drawer: const AppDrawer(currentRoute: 'templates'),
      body: templateProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: templateProvider.templates.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final t = templateProvider.templates[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: const Icon(Icons.description, color: AppColors.primary),
                    ),
                    title: Text(
                      t.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('نوع المراسلة: ${t.type} - الورق: ${t.pageSetup.paperSize} (${t.pageSetup.orientation})'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TemplateEditorScreen(template: t),
                              ),
                            );
                          },
                        ),
                        if (!t.isDefault)
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(context, t),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TemplateEditorScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('إضافة قالب جديد'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _confirmDelete(BuildContext context, LetterTemplate t) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف القالب'),
        content: Text('هل أنت متأكد من حذف القالب "${t.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              Provider.of<TemplateProvider>(context, listen: false)
                  .deleteTemplate(t.id!);
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
