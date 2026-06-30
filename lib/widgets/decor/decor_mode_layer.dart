import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/fab_layout.dart';
import '../../models/sticker_model.dart';
import '../../providers/memory_provider.dart';
import '../../providers/sticker_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'draggable_sticker.dart';
import 'sticker_palette.dart';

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

  Future<void> _onDecorTap() async {
    final provider = context.read<StickerProvider>();
    if (provider.isPaletteOpen(widget.screenId)) return;

    provider.clearDeleteTarget();
    provider.openPalette(widget.screenId);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.25),
      builder: (_) => StickerPaletteSheet(
        screenId: widget.screenId,
        canvasSize: _canvasSize,
      ),
    );

    if (mounted) {
      provider.closePalette();
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('[DecorModeLayer] build screenId=${widget.screenId}');
    final provider = context.watch<StickerProvider>();
    final paletteOpen = provider.isPaletteOpen(widget.screenId);

    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(
            color: AppColors.background,
            child: const SizedBox.expand(),
          ),
        ),

        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: kBottomBarHeight,
          child: widget.child,
        ),

        // 스티커 레이어 — 항상 드래그/삭제 가능, 빈 영역은 터치 통과
        Positioned(
          top: widget.topOffset,
          left: 0,
          right: 0,
          bottom: kBottomBarHeight,
          child: _InteractiveStickerLayer(
            screenId: widget.screenId,
            onSizeChanged: (s) => _canvasSize = s,
          ),
        ),

        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _BottomBar(
            paletteOpen: paletteOpen,
            onDecorTap: _onDecorTap,
            onFabTap: widget.onFabTap,
            fabTooltip: widget.fabTooltip,
          ),
        ),
      ],
    );
  }
}

class _InteractiveStickerLayer extends StatefulWidget {
  const _InteractiveStickerLayer({
    required this.screenId,
    required this.onSizeChanged,
  });

  final String screenId;
  final ValueChanged<Size> onSizeChanged;

  @override
  State<_InteractiveStickerLayer> createState() =>
      _InteractiveStickerLayerState();
}

class _InteractiveStickerLayerState extends State<_InteractiveStickerLayer> {
  List<StickerModel> _stickers = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncFromProvider();
  }

  void _syncFromProvider() {
    final fromProvider =
        context.read<StickerProvider>().stickersFor(widget.screenId);
    _stickers = List<StickerModel>.from(fromProvider);
  }

  Future<void> _deleteSticker(String id) async {
    await context
        .read<StickerProvider>()
        .deleteSticker(id, widget.screenId);
    if (!mounted) return;
    setState(() {
      _stickers.removeWhere((s) => s.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final fromProvider =
        context.watch<StickerProvider>().stickersFor(widget.screenId);
    if (_stickers.length != fromProvider.length ||
        !_sameStickerIds(_stickers, fromProvider)) {
      _stickers = List<StickerModel>.from(fromProvider);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
        widget.onSizeChanged(canvasSize);
        return Stack(
          clipBehavior: Clip.none,
          children: _stickers.map(
            (s) => DraggableSticker(
              key: ValueKey(s.id),
              sticker: s,
              canvasSize: canvasSize,
              onDelete: () => _deleteSticker(s.id),
            ),
          ).toList(),
        );
      },
    );
  }

  bool _sameStickerIds(List<StickerModel> a, List<StickerModel> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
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
      color: AppColors.background,
      padding: kScreenFabPadding,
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
