import 'package:flutter/material.dart';

import '../app_colors.dart';
import 'artigo_detalhe.dart';
import '../home/home.dart';

class VendedorPerfilScreen extends StatefulWidget {
  final String nomeVendedor;
  final String campusVendedor;
  final String avatarUrl;

  const VendedorPerfilScreen({
    super.key,
    required this.nomeVendedor,
    required this.campusVendedor,
    required this.avatarUrl,
  });

  @override
  State<VendedorPerfilScreen> createState() => _VendedorPerfilScreenState();
}

class _VendedorPerfilScreenState extends State<VendedorPerfilScreen> {
  // Lista de exemplo dos artigos do vendedor (futuramente virá da API)
  final List<AnuncioItem> _artigosVendedor = [
    AnuncioItem(
      id: '1',
      titulo: 'Camisola Castanha da Zara',
      tipo: 'Doar',
      tamanho: 'M',
      estado: 'Muito Bom',
      descricao: 'Camisola de malha amarela da zara.',
      imageUrl: 'https://images.unsplash.com/photo-1620799140408-edc6dcb6d633?auto=format&fit=crop&w=500&q=80',
      isFavorito: false,
    ),
    AnuncioItem(
      id: '2',
      titulo: 'Camisola Castanha da Zara',
      tipo: 'XL',
      tamanho: 'M',
      estado: 'Bom',
      descricao: 'Camisola de malha castanha da zara.',
      imageUrl: 'https://images.unsplash.com/photo-1614975059251-992f11792b9f?auto=format&fit=crop&w=500&q=80',
      isFavorito: true,
    ),
    AnuncioItem(
      id: '3',
      titulo: 'Camisola Castanha da Zara',
      tipo: 'Doar',
      tamanho: 'M',
      estado: 'Muito Bom',
      descricao: 'Casaco de malha castanha aos quadrados da zara.',
      imageUrl: 'https://images.unsplash.com/photo-1576566588028-4147f3842f27?auto=format&fit=crop&w=500&q=80',
      isFavorito: false,
    ),
    AnuncioItem(
      id: '4',
      titulo: 'Camisola Castanha da Zara',
      tipo: 'Doar',
      tamanho: 'M',
      estado: 'Muito Bom',
      descricao: 'Camisola de malha vermelha de ziper da zara.',
      imageUrl: 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?auto=format&fit=crop&w=500&q=80',
      isFavorito: false,
    ),
    AnuncioItem(
      id: '5',
      titulo: 'Camisola Castanha da Zara',
      tipo: 'Doar',
      tamanho: 'M',
      estado: 'Bom',
      descricao: 'Camisola de gola alta castanha.',
      imageUrl: 'https://images.unsplash.com/photo-1614975059251-992f11792b9f?auto=format&fit=crop&w=500&q=80',
      isFavorito: false,
    ),
    AnuncioItem(
      id: '6',
      titulo: 'Camisola Rosa de Malha',
      tipo: 'Troca',
      tamanho: 'S',
      estado: 'Muito Bom',
      descricao: 'Camisola de malha entrançada cor-de-rosa.',
      imageUrl: 'https://images.unsplash.com/photo-1576566588028-4147f3842f27?auto=format&fit=crop&w=500&q=80',
      isFavorito: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // Cabeçalho (< | Nome do Vendedor)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.textDark,
                        size: 22,
                      ),
                    ),
                  ),
                  Text(
                    widget.nomeVendedor,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Grelha de Produtos do Vendedor
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                itemCount: _artigosVendedor.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.63,
                ),
                itemBuilder: (context, index) {
                  final item = _artigosVendedor[index];
                  return _VendedorAnuncioCard(
                    item: item,
                    onFavoriteToggle: () {
                      setState(() {
                        item.isFavorito = !item.isFavorito;
                      });
                    },
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ArtigoDetalheScreen(
                            anuncio: item,
                            vendedorNome: widget.nomeVendedor,
                            vendedorCampus: widget.campusVendedor,
                            vendedorAvatar: widget.avatarUrl,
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

class _VendedorAnuncioCard extends StatelessWidget {
  final AnuncioItem item;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onTap;

  const _VendedorAnuncioCard({
    required this.item,
    required this.onFavoriteToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.borderGrey.withValues(alpha: 0.55),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3F3F5),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(17),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(17),
                      ),
                      child: Image.network(
                        item.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Center(
                          child: Icon(
                            Icons.checkroom,
                            size: 40,
                            color: AppColors.hintGrey,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: GestureDetector(
                      onTap: onFavoriteToggle,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBE8E6)
                              .withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.isFavorito
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 18,
                          color: item.isFavorito
                              ? const Color(0xFFC63628)
                              : AppColors.textDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.tipo}  •  ${item.tamanho}  •  ${item.estado}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        item.descricao,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textDark,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
