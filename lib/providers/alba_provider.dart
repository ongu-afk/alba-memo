import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../database/database_helper.dart';
import '../models/alba.dart';

class AlbaProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  static const _uuid = Uuid();

  List<Alba> _albas = [];
  bool _loading = false;
  String _searchQuery = '';

  List<Alba> get albas {
    if (_searchQuery.isEmpty) return List.unmodifiable(_albas);
    final q = _searchQuery.toLowerCase();
    return _albas.where((a) => a.name.toLowerCase().contains(q)).toList();
  }

  bool get loading => _loading;
  String get searchQuery => _searchQuery;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadAlbas() async {
    debugPrint('[AlbaProvider] loadAlbas 시작');
    _loading = true;
    notifyListeners();
    try {
      _albas = await _db.getAlbas();
      debugPrint('[AlbaProvider] loadAlbas 완료 count=${_albas.length}');
    } catch (e, st) {
      debugPrint('[AlbaProvider] loadAlbas 실패: $e');
      debugPrint('[AlbaProvider] stackTrace: $st');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Alba> addAlba({
    required String name,
    String? coverPhoto,
    required String startDate,
    required int themeColor,
  }) async {
    final alba = Alba(
      id: _uuid.v4(),
      name: name,
      coverPhoto: coverPhoto,
      startDate: startDate,
      themeColor: themeColor,
      createdAt: DateTime.now().toIso8601String(),
    );
    await _db.insertAlba(alba);
    await loadAlbas();
    return alba;
  }

  Future<void> updateAlba(Alba alba) async {
    await _db.updateAlba(alba);
    await loadAlbas();
  }

  Future<void> deleteAlba(String id) async {
    await _db.deleteAlba(id);
    await loadAlbas();
  }
}
