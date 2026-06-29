import 'package:flutter/material.dart';

import '../models/sticker_model.dart';

/// assets/stickers/files/ 이미지 매핑
class StickerAssets {
  StickerAssets._();

  static const String _dir = 'assets/stickers/files';

  static String pathFor(StickerType type) {
    switch (type) {
      case StickerType.window:
      case StickerType.windowPink:
        return '$_dir/window_pink.png';
      case StickerType.windowArch:
        return '$_dir/window_arch.png';
      case StickerType.windowNavy:
        return '$_dir/window_navy.png';
      case StickerType.windowSky:
        return '$_dir/window_sky.png';
      case StickerType.animal:
      case StickerType.charCat:
        return '$_dir/char_cat.png';
      case StickerType.charOwl:
        return '$_dir/char_owl.png';
      case StickerType.charRabbit:
        return '$_dir/char_rabbit.png';
      case StickerType.charTeal:
        return '$_dir/char_teal.png';
      case StickerType.brickPink:
      case StickerType.brickYellow:
      case StickerType.brickBlue:
      case StickerType.brickGreen:
        return '';
    }
  }

  static bool hasAssetImage(StickerType type) => pathFor(type).isNotEmpty;

  static Size sizeFor(StickerType type) {
    if (type.isWindow) return const Size(72, 96);
    if (type.isCharacter) return const Size(64, 64);
    return const Size(54, 24);
  }

  /// 팔레트에 표시할 스티커 목록
  static const List<StickerType> paletteTypes = [
    StickerType.windowArch,
    StickerType.windowNavy,
    StickerType.windowPink,
    StickerType.windowSky,
    StickerType.charCat,
    StickerType.charOwl,
    StickerType.charRabbit,
    StickerType.charTeal,
    StickerType.brickPink,
    StickerType.brickYellow,
    StickerType.brickBlue,
    StickerType.brickGreen,
  ];
}
