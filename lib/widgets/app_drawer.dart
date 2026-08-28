import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/org_profile_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/document_provider.dart';
import '../providers/template_provider.dart';
import '../core/constants/app_colors.dart';
import '../screens/home/home_screen.dart';
import '../screens/document/letter_editor_screen.dart';
import '../screens/archive/archive_screen.dart';
import '../screens/template/template_list_screen.dart';
import '../screens/org_profile/org_profile_screen.dart';
import '../screens/permissions/permissions_screen.dart';
import '../screens/settings/settings_screen.dart';

class AppDrawer extends StatelessWidget {
  final String currentRoute;

  const AppDrawer({super.key, this.currentRoute = 'home'});

  @override
  Widget build(BuildContext context) {
    final orgProv = Provider.of<OrgProfileProvider>(context);
    final docProv = Provider.of<DocumentProvider>(context);
    final profile = orgProv.profile;

    final primaryColor = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final orgNameText = profile.orgName.isNotEmpty ? profile.orgName : 'المراسل الإداري';
    final stateNameText = profile.stateName.isNotEmpty ? profile.stateName : 'الجمهورية اليمنية';
    final deptNameText = profile.deptName.isNotEmpty ? profile.deptName : 'نظام المراسلات الرسمية';

    return Drawer(
      child: Column(
        children: [
          // Header Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 48, 16, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white.withOpacity(0.15),
                      child: profile.logoPath != null &&
                              profile.logoPath!.isNotEmpty &&
                              File(profile.logoPath!).existsSync()
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: Image.file(
                                File(profile.logoPath!),
                                width: 52,
                                height: 52,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Icon(Icons.account_balance,
                              color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stateNameText,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            orgNameText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            deptNameText,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Menu List Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildDrawerItem(
                  context,
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  title: 'الرئيسية',
                  routeKey: 'home',
                  onTap: () {
                    Navigator.pop(context);
                    if (currentRoute != 'home') {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                      );
                    }
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.add_circle_outline,
                  activeIcon: Icons.add_circle,
                  title: 'مراسلة جديدة',
                  routeKey: 'new_letter',
                  onTap: () {
                    Navigator.pop(context);
                    _showTemplateSelectorModal(context);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.inventory_2_outlined,
                  activeIcon: Icons.inventory_2,
                  title: 'أرشيف المراسلات',
                  badgeText: '${docProv.documents.length}',
                  routeKey: 'archive',
                  onTap: () {
                    Navigator.pop(context);
                    if (currentRoute != 'archive') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ArchiveScreen()),
                      );
                    }
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.article_outlined,
                  activeIcon: Icons.article,
                  title: 'إدارة القوالب',
                  routeKey: 'templates',
                  onTap: () {
                    Navigator.pop(context);
                    if (currentRoute != 'templates') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TemplateListScreen()),
                      );
                    }
                  },
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Divider(),
                ),

                _buildDrawerItem(
                  context,
                  icon: Icons.corporate_fare_outlined,
                  activeIcon: Icons.corporate_fare,
                  title: 'إعداد النموذج والتوقيع',
                  routeKey: 'org_profile',
                  onTap: () {
                    Navigator.pop(context);
                    if (currentRoute != 'org_profile') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const OrgProfileScreen()),
                      );
                    }
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.security_outlined,
                  activeIcon: Icons.security,
                  title: 'صلاحيات وأذونات التطبيق',
                  routeKey: 'permissions',
                  onTap: () {
                    Navigator.pop(context);
                    if (currentRoute != 'permissions') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PermissionsScreen()),
                      );
                    }
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  title: 'الإعدادات والنسخ الاحتياطي',
                  routeKey: 'settings',
                  onTap: () {
                    Navigator.pop(context);
                    if (currentRoute != 'settings') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Footer Toggle & Version
          Consumer<SettingsProvider>(
            builder: (context, settingsProv, _) {
              final isDarkMode = Theme.of(context).brightness == Brightness.dark;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isDarkMode ? Icons.dark_mode : Icons.wb_sunny,
                          size: 20,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isDarkMode ? 'المظهر الليلي' : 'المظهر النهاري',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Switch(
                      value: isDarkMode,
                      activeColor: AppColors.accent,
                      onChanged: (val) {
                        final nextMode = val ? 'dark' : 'light';
                        final updated = settingsProv.settings.copyWith(themeMode: nextMode);
                        settingsProv.updateSettings(updated);
                      },
                    ),
                  ],
                ),
              );
            },
          ),

          Container(
            padding: const EdgeInsets.only(bottom: 12),
            child: const Text(
              'تطبيق المراسل الإداري v1.0.0',
              style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required IconData activeIcon,
    required String title,
    required String routeKey,
    required VoidCallback onTap,
    String? badgeText,
  }) {
    final isSelected = currentRoute == routeKey;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? primaryColor.withOpacity(0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(
          isSelected ? activeIcon : icon,
          color: isSelected ? primaryColor : Theme.of(context).iconTheme.color,
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? primaryColor : Theme.of(context).textTheme.bodyLarge?.color,
            fontSize: 14,
          ),
        ),
        trailing: badgeText != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
        onTap: onTap,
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
                  Text(
                    'اختر نوع المراسلة الجديدة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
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
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          child: Icon(Icons.description,
                              color: Theme.of(context).colorScheme.primary),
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