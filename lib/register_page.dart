import 'package:flutter/material.dart';
import 'services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nomeCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final localCtrl = TextEditingController();
  final dataCtrl = TextEditingController();
  final nifCtrl = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool loading = false;

  @override
  void dispose() {
    nomeCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    localCtrl.dispose();
    dataCtrl.dispose();
    nifCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    final payload = {
      'nome': nomeCtrl.text.trim(),
      'email': (emailCtrl.text.trim()).toLowerCase(),
      'password': passCtrl.text,
      'localidade': localCtrl.text.trim(),
      'dataNascimento': dataCtrl.text.trim(),
      'nif': nifCtrl.text.trim(),
    };

    try {
      final res = await AuthService.register(payload);
      print('REGISTER RESPONSE (app): $res');
      setState(() => loading = false);
      if (!mounted) return;

      if (res['ok'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['msg'] ?? 'Registo efetuado')));
        Navigator.pop(context);
      } else {
        final msg = res['msg'] ?? 'Erro no registo';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro no registo: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registo'),
        backgroundColor: Colors.deepOrange.shade400,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: nomeCtrl,
                    decoration: const InputDecoration(labelText: 'Nome', prefixIcon: Icon(Icons.person)),
                    validator: (v) => v == null || v.isEmpty ? 'Nome obrigatório' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email)),
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email obrigatório';
                      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
                      if (!emailRegex.hasMatch(v.trim())) return 'E-mail inválido';
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: passCtrl,
                    decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock)),
                    obscureText: true,
                    validator: (v) => v == null || v.isEmpty ? 'Password obrigatória' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: nifCtrl,
                    decoration: const InputDecoration(labelText: 'NIF (opcional)', prefixIcon: Icon(Icons.badge)),
                    keyboardType: TextInputType.text,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: localCtrl,
                    decoration: const InputDecoration(labelText: 'Localidade (opcional)', prefixIcon: Icon(Icons.location_on)),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: dataCtrl,
                    readOnly: true,
                    decoration: const InputDecoration(labelText: 'Data de Nascimento (opcional)', prefixIcon: Icon(Icons.calendar_today)),
                    onTap: () async {
                      final today = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: today,
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) dataCtrl.text = picked.toIso8601String();
                    },
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: loading ? null : _submit,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange.shade400),
                      child: loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Registar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}