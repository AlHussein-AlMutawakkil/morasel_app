import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../core/database/db_helper.dart';
import '../models/org_profile.dart';
import '../models/signature_info.dart';
import '../models/letter_template.dart';
import '../models/letter_document.dart';
import '../models/app_settings.dart';

class BackupService {
  static Future<String?> exportBackup() async {
    final db = DBHelper();
    final profile = await db.getOrgProfile();
    final signature = await db.getDefaultSignature();
    final settings = await db.getSettings();
    final templates = await db.getAllTemplates();
    final documents = await db.getAllDocuments();

    final backupData = {
      'version': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'orgProfile': profile.toMap(),
      'signatureInfo': signature?.toMap(),
      'appSettings': settings.toMap(),
      'templates': templates.map((t) => t.toMap()).toList(),
      'documents': documents.map((d) => d.toMap()).toList(),
    };

    final jsonString = jsonEncode(backupData);
    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    final fileName = 'murasil_backup_$dateStr.dat';

    final dir = await getApplicationDocumentsDirectory();
    final backupFile = File(p.join(dir.path, fileName));
    await backupFile.writeAsString(jsonString);

    return backupFile.path;
  }

  static Future<bool> restoreBackupFromFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return false;

      final content = await file.readAsString();
      final Map<String, dynamic> data = jsonDecode(content);

      final db = DBHelper();

      if (data['orgProfile'] != null) {
        final profile = OrgProfile.fromMap(data['orgProfile']);
        await db.saveOrgProfile(profile);
      }

      if (data['signatureInfo'] != null) {
        final sig = SignatureInfo.fromMap(data['signatureInfo']);
        await db.saveSignature(sig);
      }

      if (data['appSettings'] != null) {
        final settings = AppSettings.fromMap(data['appSettings']);
        await db.saveSettings(settings);
      }

      if (data['templates'] != null) {
        final List templatesList = data['templates'];
        for (var tMap in templatesList) {
          final t = LetterTemplate.fromMap(tMap);
          if (t.id != null) {
            final existing = await db.getTemplateById(t.id!);
            if (existing != null) {
              await db.updateTemplate(t);
            } else {
              await db.insertTemplate(t);
            }
          } else {
            await db.insertTemplate(t);
          }
        }
      }

      if (data['documents'] != null) {
        final List docsList = data['documents'];
        for (var dMap in docsList) {
          final d = LetterDocument.fromMap(dMap);
          if (d.id != null) {
            final existing = await db.getDocumentById(d.id!);
            if (existing != null) {
              await db.updateDocument(d);
            } else {
              await db.insertDocument(d);
            }
          } else {
            await db.insertDocument(d);
          }
        }
      }

      return true;
    } catch (e) {
      return false;
    }
  }
}
