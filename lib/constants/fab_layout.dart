import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// 홈 화면 + FAB와 동일한 우하단 여백.
const EdgeInsets kScreenFabPadding = EdgeInsets.fromLTRB(20, 8, 22, 22);

const double kScreenFabRight = 22;
const double kScreenFabBottom = 22;

/// 홈/상세 하단 바의 + FAB와 같은 위치·스타일 FAB.
class ScreenCornerFab extends StatelessWidget {
  const ScreenCornerFab({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Padding(
        padding: kScreenFabPadding,
        child: Align(
          alignment: Alignment.bottomRight,
          child: FloatingActionButton(
            onPressed: onPressed,
            tooltip: tooltip,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.background, width: 3),
            ),
            child: Icon(icon, size: 26),
          ),
        ),
      ),
    );
  }
}
