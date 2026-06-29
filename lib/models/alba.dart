import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class Alba {
  const Alba({
    required this.id,
    required this.name,
    this.coverPhoto,
    required this.startDate,
    required this.themeColor,
    required this.createdAt,
    this.recordCount = 0,
  });

  final String id;
  final String name;

  /// 앱 내부 저장소의 절대 경로. null 이면 플레이스홀더 표시.
  final String? coverPhoto;

  /// "2024.03.15" 형식
  final String startDate;

  /// Color.value (int) 로 저장
  final int themeColor;

  final String createdAt;

  /// DB 조인으로 채워지는 기록 수 (DB 컬럼 아님)
  final int recordCount;

  Color get color => Color(themeColor);

  /// 시작 날짜 표시용: "2024.03~" 형식
  String get startDateShort {
    final parts = startDate.split('.');
    if (parts.length >= 2) return '${parts[0]}.${parts[1]}~';
    return '$startDate~';
  }

  factory Alba.fromMap(Map<String, dynamic> map, {int recordCount = 0}) {
    return Alba(
      id: map['id'] as String,
      name: map['name'] as String,
      coverPhoto: map['cover_photo'] as String?,
      startDate: map['start_date'] as String,
      themeColor: map['theme_color'] as int,
      createdAt: map['created_at'] as String,
      recordCount: recordCount,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'cover_photo': coverPhoto,
      'start_date': startDate,
      'theme_color': themeColor,
      'created_at': createdAt,
    };
  }

  Alba copyWith({
    String? id,
    String? name,
    String? coverPhoto,
    String? startDate,
    int? themeColor,
    String? createdAt,
    int? recordCount,
  }) {
    return Alba(
      id: id ?? this.id,
      name: name ?? this.name,
      coverPhoto: coverPhoto ?? this.coverPhoto,
      startDate: startDate ?? this.startDate,
      themeColor: themeColor ?? this.themeColor,
      createdAt: createdAt ?? this.createdAt,
      recordCount: recordCount ?? this.recordCount,
    );
  }

  /// 기본 테마 색상: 카드 순서에 따라 순환
  static int defaultThemeColor(int index) {
    return AppColors.cardThemes[index % AppColors.cardThemes.length].value;
  }
}
