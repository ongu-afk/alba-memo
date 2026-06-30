import 'package:flutter/material.dart';

import '../../constants/sticker_assets.dart';
import '../../models/sticker_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// assets/stickers/files/ 이미지 우선, 없으면 코드로 그린다.
class StickerVisual extends StatelessWidget {
  const StickerVisual({
    super.key,
    required this.type,
    this.scale = 1.0,
  });

  final StickerType type;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final size = StickerAssets.sizeFor(type);
    final path = StickerAssets.pathFor(type);

    return Image.asset(
      path,
      width: size.width * scale,
      height: size.height * scale,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) =>
          _FallbackSticker(type: type, scale: scale),
    );
  }
}

class _FallbackSticker extends StatelessWidget {
  const _FallbackSticker({required this.type, required this.scale});

  final StickerType type;
  final double scale;

  @override
  Widget build(BuildContext context) {
    if (type.isWindow) return _WindowStickerFallback(scale: scale);
    return _AnimalStickerFallback(scale: scale);
  }
}

class _WindowStickerFallback extends StatelessWidget {
  const _WindowStickerFallback({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72 * scale,
      height: 96 * scale,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF4D5DA), Color(0xFFF8E4E8)],
        ),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(8 * scale),
          bottom: Radius.circular(4 * scale),
        ),
        border: Border.all(color: const Color(0xFFC99BA5), width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        '창문',
        style: AppTheme.batang(
          fontSize: 10 * scale,
          color: const Color(0xFFA87783),
        ),
      ),
    );
  }
}

class _AnimalStickerFallback extends StatelessWidget {
  const _AnimalStickerFallback({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    final size = 64 * scale;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD2E8DC), Color(0xFFE2F0E8)],
        ),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.mint, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🐾', style: TextStyle(fontSize: 18 * scale)),
          Text(
            '동물',
            style: AppTheme.batang(
              fontSize: 8 * scale,
              color: const Color(0xFF3E8A7A),
            ),
          ),
        ],
      ),
    );
  }
}
