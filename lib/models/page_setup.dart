class PageSetup {
  final String paperSize; // A4, Letter
  final String orientation; // Portrait, Landscape
  final double marginTop;
  final double marginBottom;
  final double marginLeft;
  final double marginRight;
  final bool borderEnabled;
  final bool borderFull;
  final bool borderRight;
  final bool borderCenter;
  final bool borderLeft;
  final double borderWidth;
  final double borderMargin;

  PageSetup({
    this.paperSize = 'A4',
    this.orientation = 'Portrait',
    this.marginTop = 20.0,
    this.marginBottom = 20.0,
    this.marginLeft = 20.0,
    this.marginRight = 20.0,
    this.borderEnabled = true,
    this.borderFull = true,
    this.borderRight = false,
    this.borderCenter = false,
    this.borderLeft = false,
    this.borderWidth = 1.5,
    this.borderMargin = 10.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'paperSize': paperSize,
      'orientation': orientation,
      'marginTop': marginTop,
      'marginBottom': marginBottom,
      'marginLeft': marginLeft,
      'marginRight': marginRight,
      'borderEnabled': borderEnabled ? 1 : 0,
      'borderFull': borderFull ? 1 : 0,
      'borderRight': borderRight ? 1 : 0,
      'borderCenter': borderCenter ? 1 : 0,
      'borderLeft': borderLeft ? 1 : 0,
      'borderWidth': borderWidth,
      'borderMargin': borderMargin,
    };
  }

  factory PageSetup.fromMap(Map<String, dynamic> map) {
    return PageSetup(
      paperSize: map['paperSize'] ?? 'A4',
      orientation: map['orientation'] ?? 'Portrait',
      marginTop: (map['marginTop'] as num?)?.toDouble() ?? 20.0,
      marginBottom: (map['marginBottom'] as num?)?.toDouble() ?? 20.0,
      marginLeft: (map['marginLeft'] as num?)?.toDouble() ?? 20.0,
      marginRight: (map['marginRight'] as num?)?.toDouble() ?? 20.0,
      borderEnabled: (map['borderEnabled'] ?? 1) == 1,
      borderFull: (map['borderFull'] ?? 1) == 1,
      borderRight: (map['borderRight'] ?? 0) == 1,
      borderCenter: (map['borderCenter'] ?? 0) == 1,
      borderLeft: (map['borderLeft'] ?? 0) == 1,
      borderWidth: (map['borderWidth'] as num?)?.toDouble() ?? 1.5,
      borderMargin: (map['borderMargin'] as num?)?.toDouble() ?? 10.0,
    );
  }

  PageSetup copyWith({
    String? paperSize,
    String? orientation,
    double? marginTop,
    double? marginBottom,
    double? marginLeft,
    double? marginRight,
    bool? borderEnabled,
    bool? borderFull,
    bool? borderRight,
    bool? borderCenter,
    bool? borderLeft,
    double? borderWidth,
    double? borderMargin,
  }) {
    return PageSetup(
      paperSize: paperSize ?? this.paperSize,
      orientation: orientation ?? this.orientation,
      marginTop: marginTop ?? this.marginTop,
      marginBottom: marginBottom ?? this.marginBottom,
      marginLeft: marginLeft ?? this.marginLeft,
      marginRight: marginRight ?? this.marginRight,
      borderEnabled: borderEnabled ?? this.borderEnabled,
      borderFull: borderFull ?? this.borderFull,
      borderRight: borderRight ?? this.borderRight,
      borderCenter: borderCenter ?? this.borderCenter,
      borderLeft: borderLeft ?? this.borderLeft,
      borderWidth: borderWidth ?? this.borderWidth,
      borderMargin: borderMargin ?? this.borderMargin,
    );
  }
}
