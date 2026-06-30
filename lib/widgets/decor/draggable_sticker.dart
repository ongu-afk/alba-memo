import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/sticker_assets.dart';
import '../../models/sticker_model.dart';
import '../../providers/memory_provider.dart';
import '../../providers/sticker_provider.dart';
import 'emotion_diary_modal.dart';
import 'sticker_visual.dart';

/// 드래그·길게 눌러 삭제 가능한 개별 스티커.
class DraggableSticker extends StatefulWidget {
  const DraggableSticker({
    super.key,
    required this.sticker,
    required this.canvasSize,
    required this.onDelete,
  });

  final StickerModel sticker;
  final Size canvasSize;
  final VoidCallback onDelete;

  @override
  State<DraggableSticker> createState() => _DraggableStickerState();
}

class _DraggableStickerState extends State<DraggableSticker> {
  late double _x;
  late double _y;

  bool _dragging = false;

  static double _stickerW(StickerType type, double scale) =>
      StickerAssets.sizeFor(type).width * scale;
  static double _stickerH(StickerType type, double scale) =>
      StickerAssets.sizeFor(type).height * scale;

  @override
  void initState() {
    super.initState();
    _syncFromModel();
  }

  @override
  void didUpdateWidget(DraggableSticker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sticker.id != widget.sticker.id ||
        oldWidget.sticker.x != widget.sticker.x ||
        oldWidget.sticker.y != widget.sticker.y) {
      _syncFromModel();
    }
  }

  void _syncFromModel() {
    _x = widget.sticker.x;
    _y = widget.sticker.y;
  }

  void _clampPosition() {
    final scale = widget.sticker.scale;
    final w = _stickerW(widget.sticker.type, scale);
    final h = _stickerH(widget.sticker.type, scale);
    final maxX = math.max(0.0, widget.canvasSize.width - w);
    final maxY = math.max(0.0, widget.canvasSize.height - h);
    _x = _x.clamp(0.0, maxX);
    _y = _y.clamp(0.0, maxY);
  }

  Future<void> _persist() async {
    _clampPosition();
    await context.read<StickerProvider>().updateSticker(
          widget.sticker.copyWith(x: _x, y: _y),
        );
  }

  void _onStickerTap() {
    if (_dragging) return;

    if (!widget.sticker.type.supportsEmotionDiary) return;

    final memory =
        context.read<MemoryProvider>().memoryFor(widget.sticker.id);
    showEmotionDiaryModal(
      context,
      sticker: widget.sticker,
      existing: memory,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StickerProvider>();
    final showDelete = provider.deleteTargetId == widget.sticker.id;
    final memory = context.watch<MemoryProvider>().memoryFor(widget.sticker.id);

    return Positioned(
      left: _x,
      top: _y,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onStickerTap,
        onLongPress: () => provider.showDeleteFor(widget.sticker.id),
        onPanStart: (_) {
          _dragging = false;
          provider.clearDeleteTarget();
        },
        onPanUpdate: (details) {
          _dragging = true;
          setState(() {
            _x += details.delta.dx;
            _y += details.delta.dy;
          });
        },
        onPanEnd: (_) {
          _persist();
          Future<void>.delayed(const Duration(milliseconds: 80), () {
            if (mounted) setState(() => _dragging = false);
          });
        },
        onPanCancel: () {
          _persist();
          setState(() => _dragging = false);
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            StickerVisual(
              type: widget.sticker.type,
              scale: widget.sticker.scale,
            ),

            // 감정 뱃지
            if (memory != null && widget.sticker.type.supportsEmotionDiary)
              Positioned(
                top: -6,
                right: -6,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF1B2B6B), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    memory.emotion,
                    style: const TextStyle(fontSize: 13, height: 1),
                  ),
                ),
              ),

            // 길게 누르기 → 삭제 버튼
            if (showDelete)
              Positioned(
                top: -10,
                right: -10,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    provider.clearDeleteTarget();
                    widget.onDelete();
                  },
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '×',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
