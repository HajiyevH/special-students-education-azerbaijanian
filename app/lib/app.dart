import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ui/screens/splash_screen.dart';
import 'ui/theme/app_theme.dart';

/// Main application widget
class AacApp extends StatelessWidget {
  const AacApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AAC Azərbaycan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: kIsWeb
          ? (context, child) => Banner(
              message: 'Ön baxış',
              location: BannerLocation.bottomEnd,
              child: child!,
            )
          : null,
      home: const SplashScreen(),
    );
  }
}

/// Root widget with Riverpod provider scope
class AacAppRoot extends StatelessWidget {
  const AacAppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(child: AacApp());
  }
}
