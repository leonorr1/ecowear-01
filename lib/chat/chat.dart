import 'dart:async' as async;

import 'package:flutter/material.dart';

import 'chat_detalhe.dart';
import '../app_colors.dart';
import '../services/anuncio_service.dart';
import '../services/chat_service.dart';

class ChatConversaItem {
  final String id;
  final String nomeUtilizador;
  final String tipoAnuncio;
  final String tituloAnuncio;
  final String ultimaMensagem;
  final String tempoAtras;
  final String avatarUrl;
  final bool naoLida;
  final int naoLidasCount;

  const ChatConversaItem({
    required this.id,
    required this.nomeUtilizador,
    required this.tipoAnuncio,
    this.tituloAnuncio = '',
    required this.ultimaMensagem,
    required this.tempoAtras,
    required this.avatarUrl,
    this.naoLida = false,
    this.naoLidasCount = 0,
  });

  factory ChatConversaItem.fromJson(Map<String, dynamic> json) {
    final tipoLista = json['tipoLista']?.toString() ?? 'interesses';
    final souVendedor = tipoLista == 'teus_anuncios';

    final outroUtilizador =
        (souVendedor ? json['interessado'] : json['vendedor'])
            as Map<String, dynamic>? ??
        {};

    final anuncio = json['anuncio'] as Map<String, dynamic>? ?? {};
    final naoLidas = (json['naoLidas'] as num?)?.toInt() ?? 0;

    return ChatConversaItem(
      id: json['_id']?.toString() ?? '',
      nomeUtilizador:
          outroUtilizador['nome']?.toString() ?? 'Utilizador EcoWear',
      tipoAnuncio: anuncio['tipoAnuncio']?.toString() ?? 'Proposta',
      tituloAnuncio: anuncio['titulo']?.toString() ?? '',
      ultimaMensagem: json['ultimaMensagemTexto']?.toString() ?? '',
      tempoAtras: _formatarTempoAtras(json['ultimaMensagemEm']?.toString()),
      avatarUrl: AnuncioService.resolverImagemUrl(
        outroUtilizador['avatarUrl']?.toString(),
      ),
      naoLida: naoLidas > 0,
      naoLidasCount: naoLidas,
    );
  }

  static String _formatarTempoAtras(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    final data = DateTime.tryParse(isoDate)?.toLocal();
    if (data == null) return '';

    final diff = DateTime.now().difference(data);
    if (diff.inMinutes < 1) return 'Agora';
    if (diff.inMinutes < 60) return 'há ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'há ${diff.inHours}h';
    if (diff.inDays < 7) return 'há ${diff.inDays}d';
    final semanas = (diff.inDays / 7).floor();
    return 'há $semanas sem';
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => ChatScreenState();
}

class ChatScreenState extends State<ChatScreen> {
  // 0 = Interesses | 1 = Os teus anuncios
  int _selectedTabIndex = 0;

  List<ChatConversaItem> _conversasInteresses = [];
  List<ChatConversaItem> _conversasMeusAnuncios = [];
  bool _isLoading = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarConversas();
  }

  // Método público para atualizar as conversas ao entrar no separador Chat
  async.Future<void> recarregar() async {
    await _carregarConversas(
      silencioso:
          _conversasInteresses.isNotEmpty || _conversasMeusAnuncios.isNotEmpty,
    );
  }

  async.Future<void> _carregarConversas({bool silencioso = false}) async {
    if (!silencioso) {
      setState(() {
        _isLoading = true;
        _erro = null;
      });
    }

    try {
      final listaJson = await ChatService.listarConversas();

      final interesses = <ChatConversaItem>[];
      final meusAnuncios = <ChatConversaItem>[];

      for (final item in listaJson) {
        final conversa = ChatConversaItem.fromJson(item);
        if (item['tipoLista'] == 'teus_anuncios') {
          meusAnuncios.add(conversa);
        } else {
          interesses.add(conversa);
        }
      }

      if (!mounted) return;
      setState(() {
        _conversasInteresses = interesses;
        _conversasMeusAnuncios = meusAnuncios;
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

  @override
  Widget build(BuildContext context) {
    final conversasAtuais = _selectedTabIndex == 0
        ? _conversasInteresses
        : _conversasMeusAnuncios;

    final int mensagensNaoLidasInteresses = _conversasInteresses.fold(
      0,
      (soma, c) => soma + c.naoLidasCount,
    );

    final int mensagensNaoLidasMeusAnuncios = _conversasMeusAnuncios.fold(
      0,
      (soma, c) => soma + c.naoLidasCount,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SizedBox(height: 20),

            // 1. Título Centrado
            const Text(
              'Chat',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 28),

            // 2. Tabs Segmentadas ("Interesses" com badge | "Os teus anuncios")
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22.0),
              child: Row(
                children: [
                  Expanded(
                    child: _ChatTabButton(
                      label: 'Interesses',
                      isSelected: _selectedTabIndex == 0,
                      unreadCount: mensagensNaoLidasInteresses,
                      onTap: () => setState(() => _selectedTabIndex = 0),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ChatTabButton(
                      label: 'Os teus anuncios',
                      isSelected: _selectedTabIndex == 1,
                      unreadCount: mensagensNaoLidasMeusAnuncios,
                      onTap: () => setState(() => _selectedTabIndex = 1),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 3. Lista de Conversas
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
                              onPressed: _carregarConversas,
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
                      onRefresh: _carregarConversas,
                      color: AppColors.primaryPurple,
                      child: conversasAtuais.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                32,
                                80,
                                32,
                                110,
                              ),
                              children: [
                                const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 52,
                                  color: AppColors.hintGrey,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _selectedTabIndex == 0
                                      ? 'Ainda não iniciaste nenhuma conversa sobre artigos.'
                                      : 'Ainda não recebeste mensagens nos teus anúncios.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: AppColors.hintGrey,
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                22,
                                0,
                                22,
                                110,
                              ),
                              itemCount: conversasAtuais.length,
                              itemBuilder: (context, index) {
                                final conversa = conversasAtuais[index];
                                return _ConversaTile(
                                  conversa: conversa,
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ChatDetalheScreen(
                                          conversa: conversa,
                                        ),
                                      ),
                                    );
                                    _carregarConversas();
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

class _ChatTabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final int unreadCount;
  final VoidCallback onTap;

  const _ChatTabButton({
    required this.label,
    required this.isSelected,
    required this.unreadCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryPurple : Colors.transparent,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.primaryPurple,
              ),
            ),
          ),
        ),
        if (unreadCount > 0)
          Positioned(
            top: -10,
            right: -4,
            child: Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFF9EA83B),
                shape: BoxShape.circle,
              ),
              child: Text(
                '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ConversaTile extends StatelessWidget {
  final ChatConversaItem conversa;
  final VoidCallback onTap;

  const _ConversaTile({required this.conversa, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColors.socialBgGrey.withValues(alpha: 0.8),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.socialBgGrey,
              backgroundImage: conversa.avatarUrl.isNotEmpty
                  ? NetworkImage(conversa.avatarUrl)
                  : null,
              child: conversa.avatarUrl.isEmpty
                  ? const Icon(
                      Icons.person,
                      color: AppColors.primaryPurple,
                      size: 26,
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${conversa.nomeUtilizador}  •  ${conversa.tipoAnuncio}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        conversa.tempoAtras,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.hintGrey,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    conversa.ultimaMensagem,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textDark,
                      fontWeight: conversa.naoLida
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
