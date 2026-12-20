import 'package:flutter/material.dart';

void main() {
  runApp(const NearUsBootstrapApp());
}

/// Minimal placeholder so the scaffold compiles. Replaced by the real app
/// shell in the branding and onboarding pull request.
class NearUsBootstrapApp extends StatelessWidget {
  const NearUsBootstrapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'NearUs',
      home: Scaffold(body: Center(child: Text('NearUs'))),
    );
  }
}
