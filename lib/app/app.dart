import 'package:flutter/material.dart';

class SaaSFlowApp extends StatelessWidget {
  const SaaSFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SaaSFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const Scaffold(
        body: SafeArea(child: Center(child: Text('SaaSFlow'))),
      ),
    );
  }
}
