import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../models/org_profile.dart';
import '../../models/signature_info.dart';
import '../../models/letter_template.dart';
import '../../models/letter_document.dart';
import '../../models/app_settings.dart';
import '../constants/app_constants.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    final db = await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );

    try {
      await db.execute('ALTER TABLE app_settings ADD COLUMN themeMode TEXT DEFAULT "system"');
    } catch (_) {
      // Column already exists
    }

    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    // Org Profile Table
    await db.execute('''
      CREATE TABLE org_profile (
        id INTEGER PRIMARY KEY,
        stateName TEXT,
        ministryName TEXT,
        orgName TEXT,
        commandName TEXT,
        deptName TEXT,
        address TEXT,
        phone TEXT,
        email TEXT,
        logoPath TEXT,
        stampPath TEXT
      )
    ''');

    // Signature Table
    await db.execute('''
      CREATE TABLE signature_info (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        officerName TEXT,
        rankOrTitle TEXT,
        jobTitle TEXT,
        signatureImagePath TEXT,
        stampImagePath TEXT,
        isDefault INTEGER
      )
    ''');

    // Templates Table
    await db.execute('''
      CREATE TABLE templates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        type TEXT,
        pageSetup TEXT,
        headerRightText TEXT,
        headerCenterText TEXT,
        headerLeftText TEXT,
        defaultSubjectPrefix TEXT,
        showSignature INTEGER,
        showStamp INTEGER,
        isDefault INTEGER,
        createdAt TEXT
      )
    ''');

    // Documents Table
    await db.execute('''
      CREATE TABLE documents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        templateId INTEGER,
        templateName TEXT,
        documentNumber TEXT,
        documentDate TEXT,
        hijriDate TEXT,
        recipient TEXT,
        sender TEXT,
        subject TEXT,
        body TEXT,
        priority TEXT,
        attachmentsText TEXT,
        status TEXT,
        pdfFilePath TEXT,
        createdAt TEXT,
        updatedAt TEXT
      )
    ''');

    // Settings Table
    await db.execute('''
      CREATE TABLE app_settings (
        id INTEGER PRIMARY KEY,
        autoIncrementNumber INTEGER,
        nextDocumentNumber INTEGER,
        defaultPaperSize TEXT,
        enableHijriDate INTEGER,
        autoSaveDrafts INTEGER,
        defaultFontFamily TEXT,
        defaultFontSize REAL,
        themeMode TEXT
      )
    ''');

    // Seed Initial Data
    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    // Seed Org Profile
    final org = OrgProfile(
      id: 1,
      stateName: 'الجمهورية اليُمنية',
      ministryName: 'وزارة الداخلية',
      orgName: 'المؤسسة العامة',
      deptName: 'الإدارة العامة للشؤون الإدارية',
    );
    await db.insert('org_profile', org.toMap());

    // Seed Signature Info
    final sig = SignatureInfo(
      officerName: 'علي بن أحمد',
      rankOrTitle: 'عقيد/',
      jobTitle: 'قائد الإدارة العامة',
      isDefault: true,
    );
    await db.insert('signature_info', sig.toMap());

    // Seed Settings
    final settings = AppSettings(
      id: 1,
      autoIncrementNumber: true,
      nextDocumentNumber: 1,
      defaultPaperSize: 'A4',
      enableHijriDate: true,
      autoSaveDrafts: true,
    );
    await db.insert('app_settings', settings.toMap());

    // Seed Default Templates
    final defaultTemplates = [
      LetterTemplate(
        name: 'مذكرة إدارية',
        type: 'مذكرة إدارية',
        defaultSubjectPrefix: 'الموضوع/',
        isDefault: true,
      ),
      LetterTemplate(
        name: 'خطاب رسمي',
        type: 'خطاب رسمي',
        defaultSubjectPrefix: 'الموضوع:',
        isDefault: false,
      ),
      LetterTemplate(
        name: 'تعميم إداري',
        type: 'تعميم',
        defaultSubjectPrefix: 'تعميم بشأن/',
        isDefault: false,
      ),
      LetterTemplate(
        name: 'إفادة رسمية',
        type: 'إفادة',
        defaultSubjectPrefix: 'إفادة حول/',
        isDefault: false,
      ),
      LetterTemplate(
        name: 'طلب إداري',
        type: 'طلب',
        defaultSubjectPrefix: 'طلب/',
        isDefault: false,
      ),
      LetterTemplate(
        name: 'إشعار رسمية',
        type: 'إشعار',
        defaultSubjectPrefix: 'إشعار بشأن/',
        isDefault: false,
      ),
      LetterTemplate(
        name: 'تقرير إداري',
        type: 'تقرير',
        defaultSubjectPrefix: 'تقرير عن/',
        isDefault: false,
      ),
      LetterTemplate(
        name: 'محضر اجتماع',
        type: 'محضر',
        defaultSubjectPrefix: 'محضر اجتماع رقم/',
        isDefault: false,
      ),
    ];

    for (var t in defaultTemplates) {
      await db.insert('templates', t.toMap());
    }
  }

  // --- CRUD OPERATIONS ---

  // Org Profile
  Future<OrgProfile> getOrgProfile() async {
    final db = await database;
    final maps = await db.query('org_profile', where: 'id = ?', whereArgs: [1]);
    if (maps.isNotEmpty) {
      return OrgProfile.fromMap(maps.first);
    }
    return OrgProfile(id: 1);
  }

  Future<int> saveOrgProfile(OrgProfile profile) async {
    final db = await database;
    return await db.insert(
      'org_profile',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Signature Info
  Future<SignatureInfo?> getDefaultSignature() async {
    final db = await database;
    final maps = await db.query('signature_info', where: 'isDefault = ?', whereArgs: [1]);
    if (maps.isNotEmpty) {
      return SignatureInfo.fromMap(maps.first);
    }
    final all = await db.query('signature_info', limit: 1);
    if (all.isNotEmpty) {
      return SignatureInfo.fromMap(all.first);
    }
    return null;
  }

  Future<int> saveSignature(SignatureInfo sig) async {
    final db = await database;
    if (sig.id != null) {
      return await db.update(
        'signature_info',
        sig.toMap(),
        where: 'id = ?',
        whereArgs: [sig.id],
      );
    } else {
      return await db.insert('signature_info', sig.toMap());
    }
  }

  // Settings
  Future<AppSettings> getSettings() async {
    final db = await database;
    final maps = await db.query('app_settings', where: 'id = ?', whereArgs: [1]);
    if (maps.isNotEmpty) {
      return AppSettings.fromMap(maps.first);
    }
    return AppSettings(id: 1);
  }

  Future<int> saveSettings(AppSettings settings) async {
    final db = await database;
    return await db.insert(
      'app_settings',
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Templates
  Future<List<LetterTemplate>> getAllTemplates() async {
    final db = await database;
    final maps = await db.query('templates', orderBy: 'id ASC');
    return maps.map((m) => LetterTemplate.fromMap(m)).toList();
  }

  Future<LetterTemplate?> getTemplateById(int id) async {
    final db = await database;
    final maps = await db.query('templates', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return LetterTemplate.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertTemplate(LetterTemplate template) async {
    final db = await database;
    return await db.insert('templates', template.toMap());
  }

  Future<int> updateTemplate(LetterTemplate template) async {
    final db = await database;
    return await db.update(
      'templates',
      template.toMap(),
      where: 'id = ?',
      whereArgs: [template.id],
    );
  }

  Future<int> deleteTemplate(int id) async {
    final db = await database;
    return await db.delete('templates', where: 'id = ?', whereArgs: [id]);
  }

  // Documents
  Future<List<LetterDocument>> getAllDocuments({String? statusQuery, String? searchQuery}) async {
    final db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (statusQuery != null && statusQuery.isNotEmpty) {
      whereClause = 'status = ?';
      whereArgs.add(statusQuery);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      if (whereClause.isNotEmpty) {
        whereClause += ' AND (subject LIKE ? OR recipient LIKE ? OR documentNumber LIKE ? OR body LIKE ?)';
      } else {
        whereClause = '(subject LIKE ? OR recipient LIKE ? OR documentNumber LIKE ? OR body LIKE ?)';
      }
      whereArgs.addAll([q, q, q, q]);
    }

    final maps = await db.query(
      'documents',
      where: whereClause.isEmpty ? null : whereClause,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'updatedAt DESC',
    );
    return maps.map((m) => LetterDocument.fromMap(m)).toList();
  }

  Future<LetterDocument?> getDocumentById(int id) async {
    final db = await database;
    final maps = await db.query('documents', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return LetterDocument.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertDocument(LetterDocument doc) async {
    final db = await database;
    return await db.insert('documents', doc.toMap());
  }

  Future<int> updateDocument(LetterDocument doc) async {
    final db = await database;
    return await db.update(
      'documents',
      doc.toMap(),
      where: 'id = ?',
      whereArgs: [doc.id],
    );
  }

  Future<int> deleteDocument(int id) async {
    final db = await database;
    return await db.delete('documents', where: 'id = ?', whereArgs: [id]);
  }

  // Summary statistics for Dashboard
  Future<Map<String, dynamic>> getDashboardStats() async {
    final db = await database;
    final countResult = await db.rawQuery('SELECT COUNT(*) as count FROM documents');
    final count = Sqflite.firstIntValue(countResult) ?? 0;

    final latestResult = await db.query(
      'documents',
      orderBy: 'createdAt DESC',
      limit: 1,
    );

    LetterDocument? latestDoc;
    if (latestResult.isNotEmpty) {
      latestDoc = LetterDocument.fromMap(latestResult.first);
    }

    return {
      'totalCount': count,
      'latestDocument': latestDoc,
    };
  }
}
