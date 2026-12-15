import 'dart:ui';

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'home/home.dart';
import 'anunciar/anunciar.dart';
import 'chat/chat.dart';
import 'perfil/perfil.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();
  final GlobalKey<ChatScreenState> _chatKey = GlobalKey<ChatScreenState>();

  int _currentIndex = 0;

  // Lista dos ecrãs principais ligados à Tab Bar
  // (O índice 1 é o Anunciar, que abre em ecrã inteiro, por isso deixamos um SizedBox vazio nessa posição)
  late final List<Widget> _pages = [
    HomeScreen(key: _homeKey, onAvatarTap: () => _onTabSelected(3)),
    const SizedBox.shrink(),
    ChatScreen(key: _chatKey),
    const PerfilScreen(),
  ];

  void _onNavTap(int index) {
    if (index == 1) {
      // Abre o Anunciar em ecrã inteiro (escondendo a Tab Bar)
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AnunciarScreen()),
      );
      return;
    }

    _onTabSelected(index);
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });

    if (index == 0) {
      _homeKey.currentState?.recarregar();
    } else if (index == 2) {
      _chatKey.currentState?.recarregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody:
          true, // Permite que o conteúdo dos ecrãs passe por baixo da barra
      // IndexedStack preserva o estado (scroll, favoritos, etc.) ao mudar de separador
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: _FloatingNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}

class _FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _FloatingNavBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        'icon': Icons.home_rounded,
        'outlined': Icons.home_outlined,
        'label': 'Início',
      },
      {
        'icon': Icons.add_circle,
        'outlined': Icons.add_circle_outline,
        'label': 'Anunciar',
      },
      {'icon': Icons.mail, 'outlined': Icons.mail_outline, 'label': 'Chat'},
      {
        'icon': Icons.account_circle,
        'outlined': Icons.account_circle_outlined,
        'label': 'Perfil',
      },
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        child: Container(
          height: 72, // height: 72px do Figma
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26), // border-radius: 26px
            boxShadow: const [
              BoxShadow(
                color: AppColors.borderGrey, // #B5AEBB
                blurRadius: 74.7, // 0px 0px 74.7px #B5AEBB
                spreadRadius: 0,
                offset: Offset.zero,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  // background: rgba(255, 255, 255, 0.56)
                  color: Colors.white.withValues(alpha: 0.56),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: const Color(0xFFDADADA), // border: 1px solid #DADADA
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(items.length, (index) {
                    final isSelected = currentIndex == index;
                    final item = items[index];

                    return GestureDetector(
                      onTap: () => onTap(index),
                      behavior: HitTestBehavior.opaque,
                      child: SizedBox(
                        width: 58, // Largura proporcional ao 56px do Figma
                        height: 50,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Icon(
                              isSelected
                                  ? item['icon'] as IconData
                                  : item['outlined'] as IconData,
                              color: AppColors.textDark, // #333333
                              size: 24, // width: 24px; height: 24px
                            ),
                            const SizedBox(height: 6), // gap: 6px
                            Text(
                              item['label'] as String,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 14, // font-size: 14px
                                height: 20 / 14, // line-height: 20px
                                fontWeight: isSelected
                                    ? FontWeight
                                          .w600 // weight: 600 ativo
                                    : FontWeight.w400, // weight: 400 inativo
                                color: AppColors.textDark, // #333333
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
