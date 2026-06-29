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
  await FirebaseService.initialize();
  runApp(const AlbaMemoApp());
}

class AlbaMemoApp extends StatelessWidget {
  const AlbaMemoApp({super.key});

  @override
  Widget build(BuildContext context) {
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
