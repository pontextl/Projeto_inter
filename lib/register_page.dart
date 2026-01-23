  import 'package:flutter/material.dart';
  import 'package:intl/intl.dart';
  import 'services/auth_service.dart';
  import 'theme.dart';

  class RegisterPage extends StatefulWidget {
    const RegisterPage({super.key});

    @override
    State<RegisterPage> createState() => _RegisterPageState();
  }

  class _RegisterPageState extends State<RegisterPage> {
    final _formKey = GlobalKey<FormState>();

    final nome = TextEditingController();
    final email = TextEditingController();
    final pass = TextEditingController();
    final local = TextEditingController();
    final data = TextEditingController();
    final nif = TextEditingController();

    bool loading = false;

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _input('Nome completo', nome),
                          const SizedBox(height: 18),
                          _emailInput(),
                          const SizedBox(height: 18),
                          _input('Palavra-passe', pass, obscure: true),
                          const SizedBox(height: 18),
                          _input('Localidade', local),
                          const SizedBox(height: 18),
                          _datePicker(),
                          const SizedBox(height: 18),
                          _input('NIF', nif),
                        ],
                      ),
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _button('Voltar', () => Navigator.pop(context)),
                      _button('Concluído', _submit),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Image.asset(
                    'assets/logo.png',
                    height: 36,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // 🧠 SUBMIT
    Future<void> _submit() async {
      if (!_formKey.currentState!.validate()) return;

      setState(() => loading = true);

      final ok = await AuthService.register({
        'nome': nome.text.trim(),
        'email': email.text.trim(),
        'password': pass.text,
        'localidade': local.text,
        'dataNascimento': data.text,
        'nif': nif.text,
      });

      setState(() => loading = false);

      if (!mounted) return;

      if (ok) {
        Navigator.pop(context);
      } else {
        _alert('Conta já existe ou erro no registo');
      }
    }

    // 📅 DATE PICKER COM +16 ANOS
    Widget _datePicker() {
      return TextFormField(
        controller: data,
        readOnly: true,
        validator: (v) =>
            v == null || v.isEmpty ? 'Selecione a data' : null,
        decoration: _dec('Data de nascimento'),
        onTap: () async {
          final hoje = DateTime.now();
          final limite = DateTime(hoje.year - 16, hoje.month, hoje.day);

          final d = await showDatePicker(
            context: context,
            firstDate: DateTime(1900),
            lastDate: limite,
          );

          if (d != null) {
            data.text = DateFormat('yyyy-MM-dd').format(d);
          }
        },
      );
    }

    // 📧 EMAIL
    Widget _emailInput() {
      return TextFormField(
        controller: email,
        validator: (v) {
          if (v == null || v.isEmpty) return 'Preencha o e-mail';
          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) {
            return 'E-mail inválido';
          }
          return null;
        },
        decoration: _dec('E-mail'),
      );
    }

    Widget _input(String label, TextEditingController ctrl,
        {bool obscure = false}) {
      return TextFormField(
        controller: ctrl,
        obscureText: obscure,
        validator: (v) =>
            v == null || v.isEmpty ? 'Preencha $label' : null,
        decoration: _dec(label),
      );
    }

    InputDecoration _dec(String label) {
      return InputDecoration(
        labelText: '$label*',
        labelStyle: TextStyle(color: pink),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: green),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: green, width: 2),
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
          onPressed: loading ? null : onTap,
          child: loading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text(text, style: const TextStyle(color: Colors.white)),
        ),
      );
    }

    void _alert(String msg) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(msg)));
    }
  }
