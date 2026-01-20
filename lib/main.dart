import 'package:flutter/material.dart';
import 'login_page.dart';

void main() {
  runApp(const CivitaApp());
}

class CivitaApp extends StatelessWidget {
  const CivitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
    );
  }
}
