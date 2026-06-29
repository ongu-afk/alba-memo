import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/sticker_assets.dart';
import '../../models/sticker_model.dart';
import '../../providers/memory_provider.dart';
import '../../providers/sticker_provider.dart';
import '../../theme/app_colors.dart';
import 'emotion_diary_modal.dart';
import 'sticker_visual.dart';

/// 드래그·핀치·회전이 가능한 개별 스티커.
class DraggableSticker extends StatefulWidget {
  const DraggableSticker({
    super.key,
    required this.sticker,
    required this.canvasSize,
    required this.paletteOpen,
    this.hideVisual = false,
  });

  final StickerModel sticker;
  final Size canvasSize;
  final bool paletteOpen;

  /// true면 히트 영역만 (벽돌 스티커 — 시각은 뒤 레이어에서 렌더).
  final bool hideVisual;

  @override
  State<DraggableSticker> createState() => _DraggableStickerState();
}

class _DraggableStickerState extends State<DraggableSticker> {
  late double _x;
  late double _y;
  late double _scale;
  late double _rotation;

  double _startScale = 1.0;
  double _startRotation = 0.0;
  bool _moved = false;

  static double _stickerW(StickerType type) => StickerAssets.sizeFor(type).width;
  static double _stickerH(StickerType type) => StickerAssets.sizeFor(type).height;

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
        oldWidget.sticker.y != widget.sticker.y ||
        oldWidget.sticker.scale != widget.sticker.scale ||
        oldWidget.sticker.rotation != widget.sticker.rotation) {
      _syncFromModel();
    }
  }

  void _syncFromModel() {
    _x = widget.sticker.x;
    _y = widget.sticker.y;
    _scale = widget.sticker.scale;
    _rotation = widget.sticker.rotation;
  }

  void _clampPosition() {
    final w = _stickerW(widget.sticker.type) * _scale;
    final h = _stickerH(widget.sticker.type) * _scale;
    final maxX = math.max(0.0, widget.canvasSize.width - w);
    final maxY = math.max(0.0, widget.canvasSize.height - h);
    _x = _x.clamp(0.0, maxX);
    _y = _y.clamp(0.0, maxY);
  }

  Future<void> _persist() async {
    _clampPosition();
    final updated = widget.sticker.copyWith(
      x: _x,
      y: _y,
      scale: _scale,
      rotation: _rotation,
    );
    await context.read<StickerProvider>().updateSticker(updated);
  }

  void _syncLocal() {
    _clampPosition();
    context.read<StickerProvider>().updateStickerLocal(
          widget.sticker.copyWith(
            x: _x,
            y: _y,
            scale: _scale,
            rotation: _rotation,
          ),
        );
  }

  void _onStickerTap() {
    if (widget.paletteOpen) {
      context.read<StickerProvider>().selectSticker(widget.sticker.id);
      return;
    }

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
    final selected = provider.selectedStickerId == widget.sticker.id;
    final memory = context.watch<MemoryProvider>().memoryFor(widget.sticker.id);

    return Positioned(
      left: _x,
      top: _y,
      child: Transform.rotate(
        angle: _rotation,
        child: Transform.scale(
          scale: _scale,
          alignment: Alignment.topLeft,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _moved ? null : _onStickerTap,
            onScaleStart: (_) {
              _startScale = _scale;
              _startRotation = _rotation;
              _moved = false;
              if (widget.paletteOpen) {
                provider.selectSticker(widget.sticker.id);
              }
            },
            onScaleUpdate: (details) {
              if (details.focalPointDelta != Offset.zero ||
                  details.scale != 1.0 ||
                  details.rotation != 0.0) {
                _moved = true;
              }
              setState(() {
                _x += details.focalPointDelta.dx;
                _y += details.focalPointDelta.dy;
                _scale = (_startScale * details.scale).clamp(0.4, 3.0);
                _rotation = _startRotation + details.rotation;
              });
              if (widget.hideVisual) _syncLocal();
            },
            onScaleEnd: (_) {
              _persist();
              Future<void>.delayed(const Duration(milliseconds: 100), () {
                if (mounted) setState(() => _moved = false);
              });
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: selected && widget.paletteOpen
                      ? BoxDecoration(
                          border: Border.all(
                            color: AppColors.navy,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        )
                      : null,
                  padding: selected && widget.paletteOpen
                      ? const EdgeInsets.all(4)
                      : EdgeInsets.zero,
                  child: widget.hideVisual
                      ? SizedBox(
                          width: _stickerW(widget.sticker.type),
                          height: _stickerH(widget.sticker.type),
                        )
                      : StickerVisual(type: widget.sticker.type),
                ),

                // 감정 뱃지
                if (!widget.paletteOpen &&
                    memory != null &&
                    widget.sticker.type.supportsEmotionDiary)
                  Positioned(
                    top: -6,
                    right: -6,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.navy, width: 1.5),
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

                // 팔레트 열림 + 선택 시 삭제
                if (selected && widget.paletteOpen)
                  Positioned(
                    top: -10,
                    right: -10,
                    child: GestureDetector(
                      onTap: () => provider.deleteSticker(
                        widget.sticker.id,
                        widget.sticker.screenId,
                      ),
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
                          '×',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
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
        ),
      ),
    );
  }
}
