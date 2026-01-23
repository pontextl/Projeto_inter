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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['msg'] ?? 'Registo efetuado'),
            backgroundColor: Colors.green.shade600,
          ),
        );
        Navigator.pop(context);
      } else {
        final msg = res['msg'] ?? 'Erro no registo';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red.shade400),
        );
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro no registo: $e'), backgroundColor: Colors.red.shade400),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header com logo e título
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                children: [
                  // Botão voltar
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Color(0xFFE91E63)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 12),
                  // Logo da pasta assets
                  Image.asset(
                    'assets/logo.png',
                    width: 35,
                    height: 42,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
            
            // Formulário
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      
                      _buildTextField(
                        controller: nomeCtrl,
                        label: 'Nome completo*',
                        validator: (v) => v == null || v.isEmpty ? 'Nome obrigatório' : null,
                      ),
                      
                      const SizedBox(height: 20),
                      
                      _buildTextField(
                        controller: emailCtrl,
                        label: 'E-mail*',
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Email obrigatório';
                          final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
                          if (!emailRegex.hasMatch(v.trim())) return 'E-mail inválido';
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 20),
                      
                      _buildTextField(
                        controller: passCtrl,
                        label: 'Palavra-passe*',
                        obscureText: true,
                        validator: (v) => v == null || v.isEmpty ? 'Password obrigatória' : null,
                      ),
                      
                      const SizedBox(height: 20),
                      
                      _buildTextField(
                        controller: localCtrl,
                        label: 'Localidade*',
                        validator: (v) => v == null || v.isEmpty ? 'Localidade obrigatória' : null,
                      ),
                      
                      const SizedBox(height: 20),
                      
                      _buildTextField(
                        controller: dataCtrl,
                        label: 'Data de nascimento*',
                        readOnly: true,
                        onTap: () async {
                          final hoje = DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: hoje.subtract(Duration(days: 365 * 18)),
                            firstDate: DateTime(1900),
                            lastDate: hoje,
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: ColorScheme.light(
                                    primary: Color(0xFFE91E63),
                                    onPrimary: Colors.white,
                                    surface: Colors.white,
                                    onSurface: Colors.black,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            dataCtrl.text = picked.toIso8601String().split('T')[0];
                          }
                        },
                        validator: (v) => v == null || v.isEmpty ? 'Data obrigatória' : null,
                      ),
                      
                      const SizedBox(height: 20),
                      
                      _buildTextField(
                        controller: nifCtrl,
                        label: 'NIF*',
                        keyboardType: TextInputType.number,
                        validator: (v) => v == null || v.isEmpty ? 'NIF obrigatório' : null,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Botões
                      Row(
                        children: [
                          // Botão Voltar
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Color(0xFFE91E63),
                                  side: BorderSide(color: Color(0xFFE91E63), width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  'Voltar',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(width: 12),
                          
                          // Botão Concluído
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed: loading ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFFE91E63),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  disabledBackgroundColor: Color(0xFFE91E63).withOpacity(0.6),
                                ),
                                child: loading
                                    ? SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'Concluído',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscureText = false,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      obscureText: obscureText,
      readOnly: readOnly,
      onTap: onTap,
      style: TextStyle(color: Color(0xFFE91E63)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Color(0xFFE91E63),
          fontWeight: FontWeight.w500,
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFE91E63).withOpacity(0.3)),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFE91E63), width: 2),
        ),
        errorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.red, width: 2),
        ),
      ),
    );
  }
}