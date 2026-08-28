import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/org_profile_provider.dart';
import '../../providers/document_provider.dart';
import '../../providers/template_provider.dart';
import '../../core/constants/app_colors.dart';
import '../document/letter_editor_screen.dart';
import '../archive/archive_screen.dart';
import '../template/template_list_screen.dart';
import '../org_profile/org_profile_screen.dart';
import '../permissions/permissions_screen.dart';

import '../../providers/settings_provider.dart';
import '../../widgets/app_drawer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orgProvider = Provider.of<OrgProfileProvider>(context);
    final docProvider = Provider.of<DocumentProvider>(context);

    final orgName = orgProvider.profile.orgName.isNotEmpty
        ? orgProvider.profile.orgName
        : 'المراسل الإداري';

    final totalCount = docProvider.stats['totalCount'] ?? 0;
    final latestDoc = docProvider.stats['latestDocument'];

    return Scaffold(
      appBar: AppBar(
        title: Text(orgName),
        actions: [
          Consumer<SettingsProvider>(
            builder: (context, settingsProv, _) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                tooltip: isDark ? 'المظهر النهاري' : 'المظهر والليلي',
                onPressed: () {
                  final nextMode = isDark ? 'light' : 'dark';
                  final updated = settingsProv.settings.copyWith(themeMode: nextMode);
                  settingsProv.updateSettings(updated);
                },
              );
            },
          ),
        ],
      ),
      drawer: const AppDrawer(currentRoute: 'home'),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 800;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Quick Stats Card
                    Card(
                      elevation: 4,
                      color: AppColors.primaryDark,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'إجمالي المراسلات الرسمية',
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 14),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'المحفوظة بالأرشيف الإلكتروني',
                                      style: TextStyle(
                                          color: Colors.white38, fontSize: 11),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '$totalCount مراسلة',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (latestDoc != null) ...[
                              const Divider(color: Colors.white24, height: 24),
                              Row(
                                children: [
                                  const Icon(Icons.history,
                                      color: Colors.white70, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'آخر مراسلة: ${latestDoc.subject.isNotEmpty ? latestDoc.subject : latestDoc.documentNumber}',
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 13),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Action Buttons Section
                    Text(
                      'الخدمات والوصول السريع',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // New Letter Large Button
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => _showTemplateSelectorModal(context),
                      icon: const Icon(Icons.add_circle_outline, size: 28),
                      label: const Text(
                        'إنشاء مراسلة جديدة',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Responsive Grid of Actions
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: isWide ? 4 : 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: isWide ? 1.4 : 1.3,
                      children: [
                        _buildActionCard(
                          context,
                          title: 'الأرشيف',
                          subtitle: 'عرض وبحث المراسلات',
                          icon: Icons.inventory_2_outlined,
                          color: Colors.blue.shade700,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ArchiveScreen()),
                            );
                          },
                        ),
                        _buildActionCard(
                          context,
                          title: 'القوالب',
                          subtitle: 'إدارة النماذج والأنواع',
                          icon: Icons.article_outlined,
                          color: Colors.teal.shade700,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const TemplateListScreen()),
                            );
                          },
                        ),
                        _buildActionCard(
                          context,
                          title: 'إعداد النموذج',
                          subtitle: 'بيانات الجهة والتوقيعات',
                          icon: Icons.corporate_fare_outlined,
                          color: Colors.amber.shade800,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const OrgProfileScreen()),
                            );
                          },
                        ),
                        _buildActionCard(
                          context,
                          title: 'الأذونات والصلاحيات',
                          subtitle: 'التخزين والكاميرا والطباعة',
                          icon: Icons.security_outlined,
                          color: Colors.purple.shade700,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const PermissionsScreen()),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                radius: 22,
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTemplateSelectorModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final templateProvider = Provider.of<TemplateProvider>(ctx);
        final templates = templateProvider.templates;

        return Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(ctx).size.height * 0.6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'اختر نوع المراسلة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView.separated(
                  itemCount: templates.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final t = templates[index];
                    return Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          child: const Icon(Icons.description,
                              color: AppColors.primary),
                        ),
                        title: Text(
                          t.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('النوع: ${t.type}'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LetterEditorScreen(template: t),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
