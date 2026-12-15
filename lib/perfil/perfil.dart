import 'dart:async' as async;

import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../auth/login.dart';
import '../services/anuncio_service.dart';
import '../services/auth_service.dart';
import 'editar_perfil.dart';
import 'favoritos.dart';
import 'meus_anuncios.dart';
import 'meus_pedidos.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => PerfilScreenState();
}

class PerfilScreenState extends State<PerfilScreen> {
  String _nomeUtilizador = '';
  String _emailUtilizador = '';
  String _avatarUrl = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarDadosUtilizador();
  }

  // Método público caso precises de atualizar o perfil a partir do MainLayout
  async.Future<void> recarregar() async {
    await _carregarDadosUtilizador();
  }

  async.Future<void> _carregarDadosUtilizador() async {
    final user = await AuthService.obterUtilizadorLocal();
    if (!mounted) return;

    setState(() {
      if (user != null) {
        _nomeUtilizador = user['nome']?.toString() ?? 'Utilizador EcoWear';
        _emailUtilizador = user['email']?.toString() ?? '';
        _avatarUrl = AnuncioService.resolverImagemUrl(
          user['avatarUrl']?.toString(),
        );
      }
      _isLoading = false;
    });
  }

  async.Future<void> _terminarSessao(BuildContext context) async {
    await AuthService.terminarSessao();
    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  async.Future<void> _abrirEditarPerfil() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditarPerfilScreen(
          nomeInicial: _nomeUtilizador,
          emailInicial: _emailUtilizador,
          avatarUrl: _avatarUrl,
        ),
      ),
    );

    if (resultado != null && resultado is Map<String, dynamic>) {
      setState(() {
        _nomeUtilizador = resultado['nome']?.toString() ?? _nomeUtilizador;
        _emailUtilizador = resultado['email']?.toString() ?? _emailUtilizador;
        if (resultado['avatarUrl'] != null) {
          _avatarUrl = AnuncioService.resolverImagemUrl(
            resultado['avatarUrl'].toString(),
          );
        }
      });

      // Atualiza também os dados guardados localmente
      final userAtual = await AuthService.obterUtilizadorLocal() ?? {};
      userAtual['nome'] = _nomeUtilizador;
      userAtual['email'] = _emailUtilizador;
      if (resultado['avatarUrl'] != null) {
        userAtual['avatarUrl'] = resultado['avatarUrl'];
      }
      await AuthService.guardarUtilizadorLocal(userAtual);
    } else {
      // Recarrega caso o EditarPerfilScreen tenha gravado diretamente no AuthService
      await _carregarDadosUtilizador();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Cartão Superior do Utilizador (Roxo Escuro)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF4E2276),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4E2276).withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      backgroundImage: _avatarUrl.isNotEmpty
                          ? NetworkImage(_avatarUrl)
                          : null,
                      child: _avatarUrl.isEmpty
                          ? const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 30,
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _nomeUtilizador.isNotEmpty
                                      ? _nomeUtilizador
                                      : 'Utilizador EcoWear',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _emailUtilizador,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),

              // 2. Cartão de Atividade (Favoritos, Os meus pedidos, Os meus anúncios)
              _MenuCardContainer(
                children: [
                  _PerfilMenuTile(
                    icon: Icons.favorite,
                    title: 'Favoritos',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FavoritosScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDivider(),
                  _PerfilMenuTile(
                    icon: Icons.receipt_long,
                    title: 'Os meus pedidos',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MeusPedidosScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDivider(),
                  _PerfilMenuTile(
                    icon: Icons.shopping_bag,
                    title: 'Os meus anúncios',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MeusAnunciosScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // 3. Título da secção Definições
              const Padding(
                padding: EdgeInsets.only(left: 4.0, bottom: 14.0),
                child: Text(
                  'Definições',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.hintGrey,
                  ),
                ),
              ),

              // 4. Cartão de Definições (Perfil, Gerir Notificações, Terminar sessão)
              _MenuCardContainer(
                children: [
                  _PerfilMenuTile(
                    icon: Icons.account_circle,
                    title: 'Perfil',
                    subtitle: 'Altere os dados da sua conta.',
                    onTap: _abrirEditarPerfil,
                  ),
                  _buildDivider(),
                  _PerfilMenuTile(
                    icon: Icons.mail,
                    title: 'Gerir Notificações',
                    subtitle: 'Gerir as notificações',
                    onTap: () {
                      // Futura página/modal de notificações
                    },
                  ),
                  _buildDivider(),
                  _PerfilMenuTile(
                    icon: Icons.logout_rounded,
                    title: 'Terminar sessão',
                    subtitle: 'Sair da conta atual.',
                    onTap: () => _terminarSessao(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 20,
      endIndent: 20,
      color: AppColors.socialBgGrey.withValues(alpha: 0.7),
    );
  }
}

class _MenuCardContainer extends StatelessWidget {
  final List<Widget> children;

  const _MenuCardContainer({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Column(children: children),
      ),
    );
  }
}

class _PerfilMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _PerfilMenuTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryPurple.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF4E2276), size: 21),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.hintGrey,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textDark,
              size: 26,
            ),
          ],
        ),
      ),
    );
  }
}
