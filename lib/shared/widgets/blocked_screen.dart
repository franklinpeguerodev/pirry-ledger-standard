import 'package:flutter/material.dart';

import 'standard_panels.dart';

class BlockedScreen extends StatelessWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acceso restringido')),
      body: const StandardFeedback(
        Icons.lock_outline_rounded,
        'Esta app es solo para usuarios estándar.',
      ),
    );
  }
}
