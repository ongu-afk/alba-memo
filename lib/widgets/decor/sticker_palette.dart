import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/sticker_model.dart';
import '../../providers/sticker_provider.dart';
import '../../constants/sticker_assets.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'sticker_visual.dart';

/// 하단 스티커 팔레트 (열릴 때 슬라이드 업).
class StickerPalette extends StatelessWidget {
  const StickerPalette({
    super.key,
    required this.screenId,
    required this.canvasSize,
    required this.bottomInset,
  });

  final String screenId;
  final Size canvasSize;
  final double bottomInset;

  static const List<StickerType> _paletteTypes = StickerAssets.paletteTypes;

  @override
  Widget build(BuildContext context) {
    final paletteOpen =
        context.watch<StickerProvider>().isPaletteOpen(screenId);

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      bottom: paletteOpen ? bottomInset : -(230 + bottomInset),
      left: 0,
      right: 0,
      child: Material(
        color: AppColors.white,
        elevation: 12,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.navy, width: 3),
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.navy.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '🎨 스티커 추가하기',
                style: AppTheme.batang(fontSize: 13),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _paletteTypes.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final type = _paletteTypes[i];
                    return _PaletteItem(
                      type: type,
                      onTap: () => _addSticker(context, type),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addSticker(BuildContext context, StickerType type) async {
    final rng = math.Random();
    final w = canvasSize.width > 0 ? canvasSize.width : 320.0;
    final h = canvasSize.height > 0 ? canvasSize.height : 480.0;
    final x = 40.0 + rng.nextDouble() * (w - 120).clamp(40, 200);
    final y = 80.0 + rng.nextDouble() * (h - 180).clamp(40, 200);

    await context.read<StickerProvider>().addSticker(
          screenId: screenId,
          type: type,
          x: x,
          y: y,
        );
  }
}

class _PaletteItem extends StatelessWidget {
  const _PaletteItem({required this.type, required this.onTap});

  final StickerType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.navy, width: 2),
            ),
            alignment: Alignment.center,
            child: Transform.scale(
              scale: 0.55,
              child: StickerVisual(type: type),
            ),
          ),
          Positioned(
            top: -6,
            right: -6,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.navy,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 2),
              ),
              alignment: Alignment.center,
              child: const Text(
                '+',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  height: 1,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
