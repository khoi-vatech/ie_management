import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/app_enums.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('404 — Page not found', style: TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text('Path: $path'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(MainNav.report.path),
              child: const Text('Về trang chính'),
            ),
          ],
        ),
      ),
    );
  }
}
