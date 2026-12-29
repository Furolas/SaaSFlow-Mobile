import 'package:flutter/material.dart';

import 'preview.dart';
import 'theme.dart';

class SaaSFlowApp extends StatelessWidget {
  const SaaSFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SaaSFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const DesignPreview(),
    );
  }
}
