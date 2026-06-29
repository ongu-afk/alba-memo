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

  /// screenId → 스티커 목록
  final Map<String, List<StickerModel>> _stickers = {};

  /// 스티커 팔레트가 열린 화면 id. null 이면 닫힘.
  String? _paletteScreenId;
  String? _selectedStickerId;

  String? get paletteScreenId => _paletteScreenId;
  String? get selectedStickerId => _selectedStickerId;

  bool isPaletteOpen(String screenId) => _paletteScreenId == screenId;

  List<StickerModel> stickersFor(String screenId) =>
      List.unmodifiable(_stickers[screenId] ?? []);

  /// 꾸미기 버튼 → 팔레트 열기
  void openPalette(String screenId) {
    _paletteScreenId = screenId;
    _selectedStickerId = null;
    notifyListeners();
  }

  /// 화면 빈 곳 탭 → 팔레트 닫기
  void closePalette() {
    _paletteScreenId = null;
    _selectedStickerId = null;
    notifyListeners();
  }

  void closePaletteFor(String screenId) {
    if (_paletteScreenId == screenId) closePalette();
  }

  void selectSticker(String? id) {
    _selectedStickerId = id;
    notifyListeners();
  }

  Future<void> loadStickers(String screenId) async {
    _stickers[screenId] = await _db.getStickers(screenId);
    notifyListeners();
  }

  Future<void> addSticker({
    required String screenId,
    required StickerType type,
    required double x,
    required double y,
  }) async {
    final sticker = StickerModel(
      id: _uuid.v4(),
      screenId: screenId,
      type: type,
      x: x,
      y: y,
    );
    await _db.upsertSticker(sticker);
    _stickers[screenId] = [...?_stickers[screenId], sticker];
    _selectedStickerId = sticker.id;
    notifyListeners();
  }

  Future<void> updateSticker(StickerModel updated) async {
    await _db.upsertSticker(updated);
    _applyLocalUpdate(updated);
  }

  /// 드래그 중 UI 즉시 반영 (DB 저장은 onScaleEnd에서).
  void updateStickerLocal(StickerModel updated) {
    _applyLocalUpdate(updated);
  }

  void _applyLocalUpdate(StickerModel updated) {
    final list = _stickers[updated.screenId];
    if (list != null) {
      final idx = list.indexWhere((s) => s.id == updated.id);
      if (idx != -1) {
        list[idx] = updated;
        notifyListeners();
      }
    }
  }

  Future<void> deleteSticker(String id, String screenId) async {
    await _db.deleteSticker(id);
    _stickers[screenId]?.removeWhere((s) => s.id == id);
    if (_selectedStickerId == id) _selectedStickerId = null;
    notifyListeners();
  }
}
