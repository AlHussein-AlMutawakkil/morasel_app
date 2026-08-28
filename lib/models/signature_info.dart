class SignatureInfo {
  final int? id;
  final String officerName;
  final String rankOrTitle;
  final String jobTitle;
  final String? signatureImagePath;
  final String? stampImagePath;
  final bool isDefault;

  SignatureInfo({
    this.id,
    this.officerName = '',
    this.rankOrTitle = '',
    this.jobTitle = '',
    this.signatureImagePath,
    this.stampImagePath,
    this.isDefault = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'officerName': officerName,
      'rankOrTitle': rankOrTitle,
      'jobTitle': jobTitle,
      'signatureImagePath': signatureImagePath,
      'stampImagePath': stampImagePath,
      'isDefault': isDefault ? 1 : 0,
    };
  }

  factory SignatureInfo.fromMap(Map<String, dynamic> map) {
    return SignatureInfo(
      id: map['id'],
      officerName: map['officerName'] ?? '',
      rankOrTitle: map['rankOrTitle'] ?? '',
      jobTitle: map['jobTitle'] ?? '',
      signatureImagePath: map['signatureImagePath'],
      stampImagePath: map['stampImagePath'],
      isDefault: (map['isDefault'] ?? 1) == 1,
    );
  }

  SignatureInfo copyWith({
    int? id,
    String? officerName,
    String? rankOrTitle,
    String? jobTitle,
    String? signatureImagePath,
    String? stampImagePath,
    bool? isDefault,
  }) {
    return SignatureInfo(
      id: id ?? this.id,
      officerName: officerName ?? this.officerName,
      rankOrTitle: rankOrTitle ?? this.rankOrTitle,
      jobTitle: jobTitle ?? this.jobTitle,
      signatureImagePath: signatureImagePath ?? this.signatureImagePath,
      stampImagePath: stampImagePath ?? this.stampImagePath,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
