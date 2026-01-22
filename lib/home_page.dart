import 'package:flutter/material.dart';
import 'services/auth_service.dart';

class HomePage extends StatefulWidget {
  final String email;
  const HomePage({super.key, required this.email});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? user;

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    final res = await AuthService.getUser(widget.email);
    setState(() {
      user = res;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bem-vindo ${user!['nome']}',
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 20),
            Text('Email: ${user!['email']}'),
            const SizedBox(height: 10),
            Text('Nº Voluntário: ${user!['voluntarioNumero']}'),
            Text('Validade: ${user!['validade']}'),
          ],
        ),
      ),
    );
  }
}
