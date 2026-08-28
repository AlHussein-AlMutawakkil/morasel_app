import 'dart:convert';
import 'page_setup.dart';

class LetterTemplate {
  final int? id;
  final String name;
  final String type; // مذكرة إدارية, خطاب رسمي, تعميم, إفادة, طلب, إشعار, تقرير, محضر
  final PageSetup pageSetup;
  final String headerRightText;
  final String headerCenterText;
  final String headerLeftText;
  final String defaultSubjectPrefix;
  final bool showSignature;
  final bool showStamp;
  final bool isDefault;
  final DateTime createdAt;

  LetterTemplate({
    this.id,
    required this.name,
    required this.type,
    PageSetup? pageSetup,
    this.headerRightText = '',
    this.headerCenterText = '',
    this.headerLeftText = '',
    this.defaultSubjectPrefix = 'الموضوع/',
    this.showSignature = true,
    this.showStamp = true,
    this.isDefault = false,
    DateTime? createdAt,
  })  : pageSetup = pageSetup ?? PageSetup(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'pageSetup': jsonEncode(pageSetup.toMap()),
      'headerRightText': headerRightText,
      'headerCenterText': headerCenterText,
      'headerLeftText': headerLeftText,
      'defaultSubjectPrefix': defaultSubjectPrefix,
      'showSignature': showSignature ? 1 : 0,
      'showStamp': showStamp ? 1 : 0,
      'isDefault': isDefault ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory LetterTemplate.fromMap(Map<String, dynamic> map) {
    PageSetup ps;
    if (map['pageSetup'] != null) {
      if (map['pageSetup'] is String) {
        ps = PageSetup.fromMap(jsonDecode(map['pageSetup']));
      } else {
        ps = PageSetup.fromMap(map['pageSetup']);
      }
    } else {
      ps = PageSetup();
    }

    return LetterTemplate(
      id: map['id'],
      name: map['name'] ?? '',
      type: map['type'] ?? 'خطاب رسمي',
      pageSetup: ps,
      headerRightText: map['headerRightText'] ?? '',
      headerCenterText: map['headerCenterText'] ?? '',
      headerLeftText: map['headerLeftText'] ?? '',
      defaultSubjectPrefix: map['defaultSubjectPrefix'] ?? 'الموضوع/',
      showSignature: (map['showSignature'] ?? 1) == 1,
      showStamp: (map['showStamp'] ?? 1) == 1,
      isDefault: (map['isDefault'] ?? 0) == 1,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  LetterTemplate copyWith({
    int? id,
    String? name,
    String? type,
    PageSetup? pageSetup,
    String? headerRightText,
    String? headerCenterText,
    String? headerLeftText,
    String? defaultSubjectPrefix,
    bool? showSignature,
    bool? showStamp,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return LetterTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      pageSetup: pageSetup ?? this.pageSetup,
      headerRightText: headerRightText ?? this.headerRightText,
      headerCenterText: headerCenterText ?? this.headerCenterText,
      headerLeftText: headerLeftText ?? this.headerLeftText,
      defaultSubjectPrefix: defaultSubjectPrefix ?? this.defaultSubjectPrefix,
      showSignature: showSignature ?? this.showSignature,
      showStamp: showStamp ?? this.showStamp,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
