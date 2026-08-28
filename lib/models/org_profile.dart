class OrgProfile {
  final int id;
  final String stateName;
  final String ministryName;
  final String orgName;
  final String commandName;
  final String deptName;
  final String address;
  final String phone;
  final String email;
  final String? logoPath;
  final String? stampPath;

  OrgProfile({
    this.id = 1,
    this.stateName = '',
    this.ministryName = '',
    this.orgName = '',
    this.commandName = '',
    this.deptName = '',
    this.address = '',
    this.phone = '',
    this.email = '',
    this.logoPath,
    this.stampPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'stateName': stateName,
      'ministryName': ministryName,
      'orgName': orgName,
      'commandName': commandName,
      'deptName': deptName,
      'address': address,
      'phone': phone,
      'email': email,
      'logoPath': logoPath,
      'stampPath': stampPath,
    };
  }

  factory OrgProfile.fromMap(Map<String, dynamic> map) {
    return OrgProfile(
      id: map['id'] ?? 1,
      stateName: map['stateName'] ?? '',
      ministryName: map['ministryName'] ?? '',
      orgName: map['orgName'] ?? '',
      commandName: map['commandName'] ?? '',
      deptName: map['deptName'] ?? '',
      address: map['address'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      logoPath: map['logoPath'],
      stampPath: map['stampPath'],
    );
  }

  OrgProfile copyWith({
    int? id,
    String? stateName,
    String? ministryName,
    String? orgName,
    String? commandName,
    String? deptName,
    String? address,
    String? phone,
    String? email,
    String? logoPath,
    String? stampPath,
  }) {
    return OrgProfile(
      id: id ?? this.id,
      stateName: stateName ?? this.stateName,
      ministryName: ministryName ?? this.ministryName,
      orgName: orgName ?? this.orgName,
      commandName: commandName ?? this.commandName,
      deptName: deptName ?? this.deptName,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      logoPath: logoPath ?? this.logoPath,
      stampPath: stampPath ?? this.stampPath,
    );
  }
}
