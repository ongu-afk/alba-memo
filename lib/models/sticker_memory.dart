import 'package:cloud_firestore/cloud_firestore.dart';

/// 스티커에 연결된 감정 일기.
///
/// Firestore: users/{uid}/memories/{memoryId}
class StickerMemory {
  const StickerMemory({
    required this.id,
    required this.stickerId,
    required this.screenId,
    required this.emotion,
    this.photoUrl,
    required this.memo,
    required this.createdAt,
  });

  final String id;
  final String stickerId;
  final String screenId;

  /// 이모지 문자열 (예: 😊)
  final String emotion;

  final String? photoUrl;
  final String memo;
  final DateTime createdAt;

  factory StickerMemory.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return StickerMemory(
      id: doc.id,
      stickerId: data['stickerId'] as String,
      screenId: data['screenId'] as String,
      emotion: data['emotion'] as String,
      photoUrl: data['photoUrl'] as String?,
      memo: (data['memo'] as String?) ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore({bool includeCreatedAt = true}) {
    return <String, dynamic>{
      'stickerId': stickerId,
      'screenId': screenId,
      'emotion': emotion,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'memo': memo,
      if (includeCreatedAt) 'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  StickerMemory copyWith({
    String? id,
    String? stickerId,
    String? screenId,
    String? emotion,
    String? photoUrl,
    String? memo,
    DateTime? createdAt,
  }) {
    return StickerMemory(
      id: id ?? this.id,
      stickerId: stickerId ?? this.stickerId,
      screenId: screenId ?? this.screenId,
      emotion: emotion ?? this.emotion,
      photoUrl: photoUrl ?? this.photoUrl,
      memo: memo ?? this.memo,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// 선택 가능한 감정 이모지 목록.
class EmotionOptions {
  EmotionOptions._();

  static const List<String> all = [
    '😊',
    '😢',
    '😡',
    '🥰',
    '😴',
    '😤',
    '🤩',
  ];
}
