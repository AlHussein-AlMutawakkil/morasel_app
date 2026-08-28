class LetterDocument {
  final int? id;
  final int templateId;
  final String templateName;
  final String documentNumber;
  final String documentDate; // Gregorian
  final String? hijriDate;
  final String recipient;
  final String sender;
  final String subject;
  final String body;
  final String priority; // عادية, عاجلة, عاجلة جداً, سرية
  final String attachmentsText;
  final String status; // draft, saved, pdfGenerated, printed
  final String? pdfFilePath;
  final DateTime createdAt;
  final DateTime updatedAt;

  LetterDocument({
    this.id,
    required this.templateId,
    required this.templateName,
    required this.documentNumber,
    required this.documentDate,
    this.hijriDate,
    required this.recipient,
    required this.sender,
    required this.subject,
    required this.body,
    this.priority = 'عادية',
    this.attachmentsText = '',
    this.status = 'draft',
    this.pdfFilePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'templateId': templateId,
      'templateName': templateName,
      'documentNumber': documentNumber,
      'documentDate': documentDate,
      'hijriDate': hijriDate,
      'recipient': recipient,
      'sender': sender,
      'subject': subject,
      'body': body,
      'priority': priority,
      'attachmentsText': attachmentsText,
      'status': status,
      'pdfFilePath': pdfFilePath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory LetterDocument.fromMap(Map<String, dynamic> map) {
    return LetterDocument(
      id: map['id'],
      templateId: map['templateId'] ?? 0,
      templateName: map['templateName'] ?? 'خطاب',
      documentNumber: map['documentNumber'] ?? '',
      documentDate: map['documentDate'] ?? '',
      hijriDate: map['hijriDate'],
      recipient: map['recipient'] ?? '',
      sender: map['sender'] ?? '',
      subject: map['subject'] ?? '',
      body: map['body'] ?? '',
      priority: map['priority'] ?? 'عادية',
      attachmentsText: map['attachmentsText'] ?? '',
      status: map['status'] ?? 'draft',
      pdfFilePath: map['pdfFilePath'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  LetterDocument copyWith({
    int? id,
    int? templateId,
    String? templateName,
    String? documentNumber,
    String? documentDate,
    String? hijriDate,
    String? recipient,
    String? sender,
    String? subject,
    String? body,
    String? priority,
    String? attachmentsText,
    String? status,
    String? pdfFilePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LetterDocument(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      templateName: templateName ?? this.templateName,
      documentNumber: documentNumber ?? this.documentNumber,
      documentDate: documentDate ?? this.documentDate,
      hijriDate: hijriDate ?? this.hijriDate,
      recipient: recipient ?? this.recipient,
      sender: sender ?? this.sender,
      subject: subject ?? this.subject,
      body: body ?? this.body,
      priority: priority ?? this.priority,
      attachmentsText: attachmentsText ?? this.attachmentsText,
      status: status ?? this.status,
      pdfFilePath: pdfFilePath ?? this.pdfFilePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
