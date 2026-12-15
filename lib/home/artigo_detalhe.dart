import 'dart:async' as async;

import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../chat/chat.dart';
import '../chat/chat_detalhe.dart';
import '../home/home.dart';
import '../services/anuncio_service.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import 'vendedor_perfil.dart';

class ArtigoDetalheScreen extends StatefulWidget {
  final AnuncioItem anuncio;
  final String? vendedorNome;
  final String? vendedorCampus;
  final String? vendedorAvatar;

  const ArtigoDetalheScreen({
    super.key,
    required this.anuncio,
    this.vendedorNome,
    this.vendedorCampus,
    this.vendedorAvatar,
  });

  @override
  State<ArtigoDetalheScreen> createState() => _ArtigoDetalheScreenState();
}

class _ArtigoDetalheScreenState extends State<ArtigoDetalheScreen> {
  final PageController _pageController = PageController();
  int _currentImageIndex = 0;
  bool _isProprioAnuncio = false;
  bool _isSendingProposal = false;

  late final List<String> _imagens = widget.anuncio.imagens.isNotEmpty
      ? widget.anuncio.imagens
      : (widget.anuncio.imageUrl.isNotEmpty ? [widget.anuncio.imageUrl] : ['']);

  @override
  void initState() {
    super.initState();
    _verificarSeEProprioAnuncio();
  }

  async.Future<void> _verificarSeEProprioAnuncio() async {
    final user = await AuthService.obterUtilizadorLocal();
    if (!mounted || user == null) return;
    final meuId = user['_id']?.toString() ?? '';
    if (meuId.isNotEmpty && meuId == widget.anuncio.vendedorId) {
      setState(() => _isProprioAnuncio = true);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  async.Future<void> _alternarFavorito() async {
    final estadoAnterior = widget.anuncio.isFavorito;
    setState(() {
      widget.anuncio.isFavorito = !estadoAnterior;
    });

    try {
      final novoEstado = await AnuncioService.toggleFavorito(widget.anuncio.id);
      if (!mounted) return;
      setState(() {
        widget.anuncio.isFavorito = novoEstado;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        widget.anuncio.isFavorito = estadoAnterior;
      });
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  async.Future<void> _fazerProposta() async {
    setState(() => _isSendingProposal = true);

    try {
      final conversaJson = await ChatService.iniciarOuObterConversa(
        anuncioId: widget.anuncio.id,
      );

      if (!mounted) return;

      final conversa = ChatConversaItem(
        id: conversaJson['_id']?.toString() ?? '',
        nomeUtilizador: _vendedorNome,
        tipoAnuncio: widget.anuncio.tipo == 'Doar'
            ? 'Doação'
            : widget.anuncio.tipo,
        tituloAnuncio: widget.anuncio.titulo,
        ultimaMensagem:
            conversaJson['ultimaMensagemTexto']?.toString() ?? 'Olá!',
        tempoAtras: 'Agora',
        avatarUrl: _vendedorAvatar,
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatDetalheScreen(conversa: conversa),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isSendingProposal = false);
      }
    }
  }

  void _mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: const Color(0xFFC63628),
      ),
    );
  }

  String get _categoriaExibicao {
    if (widget.anuncio.subcategoria.isNotEmpty &&
        widget.anuncio.subcategoria != 'Tudo') {
      return '${widget.anuncio.categoria} • ${widget.anuncio.subcategoria}';
    }
    return widget.anuncio.categoria.isNotEmpty
        ? widget.anuncio.categoria
        : 'Geral';
  }

  String get _vendedorNome =>
      widget.vendedorNome ?? widget.anuncio.vendedorNome;

  String get _vendedorAvatar =>
      widget.vendedorAvatar ?? widget.anuncio.vendedorAvatar;

  String get _campusExibicao {
    final campusVendedor = widget.vendedorCampus;
    if (campusVendedor != null && campusVendedor.isNotEmpty) {
      return campusVendedor;
    }
    if (widget.anuncio.vendedorCampus.isNotEmpty) {
      return widget.anuncio.vendedorCampus;
    }
    return widget.anuncio.localizacao.isNotEmpty
        ? widget.anuncio.localizacao
        : 'Campus P.Porto';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Conteúdo principal em Scroll
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Área Superior da Imagem (Carrossel + Botões sobrepostos)
                  SizedBox(
                    height: 370,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          itemCount: _imagens.length,
                          onPageChanged: (index) {
                            setState(() => _currentImageIndex = index);
                          },
                          itemBuilder: (context, index) {
                            final imgUrl = _imagens[index];
                            return Container(
                              color: const Color(0xFFF3F3F5),
                              child: imgUrl.isNotEmpty
                                  ? Image.network(
                                      imgUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Center(
                                            child: Icon(
                                              Icons.checkroom,
                                              size: 64,
                                              color: AppColors.hintGrey,
                                            ),
                                          ),
                                    )
                                  : const Center(
                                      child: Icon(
                                        Icons.checkroom,
                                        size: 64,
                                        color: AppColors.hintGrey,
                                      ),
                                    ),
                            );
                          },
                        ),

                        // Barra Superior (< e ...)
                        SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 6.0,
                            ),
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
                                IconButton(
                                  onPressed: () {},
                                  icon: const Icon(
                                    Icons.more_horiz,
                                    color: AppColors.textDark,
                                    size: 26,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Indicadores (bolinhas) da galeria no centro inferior
                        if (_imagens.length > 1)
                          Positioned(
                            bottom: 16,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(_imagens.length, (index) {
                                final isSelected = _currentImageIndex == index;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 3.5,
                                  ),
                                  width: isSelected ? 7 : 5.5,
                                  height: isSelected ? 7 : 5.5,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryPurple
                                        : const Color(0xFFD0CBD4),
                                    shape: BoxShape.circle,
                                  ),
                                );
                              }),
                            ),
                          ),

                        // Botão de Favorito no canto inferior direito
                        Positioned(
                          right: 18,
                          bottom: 14,
                          child: GestureDetector(
                            onTap: _alternarFavorito,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEBE8E6)
                                    .withValues(alpha: 0.92),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                widget.anuncio.isFavorito
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 20,
                                color: widget.anuncio.isFavorito
                                    ? const Color(0xFFC63628)
                                    : AppColors.textDark,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 2. Informação Textual e Especificações
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.anuncio.tipo}  •  $_campusExibicao',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.hintGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),

                        Text(
                          widget.anuncio.titulo,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 10),

                        Text(
                          widget.anuncio.descricao,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textDark,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 28),

                        const Text(
                          'Detalhes do artigo',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 12),

                        _DetalheSpecRow(
                          label: 'Categoria',
                          value: _categoriaExibicao,
                        ),
                        _DetalheSpecRow(
                          label: 'Marca',
                          value: widget.anuncio.marca.isNotEmpty
                              ? widget.anuncio.marca
                              : 'Outra',
                        ),
                        _DetalheSpecRow(
                          label: 'Estado',
                          value: widget.anuncio.estado,
                        ),
                        _DetalheSpecRow(
                          label: 'Tamanho',
                          value: widget.anuncio.tamanho,
                        ),
                        _DetalheSpecRow(
                          label: 'Cor',
                          value: widget.anuncio.cor.isNotEmpty
                              ? widget.anuncio.cor
                              : '-',
                          showDivider: false,
                        ),
                        const SizedBox(height: 28),

                        const Text(
                          'Vendido por:',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 14),

                        Row(
                          children: [
                            CircleAvatar(
                              radius: 23,
                              backgroundColor: AppColors.socialBgGrey,
                              backgroundImage: _vendedorAvatar.isNotEmpty
                                  ? NetworkImage(_vendedorAvatar)
                                  : null,
                              child: _vendedorAvatar.isEmpty
                                  ? const Icon(
                                      Icons.person,
                                      color: AppColors.primaryPurple,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _vendedorNome,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _campusExibicao,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.hintGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => VendedorPerfilScreen(
                                      nomeVendedor: _vendedorNome,
                                      campusVendedor: _campusExibicao,
                                      avatarUrl: _vendedorAvatar,
                                    ),
                                  ),
                                );
                              },
                              child: const Row(
                                children: [
                                  Text(
                                    'Ver mais anúncios',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.hintGrey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.textDark,
                                    size: 20,
                                  ),
                                ],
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

          // 3. Botão Fixo Inferior "Fazer uma proposta"
          if (!_isProprioAnuncio)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSendingProposal ? null : _fazerProposta,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSendingProposal
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'Fazer uma proposta',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DetalheSpecRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _DetalheSpecRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 13.0, horizontal: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.socialBgGrey.withValues(alpha: 0.7),
          ),
      ],
    );
  }
}
