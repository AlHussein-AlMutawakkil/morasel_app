import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/app_drawer.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  bool _isLoading = true;

  PermissionStatus _storageStatus = PermissionStatus.denied;
  PermissionStatus _cameraStatus = PermissionStatus.denied;
  PermissionStatus _photosStatus = PermissionStatus.denied;
  PermissionStatus _notificationStatus = PermissionStatus.denied;

  @override
  void initState() {
    super.initState();
    _checkAllPermissions();
  }

  Future<void> _checkAllPermissions() async {
    setState(() => _isLoading = true);

    PermissionStatus storage;
    if (Platform.isAndroid) {
      storage = await Permission.storage.status;
      if (storage.isDenied) {
        final photos = await Permission.photos.status;
        if (photos.isGranted) storage = PermissionStatus.granted;
      }
    } else {
      storage = PermissionStatus.granted;
    }

    final camera = await Permission.camera.status;
    final photos = await Permission.photos.status;
    final notification = await Permission.notification.status;

    setState(() {
      _storageStatus = storage;
      _cameraStatus = camera;
      _photosStatus = photos;
      _notificationStatus = notification;
      _isLoading = false;
    });
  }

  Future<void> _requestPermission(Permission permission) async {
    final status = await permission.request();
    if (status.isPermanentlyDenied) {
      if (mounted) {
        _showOpenSettingsDialog();
      }
    }
    await _checkAllPermissions();
  }

  Future<void> _requestAllPermissions() async {
    await [
      Permission.storage,
      Permission.camera,
      Permission.photos,
      Permission.notification,
    ].request();

    await _checkAllPermissions();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تحديث أذونات التطبيق'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _showOpenSettingsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إذن مرفوض بالكامل'),
        content: const Text(
          'تم رفض الإذن بشكل دائم. يتطلب فتح إعدادات النظام وتفعيل الإذن يدويًا لتطبيق المراسل الإداري.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: const Text('فتح الإعدادات'),
          ),
        ],
      ),
    );
  }

  int get _grantedCount {
    int count = 0;
    if (_storageStatus.isGranted) count++;
    if (_cameraStatus.isGranted) count++;
    if (_photosStatus.isGranted) count++;
    if (_notificationStatus.isGranted) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('صلاحيات وأذونات التطبيق'),
      ),
      drawer: const AppDrawer(currentRoute: 'permissions'),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Status Overview Card
                          Card(
                            elevation: 3,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor: primaryColor.withOpacity(0.12),
                                    child: Icon(Icons.security,
                                        color: primaryColor, size: 32),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'حالة أذونات التطبيق',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'تم منح $_grantedCount من 4 أذونات رئيسية مطلوبة للتشغيل التام',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: _requestAllPermissions,
                                    icon: const Icon(Icons.check_circle_outline, size: 18),
                                    label: const Text('منح الكل'),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          const Text(
                            'الأذونات والصلاحيات المطلوبة',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Responsive Grid/List of Permissions
                          isWide
                              ? GridView.count(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 2.2,
                                  children: _buildPermissionCards(),
                                )
                              : ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _buildPermissionCards().length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) =>
                                      _buildPermissionCards()[index],
                                ),

                          const SizedBox(height: 24),

                          // Settings Banner
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () => openAppSettings(),
                            icon: const Icon(Icons.settings),
                            label: const Text('فتح إعدادات أذونات النظام في الجهاز'),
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

  List<Widget> _buildPermissionCards() {
    return [
      _buildPermissionItem(
        title: 'إذن الوصول للملفات والتخزين',
        subtitle: 'مطلوب لتصدير وحفظ ملفات الـ PDF والنسخ الاحتياطية',
        icon: Icons.folder_open,
        status: _storageStatus,
        onRequest: () => _requestPermission(Permission.storage),
      ),
      _buildPermissionItem(
        title: 'إذن الكاميرا',
        subtitle: 'مطلوب لالتقاط التوقيعات والأختام والشعارات مباشرة',
        icon: Icons.camera_alt_outlined,
        status: _cameraStatus,
        onRequest: () => _requestPermission(Permission.camera),
      ),
      _buildPermissionItem(
        title: 'إذن معرض الصور',
        subtitle: 'مطلوب لاختيار صور الشعار والتوقيع المخزنة على الجهاز',
        icon: Icons.photo_library_outlined,
        status: _photosStatus,
        onRequest: () => _requestPermission(Permission.photos),
      ),
      _buildPermissionItem(
        title: 'إذن الإشعارات والتنبيهات',
        subtitle: 'مطلوب لتنبيهك عند اكتمال تصدير المراسلات أو الاستعادة',
        icon: Icons.notifications_none_outlined,
        status: _notificationStatus,
        onRequest: () => _requestPermission(Permission.notification),
      ),
    ];
  }

  Widget _buildPermissionItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required PermissionStatus status,
    required VoidCallback onRequest,
  }) {
    final isGranted = status.isGranted;
    final isPermanentlyDenied = status.isPermanentlyDenied;

    Color badgeColor = Colors.orange;
    String badgeText = 'غير ممنوح';
    IconData statusIcon = Icons.warning_amber_rounded;

    if (isGranted) {
      badgeColor = Colors.green;
      badgeText = 'ممنوح';
      statusIcon = Icons.check_circle;
    } else if (isPermanentlyDenied) {
      badgeColor = Colors.red;
      badgeText = 'مرفوض بالكامل';
      statusIcon = Icons.cancel;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  child: Icon(icon, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: badgeColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, color: badgeColor, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        badgeText,
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isGranted)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    onPressed: onRequest,
                    child: Text(isPermanentlyDenied ? 'الإعدادات' : 'طلب الإذن'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}