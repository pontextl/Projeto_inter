import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'theme.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nome = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  final local = TextEditingController();
  final data = TextEditingController();
  final nif = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 40),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _input('Nome completo', nome),
                      const SizedBox(height: 18),
                      _input('E-mail', email),
                      const SizedBox(height: 18),
                      _input('Palavra-passe', pass, obscure: true),
                      const SizedBox(height: 18),
                      _input('Localidade', local),
                      const SizedBox(height: 18),
                      _input('Data de nascimento', data),
                      const SizedBox(height: 18),
                      _input('NIF', nif),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _button('Voltar', () {
                    Navigator.pop(context);
                  }),
                  _button('Concluído', () async {
                    final ok = await AuthService.register({
                      'nome': nome.text,
                      'email': email.text,
                      'password': pass.text,
                      'localidade': local.text,
                      'dataNascimento': data.text,
                      'nif': nif.text,
                    });

                    if (ok) {
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Erro no registo')),
                      );
                    }
                  }),
                ],
              ),

              const SizedBox(height: 24),

             Image.asset(
  'assets/logo.png',
  height: 36,
  fit: BoxFit.contain,
),

            ],
          ),
        ),
      ),
    );
  }

  Widget _input(
    String label,
    TextEditingController ctrl, {
    bool obscure = false,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: '$label*',
        labelStyle: const TextStyle(color: pink),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: green),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: green, width: 2),
        ),
      ),
    );
  }

  Widget _button(String text, VoidCallback onTap) {
    return SizedBox(
      width: 130,
      height: 44,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: pink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
        onPressed: onTap,
        child: Text(
          text,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
