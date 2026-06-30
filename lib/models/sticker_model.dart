/// 스티커 종류
enum StickerType {
  /// (구버전 DB 호환)
  window,
  animal,

  windowArch,
  windowNavy,
  windowPink,
  windowSky,

  charCat,
  charOwl,
  charRabbit,
  charTeal;

  String get dbValue => name;

  static StickerType fromDb(String value) {
    switch (value) {
      case 'window':
        return StickerType.windowPink;
      case 'animal':
        return StickerType.charCat;
    }
    if (value.startsWith('brick')) {
      return StickerType.windowPink;
    }
    return StickerType.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => StickerType.windowPink,
    );
  }

  bool get supportsEmotionDiary => isWindow || isCharacter;

  bool get isWindow =>
      this == StickerType.window ||
      this == StickerType.windowArch ||
      this == StickerType.windowNavy ||
      this == StickerType.windowPink ||
      this == StickerType.windowSky;

  bool get isCharacter =>
      this == StickerType.animal ||
      this == StickerType.charCat ||
      this == StickerType.charOwl ||
      this == StickerType.charRabbit ||
      this == StickerType.charTeal;
}

class StickerModel {
  const StickerModel({
    required this.id,
    required this.screenId,
    required this.type,
    required this.x,
    required this.y,
    this.scale = 1.0,
    this.rotation = 0.0,
  });

  final String id;
  final String screenId;
  final StickerType type;
  final double x;
  final double y;
  final double scale;
  final double rotation;

  factory StickerModel.fromMap(Map<String, dynamic> map) {
    return StickerModel(
      id: map['id'] as String,
      screenId: map['screen_id'] as String,
      type: StickerType.fromDb(map['type'] as String),
      x: (map['x'] as num).toDouble(),
      y: (map['y'] as num).toDouble(),
      scale: (map['scale'] as num?)?.toDouble() ?? 1.0,
      rotation: (map['rotation'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'screen_id': screenId,
      'type': type.dbValue,
      'x': x,
      'y': y,
      'scale': scale,
      'rotation': rotation,
    };
  }

  StickerModel copyWith({
    String? id,
    String? screenId,
    StickerType? type,
    double? x,
    double? y,
    double? scale,
    double? rotation,
  }) {
    return StickerModel(
      id: id ?? this.id,
      screenId: screenId ?? this.screenId,
      type: type ?? this.type,
      x: x ?? this.x,
      y: y ?? this.y,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
    );
  }
}
