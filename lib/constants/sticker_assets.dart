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
    }
  }

  static Size sizeFor(StickerType type) {
    if (type.isWindow) return const Size(72, 96);
    return const Size(64, 64);
  }

  static const List<StickerType> paletteTypes = [
    StickerType.windowArch,
    StickerType.windowNavy,
    StickerType.windowPink,
    StickerType.windowSky,
    StickerType.charCat,
    StickerType.charOwl,
    StickerType.charRabbit,
    StickerType.charTeal,
  ];
}
