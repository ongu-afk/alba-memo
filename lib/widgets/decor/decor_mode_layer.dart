import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/sticker_model.dart';
import '../../providers/memory_provider.dart';
import '../../providers/sticker_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'draggable_sticker.dart';
import 'sticker_palette.dart';
import 'sticker_visual.dart';

/// 하단 바 높이 (꾸미기 버튼 + FAB 영역).
const double kBottomBarHeight = 88;

/// 홈/상세 화면에 스티커·팔레트·하단 바를 올리는 레이어.
class DecorModeLayer extends StatefulWidget {
  const DecorModeLayer({
    super.key,
    required this.screenId,
    required this.child,
    required this.onFabTap,
    this.fabTooltip = '추가',
    this.topOffset = 0,
  });

  final String screenId;
  final Widget child;
  final VoidCallback onFabTap;
  final String fabTooltip;
  final double topOffset;

  @override
  State<DecorModeLayer> createState() => _DecorModeLayerState();
}

class _DecorModeLayerState extends State<DecorModeLayer> {
  Size _canvasSize = Size.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StickerProvider>().loadStickers(widget.screenId);
      context.read<MemoryProvider>().loadMemoriesForScreen(widget.screenId);
    });
  }

  @override
  void deactivate() {
    context.read<StickerProvider>().closePaletteFor(widget.screenId);
    super.deactivate();
  }

  void _closePaletteOnEmptyTap() {
    final provider = context.read<StickerProvider>();
    if (provider.isPaletteOpen(widget.screenId)) {
      provider.closePalette();
      provider.selectSticker(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StickerProvider>();
    final paletteOpen = provider.isPaletteOpen(widget.screenId);
    final allStickers = provider.stickersFor(widget.screenId);
    final brickStickers =
        allStickers.where((s) => s.type.isBrick).toList();
    final foregroundStickers =
        allStickers.where((s) => !s.type.isBrick).toList();

    return Stack(
      children: [
        // 1. 벽돌 스티커 시각 — 콘텐츠 뒤 (터치 불가)
        Positioned(
          top: widget.topOffset,
          left: 0,
          right: 0,
          bottom: kBottomBarHeight,
          child: IgnorePointer(
            child: _StickerDisplayLayer(
              stickers: brickStickers,
              onSizeChanged: (s) => _canvasSize = s,
            ),
          ),
        ),

        // 2. 본문 콘텐츠 (전체 화면 — 커버 포함)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: kBottomBarHeight,
          child: widget.child,
        ),

        // 3. 창문/동물 스티커 — 콘텐츠 위
        Positioned(
          top: widget.topOffset,
          left: 0,
          right: 0,
          bottom: kBottomBarHeight,
          child: _InteractiveStickerLayer(
            stickers: foregroundStickers,
            paletteOpen: paletteOpen,
            onEmptyTap: _closePaletteOnEmptyTap,
            onSizeChanged: (s) => _canvasSize = s,
          ),
        ),

        // 4. 벽돌 스티커 드래그 — 투명 히트 영역 (콘텐츠 위)
        Positioned(
          top: widget.topOffset,
          left: 0,
          right: 0,
          bottom: kBottomBarHeight,
          child: _InteractiveStickerLayer(
            stickers: brickStickers,
            paletteOpen: paletteOpen,
            hideVisual: true,
            onEmptyTap: _closePaletteOnEmptyTap,
            onSizeChanged: (s) => _canvasSize = s,
          ),
        ),

        // 5. 스티커 팔레트
        StickerPalette(
          screenId: widget.screenId,
          canvasSize: _canvasSize,
          bottomInset: kBottomBarHeight,
        ),

        // 6. 하단 바
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _BottomBar(
            paletteOpen: paletteOpen,
            onDecorTap: () => provider.openPalette(widget.screenId),
            onFabTap: widget.onFabTap,
            fabTooltip: widget.fabTooltip,
          ),
        ),
      ],
    );
  }
}

/// 읽기 전용 스티커 표시 (벽돌 뒤 레이어).
class _StickerDisplayLayer extends StatelessWidget {
  const _StickerDisplayLayer({
    required this.stickers,
    required this.onSizeChanged,
  });

  final List<StickerModel> stickers;
  final ValueChanged<Size> onSizeChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        onSizeChanged(Size(constraints.maxWidth, constraints.maxHeight));
        return Stack(
          clipBehavior: Clip.none,
          children: stickers.map((s) {
            return Positioned(
              left: s.x,
              top: s.y,
              child: Transform.rotate(
                angle: s.rotation,
                child: Transform.scale(
                  scale: s.scale,
                  alignment: Alignment.topLeft,
                  child: StickerVisual(type: s.type),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

/// 드래그 가능 스티커 레이어.
class _InteractiveStickerLayer extends StatelessWidget {
  const _InteractiveStickerLayer({
    required this.stickers,
    required this.paletteOpen,
    required this.onEmptyTap,
    required this.onSizeChanged,
    this.hideVisual = false,
  });

  final List<StickerModel> stickers;
  final bool paletteOpen;
  final VoidCallback onEmptyTap;
  final ValueChanged<Size> onSizeChanged;
  final bool hideVisual;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
        onSizeChanged(canvasSize);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (paletteOpen)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: onEmptyTap,
                ),
              ),
            ...stickers.map(
              (s) => DraggableSticker(
                key: ValueKey('${hideVisual ? 'hit' : 'fg'}_${s.id}'),
                sticker: s,
                canvasSize: canvasSize,
                paletteOpen: paletteOpen,
                hideVisual: hideVisual,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.paletteOpen,
    required this.onDecorTap,
    required this.onFabTap,
    required this.fabTooltip,
  });

  final bool paletteOpen;
  final VoidCallback onDecorTap;
  final VoidCallback onFabTap;
  final String fabTooltip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 22, 22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: onDecorTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: paletteOpen ? AppColors.pink : AppColors.navy,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '✏️ 꾸미기',
                style: AppTheme.batang(
                  fontSize: 12,
                  color: paletteOpen ? AppColors.navy : AppColors.background,
                ),
              ),
            ),
          ),
          FloatingActionButton(
            onPressed: onFabTap,
            tooltip: fabTooltip,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.background, width: 3),
            ),
            child: const Icon(Icons.add, size: 26),
          ),
        ],
      ),
    );
  }
}
