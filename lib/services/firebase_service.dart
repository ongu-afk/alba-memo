import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
/// Firebase 초기화 및 익명 로그인.
class FirebaseService {
  FirebaseService._();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      debugPrint('[Firebase] initializeApp 시작');
      await Firebase.initializeApp();
      debugPrint('[Firebase] initializeApp 완료');

      await ensureSignedIn().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          debugPrint('[Firebase] ensureSignedIn timeout');
          throw TimeoutException('Firebase sign-in timeout');
        },
      );
      _initialized = true;
      debugPrint('[Firebase] 초기화 완료');
    } catch (e, st) {
      debugPrint('[Firebase] 초기화 실패: $e');
      debugPrint('[Firebase] stackTrace: $st');
      rethrow;
    }
  }

  /// 익명 로그인을 보장하고 uid를 반환한다.
  static Future<String> ensureSignedIn() async {
    if (!_initialized) {
      debugPrint('[Firebase] ensureSignedIn: initializeApp 호출');
      await Firebase.initializeApp();
      _initialized = true;
    }

    var user = FirebaseAuth.instance.currentUser;
    if (user != null && user.uid.isNotEmpty) {
      debugPrint('[Firebase] 기존 사용자 uid=${user.uid}');
      return user.uid;
    }

    debugPrint('[Firebase] 익명 로그인 시도');
    try {
      final credential = await FirebaseAuth.instance.signInAnonymously();
      user = credential.user;
      if (user == null || user.uid.isEmpty) {
        throw StateError('익명 로그인 후 uid가 비어 있습니다.');
      }
      debugPrint('[Firebase] 익명 로그인 성공 uid=${user.uid}');
      return user.uid;
    } on FirebaseAuthException catch (e, st) {
      debugPrint('[Firebase] 익명 로그인 FirebaseAuthException: '
          'code=${e.code}, message=${e.message}');
      debugPrint('[Firebase] stackTrace: $st');
      rethrow;
    } catch (e, st) {
      debugPrint('[Firebase] 익명 로그인 실패: $e');
      debugPrint('[Firebase] stackTrace: $st');
      rethrow;
    }
  }

  static String? get currentUid => FirebaseAuth.instance.currentUser?.uid;
}
