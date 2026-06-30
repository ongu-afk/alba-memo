import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/alba_provider.dart';
import 'providers/memory_provider.dart';
import 'providers/record_provider.dart';
import 'providers/sticker_provider.dart';
import 'screens/home_screen.dart';
import 'services/firebase_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('[main] 1. WidgetsFlutterBinding.ensureInitialized');

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('[FlutterError] ${details.exceptionAsString()}');
    if (details.stack != null) {
      debugPrint('[FlutterError] ${details.stack}');
    }
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    debugPrint('[ErrorWidget] ${details.exceptionAsString()}');
    return Material(
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'UI 오류:\n${details.exceptionAsString()}',
            style: const TextStyle(color: Colors.red, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  };

  debugPrint('[main] 2. runApp 호출');
  runApp(const AlbaMemoApp());

  unawaited(_bootstrapFirebase());
}

Future<void> _bootstrapFirebase() async {
  try {
    debugPrint('[main] 3. Firebase 초기화 시작 (background)');
    await FirebaseService.initialize().timeout(
      const Duration(seconds: 20),
      onTimeout: () {
        debugPrint('[main] Firebase 초기화 timeout (20s)');
        throw TimeoutException('Firebase initialize timeout');
      },
    );
    debugPrint('[main] 4. Firebase 초기화 성공');
  } catch (e, st) {
    debugPrint('[main] Firebase 초기화 실패 — 앱은 계속 실행: $e');
    debugPrint('[main] stackTrace: $st');
  }
}

class AlbaMemoApp extends StatelessWidget {
  const AlbaMemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('[AlbaMemoApp] build');
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AlbaProvider()),
        ChangeNotifierProvider(create: (_) => RecordProvider()),
        ChangeNotifierProvider(create: (_) => StickerProvider()),
        ChangeNotifierProvider(create: (_) => MemoryProvider()),
      ],
      child: MaterialApp(
        title: '내 알바 기록장',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );
  }
}
