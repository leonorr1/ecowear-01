import 'dart:async' as async;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../anunciar/anunciar.dart';
import '../app_colors.dart';
import '../services/anuncio_service.dart';
import '../services/auth_service.dart';
import 'categoria_detalhe.dart';
import 'artigo_detalhe.dart';

class CategoriaItem {
  final String label;
  final dynamic icon;

  const CategoriaItem({required this.label, required this.icon});
}

class AnuncioItem {
  final String id;
  final String titulo;
  final String tipo;
  final String tamanho;
  final String estado;
  final String descricao;
  final String imageUrl;
  final List<String> imagens;
  final String localizacao;
  final String categoria;
  final String subcategoria;
  final String marca;
  final String cor;
  final String vendedorId;
  final String vendedorNome;
  final String vendedorCampus;
  final String vendedorAvatar;
  bool isFavorito;

  AnuncioItem({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.tamanho,
    required this.estado,
    required this.descricao,
    required this.imageUrl,
    this.imagens = const [],
    this.localizacao = '',
    this.categoria = '',
    this.subcategoria = 'Tudo',
    this.marca = '',
    this.cor = '',
    this.vendedorId = '',
    this.vendedorNome = 'Utilizador EcoWear',
    this.vendedorCampus = '',
    this.vendedorAvatar = '',
    this.isFavorito = false,
  });

  factory AnuncioItem.fromJson(
    Map<String, dynamic> json, {
    Set<String> favoritosIds = const {},
  }) {
    final id = json['_id']?.toString() ?? '';
    final rawImagens = (json['imagens'] as List<dynamic>?) ?? [];
    final imagensResolvidas = rawImagens
        .map((img) => AnuncioService.resolverImagemUrl(img.toString()))
        .where((url) => url.isNotEmpty)
        .toList();

    final vendedor = json['vendedor'] is Map<String, dynamic>
        ? json['vendedor'] as Map<String, dynamic>
        : <String, dynamic>{};

    return AnuncioItem(
      id: id,
      titulo: json['titulo']?.toString() ?? 'Sem título',
      tipo: json['tipoAnuncio']?.toString() ?? 'Doação',
      tamanho: json['tamanho']?.toString() ?? '-',
      estado: json['estadoArtigo']?.toString() ?? '-',
      descricao: json['descricao']?.toString() ?? '',
      imageUrl: imagensResolvidas.isNotEmpty ? imagensResolvidas.first : '',
      imagens: imagensResolvidas,
      localizacao: json['localizacao']?.toString() ?? '',
      categoria: json['categoria']?.toString() ?? '',
      subcategoria: json['subcategoria']?.toString() ?? 'Tudo',
      marca: json['marca']?.toString() ?? '',
      cor: json['cor']?.toString() ?? '',
      vendedorId: vendedor['_id']?.toString() ?? '',
      vendedorNome: vendedor['nome']?.toString() ?? 'Estudante EcoWear',
      vendedorCampus: vendedor['campus']?.toString() ?? '',
      vendedorAvatar: AnuncioService.resolverImagemUrl(
        vendedor['avatarUrl']?.toString(),
      ),
      isFavorito: favoritosIds.contains(id),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final VoidCallback? onAvatarTap;

  const HomeScreen({super.key, this.onAvatarTap});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final List<CategoriaItem> _categorias = const [
    CategoriaItem(label: 'Mulher', icon: FontAwesomeIcons.personDress),
    CategoriaItem(label: 'Homem', icon: FontAwesomeIcons.userTie),
    CategoriaItem(label: 'Unisexo', icon: FontAwesomeIcons.shirt),
    CategoriaItem(label: 'Académico', icon: Icons.school),
    CategoriaItem(label: 'Todos', icon: Icons.apps),
  ];

  List<AnuncioItem> _anuncios = [];
  bool _isLoading = true;
  String? _erroCarregamento;
  String _primeiroNome = 'Utilizador';
  String _avatarUrl = '';

  @override
  void initState() {
    super.initState();
    _carregarDadosIniciais();
  }

  async.Future<void> recarregar() async {
    await _carregarDadosIniciais(silencioso: _anuncios.isNotEmpty);
  }

  async.Future<void> _carregarDadosIniciais({
    bool silencioso = false,
  }) async {
    if (!silencioso) {
      setState(() {
        _isLoading = true;
        _erroCarregamento = null;
      });
    }

    try {
      // 1. Carrega dados locais do utilizador para o cabeçalho ("Olá, Nome!")
      final user = await AuthService.obterUtilizadorLocal();
      if (user != null) {
        final nomeCompleto = (user['nome']?.toString() ?? '').trim();
        if (nomeCompleto.isNotEmpty) {
          _primeiroNome = nomeCompleto.split(' ').first;
        }
        _avatarUrl = AnuncioService.resolverImagemUrl(
          user['avatarUrl']?.toString(),
        );
      }

      // 2. Carrega anúncios ativos e favoritos em paralelo
      final resultados = await async.Future.wait([
        AnuncioService.listarAnuncios(),
        AnuncioService.obterIdsFavoritos(),
      ]);

      final listaJson = resultados[0] as List<Map<String, dynamic>>;
      final favoritosIds = resultados[1] as Set<String>;

      if (!mounted) return;
      setState(() {
        _anuncios = listaJson
            .map(
              (json) => AnuncioItem.fromJson(json, favoritosIds: favoritosIds),
            )
            .toList();
        _isLoading = false;
        _erroCarregamento = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erroCarregamento = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  async.Future<void> _alternarFavorito(AnuncioItem item) async {
    final estadoAnterior = item.isFavorito;
    setState(() {
      item.isFavorito = !estadoAnterior;
    });

    try {
      final novoEstado = await AnuncioService.toggleFavorito(item.id);
      if (!mounted) return;
      setState(() {
        item.isFavorito = novoEstado;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        item.isFavorito = estadoAnterior;
      });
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryPurple,
                ),
              )
            : _erroCarregamento != null
            ? _buildErrorState()
            : _anuncios.isEmpty
            ? _buildEmptyState(context)
            : _buildPopulatedState(context),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Olá, $_primeiroNome!',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.primaryPurple,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: widget.onAvatarTap,
          child: CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.socialBgGrey,
            backgroundImage: _avatarUrl.isNotEmpty
                ? NetworkImage(_avatarUrl)
                : null,
            child: _avatarUrl.isEmpty
                ? const Icon(
                    Icons.person,
                    color: AppColors.primaryPurple,
                    size: 26,
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          const Spacer(),
          const Icon(
            Icons.wifi_off_rounded,
            size: 56,
            color: AppColors.hintGrey,
          ),
          const SizedBox(height: 16),
          Text(
            _erroCarregamento ?? 'Não foi possível carregar os anúncios.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: AppColors.hintGrey),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _carregarDadosIniciais,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Tentar novamente'),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _carregarDadosIniciais,
      color: AppColors.primaryPurple,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 110),
        child: SizedBox(
          height: MediaQuery.of(context).size.height - 150,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const Spacer(),
              Center(
                child: Image.asset(
                  'assets/empty_anuncios.png',
                  width: 220,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Ainda não existem anúncios publicados.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.5,
                  color: AppColors.hintGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 55),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AnunciarScreen(),
                      ),
                    );
                    _carregarDadosIniciais();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'PUBLICAR ANÚNCIO',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopulatedState(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _carregarDadosIniciais,
      color: AppColors.primaryPurple,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 26),

            // Categorias
            const Text(
              'Categorias',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _categorias.map((cat) {
                return _CategoryItem(
                  label: cat.label,
                  icon: cat.icon,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CategoriaDetalheScreen(categoriaNome: cat.label),
                      ),
                    );
                    _carregarDadosIniciais();
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            // Anúncios recomendados
            const Text(
              'Anúncios recomendados',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 16),

            // Grelha de Produtos
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _anuncios.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.63,
              ),
              itemBuilder: (context, index) {
                final item = _anuncios[index];
                return _AnuncioCard(
                  item: item,
                  onFavoriteToggle: () => _alternarFavorito(item),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ArtigoDetalheScreen(anuncio: item),
                      ),
                    );
                    _carregarDadosIniciais();
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final String label;
  final dynamic icon;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.socialBgGrey, width: 1.2),
            ),
            child: Center(
              child: icon is FaIconData
                  ? FaIcon(icon, color: AppColors.primaryPurple, size: 22)
                  : Icon(
                      icon as IconData,
                      color: AppColors.primaryPurple,
                      size: 24,
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnuncioCard extends StatelessWidget {
  final AnuncioItem item;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onTap;

  const _AnuncioCard({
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
