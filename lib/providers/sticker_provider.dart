import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../database/database_helper.dart';
import '../models/sticker_model.dart';

/// 홈 화면 스티커 screenId
const String kHomeScreenId = 'home';

class StickerProvider extends ChangeNotifier {
  StickerProvider();

  final DatabaseHelper _db = DatabaseHelper.instance;
  static const _uuid = Uuid();

  final Map<String, List<StickerModel>> _stickers = {};

  String? _paletteScreenId;
  String? _deleteTargetId;

  String? get deleteTargetId => _deleteTargetId;

  bool isPaletteOpen(String screenId) => _paletteScreenId == screenId;

  List<StickerModel> stickersFor(String screenId) =>
      List.unmodifiable(_stickers[screenId] ?? []);

  void openPalette(String screenId) {
    _paletteScreenId = screenId;
    _deleteTargetId = null;
    notifyListeners();
  }

  void closePalette() {
    _paletteScreenId = null;
    _deleteTargetId = null;
    notifyListeners();
  }

  void closePaletteFor(String screenId) {
    if (_paletteScreenId == screenId) closePalette();
  }

  void showDeleteFor(String id) {
    _deleteTargetId = id;
    notifyListeners();
  }

  void clearDeleteTarget() {
    if (_deleteTargetId != null) {
      _deleteTargetId = null;
      notifyListeners();
    }
  }

  Future<void> loadStickers(String screenId) async {
    try {
      _stickers[screenId] = await _db.getStickers(screenId);
      notifyListeners();
    } catch (e, st) {
      debugPrint('[StickerProvider] loadStickers 실패 screenId=$screenId: $e');
      debugPrint('[StickerProvider] stackTrace: $st');
    }
  }

  Future<void> addSticker({
    required String screenId,
    required StickerType type,
    required double x,
    required double y,
    double scale = 1.0,
  }) async {
    final sticker = StickerModel(
      id: _uuid.v4(),
      screenId: screenId,
      type: type,
      x: x,
      y: y,
      scale: scale,
    );
    await _db.upsertSticker(sticker);
    _stickers[screenId] = [...?_stickers[screenId], sticker];
    notifyListeners();
  }

  Future<void> updateSticker(StickerModel updated) async {
    await _db.upsertSticker(updated);
    _applyLocalUpdate(updated);
  }

  void _applyLocalUpdate(StickerModel updated) {
    final list = _stickers[updated.screenId];
    if (list == null) return;

    final idx = list.indexWhere((s) => s.id == updated.id);
    if (idx == -1) return;

    final next = List<StickerModel>.from(list);
    next[idx] = updated;
    _stickers[updated.screenId] = next;
    notifyListeners();
  }

  Future<void> deleteSticker(String id, String screenId) async {
    await _db.deleteSticker(id);
    final list = _stickers[screenId];
    if (list != null) {
      _stickers[screenId] = list.where((s) => s.id != id).toList();
    }
    if (_deleteTargetId == id) _deleteTargetId = null;
    notifyListeners();
  }
}
