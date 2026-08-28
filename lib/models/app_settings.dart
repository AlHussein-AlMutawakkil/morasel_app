class AppSettings {
  final int id;
  final bool autoIncrementNumber;
  final int nextDocumentNumber;
  final String defaultPaperSize; // A4
  final bool enableHijriDate;
  final bool autoSaveDrafts;
  final String defaultFontFamily;
  final double defaultFontSize;

  AppSettings({
    this.id = 1,
    this.autoIncrementNumber = true,
    this.nextDocumentNumber = 1,
    this.defaultPaperSize = 'A4',
    this.enableHijriDate = true,
    this.autoSaveDrafts = true,
    this.defaultFontFamily = 'Cairo',
    this.defaultFontSize = 14.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'autoIncrementNumber': autoIncrementNumber ? 1 : 0,
      'nextDocumentNumber': nextDocumentNumber,
      'defaultPaperSize': defaultPaperSize,
      'enableHijriDate': enableHijriDate ? 1 : 0,
      'autoSaveDrafts': autoSaveDrafts ? 1 : 0,
      'defaultFontFamily': defaultFontFamily,
      'defaultFontSize': defaultFontSize,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      id: map['id'] ?? 1,
      autoIncrementNumber: (map['autoIncrementNumber'] ?? 1) == 1,
      nextDocumentNumber: map['nextDocumentNumber'] ?? 1,
      defaultPaperSize: map['defaultPaperSize'] ?? 'A4',
      enableHijriDate: (map['enableHijriDate'] ?? 1) == 1,
      autoSaveDrafts: (map['autoSaveDrafts'] ?? 1) == 1,
      defaultFontFamily: map['defaultFontFamily'] ?? 'Cairo',
      defaultFontSize: (map['defaultFontSize'] as num?)?.toDouble() ?? 14.0,
    );
  }

  AppSettings copyWith({
    int? id,
    bool? autoIncrementNumber,
    int? nextDocumentNumber,
    String? defaultPaperSize,
    bool? enableHijriDate,
    bool? autoSaveDrafts,
    String? defaultFontFamily,
    double? defaultFontSize,
  }) {
    return AppSettings(
      id: id ?? this.id,
      autoIncrementNumber: autoIncrementNumber ?? this.autoIncrementNumber,
      nextDocumentNumber: nextDocumentNumber ?? this.nextDocumentNumber,
      defaultPaperSize: defaultPaperSize ?? this.defaultPaperSize,
      enableHijriDate: enableHijriDate ?? this.enableHijriDate,
      autoSaveDrafts: autoSaveDrafts ?? this.autoSaveDrafts,
      defaultFontFamily: defaultFontFamily ?? this.defaultFontFamily,
      defaultFontSize: defaultFontSize ?? this.defaultFontSize,
    );
  }
}
