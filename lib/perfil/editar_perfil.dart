import 'dart:async' as async;
import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_colors.dart';
import '../services/auth_service.dart';

class EditarPerfilScreen extends StatefulWidget {
  final String nomeInicial;
  final String emailInicial;
  final String avatarUrl;

  const EditarPerfilScreen({
    super.key,
    required this.nomeInicial,
    required this.emailInicial,
    required this.avatarUrl,
  });

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen> {
  late final TextEditingController _nomeController;
  late final TextEditingController _emailController;
  final FocusNode _nomeFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final ImagePicker _picker = ImagePicker();

  XFile? _novaFoto;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.nomeInicial);
    _emailController = TextEditingController(text: widget.emailInicial);
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _nomeFocus.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  async.Future<void> _selecionarFoto() async {
    try {
      final escolhida = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (escolhida != null && mounted) {
        setState(() => _novaFoto = escolhida);
      }
    } catch (_) {
      if (!mounted) return;
      _mostrarErro('Não foi possível abrir a galeria de imagens.');
    }
  }

  async.Future<void> _salvarPerfil() async {
    final novoNome = _nomeController.text.trim();
    final novoEmail = _emailController.text.trim();

    if (novoNome.isEmpty || novoEmail.isEmpty) {
      _mostrarErro('O nome e o email não podem ficar vazios.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final userAtualizado = await AuthService.atualizarPerfil(
        nome: novoNome,
        email: novoEmail,
        avatar: _novaFoto,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perfil atualizado com sucesso!'),
          duration: Duration(seconds: 2),
        ),
      );

      Navigator.pop(context, userAtualizado);
    } catch (e) {
      if (!mounted) return;
      _mostrarErro(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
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

  ImageProvider? _obterImagemAvatar() {
    if (_novaFoto != null) {
      return kIsWeb
          ? NetworkImage(_novaFoto!.path)
          : FileImage(File(_novaFoto!.path)) as ImageProvider;
    }
    if (widget.avatarUrl.isNotEmpty) {
      return NetworkImage(widget.avatarUrl);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final imagemAvatar = _obterImagemAvatar();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),

              // 1. Cabeçalho (< | Editar perfil)
              Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.textDark,
                        size: 22,
                      ),
                    ),
                  ),
                  const Text(
                    'Editar perfil',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 44),

              // 2. Foto de Perfil Circular com Lápis Branco Centrado
              Center(
                child: GestureDetector(
                  onTap: _selecionarFoto,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircleAvatar(
                        radius: 74,
                        backgroundColor: AppColors.socialBgGrey,
                        backgroundImage: imagemAvatar,
                        child: imagemAvatar == null
                            ? const Icon(
                                Icons.person,
                                size: 64,
                                color: AppColors.primaryPurple,
                              )
                            : null,
                      ),
                      Container(
                        width: 148,
                        height: 148,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.22),
                        ),
                      ),
                      const Icon(Icons.edit, color: Colors.white, size: 32),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),

              // 3. Secção "Sobre ti"
              const Text(
                'Sobre ti',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.hintGrey,
                ),
              ),
              const SizedBox(height: 26),

              // Linha Nome
              _EditableProfileRow(
                label: 'Nome',
                controller: _nomeController,
                focusNode: _nomeFocus,
              ),
              const SizedBox(height: 24),

              // Linha Email
              _EditableProfileRow(
                label: 'Email',
                controller: _emailController,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
              ),

              const Spacer(),

              // 4. Botão Salvar
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _salvarPerfil,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'Salvar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditableProfileRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final TextInputType keyboardType;

  const _EditableProfileRow({
    required this.label,
    required this.controller,
    required this.focusNode,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => focusNode.requestFocus(),
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: keyboardType,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.hintGrey,
                fontWeight: FontWeight.w400,
              ),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Icon(Icons.edit, size: 18, color: Color(0xFF4E2276)),
        ],
      ),
    );
  }
}
