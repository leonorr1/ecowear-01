import 'dart:async' as async;

import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../services/anuncio_service.dart';
import '../widgets/status_badge.dart';
import 'editar_anuncio.dart';

class MeuAnuncioItem {
  final String id;
  String titulo;
  String tipo;
  String tamanho;
  String estadoArtigo;
  String descricao;
  String localizacao;
  String categoria;
  String subcategoria;
  String marca;
  String cor;
  String? imageUrl;
  List<String> imagens;
  String estadoPublicacao;
  bool isAtivo;
  EstadoBadgeType status;

  MeuAnuncioItem({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.tamanho,
    required this.estadoArtigo,
    required this.descricao,
    this.localizacao = '',
    this.categoria = 'Mulher',
    this.subcategoria = '',
    this.marca = 'Outra',
    this.cor = '',
    this.imageUrl,
    this.imagens = const [],
    this.estadoPublicacao = 'Ativo',
    this.isAtivo = true,
    this.status = EstadoBadgeType.ativo,
  });

  factory MeuAnuncioItem.fromJson(Map<String, dynamic> json) {
    final estadoPub = json['status']?.toString() ?? 'Ativo';
    final ativo = estadoPub == 'Ativo';
    final rawImagens = (json['imagens'] as List<dynamic>?) ?? [];
    final imagensResolvidas = rawImagens
        .map((img) => AnuncioService.resolverImagemUrl(img.toString()))
        .where((url) => url.isNotEmpty)
        .toList();

    final EstadoBadgeType badgeStatus;
    if (estadoPub == 'Ativo') {
      badgeStatus = EstadoBadgeType.ativo;
    } else if (estadoPub == 'Concluído') {
      badgeStatus = EstadoBadgeType.concluido;
    } else {
      badgeStatus = EstadoBadgeType.inativo;
    }

    return MeuAnuncioItem(
      id: json['_id']?.toString() ?? '',
      titulo: json['titulo']?.toString() ?? 'Sem título',
      tipo: json['tipoAnuncio']?.toString() ?? 'Doação',
      tamanho: json['tamanho']?.toString() ?? 'M',
      estadoArtigo: json['estadoArtigo']?.toString() ?? 'Muito Bom',
      descricao: json['descricao']?.toString() ?? '',
      localizacao: json['localizacao']?.toString() ?? '',
      categoria: json['categoria']?.toString() ?? 'Mulher',
      subcategoria: json['subcategoria']?.toString() ?? '',
      marca: json['marca']?.toString() ?? 'Outra',
      cor: json['cor']?.toString() ?? '',
      imageUrl: imagensResolvidas.isNotEmpty ? imagensResolvidas.first : null,
      imagens: imagensResolvidas,
      estadoPublicacao: estadoPub,
      isAtivo: ativo,
      status: badgeStatus,
    );
  }
}

class MeusAnunciosScreen extends StatefulWidget {
  const MeusAnunciosScreen({super.key});

  @override
  State<MeusAnunciosScreen> createState() => _MeusAnunciosScreenState();
}

class _MeusAnunciosScreenState extends State<MeusAnunciosScreen> {
  // 0 = Ativos | 1 = Histórico
  int _selectedTabIndex = 0;

  List<MeuAnuncioItem> _anuncios = [];
  bool _isLoading = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarMeusAnuncios();
  }

  async.Future<void> _carregarMeusAnuncios() async {
    setState(() {
      _isLoading = true;
      _erro = null;
    });

    try {
      final listaJson = await AnuncioService.listarMeusAnuncios();
      if (!mounted) return;
      setState(() {
        _anuncios = listaJson
            .map((json) => MeuAnuncioItem.fromJson(json))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  async.Future<void> _desativarAnuncio(MeuAnuncioItem item) async {
    try {
      await AnuncioService.alterarEstadoAnuncio(
        anuncioId: item.id,
        estado: 'Inativo',
      );
      if (!mounted) return;
      setState(() {
        item.estadoPublicacao = 'Inativo';
        item.isAtivo = false;
        item.status = EstadoBadgeType.inativo;
      });
      _mostrarMensagem('Anúncio desativado e movido para o histórico.');
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  async.Future<void> _concluirAnuncio(MeuAnuncioItem item) async {
    try {
      await AnuncioService.alterarEstadoAnuncio(
        anuncioId: item.id,
        estado: 'Concluído',
      );
      if (!mounted) return;
      setState(() {
        item.estadoPublicacao = 'Concluído';
        item.isAtivo = false;
        item.status = EstadoBadgeType.concluido;
      });
      _mostrarMensagem('Anúncio marcado como concluído!');
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  async.Future<void> _reativarAnuncio(MeuAnuncioItem item) async {
    try {
      await AnuncioService.alterarEstadoAnuncio(
        anuncioId: item.id,
        estado: 'Ativo',
      );
      if (!mounted) return;
      setState(() {
        item.estadoPublicacao = 'Ativo';
        item.isAtivo = true;
        item.status = EstadoBadgeType.ativo;
      });
      _mostrarMensagem('Anúncio reativado com sucesso!');
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _confirmarEliminacao(MeuAnuncioItem item) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Eliminar anúncio',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        content: const Text(
          'Tens a certeza que queres eliminar este anúncio permanentemente?',
          style: TextStyle(color: AppColors.textDark),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppColors.hintGrey),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await AnuncioService.eliminarAnuncio(item.id);
                if (!mounted) return;
                setState(() {
                  _anuncios.removeWhere((a) => a.id == item.id);
                });
                _mostrarMensagem('Anúncio eliminado.');
              } catch (e) {
                if (!mounted) return;
                _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC63628),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), duration: const Duration(seconds: 2)),
    );
  }

  void _mostrarErro(String texto) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: const Color(0xFFC63628)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listaFiltrada = _anuncios
        .where((a) => _selectedTabIndex == 0 ? a.isAtivo : !a.isAtivo)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // 1. Cabeçalho (< | Os meus anúncios)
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
                  const Text(
                    'Os meus anúncios',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 2. Tabs Segmentadas (Ativos | Histórico)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22.0),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTabIndex = 0),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == 0
                              ? AppColors.primaryPurple
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Text(
                          'Ativos',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: _selectedTabIndex == 0
                                ? Colors.white
                                : AppColors.primaryPurple,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTabIndex = 1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == 1
                              ? AppColors.primaryPurple
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Text(
                          'Histórico',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: _selectedTabIndex == 1
                                ? Colors.white
                                : AppColors.primaryPurple,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 3. Lista de Cartões de Anúncio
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
                              onPressed: _carregarMeusAnuncios,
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
                      onRefresh: _carregarMeusAnuncios,
                      color: AppColors.primaryPurple,
                      child: listaFiltrada.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(top: 120),
                              children: [
                                Center(
                                  child: Text(
                                    _selectedTabIndex == 0
                                        ? 'Não tens anúncios ativos neste momento.'
                                        : 'O teu histórico está vazio.',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: AppColors.hintGrey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
                              itemCount: listaFiltrada.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 18),
                              itemBuilder: (context, index) {
                                final item = listaFiltrada[index];
                                return _MeuAnuncioCard(
                                  item: item,
                                  onEditar: () async {
                                    final atualizado = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            EditarAnuncioScreen(anuncio: item),
                                      ),
                                    );
                                    if (atualizado == true) {
                                      _carregarMeusAnuncios();
                                    }
                                  },
                                  onDesativar: () => _desativarAnuncio(item),
                                  onEliminar: () => _confirmarEliminacao(item),
                                  onConcluido: () => _concluirAnuncio(item),
                                  onReativar: () => _reativarAnuncio(item),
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

class _MeuAnuncioCard extends StatelessWidget {
  final MeuAnuncioItem item;
  final VoidCallback onEditar;
  final VoidCallback onDesativar;
  final VoidCallback onEliminar;
  final VoidCallback onConcluido;
  final VoidCallback onReativar;

  const _MeuAnuncioCard({
    required this.item,
    required this.onEditar,
    required this.onDesativar,
    required this.onEliminar,
    required this.onConcluido,
    required this.onReativar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.055),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Parte Superior: Imagem + Informação + Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 88,
                height: 102,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          item.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(
                              Icons.checkroom,
                              color: AppColors.hintGrey,
                              size: 32,
                            ),
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.checkroom,
                          color: AppColors.hintGrey,
                          size: 32,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.titulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(tipo: item.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${item.tipo}  •  ${item.tamanho}  •  ${item.estadoArtigo}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.descricao,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textDark,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Botões de Ação (Ativos vs Histórico)
          if (item.isAtivo) ...[
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: ElevatedButton.icon(
                      onPressed: onEditar,
                      icon: const Icon(Icons.edit, size: 14),
                      label: const Text(
                        'Editar',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: onDesativar,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryPurple,
                        side: const BorderSide(
                          color: AppColors.primaryPurple,
                          width: 1.3,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'Desativar',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: ElevatedButton.icon(
                      onPressed: onEliminar,
                      icon: const Icon(Icons.delete, size: 15),
                      label: const Text(
                        'Eliminar',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC63628),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: onConcluido,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Concluído',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ] else ...[
            Row(
              children: [
                if (item.estadoPublicacao != 'Concluído') ...[
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: OutlinedButton(
                        onPressed: onReativar,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryPurple,
                          side: const BorderSide(
                            color: AppColors.primaryPurple,
                            width: 1.3,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Reativar anúncio',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: ElevatedButton.icon(
                      onPressed: onEliminar,
                      icon: const Icon(Icons.delete, size: 16),
                      label: const Text(
                        'Eliminar',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC63628),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
