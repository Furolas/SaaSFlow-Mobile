import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'preview.dart';
import 'theme.dart';

class SaaSFlowApp extends StatelessWidget {
  const SaaSFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'SaaSFlow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const DesignPreview(),
      ),
    );
  }
}
