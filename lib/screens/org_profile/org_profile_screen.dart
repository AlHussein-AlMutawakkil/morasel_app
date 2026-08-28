import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../providers/org_profile_provider.dart';
import '../../models/signature_info.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/app_drawer.dart';

class OrgProfileScreen extends StatefulWidget {
  const OrgProfileScreen({super.key});

  @override
  State<OrgProfileScreen> createState() => _OrgProfileScreenState();
}

class _OrgProfileScreenState extends State<OrgProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _stateNameCtrl;
  late TextEditingController _ministryNameCtrl;
  late TextEditingController _orgNameCtrl;
  late TextEditingController _commandNameCtrl;
  late TextEditingController _deptNameCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;

  late TextEditingController _officerNameCtrl;
  late TextEditingController _rankOrTitleCtrl;
  late TextEditingController _jobTitleCtrl;

  String? _logoPath;
  String? _stampPath;
  String? _signaturePath;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<OrgProfileProvider>(context, listen: false);
    final profile = provider.profile;
    final sig = provider.signature;

    _stateNameCtrl = TextEditingController(text: profile.stateName);
    _ministryNameCtrl = TextEditingController(text: profile.ministryName);
    _orgNameCtrl = TextEditingController(text: profile.orgName);
    _commandNameCtrl = TextEditingController(text: profile.commandName);
    _deptNameCtrl = TextEditingController(text: profile.deptName);
    _addressCtrl = TextEditingController(text: profile.address);
    _phoneCtrl = TextEditingController(text: profile.phone);
    _emailCtrl = TextEditingController(text: profile.email);

    _officerNameCtrl = TextEditingController(text: sig?.officerName ?? '');
    _rankOrTitleCtrl = TextEditingController(text: sig?.rankOrTitle ?? '');
    _jobTitleCtrl = TextEditingController(text: sig?.jobTitle ?? '');

    _logoPath = profile.logoPath;
    _stampPath = profile.stampPath ?? sig?.stampImagePath;
    _signaturePath = sig?.signatureImagePath;
  }

  @override
  void dispose() {
    _stateNameCtrl.dispose();
    _ministryNameCtrl.dispose();
    _orgNameCtrl.dispose();
    _commandNameCtrl.dispose();
    _deptNameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _officerNameCtrl.dispose();
    _rankOrTitleCtrl.dispose();
    _jobTitleCtrl.dispose();
    super.dispose();
  }

  Future<String?> _pickAndSaveImage(String type) async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(appDir.path, 'murasil_assets'));
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }
      final ext = p.extension(picked.path);
      final newPath = p.join(imagesDir.path, '${type}_${DateTime.now().millisecondsSinceEpoch}$ext');
      await File(picked.path).copy(newPath);
      return newPath;
    }
    return null;
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<OrgProfileProvider>(context, listen: false);

      final updatedProfile = provider.profile.copyWith(
        stateName: _stateNameCtrl.text.trim(),
        ministryName: _ministryNameCtrl.text.trim(),
        orgName: _orgNameCtrl.text.trim(),
        commandName: _commandNameCtrl.text.trim(),
        deptName: _deptNameCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        logoPath: _logoPath,
        stampPath: _stampPath,
      );

      final updatedSig = (provider.signature ?? SignatureInfo()).copyWith(
        officerName: _officerNameCtrl.text.trim(),
        rankOrTitle: _rankOrTitleCtrl.text.trim(),
        jobTitle: _jobTitleCtrl.text.trim(),
        signatureImagePath: _signaturePath,
        stampImagePath: _stampPath,
      );

      await provider.updateProfile(updatedProfile);
      await provider.updateSignature(updatedSig);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ بيانات النموذج والهوية بنجاح'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعداد النموذج وبيانات الجهة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _save,
          ),
        ],
      ),
      drawer: const AppDrawer(currentRoute: 'org_profile'),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo & Images Picker Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الشعار والتوقيع والختم',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildImagePickerItem(
                            title: 'الشعار',
                            imagePath: _logoPath,
                            onPick: () async {
                              final path = await _pickAndSaveImage('logo');
                              if (path != null) setState(() => _logoPath = path);
                            },
                          ),
                          _buildImagePickerItem(
                            title: 'التوقيع',
                            imagePath: _signaturePath,
                            onPick: () async {
                              final path = await _pickAndSaveImage('signature');
                              if (path != null) setState(() => _signaturePath = path);
                            },
                          ),
                          _buildImagePickerItem(
                            title: 'الختم',
                            imagePath: _stampPath,
                            onPick: () async {
                              final path = await _pickAndSaveImage('stamp');
                              if (path != null) setState(() => _stampPath = path);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Org Header Details Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'بيانات رأس المراسلة (الهيكل التنظيمي)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _stateNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'اسم الدولة (مثال: الجمهورية اليمنية)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _ministryNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'اسم الوزارة (مثال: وزارة الداخلية)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _orgNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'اسم المؤسسة/الجهة (مثال: الإدارة العامة)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _commandNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'اسم القيادة (اختياري)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _deptNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'اسم الإدارة/القسم (مثال: الشؤون الإدارية)',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Signature Details Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'بيانات التوقيع والمسؤول',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _jobTitleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'المسمى الوظيفي (مثال: مدير عام الإدارة)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: TextFormField(
                              controller: _rankOrTitleCtrl,
                              decoration: const InputDecoration(
                                labelText: 'الرتبة/اللقب (عقيد/د.)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _officerNameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'اسم المسؤول (مثال: أحمد علي)',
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

              // Contact & Footer Details Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'بيانات العنوان والتواصل (تذييل الصفحة)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _addressCtrl,
                        decoration: const InputDecoration(
                          labelText: 'العنوان الرسمي',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _phoneCtrl,
                              decoration: const InputDecoration(
                                labelText: 'رقم الهاتف',
                              ),
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _emailCtrl,
                              decoration: const InputDecoration(
                                labelText: 'البريد الإلكتروني',
                              ),
                              keyboardType: TextInputType.emailAddress,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('حفظ البيانات والتغييرات'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePickerItem({
    required String title,
    required String? imagePath,
    required VoidCallback onPick,
  }) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onPick,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border, width: 2),
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade100,
            ),
            child: imagePath != null && File(imagePath).existsSync()
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      File(imagePath),
                      fit: BoxFit.cover,
                    ),
                  )
                : const Icon(Icons.add_a_photo_outlined,
                    color: AppColors.primary, size: 30),
          ),
        ),
      ],
    );
  }
}
