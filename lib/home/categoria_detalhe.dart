import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../app_colors.dart';
import 'categoria_produtos.dart';

class SubcategoriaItem {
  final String label;
  final dynamic icon;

  const SubcategoriaItem({required this.label, required this.icon});
}

class CategoriaDetalheScreen extends StatelessWidget {
  final String categoriaNome;

  const CategoriaDetalheScreen({super.key, required this.categoriaNome});

  // Devolve as subcategorias exatas consoante a categoria principal escolhida
  List<SubcategoriaItem> _getSubcategorias() {
    switch (categoriaNome.toLowerCase()) {
      case 'mulher':
        return const [
          SubcategoriaItem(label: 'Tudo', icon: Icons.apps),
          SubcategoriaItem(
            label: 'Camisolas e Sweats',
            icon: FontAwesomeIcons.shirt,
          ),
          SubcategoriaItem(label: 'Casacos', icon: Icons.checkroom),
          SubcategoriaItem(label: 'Calças e Jeans', icon: Icons.straighten),
          SubcategoriaItem(
            label: 'Saias e Calções',
            icon: FontAwesomeIcons.personDress,
          ),
          SubcategoriaItem(
            label: 'Vestidos',
            icon: FontAwesomeIcons.personDress,
          ),
          SubcategoriaItem(label: 'Calçado', icon: FontAwesomeIcons.shoePrints),
          SubcategoriaItem(label: 'Malas e Mochilas', icon: Icons.shopping_bag),
          SubcategoriaItem(label: 'Acessórios', icon: FontAwesomeIcons.glasses),
          SubcategoriaItem(label: 'Outros', icon: Icons.more_horiz),
        ];

      case 'homem':
        return const [
          SubcategoriaItem(label: 'Tudo', icon: Icons.apps),
          SubcategoriaItem(
            label: 'Camisolas e Sweats',
            icon: FontAwesomeIcons.shirt,
          ),
          SubcategoriaItem(label: 'Casacos', icon: Icons.checkroom),
          SubcategoriaItem(label: 'Calças e Jeans', icon: Icons.straighten),
          SubcategoriaItem(label: 'Calções', icon: Icons.accessibility_new),
          SubcategoriaItem(label: 'Calçado', icon: FontAwesomeIcons.shoePrints),
          SubcategoriaItem(label: 'Mochilas e Malas', icon: Icons.work),
          SubcategoriaItem(label: 'Acessórios', icon: FontAwesomeIcons.glasses),
          SubcategoriaItem(label: 'Outros', icon: Icons.more_horiz),
        ];

      case 'académico':
        return const [
          SubcategoriaItem(label: 'Tudo', icon: Icons.apps),
          SubcategoriaItem(label: 'Capa', icon: FontAwesomeIcons.userGraduate),
          SubcategoriaItem(label: 'Casaco / Batina', icon: Icons.checkroom),
          SubcategoriaItem(
            label: 'Camisa branca',
            icon: FontAwesomeIcons.shirt,
          ),
          SubcategoriaItem(label: 'Saia / Calças', icon: Icons.straighten),
          SubcategoriaItem(label: 'Gravata', icon: FontAwesomeIcons.userTie),
          SubcategoriaItem(label: 'Sapatos', icon: FontAwesomeIcons.shoePrints),
          SubcategoriaItem(
            label: 'Meias / Collants',
            icon: FontAwesomeIcons.socks,
          ),
          SubcategoriaItem(label: 'Pasta académica', icon: Icons.work),
          SubcategoriaItem(
            label: 'Emblemas e Fitas',
            icon: Icons.workspace_premium,
          ),
          SubcategoriaItem(label: 'Outros', icon: Icons.more_horiz),
        ];

      default: // Unisexo ou Todos
        return const [
          SubcategoriaItem(label: 'Tudo', icon: Icons.apps),
          SubcategoriaItem(label: 'Camisolas', icon: FontAwesomeIcons.shirt),
          SubcategoriaItem(label: 'Casacos', icon: Icons.checkroom),
          SubcategoriaItem(label: 'Calças e Jeans', icon: Icons.straighten),
          SubcategoriaItem(label: 'Calções', icon: Icons.accessibility_new),
          SubcategoriaItem(label: 'Calçado', icon: FontAwesomeIcons.shoePrints),
          SubcategoriaItem(label: 'Mochilas e Malas', icon: Icons.work),
          SubcategoriaItem(label: 'Acessórios', icon: FontAwesomeIcons.glasses),
          SubcategoriaItem(label: 'Outros', icon: Icons.more_horiz),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final subcategorias = _getSubcategorias();
    final tituloPagina = categoriaNome.toLowerCase() == 'todos'
        ? 'Todas as categorias'
        : 'Categorias ${categoriaNome.toLowerCase()}';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),

            // Cabeçalho: Botão Voltar | Título Centrado | Lupa de Pesquisa
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: AppColors.textDark,
                      size: 22,
                    ),
                  ),
                  Text(
                    tituloPagina,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CategoriaProdutosScreen(
                            categoriaNome: categoriaNome,
                            subcategoriaInicial: 'Tudo',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.search,
                      color: AppColors.textDark,
                      size: 25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Lista de Subcategorias
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(24.0, 0, 24.0, 24.0),
                itemCount: subcategorias.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.socialBgGrey.withValues(alpha: 0.7),
                ),
                itemBuilder: (context, index) {
                  final sub = subcategorias[index];
                  return _SubcategoriaTile(
                    item: sub,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CategoriaProdutosScreen(
                            categoriaNome: categoriaNome,
                            subcategoriaInicial: sub.label,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubcategoriaTile extends StatelessWidget {
  final SubcategoriaItem item;
  final VoidCallback onTap;

  const _SubcategoriaTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
        child: Row(
          children: [
            // Círculo lilás claro com ícone roxo
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryPurple.withValues(alpha: 0.22),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: item.icon is FaIconData
                    ? FaIcon(
                        item.icon,
                        color: AppColors.primaryPurple,
                        size: 18,
                      )
                    : Icon(
                        item.icon as IconData,
                        color: AppColors.primaryPurple,
                        size: 20,
                      ),
              ),
            ),
            const SizedBox(width: 18),

            // Nome da subcategoria
            Expanded(
              child: Text(
                item.label,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
            ),

            // Seta à direita
            const Icon(
              Icons.chevron_right,
              color: AppColors.textDark,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
