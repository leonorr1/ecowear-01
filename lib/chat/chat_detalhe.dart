import 'dart:async' as async;

import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../services/anuncio_service.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import 'chat.dart';

class MensagemItem {
  final String id;
  final String texto;
  final String imagemUrl;
  final String hora;
  final bool isEnviadaPorMim;

  const MensagemItem({
    required this.id,
    required this.texto,
    this.imagemUrl = '',
    required this.hora,
    required this.isEnviadaPorMim,
  });

  factory MensagemItem.fromJson(
    Map<String, dynamic> json, {
    required String meuUserId,
  }) {
    final remetenteRaw = json['remetente'];
    final remetenteId = remetenteRaw is Map<String, dynamic>
        ? remetenteRaw['_id']?.toString() ?? ''
        : remetenteRaw?.toString() ?? '';

    final createdAt = json['createdAt']?.toString();
    final dataLocal = createdAt != null
        ? DateTime.tryParse(createdAt)?.toLocal()
        : null;

    final horaFormatada = dataLocal != null
        ? '${dataLocal.hour.toString().padLeft(2, '0')}h${dataLocal.minute.toString().padLeft(2, '0')}'
        : '';

    return MensagemItem(
      id:
          json['_id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      texto: json['texto']?.toString() ?? '',
      imagemUrl: AnuncioService.resolverImagemUrl(
        json['imagemUrl']?.toString(),
      ),
      hora: horaFormatada,
      isEnviadaPorMim: meuUserId.isNotEmpty && remetenteId == meuUserId,
    );
  }
}

class ChatDetalheScreen extends StatefulWidget {
  final ChatConversaItem conversa;

  const ChatDetalheScreen({super.key, required this.conversa});

  @override
  State<ChatDetalheScreen> createState() => _ChatDetalheScreenState();
}

class _ChatDetalheScreenState extends State<ChatDetalheScreen> {
  final TextEditingController _mensagemController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<MensagemItem> _mensagens = [];
  String _meuUserId = '';
  bool _isLoading = true;
  bool _isSending = false;
  async.Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _inicializarChat();
  }

  async.Future<void> _inicializarChat() async {
    final user = await AuthService.obterUtilizadorLocal();
    if (user != null) {
      _meuUserId = user['_id']?.toString() ?? '';
    }

    await _carregarMensagens(scrollParaFundo: true);

    // Atualiza mensagens automaticamente a cada 4 segundos enquanto o ecrã está aberto
    _pollingTimer = async.Timer.periodic(
      const Duration(seconds: 4),
      (_) => _carregarMensagens(silencioso: true),
    );
  }

  async.Future<void> _carregarMensagens({
    bool silencioso = false,
    bool scrollParaFundo = false,
  }) async {
    if (!silencioso && mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final conversaJson = await ChatService.obterMensagens(widget.conversa.id);
      final listaRaw = (conversaJson['mensagens'] as List<dynamic>?) ?? [];

      final mensagensCarregadas = listaRaw
          .whereType<Map<String, dynamic>>()
          .map((m) => MensagemItem.fromJson(m, meuUserId: _meuUserId))
          .toList();

      if (!mounted) return;
      final houveNovas = mensagensCarregadas.length > _mensagens.length;

      setState(() {
        _mensagens = mensagensCarregadas;
        _isLoading = false;
      });

      if (scrollParaFundo || houveNovas) {
        _scrollParaOFundo();
      }
    } catch (e) {
      if (!mounted) return;
      if (!silencioso) {
        setState(() => _isLoading = false);
        _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  void _scrollParaOFundo() {
    async.Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  async.Future<void> _enviarMensagem() async {
    final texto = _mensagemController.text.trim();
    if (texto.isEmpty || _isSending) return;

    _mensagemController.clear();
    setState(() => _isSending = true);

    try {
      final conversaAtualizada = await ChatService.enviarMensagem(
        conversaId: widget.conversa.id,
        texto: texto,
      );

      final listaRaw =
          (conversaAtualizada['mensagens'] as List<dynamic>?) ?? [];
      final mensagensAtualizadas = listaRaw
          .whereType<Map<String, dynamic>>()
          .map((m) => MensagemItem.fromJson(m, meuUserId: _meuUserId))
          .toList();

      if (!mounted) return;
      setState(() {
        _mensagens = mensagensAtualizadas;
        _isSending = false;
      });
      _scrollParaOFundo();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      _mensagemController.text = texto;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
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

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _mensagemController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. Cabeçalho (< | Avatar + Nome | ...)
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 16, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: AppColors.textDark,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 4),
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: AppColors.socialBgGrey,
                    backgroundImage: widget.conversa.avatarUrl.isNotEmpty
                        ? NetworkImage(widget.conversa.avatarUrl)
                        : null,
                    child: widget.conversa.avatarUrl.isEmpty
                        ? const Icon(
                            Icons.person,
                            color: AppColors.primaryPurple,
                            size: 22,
                          )
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.conversa.nomeUtilizador,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        if (widget.conversa.tituloAnuncio.isNotEmpty)
                          Text(
                            '${widget.conversa.tituloAnuncio} • ${widget.conversa.tipoAnuncio}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.hintGrey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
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

            // 2. Lista de Mensagens
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryPurple,
                      ),
                    )
                  : _mensagens.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          'Ainda não há mensagens nesta conversa.\nEnvia uma proposta para começar!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5,
                            color: AppColors.hintGrey,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                      itemCount: _mensagens.length,
                      itemBuilder: (context, index) {
                        final msg = _mensagens[index];
                        final bool mesmaPessoaAnterior =
                            index > 0 &&
                            _mensagens[index - 1].isEnviadaPorMim ==
                                msg.isEnviadaPorMim;

                        return Padding(
                          padding: EdgeInsets.only(
                            top: mesmaPessoaAnterior ? 6.0 : 16.0,
                          ),
                          child: _MensagemBubble(mensagem: msg),
                        );
                      },
                    ),
            ),

            // 3. Barra Inferior de Input (+ | Câmara | Campo de Texto + Enviar)
            Container(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                MediaQuery.of(context).padding.bottom + 14,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFE7DFEE).withValues(alpha: 0.75),
                    const Color(0xFFF6F4F8),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Botão "+"
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Botão Câmara
                  GestureDetector(
                    onTap: () {},
                    child: const Icon(
                      Icons.photo_camera,
                      color: AppColors.primaryPurple,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Campo de texto arredondado com botão de envio interno
                  Expanded(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.borderGrey.withValues(alpha: 0.5),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _mensagemController,
                              onSubmitted: (_) => _enviarMensagem(),
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textDark,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Mensagem de texto...',
                                hintStyle: TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.hintGrey,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 11,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _isSending ? null : _enviarMensagem,
                            icon: _isSending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      color: AppColors.primaryPurple,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.send_rounded,
                                    color: AppColors.primaryPurple,
                                    size: 21,
                                  ),
                          ),
                        ],
                      ),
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

class _MensagemBubble extends StatelessWidget {
  final MensagemItem mensagem;

  const _MensagemBubble({required this.mensagem});

  @override
  Widget build(BuildContext context) {
    final isMine = mensagem.isEnviadaPorMim;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.72,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 14, 8),
          decoration: BoxDecoration(
            color: isMine ? AppColors.primaryPurple : const Color(0xFFF1F0F2),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mensagem.imagemUrl.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    mensagem.imagemUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.hintGrey,
                    ),
                  ),
                ),
                if (mensagem.texto.isNotEmpty) const SizedBox(height: 8),
              ],
              if (mensagem.texto.isNotEmpty)
                Text(
                  mensagem.texto,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: isMine ? Colors.white : AppColors.textDark,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  mensagem.hora,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: isMine
                        ? Colors.white.withValues(alpha: 0.85)
                        : AppColors.hintGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
