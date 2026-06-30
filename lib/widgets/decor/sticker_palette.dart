import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/sticker_assets.dart';
import '../../models/sticker_model.dart';
import '../../providers/sticker_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'sticker_visual.dart';

/// 화면 맨 아래에서 올라오는 스티커 팔레트 (showModalBottomSheet 콘텐츠).
class StickerPaletteSheet extends StatelessWidget {
  const StickerPaletteSheet({
    super.key,
    required this.screenId,
    required this.canvasSize,
  });

  final String screenId;
  final Size canvasSize;

  static const List<StickerType> _paletteTypes = StickerAssets.paletteTypes;

  /// 팔레트 아이템 박스 크기 (+ 뱃지 여유 포함).
  static const double _itemSize = 108;
  static const double _listHeight = 144;
  static const double _badgeOverflow = 10;
  static const double _stickerScale = 1.1;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.28,
      minChildSize: 0.18,
      maxChildSize: 0.55,
      builder: (context, scrollController) {
        return Material(
          color: AppColors.white,
          elevation: 16,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.none,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.navy, width: 3),
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.navy.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '🎨 스티커 추가하기',
                  style: AppTheme.batang(fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(top: _badgeOverflow),
                  child: SizedBox(
                    height: _listHeight,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: _paletteTypes.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 16),
                      itemBuilder: (context, i) {
                        final type = _paletteTypes[i];
                        return _PaletteItem(
                          type: type,
                          onTap: () => _addSticker(context, type),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
          scale: screenId == kHomeScreenId ? 1.5 : 1.0,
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
            width: StickerPaletteSheet._itemSize,
            height: StickerPaletteSheet._itemSize,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.navy, width: 2),
            ),
            alignment: Alignment.center,
            child: Transform.scale(
              scale: StickerPaletteSheet._stickerScale,
              child: StickerVisual(type: type),
            ),
          ),
          Positioned(
            top: -6,
            right: -6,
            child: Container(
              width: 20,
              height: 20,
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
                  fontSize: 11,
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
