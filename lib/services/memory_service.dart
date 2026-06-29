import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

import '../models/sticker_memory.dart';

/// Firestore + Storage 기반 감정 일기 CRUD.
class MemoryService {
  MemoryService({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;
  static const _uuid = Uuid();

  CollectionReference<Map<String, dynamic>> _memoriesRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('memories');
  }

  String? get _uid => _auth.currentUser?.uid;

  /// 화면(screenId)에 속한 모든 감정 일기를 불러온다.
  Future<List<StickerMemory>> getMemoriesForScreen(String screenId) async {
    final uid = _uid;
    if (uid == null) return [];

    final snap = await _memoriesRef(uid)
        .where('screenId', isEqualTo: screenId)
        .get();

    final memories = snap.docs.map(StickerMemory.fromFirestore).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // 스티커당 최신 1개만 유지
    final latestBySticker = <String, StickerMemory>{};
    for (final memory in memories) {
      latestBySticker.putIfAbsent(memory.stickerId, () => memory);
    }
    return latestBySticker.values.toList();
  }

  /// 특정 스티커의 최신 감정 일기.
  Future<StickerMemory?> getMemoryForSticker(String stickerId) async {
    final uid = _uid;
    if (uid == null) return null;

    final snap = await _memoriesRef(uid)
        .where('stickerId', isEqualTo: stickerId)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) return null;
    return StickerMemory.fromFirestore(snap.docs.first);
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
    final uid = _uid;
    if (uid == null) {
      throw StateError('Firebase 사용자가 로그인되어 있지 않습니다.');
    }

    final memoryId = existing?.id ?? _uuid.v4();
    String? photoUrl = existing?.photoUrl;

    if (photoFile != null) {
      final ref =
          _storage.ref('users/$uid/memories/$memoryId/photo.jpg');
      await ref.putFile(photoFile);
      photoUrl = await ref.getDownloadURL();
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

    await _memoriesRef(uid).doc(memoryId).set(
          memory.toFirestore(),
          SetOptions(merge: true),
        );

    return memory;
  }
}
