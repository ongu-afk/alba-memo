import 'package:flutter/material.dart';

/// 앱 전역 색상 팔레트.
///
/// HTML 시안(alba_app_final_1.html)의 색감을 그대로 옮겨온 값들이다.
class AppColors {
  AppColors._();

  /// 배경: 크림색
  static const Color background = Color(0xFFF5EFE0);

  /// 폰 내부 카드/표면 배경 (시안의 .phone 배경)
  static const Color surface = Color(0xFFFAF4E4);

  /// 메인: 네이비
  static const Color navy = Color(0xFF1B2B6B);

  /// 네이비 버튼 그림자용 진한 네이비 (.save-btn box-shadow)
  static const Color navyShadow = Color(0xFF0F1A4A);

  /// 포인트1: 파스텔 핑크
  static const Color pink = Color(0xFFF4B5C0);

  /// 포인트2: 옐로우
  static const Color yellow = Color(0xFFF5D547);

  /// 포인트3: 민트 그린
  static const Color mint = Color(0xFF5BB5A2);

  /// 새 알바 테마 색상 선택지 다섯 번째 (.color-dot:nth-child(5))
  static const Color orange = Color(0xFFE89A6E);

  /// 흰색 표면 (검색창, 입력창, 메모 박스 등)
  static const Color white = Color(0xFFFFFFFF);

  /// 알바 카드에 순환 적용되는 테마 색상.
  /// 시안 순서: 네이비 → 핑크 → 옐로우 → 민트.
  static const List<Color> cardThemes = <Color>[
    navy,
    pink,
    yellow,
    mint,
  ];

  /// 새 알바 추가 화면의 테마 색상 선택지.
  static const List<Color> themeChoices = <Color>[
    navy,
    pink,
    yellow,
    mint,
    orange,
  ];

  /// 주어진 배경색 위에 올라갈 전경(글자) 색을 반환한다.
  /// 네이비 배경에는 크림색 글자, 밝은 포인트 색에는 네이비 글자.
  static Color onColor(Color background) {
    return background == navy ? AppColors.background : navy;
  }

  /// 벽돌 스티커 색상 (밝은 톤 / 어두운 톤 번갈아 표시)
  static const Map<String, List<Color>> brickColors = <String, List<Color>>{
    'pink': <Color>[Color(0xFFF8E4E8), Color(0xFFF4D5DA)],
    'blue': <Color>[Color(0xFFE5EBF6), Color(0xFFD6DFF0)],
    'yellow': <Color>[Color(0xFFFCF1D0), Color(0xFFF8E8B8)],
    'green': <Color>[Color(0xFFE2F0E8), Color(0xFFD2E8DC)],
  };
}
