import 'package:flutter/material.dart';

import 'emi_calculator.dart';

void main() => runApp(const EmiApp());

class EmiApp extends StatelessWidget {
  const EmiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loan EMI Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1F5FBF),
        useMaterial3: true,
      ),
      home: const _HomePage(),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loan EMI Calculator')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              // Readable on desktop web, full width on phones.
              constraints: const BoxConstraints(maxWidth: 480),
              child: const EmiCalculator(),
            ),
          ),
        ),
      ),
    );
  }
}
