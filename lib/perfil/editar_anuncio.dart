import 'dart:async' as async;
import 'dart:io' show File;
import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_colors.dart';
import '../services/anuncio_service.dart';
import 'meus_anuncios.dart';

class EditarAnuncioScreen extends StatefulWidget {
  final MeuAnuncioItem anuncio;

  const EditarAnuncioScreen({super.key, required this.anuncio});

  @override
  State<EditarAnuncioScreen> createState() => _EditarAnuncioScreenState();
}

class _EditarAnuncioScreenState extends State<EditarAnuncioScreen> {
  static const List<String> _universidades = [
    'P.Porto - FMAD (Faculdade de Media Artes e Design)',
    'P.Porto - ISEP (Instituto Superior de Engenharia do Porto)',
    'P.Porto - ISCAP (Instituto Superior de Contabilidade e Administração)',
    'P.Porto - ESE (Escola Superior de Educação)',
    'P.Porto - ESS (Escola Superior de Saúde)',
    'P.Porto - ESTG (Escola Superior de Tecnologia e Gestão)',
    'P.Porto - ESHT (Escola Superior de Hotelaria e Turismo)',
    'P.Porto - ESMAE (Escola Superior de Música e Artes do Espetáculo)',
    'IPMAIA - Instituto Politécnico da Maia',
    'Universidade do Porto (U.Porto)',
    'Universidade do Minho (UMinho)',
    'Universidade de Aveiro (UA)',
    'Universidade de Coimbra (UC)',
    'Universidade de Lisboa (ULisboa)',
    'Universidade NOVA de Lisboa',
    'ISCTE - Instituto Universitário de Lisboa',
    'Universidade Católica Portuguesa (UCP)',
    'Universidade Portucalense (UPT)',
    'Universidade Fernando Pessoa (UFP)',
    'Universidade Lusíada',
    'Universidade Lusófona',
  ];

  static const List<String> _tiposAnuncio = ['Doação', 'Troca', 'Empréstimo'];
  static const List<String> _tamanhos = [
    'XXS',
    'XS',
    'S',
    'M',
    'L',
    'XL',
    'XXL',
  ];
  static const List<String> _estados = [
    'Novo com etiquetas',
    'Novo sem etiquetas',
    'Muito Bom',
    'Bom',
    'Satisfatório',
  ];
  static const List<String> _marcas = [
    'Zara',
    'H&M',
    'Mango',
    'Pull&Bear',
    'Bershka',
    'Stradivarius',
    'Outra',
  ];
  static const List<String> _categorias = [
    'Mulher',
    'Homem',
    'Unisexo',
    'Académico',
  ];

  static const Map<String, List<String>> _subcategoriasPorCategoria = {
    'Mulher': [
      'Camisolas e Sweats',
      'Casacos',
      'Calças e Jeans',
      'Saias e Calções',
      'Vestidos',
      'Calçado',
      'Malas e Mochilas',
      'Acessórios',
      'Outros',
    ],
    'Homem': [
      'Camisolas e Sweats',
      'Casacos',
      'Calças e Jeans',
      'Calções',
      'Calçado',
      'Mochilas e Malas',
      'Acessórios',
      'Outros',
    ],
    'Unisexo': [
      'Camisolas',
      'Casacos',
      'Calças e Jeans',
      'Calções',
      'Calçado',
      'Mochilas e Malas',
      'Acessórios',
      'Outros',
    ],
    'Académico': [
      'Capa',
      'Casaco / Batina',
      'Camisa branca',
      'Saia / Calças',
      'Gravata',
      'Sapatos',
      'Meias / Collants',
      'Pasta académica',
      'Emblemas e Fitas',
      'Outros',
    ],
  };

  static const List<Color> _cores = [
    Color(0xFF157A9E), // Azul petróleo
    Color(0xFF793BAE), // Roxo
    Color(0xFFBC3925), // Terracota
    Color(0xFF9EA83B), // Verde azeitona
    Color(0xFFE7A9A0), // Rosa claro
    Color(0xFF2D2D2D), // Preto/Cinza escuro
    Color(0xFF4D8E5D), // Verde floresta
  ];

  static const List<String> _nomesCores = [
    'Azul petróleo',
    'Roxo',
    'Terracota',
    'Verde azeitona',
    'Rosa claro',
    'Preto',
    'Verde floresta',
  ];

  late final TextEditingController _tituloController;
  late final TextEditingController _descricaoController;
  final ImagePicker _picker = ImagePicker();

  late List<String> _imagensExistentes;
  final List<XFile> _novasImagens = [];
  bool _isSaving = false;

  String? _universidadeSelecionada;
  late String _tipoAnuncio;
  String? _tamanhoSelecionado;
  String? _estadoSelecionado;
  String? _marcaSelecionada;
  String? _categoriaSelecionada;
  String? _subcategoriaSelecionada;
  int _corIndexSelecionada = 0;

  @override
  void initState() {
    super.initState();
    final anuncio = widget.anuncio;
    _tituloController = TextEditingController(text: anuncio.titulo);
    _descricaoController = TextEditingController(text: anuncio.descricao);
    _imagensExistentes = List<String>.from(anuncio.imagens);

    if (anuncio.localizacao.trim().isNotEmpty) {
      _universidadeSelecionada = anuncio.localizacao.trim();
    }

    _tipoAnuncio = _tiposAnuncio.contains(anuncio.tipo)
        ? anuncio.tipo
        : 'Doação';

    if (anuncio.tamanho.isNotEmpty) {
      _tamanhoSelecionado = anuncio.tamanho;
    }
    if (anuncio.estadoArtigo.isNotEmpty) {
      _estadoSelecionado = anuncio.estadoArtigo;
    }
    if (anuncio.marca.isNotEmpty) {
      _marcaSelecionada = anuncio.marca;
    }
    if (_categorias.contains(anuncio.categoria)) {
      _categoriaSelecionada = anuncio.categoria;
      if (anuncio.subcategoria.isNotEmpty) {
        _subcategoriaSelecionada = anuncio.subcategoria;
      }
    }

    final idxCor = _nomesCores.indexWhere(
      (c) => c.toLowerCase() == anuncio.cor.trim().toLowerCase(),
    );
    if (idxCor != -1) {
      _corIndexSelecionada = idxCor;
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  int get _totalImagens => _imagensExistentes.length + _novasImagens.length;

  List<String> _opcoesComValorAtual(List<String> opcoes, String? valor) {
    if (valor == null || valor.isEmpty || opcoes.contains(valor)) {
      return opcoes;
    }
    return [valor, ...opcoes];
  }

  async.Future<void> _selecionarNovasImagens() async {
    final restantes = 5 - _totalImagens;
    if (restantes <= 0) {
      _mostrarErro('Podes carregar no máximo 5 imagens por anúncio.');
      return;
    }

    try {
      final escolhidas = await _picker.pickMultiImage(limit: restantes);
      if (escolhidas.isNotEmpty && mounted) {
        setState(() {
          _novasImagens.addAll(escolhidas.take(restantes));
        });
      }
    } catch (_) {
      if (!mounted) return;
      _mostrarErro('Não foi possível aceder à galeria de imagens.');
    }
  }

  void _abrirSeletorUniversidade() {
    String pesquisa = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtradas = _universidades
                .where(
                  (uni) => uni.toLowerCase().contains(pesquisa.toLowerCase()),
                )
                .toList();

            return Padding(
              padding: EdgeInsets.only(
                left: 22,
                right: 22,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.65,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.borderGrey,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Seleciona a tua Universidade / Campus',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      autofocus: true,
                      onChanged: (val) => setModalState(() => pesquisa = val),
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Pesquisar universidade ou escola...',
                        hintStyle: const TextStyle(
                          color: AppColors.hintGrey,
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.primaryPurple,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: AppColors.borderGrey.withValues(alpha: 0.8),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                            color: AppColors.primaryPurple,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: filtradas.isEmpty
                          ? const Center(
                              child: Text(
                                'Nenhuma universidade encontrada.',
                                style: TextStyle(
                                  color: AppColors.hintGrey,
                                  fontSize: 14,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: filtradas.length,
                              separatorBuilder: (_, __) => Divider(
                                height: 1,
                                color: AppColors.socialBgGrey.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                              itemBuilder: (context, index) {
                                final uni = filtradas[index];
                                final isSelected =
                                    _universidadeSelecionada == uni;
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  leading: Icon(
                                    Icons.school_outlined,
                                    color: isSelected
                                        ? AppColors.primaryPurple
                                        : AppColors.hintGrey,
                                  ),
                                  title: Text(
                                    uni,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.primaryPurple
                                          : AppColors.textDark,
                                    ),
                                  ),
                                  trailing: isSelected
                                      ? const Icon(
                                          Icons.check_circle,
                                          color: AppColors.primaryPurple,
                                          size: 20,
                                        )
                                      : null,
                                  onTap: () {
                                    setState(
                                      () => _universidadeSelecionada = uni,
                                    );
                                    Navigator.pop(modalContext);
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  async.Future<void> _salvarAlteracoes() async {
    final titulo = _tituloController.text.trim();
    final descricao = _descricaoController.text.trim();
    final localizacao = (_universidadeSelecionada ?? '').trim();

    if (titulo.isEmpty ||
        descricao.isEmpty ||
        localizacao.isEmpty ||
        _tamanhoSelecionado == null ||
        _estadoSelecionado == null ||
        _categoriaSelecionada == null ||
        _subcategoriaSelecionada == null) {
      _mostrarErro('Por favor, preenche todos os campos obrigatórios.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final corSelecionada = _nomesCores[_corIndexSelecionada];

      await AnuncioService.editarAnuncio(
        anuncioId: widget.anuncio.id,
        titulo: titulo,
        descricao: descricao,
        localizacao: localizacao,
        tipoAnuncio: _tipoAnuncio,
        categoria: _categoriaSelecionada!,
        subcategoria: _subcategoriaSelecionada!,
        tamanho: _tamanhoSelecionado!,
        estadoArtigo: _estadoSelecionado!,
        marca: _marcaSelecionada ?? 'Outra',
        cor: corSelecionada,
        imagensExistentes: _imagensExistentes,
        novasImagens: _novasImagens,
      );

      widget.anuncio
        ..titulo = titulo
        ..descricao = descricao
        ..localizacao = localizacao
        ..tipo = _tipoAnuncio
        ..categoria = _categoriaSelecionada!
        ..subcategoria = _subcategoriaSelecionada!
        ..tamanho = _tamanhoSelecionado!
        ..estadoArtigo = _estadoSelecionado!
        ..marca = _marcaSelecionada ?? 'Outra'
        ..cor = corSelecionada;

      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alterações guardadas com sucesso!'),
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pop(context, true);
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

  @override
  Widget build(BuildContext context) {
    final subcategoriasBase = _categoriaSelecionada != null
        ? (_subcategoriasPorCategoria[_categoriaSelecionada] ??
              const <String>[])
        : const <String>[];
    final subcategoriasDisponiveis = _opcoesComValorAtual(
      subcategoriasBase,
      _subcategoriaSelecionada,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // 1. Cabeçalho (< | Editar anúncio)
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
                    'Editar anúncio',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 2. Conteúdo em Scroll (idêntico ao ecrã Anunciar)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Caixa tracejada "Carregar imagens +" ou pré-visualização (existentes + novas)
                    GestureDetector(
                      onTap: _totalImagens == 0
                          ? _selecionarNovasImagens
                          : null,
                      child: CustomPaint(
                        painter: _DashedRoundedRectPainter(
                          color: AppColors.primaryPurple,
                          strokeWidth: 1.5,
                          radius: 18,
                        ),
                        child: Container(
                          height: 165,
                          padding: const EdgeInsets.all(12),
                          alignment: Alignment.center,
                          child: _totalImagens == 0
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Carregar imagens',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryPurple,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Icon(
                                      Icons.add,
                                      color: AppColors.primaryPurple,
                                      size: 26,
                                    ),
                                  ],
                                )
                              : ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    ...List.generate(
                                      _imagensExistentes.length,
                                      (index) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            right: 10,
                                          ),
                                          child: _ImagemPreviewTile(
                                            onRemove: () {
                                              setState(() {
                                                _imagensExistentes.removeAt(
                                                  index,
                                                );
                                              });
                                            },
                                            child: Image.network(
                                              _imagensExistentes[index],
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  const Center(
                                                    child: Icon(
                                                      Icons.checkroom,
                                                      color: AppColors.hintGrey,
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    ...List.generate(_novasImagens.length, (
                                      index,
                                    ) {
                                      final file = _novasImagens[index];
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          right: 10,
                                        ),
                                        child: _ImagemPreviewTile(
                                          onRemove: () {
                                            setState(() {
                                              _novasImagens.removeAt(index);
                                            });
                                          },
                                          child: kIsWeb
                                              ? Image.network(
                                                  file.path,
                                                  fit: BoxFit.cover,
                                                )
                                              : Image.file(
                                                  File(file.path),
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                      );
                                    }),
                                    if (_totalImagens < 5)
                                      GestureDetector(
                                        onTap: _selecionarNovasImagens,
                                        child: Container(
                                          width: 110,
                                          decoration: BoxDecoration(
                                            color: AppColors.socialBgGrey
                                                .withValues(alpha: 0.6),
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                          child: const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons
                                                    .add_photo_alternate_outlined,
                                                color: AppColors.primaryPurple,
                                                size: 28,
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                'Adicionar',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      AppColors.primaryPurple,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Campo Título
                    const Text(
                      'Título',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _tituloController,
                      style: const TextStyle(color: AppColors.textDark),
                      decoration: InputDecoration(
                        hintText: 'O que estás a anunciar?',
                        hintStyle: const TextStyle(
                          color: AppColors.hintGrey,
                          fontSize: 14,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.borderGrey,
                            width: 1.1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.primaryPurple,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Campo Descrição
                    const Text(
                      'Descrição',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _descricaoController,
                      maxLines: 4,
                      style: const TextStyle(color: AppColors.textDark),
                      decoration: InputDecoration(
                        hintText:
                            'Dá mais pormenores sobre o que estás a anunciar.',
                        hintStyle: const TextStyle(
                          color: AppColors.hintGrey,
                          fontSize: 14,
                        ),
                        contentPadding: const EdgeInsets.all(16),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.borderGrey,
                            width: 1.1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.primaryPurple,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Campo Localização (Seletor pesquisável de Universidade/Campus)
                    const Text(
                      'Localização',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _abrirSeletorUniversidade,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: _universidadeSelecionada != null
                                ? AppColors.primaryPurple
                                : AppColors.borderGrey.withValues(alpha: 0.8),
                            width: _universidadeSelecionada != null ? 1.3 : 1.1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _universidadeSelecionada ??
                                    'Seleciona a tua universidade / campus',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _universidadeSelecionada != null
                                      ? AppColors.textDark
                                      : AppColors.hintGrey,
                                  fontWeight: _universidadeSelecionada != null
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.search,
                              color: AppColors.textDark,
                              size: 21,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Tipo de Anúncio
                    const Text(
                      'Tipo de Anúncio',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _tiposAnuncio.map((tipo) {
                        final isSelected = _tipoAnuncio == tipo;
                        return GestureDetector(
                          onTap: () => setState(() => _tipoAnuncio = tipo),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.textDark
                                    : AppColors.borderGrey.withValues(
                                        alpha: 0.8,
                                      ),
                                width: isSelected ? 1.3 : 1,
                              ),
                            ),
                            child: Text(
                              tipo,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Detalhes do artigo
                    const Text(
                      'Detalhes do artigo',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DetailDropdown(
                      hint: 'Tamanho',
                      value: _tamanhoSelecionado,
                      items: _opcoesComValorAtual(
                        _tamanhos,
                        _tamanhoSelecionado,
                      ),
                      onChanged: (val) =>
                          setState(() => _tamanhoSelecionado = val),
                    ),
                    const SizedBox(height: 12),
                    _DetailDropdown(
                      hint: 'Estado',
                      value: _estadoSelecionado,
                      items: _opcoesComValorAtual(_estados, _estadoSelecionado),
                      onChanged: (val) =>
                          setState(() => _estadoSelecionado = val),
                    ),
                    const SizedBox(height: 12),
                    _DetailDropdown(
                      hint: 'Marca',
                      value: _marcaSelecionada,
                      items: _opcoesComValorAtual(_marcas, _marcaSelecionada),
                      onChanged: (val) =>
                          setState(() => _marcaSelecionada = val),
                    ),
                    const SizedBox(height: 12),
                    _DetailDropdown(
                      hint: 'Categoria',
                      value: _categoriaSelecionada,
                      items: _categorias,
                      onChanged: (val) {
                        setState(() {
                          _categoriaSelecionada = val;
                          _subcategoriaSelecionada = null;
                        });
                      },
                    ),

                    // Subcategoria dinâmica
                    if (subcategoriasDisponiveis.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _DetailDropdown(
                        hint: 'Subcategoria',
                        value: _subcategoriaSelecionada,
                        items: subcategoriasDisponiveis,
                        onChanged: (val) =>
                            setState(() => _subcategoriaSelecionada = val),
                      ),
                    ],
                    const SizedBox(height: 24),

                    // Seletor de Cor
                    const Text(
                      'Cor',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_cores.length, (index) {
                        final isSelected = _corIndexSelecionada == index;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _corIndexSelecionada = index),
                          child: Container(
                            width: 38,
                            height: 36,
                            decoration: BoxDecoration(
                              color: _cores[index],
                              borderRadius: BorderRadius.circular(10),
                              border: isSelected
                                  ? Border.all(
                                      color: AppColors.textDark,
                                      width: 2,
                                    )
                                  : null,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 36),

                    // Botão Salvar Alterações
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _salvarAlteracoes,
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
                                'Salvar Alterações',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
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

class _ImagemPreviewTile extends StatelessWidget {
  final Widget child;
  final VoidCallback onRemove;

  const _ImagemPreviewTile({required this.child, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(width: 110, height: double.infinity, child: child),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailDropdown extends StatelessWidget {
  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DetailDropdown({
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderGrey.withValues(alpha: 0.45),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text(
            hint,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textDark,
            size: 26,
          ),
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(14),
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final double dashLength;
  final double gapLength;

  _DashedRoundedRectPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.radius = 18,
    this.dashLength = 5.5,
    this.gapLength = 4.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    final PathMetrics pathMetrics = path.computeMetrics();

    for (final PathMetric pathMetric in pathMetrics) {
      double distance = 0.0;
      while (distance < pathMetric.length) {
        final double nextDistance = distance + dashLength;
        canvas.drawPath(
          pathMetric.extractPath(
            distance,
            nextDistance.clamp(0.0, pathMetric.length),
          ),
          paint,
        );
        distance = nextDistance + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
