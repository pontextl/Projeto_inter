import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'services/volunteer_service.dart';

class HomePage extends StatefulWidget {
  final String email;
  const HomePage({super.key, required this.email});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? user;
  List<Map<String, dynamic>> opportunities = [];
  bool loadingUser = true;
  bool loadingVols = true;
  String? errorVols;

  @override
  void initState() {
    super.initState();
    carregarTudo();
  }

  Future<void> carregarTudo() async {
    await Future.wait([_carregarUser(), _carregarVols()]);
  }

  Future<void> _carregarUser() async {
    final res = await AuthService.getUser(widget.email);
    if (!mounted) return;
    setState(() {
      user = res;
      loadingUser = false;
    });
  }

  Future<void> _carregarVols() async {
    setState(() {
      loadingVols = true;
      errorVols = null;
    });
    try {
      final list = await VolunteerService.getOpportunities();
      if (!mounted) return;
      setState(() {
        opportunities = list;
        loadingVols = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorVols = e.toString();
        loadingVols = false;
      });
    }
  }

  String _initials(String? nome) {
    if (nome == null || nome.trim().isEmpty) return 'JA';
    final parts = nome.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bg = const Color(0xFFF6F6F8);
    final accent = const Color(0xFFFF7A7A);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        toolbarHeight: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateModal,
        label: const Text('Criar Voluntariado'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.deepOrange.shade400,
      ),
      body: SafeArea(
        child: loadingUser
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: accent,
                          child: Text(
                            _initials(user?['nome']),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Bem-vinda', style: TextStyle(fontSize: 14, color: Colors.black54)),
                              Text(user?['nome'] ?? 'Utilizador', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Suporte contactado'))),
                          icon: const Icon(Icons.support_agent_outlined),
                          label: const Text('Suporte'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orangeAccent.shade100,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // info do utilizador
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8),
                    child: Row(
                      children: [
                        Expanded(child: Text('Email: ${user?['email'] ?? ''}')),
                        Expanded(child: Text('Nº Voluntário: ${user?['nif'] ?? '—'}')),
                      ],
                    ),
                  ),

                  // lista de oportunidades
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: loadingVols
                          ? const Center(child: CircularProgressIndicator())
                          : errorVols != null
                              ? Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('Erro: $errorVols'),
                                      const SizedBox(height: 10),
                                      ElevatedButton(onPressed: _carregarVols, child: const Text('Tentar novamente')),
                                    ],
                                  ),
                                )
                              : ListView.separated(
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: opportunities.length,
                                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final item = opportunities[index];
                                    return VolunteerCard.fromJson(item, onTap: () => _openDetail(item));
                                  },
                                ),
                    ),
                  ),
                ],
              ),
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavButton(icon: Icons.card_giftcard, label: 'Volunt.', active: false),
              _NavButton(icon: Icons.home, label: 'Home', active: true),
              _NavButton(icon: Icons.favorite_border, label: 'Favoritos', active: false),
              _NavButton(icon: Icons.settings, label: 'Config.', active: false),
            ],
          ),
        ),
      ),
    );
  }

  void _openDetail(Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VolunteerDetailSheet(opportunity: item),
    );
  }

  Future<void> _openCreateModal() async {
    final created = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CreateVolunteerModal(),
    );

    if (created != null) {
      setState(() {
        opportunities.insert(0, created);
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Voluntariado criado com sucesso')));
    }
  }
}

/// Cartão para oportunidade
class VolunteerCard extends StatelessWidget {
  final Map<String, dynamic> opportunity;
  final VoidCallback? onTap;

  const VolunteerCard({super.key, required this.opportunity, this.onTap});

  VolunteerCard.fromJson(this.opportunity, {this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorHex = opportunity['colorHex'] as String?; // opcional
    Color bgColor;
    try {
      bgColor = colorHex != null && colorHex.isNotEmpty ? Color(int.parse(colorHex)) : Colors.grey.shade200;
    } catch (_) {
      bgColor = Colors.grey.shade200;
    }

    final imageUrl = (opportunity['imageUrl'] as String?) ?? '';

    return Material(
      color: Colors.white,
      elevation: 4,
      borderRadius: BorderRadius.circular(14),
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 86,
                  height: 86,
                  color: bgColor.withValues(alpha: 0.3),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, e, st) => Center(child: Icon(Icons.image_not_supported, color: Colors.grey.shade400)),
                        )
                      : Icon(Icons.image, color: Colors.grey.shade400),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      opportunity['title'] ?? 'Sem título',
                      style: TextStyle(color: Colors.deepOrange.shade400, fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      opportunity['description'] ?? '',
                      style: const TextStyle(color: Colors.black87, fontSize: 13),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Folha de detalhe
class VolunteerDetailSheet extends StatelessWidget {
  final Map<String, dynamic> opportunity;
  const VolunteerDetailSheet({super.key, required this.opportunity});

  @override
  Widget build(BuildContext context) {
    final img = opportunity['imageUrl'] as String?;
    return DraggableScrollableSheet(
      initialChildSize: 0.56,
      minChildSize: 0.3,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 48, height: 6, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)))),
                const SizedBox(height: 12),
                Text(opportunity['title'] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (img != null && img.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(img, height: 160, width: double.infinity, fit: BoxFit.cover, errorBuilder: (ctx, e, st) => Container(height: 160, color: Colors.grey.shade200, child: Icon(Icons.image_not_supported, size: 48, color: Colors.grey.shade400))),
                  )
                else
                  Container(height: 160, color: Colors.grey.shade200),
                const SizedBox(height: 12),
                const Text('Descrição:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(opportunity['description'] ?? ''),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Inscrito em "${opportunity['title']}"')));
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Voluntariar-me'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange.shade400,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Modal para criar voluntariado
class CreateVolunteerModal extends StatefulWidget {
  const CreateVolunteerModal({super.key});

  @override
  State<CreateVolunteerModal> createState() => _CreateVolunteerModalState();
}

class _CreateVolunteerModalState extends State<CreateVolunteerModal> {
  final _formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final imageCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final dateCtrl = TextEditingController();
  final capacityCtrl = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    imageCtrl.dispose();
    locationCtrl.dispose();
    dateCtrl.dispose();
    capacityCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);

    final Map<String, dynamic> payload = {
      'title': titleCtrl.text.trim(),
      'description': descCtrl.text.trim(),
      'imageUrl': imageCtrl.text.trim(),
      'location': locationCtrl.text.trim(),
      'date': dateCtrl.text.isNotEmpty ? dateCtrl.text : null,
      'capacity': capacityCtrl.text.isNotEmpty ? int.tryParse(capacityCtrl.text) ?? 0 : 0,
    };

    try {
      final created = await VolunteerService.create(payload);
      if (!mounted) return;
      Navigator.pop(context, created);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao criar: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _pickDate() async {
    final hoje = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: hoje,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) {
      dateCtrl.text = d.toIso8601String();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 48, height: 6, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)))),
                const SizedBox(height: 12),
                const Text('Criar Voluntariado', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: titleCtrl,
                        validator: (v) => v == null || v.isEmpty ? 'Título obrigatório' : null,
                        decoration: const InputDecoration(labelText: 'Título*'),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: descCtrl,
                        validator: (v) => v == null || v.isEmpty ? 'Descrição obrigatória' : null,
                        decoration: const InputDecoration(labelText: 'Descrição*'),
                        maxLines: 4,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: imageCtrl,
                        decoration: const InputDecoration(labelText: 'URL da imagem (opcional)'),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: locationCtrl,
                        decoration: const InputDecoration(labelText: 'Local (opcional)'),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: dateCtrl,
                        readOnly: true,
                        decoration: const InputDecoration(labelText: 'Data (opcional)'),
                        onTap: _pickDate,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: capacityCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Capacidade (opcional)'),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: loading ? null : _submit,
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange.shade400),
                          child: loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Criar'),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Botão do bottom navigation
class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const _NavButton({required this.icon, required this.label, this.active = false});

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.deepOrange.shade400 : Colors.grey.shade600;
    return Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: color, size: 26), const SizedBox(height: 4), Text(label, style: TextStyle(color: color, fontSize: 12))]);
  }
}