import 'dart:async' as async;

import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../services/anuncio_service.dart';
import '../services/pedido_service.dart';
import '../widgets/status_badge.dart';

class PedidoItem {
  final String id;
  final String titulo;
  final String tipo;
  final String tamanho;
  final String estadoArtigo;
  final String descricao;
  final String? imageUrl;
  final EstadoBadgeType estadoPedido;

  const PedidoItem({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.tamanho,
    required this.estadoArtigo,
    required this.descricao,
    this.imageUrl,
    required this.estadoPedido,
  });

  factory PedidoItem.fromJson(Map<String, dynamic> json) {
    // Suporta tanto um objeto Pedido direto como uma Conversa com campo 'anuncio'
    final anuncio = (json['anuncio'] is Map<String, dynamic>)
        ? json['anuncio'] as Map<String, dynamic>
        : json;

    final rawImagens = (anuncio['imagens'] as List<dynamic>?) ?? [];
    final primeiraImagem = rawImagens.isNotEmpty
        ? AnuncioService.resolverImagemUrl(rawImagens.first.toString())
        : null;

    final estadoRaw = (json['estadoPedido'] ?? json['estado'] ?? 'Pendente')
        .toString();

    return PedidoItem(
      id: json['_id']?.toString() ?? '',
      titulo: anuncio['titulo']?.toString() ?? 'Artigo sem título',
      tipo: anuncio['tipoAnuncio']?.toString() ?? 'Doação',
      tamanho: anuncio['tamanho']?.toString() ?? 'M',
      estadoArtigo: anuncio['estadoArtigo']?.toString() ?? 'Muito Bom',
      descricao: anuncio['descricao']?.toString() ?? '',
      imageUrl: (primeiraImagem != null && primeiraImagem.isNotEmpty)
          ? primeiraImagem
          : null,
      estadoPedido: _mapearEstadoPedido(estadoRaw),
    );
  }

  static EstadoBadgeType _mapearEstadoPedido(String estado) {
    switch (estado.toLowerCase()) {
      case 'aceite':
      case 'concluído':
      case 'concluido':
        return EstadoBadgeType.aceite;
      case 'rejeitado':
      case 'recusado':
      case 'cancelado':
        return EstadoBadgeType.rejeitado;
      default:
        return EstadoBadgeType.pendente;
    }
  }
}

class MeusPedidosScreen extends StatefulWidget {
  const MeusPedidosScreen({super.key});

  @override
  State<MeusPedidosScreen> createState() => _MeusPedidosScreenState();
}

class _MeusPedidosScreenState extends State<MeusPedidosScreen> {
  List<PedidoItem> _pedidos = [];
  bool _isLoading = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarPedidos();
  }

  async.Future<void> _carregarPedidos() async {
    setState(() {
      _isLoading = true;
      _erro = null;
    });

    try {
      final listaJson = await PedidoService.listarMeusPedidos();
      if (!mounted) return;
      setState(() {
        _pedidos = listaJson.map((json) => PedidoItem.fromJson(json)).toList();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // 1. Cabeçalho (< | Os meus pedidos)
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
                    'Os meus pedidos',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. Lista de Pedidos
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
                              onPressed: _carregarPedidos,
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
                      onRefresh: _carregarPedidos,
                      color: AppColors.primaryPurple,
                      child: _pedidos.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(top: 140),
                              children: const [
                                Center(
                                  child: Text(
                                    'Ainda não efetuaste nenhum pedido.',
                                    style: TextStyle(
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
                              padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                              itemCount: _pedidos.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 16),
                              itemBuilder: (context, index) {
                                return _PedidoCard(pedido: _pedidos[index]);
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

class _PedidoCard extends StatelessWidget {
  final PedidoItem pedido;

  const _PedidoCard({required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Miniatura do artigo
          Container(
            width: 88,
            height: 102,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F3F5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: pedido.imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      pedido.imageUrl!,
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

          // Informação e Badge de Estado
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        pedido.titulo,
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
                    StatusBadge(tipo: pedido.estadoPedido),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${pedido.tipo}  •  ${pedido.tamanho}  •  ${pedido.estadoArtigo}',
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
                  pedido.descricao,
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
    );
  }
}
