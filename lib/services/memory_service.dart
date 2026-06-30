import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/sticker_memory.dart';
import 'firebase_service.dart';

/// Firestore + Storage 기반 감정 일기 CRUD.
class MemoryService {
  MemoryService({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestoreOverride = firestore,
        _storageOverride = storage;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseStorage? _storageOverride;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  FirebaseStorage get _storage => _storageOverride ?? FirebaseStorage.instance;
  static const _uuid = Uuid();

  CollectionReference<Map<String, dynamic>> _memoriesRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('memories');
  }

  void _validateSavePayload({
    required String uid,
    required String memoryId,
    required String stickerId,
    required String screenId,
    required String emotion,
  }) {
    if (uid.isEmpty) {
      throw ArgumentError('uid가 비어 있습니다.');
    }
    if (memoryId.isEmpty) {
      throw ArgumentError('memoryId가 비어 있습니다.');
    }
    if (stickerId.isEmpty) {
      throw ArgumentError('stickerId가 비어 있습니다.');
    }
    if (screenId.isEmpty) {
      throw ArgumentError('screenId가 비어 있습니다.');
    }
    if (emotion.isEmpty) {
      throw ArgumentError('emotion이 비어 있습니다.');
    }
  }

  /// 화면(screenId)에 속한 모든 감정 일기를 불러온다.
  Future<List<StickerMemory>> getMemoriesForScreen(String screenId) async {
    debugPrint('[MemoryService] load 시작 screenId=$screenId');
    try {
      final uid = await FirebaseService.ensureSignedIn();
      final snap = await _memoriesRef(uid)
          .where('screenId', isEqualTo: screenId)
          .get();

      debugPrint('[MemoryService] load 완료 count=${snap.docs.length}');

      final memories = snap.docs.map(StickerMemory.fromFirestore).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      final latestBySticker = <String, StickerMemory>{};
      for (final memory in memories) {
        latestBySticker.putIfAbsent(memory.stickerId, () => memory);
      }
      return latestBySticker.values.toList();
    } on FirebaseException catch (e, st) {
      debugPrint('[MemoryService] load FirebaseException: '
          'code=${e.code}, message=${e.message}');
      debugPrint('[MemoryService] stackTrace: $st');
      rethrow;
    } catch (e, st) {
      debugPrint('[MemoryService] load 실패: $e');
      debugPrint('[MemoryService] stackTrace: $st');
      rethrow;
    }
  }

  /// 특정 스티커의 최신 감정 일기.
  Future<StickerMemory?> getMemoryForSticker(String stickerId) async {
    debugPrint('[MemoryService] getMemoryForSticker stickerId=$stickerId');
    try {
      final uid = await FirebaseService.ensureSignedIn();
      final snap = await _memoriesRef(uid)
          .where('stickerId', isEqualTo: stickerId)
          .limit(1)
          .get();

      if (snap.docs.isEmpty) return null;
      return StickerMemory.fromFirestore(snap.docs.first);
    } on FirebaseException catch (e, st) {
      debugPrint('[MemoryService] getMemoryForSticker FirebaseException: '
          'code=${e.code}, message=${e.message}');
      debugPrint('[MemoryService] stackTrace: $st');
      rethrow;
    }
  }

  /// 감정 일기 저장 (신규 또는 수정).
  Future<StickerMemory> saveMemory({
    required String stickerId,
    required String screenId,
    required String emotion,
    required String memo,
    File? photoFile,
    StickerMemory? existing,
  }) async {
    debugPrint('[MemoryService] save 시작 '
        'stickerId=$stickerId, screenId=$screenId, emotion=$emotion, '
        'hasPhoto=${photoFile != null}, existingId=${existing?.id}');

    final uid = await FirebaseService.ensureSignedIn();
    final memoryId = existing?.id ?? _uuid.v4();

    _validateSavePayload(
      uid: uid,
      memoryId: memoryId,
      stickerId: stickerId,
      screenId: screenId,
      emotion: emotion,
    );

    final docPath = 'users/$uid/memories/$memoryId';
    debugPrint('[MemoryService] Firestore 경로: $docPath');

    String? photoUrl = existing?.photoUrl;

    if (photoFile != null) {
      if (!photoFile.existsSync()) {
        debugPrint('[MemoryService] 사진 파일 없음 path=${photoFile.path}');
        throw StateError('선택한 사진 파일을 찾을 수 없습니다: ${photoFile.path}');
      }

      final storagePath = 'users/$uid/memories/$memoryId/photo.jpg';
      debugPrint('[MemoryService] Storage 업로드 시작 path=$storagePath '
          'local=${photoFile.path} size=${photoFile.lengthSync()}');

      try {
        final ref = _storage.ref(storagePath);
        await ref.putFile(
          photoFile,
          SettableMetadata(contentType: 'image/jpeg'),
        );
        photoUrl = await ref.getDownloadURL();
        debugPrint('[MemoryService] Storage 업로드 완료 photoUrl=$photoUrl');
      } on FirebaseException catch (e, st) {
        debugPrint('[MemoryService] Storage FirebaseException: '
            'code=${e.code}, message=${e.message}');
        debugPrint('[MemoryService] stackTrace: $st');
        rethrow;
      }
    } else {
      debugPrint('[MemoryService] 사진 업로드 생략 (photoFile=null)');
    }

    final memory = StickerMemory(
      id: memoryId,
      stickerId: stickerId,
      screenId: screenId,
      emotion: emotion,
      photoUrl: photoUrl,
      memo: memo,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    final payload = memory.toFirestore(includeCreatedAt: existing == null);
    debugPrint('[MemoryService] Firestore 저장 payload=$payload');

    try {
      await _memoriesRef(uid).doc(memoryId).set(
            payload,
            SetOptions(merge: true),
          );
      debugPrint('[MemoryService] Firestore 저장 완료 id=$memoryId');
    } on FirebaseException catch (e, st) {
      debugPrint('[MemoryService] Firestore FirebaseException: '
          'code=${e.code}, message=${e.message}');
      debugPrint('[MemoryService] stackTrace: $st');
      rethrow;
    }

    debugPrint('[MemoryService] save 성공 id=${memory.id}');
    return memory;
  }
}
