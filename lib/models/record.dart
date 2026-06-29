class Record {
  const Record({
    required this.id,
    required this.albaId,
    this.photo,
    required this.title,
    required this.category,
    this.memo = '',
    required this.createdAt,
  });

  final String id;
  final String albaId;

  /// 앱 내부 저장소의 절대 경로. null 이면 플레이스홀더 표시.
  final String? photo;

  final String title;

  /// 예: "음료", "청소", "규칙"
  final String category;

  final String memo;

  /// ISO 8601: "2024-05-10T14:32:00"
  final String createdAt;

  /// "2024.05.10" 형식
  String get dateDisplay {
    try {
      final dt = DateTime.parse(createdAt);
      return '${dt.year}.${dt.month.toString().padLeft(2, '0')}.${dt.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return createdAt;
    }
  }

  factory Record.fromMap(Map<String, dynamic> map) {
    return Record(
      id: map['id'] as String,
      albaId: map['alba_id'] as String,
      photo: map['photo'] as String?,
      title: map['title'] as String,
      category: map['category'] as String,
      memo: (map['memo'] as String?) ?? '',
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'alba_id': albaId,
      'photo': photo,
      'title': title,
      'category': category,
      'memo': memo,
      'created_at': createdAt,
    };
  }

  Record copyWith({
    String? id,
    String? albaId,
    String? photo,
    String? title,
    String? category,
    String? memo,
    String? createdAt,
  }) {
    return Record(
      id: id ?? this.id,
      albaId: albaId ?? this.albaId,
      photo: photo ?? this.photo,
      title: title ?? this.title,
      category: category ?? this.category,
      memo: memo ?? this.memo,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
