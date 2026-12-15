import 'dart:async' as async;

import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../home/artigo_detalhe.dart';
import '../home/home.dart';
import '../services/anuncio_service.dart';

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<AnuncioItem> _favoritos = [];
  bool _isLoading = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarFavoritos();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  async.Future<void> _carregarFavoritos({bool silencioso = false}) async {
    if (!silencioso) {
      setState(() {
        _isLoading = true;
        _erro = null;
      });
    }

    try {
      final listaJson = await AnuncioService.listarFavoritos();
      if (!mounted) return;

      setState(() {
        _favoritos = listaJson.map((json) {
          final id = json['_id']?.toString() ?? '';
          return AnuncioItem.fromJson(json, favoritosIds: {id});
        }).toList();
        _isLoading = false;
        _erro = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  List<AnuncioItem> get _favoritosFiltrados {
    if (_searchQuery.isEmpty) return _favoritos;
    final query = _searchQuery.toLowerCase();
    return _favoritos
        .where(
          (item) =>
              item.titulo.toLowerCase().contains(query) ||
              item.descricao.toLowerCase().contains(query) ||
              item.marca.toLowerCase().contains(query),
        )
        .toList();
  }

  async.Future<void> _removerFavorito(int indexNoFiltrado) async {
    final itemRemovido = _favoritosFiltrados[indexNoFiltrado];
    final indexOriginal = _favoritos.indexOf(itemRemovido);

    setState(() {
      _favoritos.removeAt(indexOriginal);
    });

    try {
      await AnuncioService.toggleFavorito(itemRemovido.id);
      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Removido dos favoritos'),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'Anular',
            textColor: Colors.white,
            onPressed: () async {
              setState(() {
                _favoritos.insert(indexOriginal, itemRemovido);
              });
              try {
                await AnuncioService.toggleFavorito(itemRemovido.id);
              } catch (_) {
                if (mounted) _carregarFavoritos(silencioso: true);
              }
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _favoritos.insert(indexOriginal, itemRemovido);
      });
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: const Color(0xFFC63628),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final listaExibida = _favoritosFiltrados;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // 1. Cabeçalho (< | Favoritos | Lupa)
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
                  const Text(
                    'Favoritos',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _isSearching = !_isSearching;
                        if (!_isSearching) {
                          _searchController.clear();
                          _searchQuery = '';
                        }
                      });
                    },
                    icon: Icon(
                      _isSearching ? Icons.close : Icons.search,
                      color: AppColors.textDark,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            // Barra de pesquisa expansível ao carregar na lupa
            if (_isSearching)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 8),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 14.5,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Pesquisar nos favoritos...',
                    hintStyle: const TextStyle(
                      color: AppColors.hintGrey,
                      fontSize: 14.5,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.hintGrey,
                      size: 20,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 11,
                      horizontal: 16,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(
                        color: AppColors.borderGrey.withValues(alpha: 0.7),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(
                        color: AppColors.primaryPurple,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // 2. Grelha de Produtos Favoritos
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryPurple,
                      ),
                    )
                  : _erro != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _erro!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.hintGrey,
                                fontSize: 14.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _carregarFavoritos,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryPurple,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _carregarFavoritos,
                      color: AppColors.primaryPurple,
                      child: listaExibida.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(top: 140),
                              children: [
                                Center(
                                  child: Text(
                                    _searchQuery.isEmpty
                                        ? 'Ainda não tens artigos nos favoritos.'
                                        : 'Nenhum favorito encontrado.',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: AppColors.hintGrey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : GridView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
                              itemCount: listaExibida.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    childAspectRatio: 0.72,
                                  ),
                              itemBuilder: (context, index) {
                                final item = listaExibida[index];
                                return _FavoritoCard(
                                  item: item,
                                  onRemoveFavorite: () =>
                                      _removerFavorito(index),
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ArtigoDetalheScreen(anuncio: item),
                                      ),
                                    );
                                    // Recarrega caso o utilizador tenha removido o favorito no detalhe
                                    _carregarFavoritos(silencioso: true);
                                  },
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritoCard extends StatelessWidget {
  final AnuncioItem item;
  final VoidCallback onRemoveFavorite;
  final VoidCallback onTap;

  const _FavoritoCard({
    required this.item,
    required this.onRemoveFavorite,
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
            // Imagem + Botão Coração
            Expanded(
              flex: 7,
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
                      child: item.imageUrl.isNotEmpty
                          ? Image.network(
                              item.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Center(
                                    child: Icon(
                                      Icons.checkroom,
                                      size: 40,
                                      color: AppColors.hintGrey,
                                    ),
                                  ),
                            )
                          : const Center(
                              child: Icon(
                                Icons.checkroom,
                                size: 40,
                                color: AppColors.hintGrey,
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: GestureDetector(
                      onTap: onRemoveFavorite,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBE8E6)
                              .withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite,
                          size: 18,
                          color: Color(0xFFC63628),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Título + Detalhes
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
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
