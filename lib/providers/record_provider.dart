import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../database/database_helper.dart';
import '../models/record.dart';

class RecordProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  static const _uuid = Uuid();

  List<Record> _records = [];
  bool _loading = false;
  String _searchQuery = '';
  String _selectedCategory = '전체';

  List<Record> get records => List.unmodifiable(_records);
  bool get loading => _loading;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> loadRecords(String albaId) async {
    _loading = true;
    notifyListeners();
    try {
      _records = await _db.getRecords(
        albaId,
        category: _selectedCategory == '전체' ? null : _selectedCategory,
        query: _searchQuery.isEmpty ? null : _searchQuery,
      );
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Record> addRecord({
    required String albaId,
    String? photo,
    required String title,
    required String category,
    String memo = '',
  }) async {
    final record = Record(
      id: _uuid.v4(),
      albaId: albaId,
      photo: photo,
      title: title,
      category: category,
      memo: memo,
      createdAt: DateTime.now().toIso8601String(),
    );
    await _db.insertRecord(record);
    await loadRecords(albaId);
    return record;
  }

  Future<void> updateRecord(Record record) async {
    await _db.updateRecord(record);
    await loadRecords(record.albaId);
  }

  Future<void> deleteRecord(String id, String albaId) async {
    await _db.deleteRecord(id);
    await loadRecords(albaId);
  }
}
