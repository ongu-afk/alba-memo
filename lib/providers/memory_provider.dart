import 'dart:io';

import 'package:flutter/material.dart';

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
    _loading = true;
    notifyListeners();
    try {
      final list = await _service.getMemoriesForScreen(screenId);
      for (final memory in list) {
        _memories[memory.stickerId] = memory;
      }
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
  }) async {
    final existing = _memories[stickerId];
    final saved = await _service.saveMemory(
      stickerId: stickerId,
      screenId: screenId,
      emotion: emotion,
      memo: memo,
      photoFile: photoFile,
      existing: existing,
    );
    _memories[stickerId] = saved;
    notifyListeners();
    return saved;
  }
}
