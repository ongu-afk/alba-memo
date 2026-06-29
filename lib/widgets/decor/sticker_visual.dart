import 'package:flutter/material.dart';

import '../../constants/sticker_assets.dart';
import '../../models/sticker_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// assets/stickers/files/ 이미지 우선, 없으면 코드로 그린다.
class StickerVisual extends StatelessWidget {
  const StickerVisual({super.key, required this.type});

  final StickerType type;

  @override
  Widget build(BuildContext context) {
    final size = StickerAssets.sizeFor(type);
    final path = StickerAssets.pathFor(type);

    if (path.isNotEmpty) {
      return Image.asset(
        path,
        width: size.width,
        height: size.height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, __, ___) => _FallbackSticker(type: type),
      );
    }

    return _FallbackSticker(type: type);
  }
}

class _FallbackSticker extends StatelessWidget {
  const _FallbackSticker({required this.type});

  final StickerType type;

  @override
  Widget build(BuildContext context) {
    if (type.isWindow) return const _WindowStickerFallback();
    if (type.isCharacter) return const _AnimalStickerFallback();
    return _BrickStickerFallback(colorKey: _brickColorKey(type));
  }

  String _brickColorKey(StickerType type) {
    switch (type) {
      case StickerType.brickYellow:
        return 'yellow';
      case StickerType.brickBlue:
        return 'blue';
      case StickerType.brickGreen:
        return 'green';
      default:
        return 'pink';
    }
  }
}

class _WindowStickerFallback extends StatelessWidget {
  const _WindowStickerFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 96,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF4D5DA), Color(0xFFF8E4E8)],
        ),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(8),
          bottom: Radius.circular(4),
        ),
        border: Border.all(color: const Color(0xFFC99BA5), width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        '창문',
        style: AppTheme.batang(fontSize: 10, color: const Color(0xFFA87783)),
      ),
    );
  }
}

class _AnimalStickerFallback extends StatelessWidget {
  const _AnimalStickerFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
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
          const Text('🐾', style: TextStyle(fontSize: 18)),
          Text(
            '동물',
            style: AppTheme.batang(fontSize: 8, color: const Color(0xFF3E8A7A)),
          ),
        ],
      ),
    );
  }
}

class _BrickStickerFallback extends StatelessWidget {
  const _BrickStickerFallback({required this.colorKey});

  final String colorKey;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.brickColors[colorKey]!;
    return SizedBox(
      width: 54,
      height: 24,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              _brick(colors[0]),
              const SizedBox(width: 2),
              _brick(colors[1]),
            ],
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Row(
              children: [
                _brick(colors[0]),
                const SizedBox(width: 2),
                _brick(colors[1]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _brick(Color color) {
    return Container(
      width: 22,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
