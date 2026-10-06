import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import 'main_aac_screen.dart';

/// Splash screen for app initialization
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  String _status = 'Yüklənir...';
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      setState(() => _status = 'Verilənlər bazası hazırlanır...');

      // Trigger app initialization (seeds database on first run)
      await ref.read(appInitializerProvider.future);
      if (!mounted) return;

      setState(() => _status = 'Hazırdır!');

      // Small delay to show success
      await Future<void>.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const MainAacScreen()),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = 'Xəta: $e';
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                'assets/images/logo.png',
                width: 120,
                height: 120,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24),
            Text('Səsim', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              _status,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: _hasError ? Colors.red : null,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (!_hasError)
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            if (_hasError)
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _hasError = false;
                    _status = 'Yüklənir...';
                  });
                  ref.invalidate(appInitializerProvider);
                  _initializeApp();
                },
                child: const Text('Yenidən cəhd et'),
              ),
          ],
        ),
      ),
    );
  }
}
