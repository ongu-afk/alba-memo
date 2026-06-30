import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/sticker_memory.dart';
import '../services/memory_service.dart';

class MemoryProvider extends ChangeNotifier {
  MemoryProvider({MemoryService? service})
      : _service = service ?? MemoryService();

  final MemoryService _service;

  /// stickerId → 최신 감정 일기
  final Map<String, StickerMemory> _memories = {};
  bool _loading = false;

  bool get loading => _loading;

  StickerMemory? memoryFor(String stickerId) => _memories[stickerId];

  Future<void> loadMemoriesForScreen(String screenId) async {
    debugPrint('[MemoryProvider] loadMemoriesForScreen screenId=$screenId');
    _loading = true;
    notifyListeners();
    try {
      final list = await _service.getMemoriesForScreen(screenId);
      for (final memory in list) {
        _memories[memory.stickerId] = memory;
      }
      debugPrint('[MemoryProvider] load 완료 count=${list.length}');
    } catch (e, st) {
      debugPrint('[MemoryProvider] load 실패: $e');
      debugPrint('[MemoryProvider] stackTrace: $st');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<StickerMemory> saveMemory({
    required String stickerId,
    required String screenId,
    required String emotion,
    required String memo,
    File? photoFile,
    StickerMemory? existing,
  }) async {
    debugPrint('[MemoryProvider] saveMemory 시작 stickerId=$stickerId');
    final resolvedExisting = existing ?? _memories[stickerId];
    try {
      final saved = await _service.saveMemory(
        stickerId: stickerId,
        screenId: screenId,
        emotion: emotion,
        memo: memo,
        photoFile: photoFile,
        existing: resolvedExisting,
      );
      _memories[stickerId] = saved;
      notifyListeners();
      debugPrint('[MemoryProvider] saveMemory 성공 id=${saved.id}');
      return saved;
    } catch (e, st) {
      debugPrint('[MemoryProvider] saveMemory 실패: $e');
      debugPrint('[MemoryProvider] stackTrace: $st');
      rethrow;
    }
  }
}
