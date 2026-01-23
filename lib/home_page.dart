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
  List<Map<String, dynamic>> enrolledOpportunities = [];
  bool loadingUser = true;
  bool loadingVols = true;
  String? errorVols;
  int _selectedIndex = 1; // Home selecionado por padrão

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFAFAFA),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateModal,
        backgroundColor: Color(0xFFE91E63),
        icon: Icon(Icons.add, color: Colors.white),
        label: Text(
          'Criar Voluntariado',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        elevation: 4,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: loadingUser
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFE91E63)))
            : Column(
                children: [
                  // Header com perfil e suporte
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        // Avatar com iniciais
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Color(0xFFFF9800),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              _getInitials(user?['nome']),
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Nome do usuário
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bem-vinda',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                user?['nome'] ?? 'Utilizador',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Botão Suporte
                        ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Suporte contactado')),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFFF9800),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                          child: Text(
                            'Suporte',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Conteúdo baseado na aba selecionada
                  Expanded(
                    child: _buildSelectedContent(),
                  ),
                ],
              ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavButton(
                icon: Icons.volunteer_activism_outlined,
                label: 'Voluntariados',
                active: _selectedIndex == 0,
                color: Color(0xFFFF6B9D),
                onTap: () => setState(() => _selectedIndex = 0),
              ),
              _NavButton(
                icon: Icons.home_outlined,
                label: 'Início',
                active: _selectedIndex == 1,
                color: Color(0xFFE91E63),
                onTap: () => setState(() => _selectedIndex = 1),
              ),
              _NavButton(
                icon: Icons.favorite_border,
                label: 'Favoritos',
                active: _selectedIndex == 2,
                color: Color(0xFFE91E63),
                onTap: () => setState(() => _selectedIndex = 2),
              ),
              _NavButton(
                icon: Icons.settings_outlined,
                label: 'Definições',
                active: _selectedIndex == 3,
                color: Color(0xFFE91E63),
                onTap: () => setState(() => _selectedIndex = 3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildVolunteerTab();
      case 1:
        return _buildHomeTab();
      case 2:
        return _buildFavoritesTab();
      case 3:
        return _buildSettingsTab();
      default:
        return _buildHomeTab();
    }
  }

  Widget _buildHomeTab() {
    if (loadingVols) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE91E63)),
      );
    }

    if (errorVols != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
            const SizedBox(height: 12),
            Text('Erro: $errorVols'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _carregarVols,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFE91E63),
              ),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: Color(0xFFE91E63),
      onRefresh: _carregarVols,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: opportunities.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final item = opportunities[index];
          return VolunteerCard(
            opportunity: item,
            onTap: () => _openDetail(item),
          );
        },
      ),
    );
  }

  Widget _buildVolunteerTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.volunteer_activism,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Todos os Voluntariados',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Em breve',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesTab() {
    if (enrolledOpportunities.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Nenhuma inscrição',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Os voluntariados em que se inscrever aparecerão aqui',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade500),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => setState(() => _selectedIndex = 1),
              icon: Icon(Icons.search),
              label: Text('Explorar Voluntariados'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFE91E63),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: enrolledOpportunities.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = enrolledOpportunities[index];
        return Dismissible(
          key: Key(item['title'] ?? index.toString()),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) {
            setState(() {
              enrolledOpportunities.removeAt(index);
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Inscrição removida'),
                backgroundColor: Colors.red.shade600,
              ),
            );
          },
          child: EnrolledVolunteerCard(
            opportunity: item,
            onTap: () => _openDetail(item),
          ),
        );
      },
    );
  }

  Widget _buildSettingsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSettingsTile(
          icon: Icons.person_outline,
          title: 'Perfil',
          subtitle: user?['email'] ?? '',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Funcionalidade em breve')),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildSettingsTile(
          icon: Icons.notifications_outlined,
          title: 'Notificações',
          subtitle: 'Gerir notificações',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Funcionalidade em breve')),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildSettingsTile(
          icon: Icons.privacy_tip_outlined,
          title: 'Privacidade',
          subtitle: 'Definições de privacidade',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Funcionalidade em breve')),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildSettingsTile(
          icon: Icons.help_outline,
          title: 'Ajuda',
          subtitle: 'FAQ e suporte',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Funcionalidade em breve')),
            );
          },
        ),
        const SizedBox(height: 24),
        _buildSettingsTile(
          icon: Icons.logout,
          title: 'Terminar Sessão',
          subtitle: 'Sair da conta',
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('Terminar Sessão'),
                content: Text('Tem certeza que deseja sair?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancelar'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: Text(
                      'Sair',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );
          },
          isDestructive: true,
        ),
      ],
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDestructive
                      ? Colors.red.shade50
                      : Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: isDestructive ? Colors.red : Color(0xFFE91E63),
                  size: 22,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDestructive ? Colors.red : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
              ),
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
      builder: (_) => VolunteerDetailSheet(
        opportunity: item,
        onEnroll: () => _enrollInVolunteer(item),
      ),
    );
  }

  void _enrollInVolunteer(Map<String, dynamic> opportunity) {
    // Verificar se já está inscrito
    final alreadyEnrolled = enrolledOpportunities.any(
      (o) => o['title'] == opportunity['title'],
    );

    if (alreadyEnrolled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Já está inscrito neste voluntariado!'),
          backgroundColor: Colors.orange.shade600,
        ),
      );
      return;
    }

    setState(() {
      enrolledOpportunities.add(opportunity);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Inscrito em "${opportunity['title']}" com sucesso!'),
        backgroundColor: Colors.green.shade600,
        action: SnackBarAction(
          label: 'Ver',
          textColor: Colors.white,
          onPressed: () {
            setState(() => _selectedIndex = 2); // Ir para favoritos
          },
        ),
      ),
    );
  }

  Future<void> _openCreateModal() async {
    final created = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CreateVolunteerModal(),
    );

    if (created != null && mounted) {
      setState(() {
        opportunities.insert(0, created);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Voluntariado criado com sucesso!'),
          backgroundColor: Colors.green.shade600,
        ),
      );
    }
  }

  String _getInitials(String? nome) {
    if (nome == null || nome.trim().isEmpty) return 'JA';
    final parts = nome.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
  }
}

/// Cartão de voluntariado com design moderno
class VolunteerCard extends StatelessWidget {
  final Map<String, dynamic> opportunity;
  final VoidCallback? onTap;

  const VolunteerCard({super.key, required this.opportunity, this.onTap});

  @override
  Widget build(BuildContext context) {
    final imageUrl = (opportunity['imageUrl'] as String?) ?? '';
    final title = opportunity['title'] ?? 'Sem título';
    final description = opportunity['description'] ?? 'Sem descrição';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.08),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Imagem
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 100,
                  height: 100,
                  color: Colors.grey.shade200,
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, e, st) => Icon(
                            Icons.image_not_supported,
                            color: Colors.grey.shade400,
                            size: 32,
                          ),
                        )
                      : Icon(
                          Icons.volunteer_activism,
                          color: Colors.grey.shade400,
                          size: 32,
                        ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Conteúdo
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        height: 1.3,
                      ),
                      maxLines: 3,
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
  final VoidCallback? onEnroll;
  
  const VolunteerDetailSheet({
    super.key,
    required this.opportunity,
    this.onEnroll,
  });

  @override
  Widget build(BuildContext context) {
    final img = opportunity['imageUrl'] as String?;
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  opportunity['title'] ?? '',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                if (img != null && img.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      img,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, e, st) => Container(
                        height: 180,
                        color: Colors.grey.shade200,
                        child: Icon(
                          Icons.image_not_supported,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                const SizedBox(height: 16),
                const Text(
                  'Descrição:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  opportunity['description'] ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      if (onEnroll != null) {
                        onEnroll!();
                      }
                    },
                    icon: Icon(Icons.check_circle_outline),
                    label: const Text(
                      'Voluntariar-me',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFE91E63),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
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

/// Botão do bottom navigation
class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color color;
  final VoidCallback? onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active ? color : Colors.grey.shade400,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: active ? color : Colors.grey.shade400,
                fontSize: 11,
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card para voluntariados inscritos (aba favoritos)
class EnrolledVolunteerCard extends StatelessWidget {
  final Map<String, dynamic> opportunity;
  final VoidCallback? onTap;

  const EnrolledVolunteerCard({
    super.key,
    required this.opportunity,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = (opportunity['imageUrl'] as String?) ?? '';
    final title = opportunity['title'] ?? 'Sem título';
    final description = opportunity['description'] ?? 'Sem descrição';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.08),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Imagem
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 100,
                  height: 100,
                  color: Colors.grey.shade200,
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, e, st) => Icon(
                            Icons.image_not_supported,
                            color: Colors.grey.shade400,
                            size: 32,
                          ),
                        )
                      : Icon(
                          Icons.volunteer_activism,
                          color: Color(0xFFE91E63),
                          size: 32,
                        ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Conteúdo
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Badge "Inscrito"
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Inscrito',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.favorite,
                          size: 16,
                          color: Color(0xFFE91E63),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Deslize para remover',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao criar: $e'),
          backgroundColor: Colors.red.shade400,
        ),
      );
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
    if (d != null) {
      dateCtrl.text = d.toIso8601String().split('T')[0];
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
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Título
                Text(
                  'Criar Voluntariado',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Formulário
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: titleCtrl,
                        label: 'Título*',
                        hint: 'Ex: Limpeza de Praia',
                        validator: (v) => v == null || v.isEmpty ? 'Título obrigatório' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      _buildTextField(
                        controller: descCtrl,
                        label: 'Descrição*',
                        hint: 'Descreva o voluntariado...',
                        maxLines: 4,
                        validator: (v) => v == null || v.isEmpty ? 'Descrição obrigatória' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      _buildTextField(
                        controller: imageCtrl,
                        label: 'URL da Imagem',
                        hint: 'https://exemplo.com/imagem.jpg',
                      ),
                      const SizedBox(height: 16),
                      
                      _buildTextField(
                        controller: locationCtrl,
                        label: 'Local',
                        hint: 'Ex: Praia de Matosinhos',
                      ),
                      const SizedBox(height: 16),
                      
                      _buildTextField(
                        controller: dateCtrl,
                        label: 'Data',
                        hint: 'Selecione a data',
                        readOnly: true,
                        onTap: _pickDate,
                        suffixIcon: Icon(Icons.calendar_today, color: Color(0xFFE91E63)),
                      ),
                      const SizedBox(height: 16),
                      
                      _buildTextField(
                        controller: capacityCtrl,
                        label: 'Capacidade',
                        hint: 'Número de voluntários',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 24),
                      
                      // Botões
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Color(0xFFE91E63),
                                side: BorderSide(color: Color(0xFFE91E63), width: 1.5),
                                padding: EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Cancelar',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: loading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFFE91E63),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 14),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                disabledBackgroundColor: Color(0xFFE91E63).withOpacity(0.6),
                              ),
                              child: loading
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'Criar',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      style: TextStyle(fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(
          color: Color(0xFFE91E63),
          fontWeight: FontWeight.w500,
        ),
        hintStyle: TextStyle(
          color: Colors.grey.shade400,
          fontSize: 14,
        ),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFFE91E63), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}