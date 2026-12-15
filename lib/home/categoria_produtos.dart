import 'dart:async' as async;

import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../services/anuncio_service.dart';
import 'artigo_detalhe.dart';
import 'home.dart';

class CategoriaProdutosScreen extends StatefulWidget {
  final String categoriaNome;
  final String? subcategoriaInicial;

  const CategoriaProdutosScreen({
    super.key,
    required this.categoriaNome,
    this.subcategoriaInicial,
  });

  @override
  State<CategoriaProdutosScreen> createState() =>
      _CategoriaProdutosScreenState();
}

class _CategoriaProdutosScreenState extends State<CategoriaProdutosScreen> {
  final TextEditingController _searchController = TextEditingController();
  async.Timer? _debounce;

  late final List<String> _tabs;
  late String _selectedTab;
  String _searchQuery = '';

  // Estado dos filtros selecionados (começam vazios para não restringir a lista inicial)
  String? _ordenarPor;
  String? _tamanhoSelecionado;
  String? _tipoAnuncio;
  int? _corIndexSelecionada;

  List<AnuncioItem> _produtos = [];
  bool _isLoading = true;
  String? _erro;

  static const List<Color> _opcoesCores = [
    Color(0xFF157A9E), // Azul petróleo
    Color(0xFF793BAE), // Roxo
    Color(0xFFBC3925), // Terracota
    Color(0xFF9EA83B), // Verde azeitona
    Color(0xFFE7A9A0), // Rosa claro
    Color(0xFF2D2D2D), // Preto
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

  static const List<String> _ordemEstados = [
    'Novo com etiquetas',
    'Novo sem etiquetas',
    'Muito Bom',
    'Bom',
    'Satisfatório',
  ];

  List<String> _obterTabsDaCategoria() {
    switch (widget.categoriaNome.toLowerCase()) {
      case 'mulher':
        return const [
          'Tudo',
          'Camisolas e Sweats',
          'Casacos',
          'Calças e Jeans',
          'Saias e Calções',
          'Vestidos',
          'Calçado',
          'Malas e Mochilas',
          'Acessórios',
          'Outros',
        ];
      case 'homem':
        return const [
          'Tudo',
          'Camisolas e Sweats',
          'Casacos',
          'Calças e Jeans',
          'Calções',
          'Calçado',
          'Mochilas e Malas',
          'Acessórios',
          'Outros',
        ];
      case 'académico':
        return const [
          'Tudo',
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
        ];
      case 'unisexo':
        return const [
          'Tudo',
          'Camisolas',
          'Casacos',
          'Calças e Jeans',
          'Calções',
          'Calçado',
          'Mochilas e Malas',
          'Acessórios',
          'Outros',
        ];
      default: // Todos
        return const ['Tudo'];
    }
  }

  @override
  void initState() {
    super.initState();
    _tabs = _obterTabsDaCategoria();
    if (widget.subcategoriaInicial != null &&
        _tabs.contains(widget.subcategoriaInicial)) {
      _selectedTab = widget.subcategoriaInicial!;
    } else {
      _selectedTab = _tabs.first;
    }
    _carregarProdutos();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  int get _filtrosAtivosCount {
    int count = 0;
    if (_ordenarPor != null) count++;
    if (_tamanhoSelecionado != null) count++;
    if (_tipoAnuncio != null) count++;
    if (_corIndexSelecionada != null) count++;
    return count;
  }

  async.Future<void> _carregarProdutos({bool silencioso = false}) async {
    if (!silencioso) {
      setState(() {
        _isLoading = true;
        _erro = null;
      });
    }

    try {
      final corFiltro = _corIndexSelecionada != null
          ? _nomesCores[_corIndexSelecionada!]
          : null;

      final resultados = await async.Future.wait([
        AnuncioService.listarAnuncios(
          categoria: widget.categoriaNome,
          subcategoria: _selectedTab,
          tamanho: _tamanhoSelecionado,
          tipoAnuncio: _tipoAnuncio,
          cor: corFiltro,
          pesquisa: _searchQuery.trim().isNotEmpty ? _searchQuery.trim() : null,
          ordenar: _ordenarPor,
        ),
        AnuncioService.obterIdsFavoritos(),
      ]);

      final listaJson = resultados[0] as List<Map<String, dynamic>>;
      final favoritosIds = resultados[1] as Set<String>;

      var itens = listaJson
          .map((json) => AnuncioItem.fromJson(json, favoritosIds: favoritosIds))
          .toList();

      // Garante ordenação local caso o backend só ordene por data
      if (_ordenarPor == 'Melhor estado') {
        itens.sort((a, b) {
          final idxA = _ordemEstados.indexOf(a.estado);
          final idxB = _ordemEstados.indexOf(b.estado);
          return (idxA == -1 ? 99 : idxA).compareTo(idxB == -1 ? 99 : idxB);
        });
      } else if (_ordenarPor == 'Mais usados') {
        itens.sort((a, b) {
          final idxA = _ordemEstados.indexOf(a.estado);
          final idxB = _ordemEstados.indexOf(b.estado);
          return (idxB == -1 ? -1 : idxB).compareTo(idxA == -1 ? -1 : idxA);
        });
      } else if (_ordenarPor == 'Antigos') {
        itens = itens.reversed.toList();
      }

      if (!mounted) return;
      setState(() {
        _produtos = itens;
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

  void _onPesquisaChanged(String value) {
    _searchQuery = value;
    _debounce?.cancel();
    _debounce = async.Timer(const Duration(milliseconds: 350), () {
      if (mounted) _carregarProdutos();
    });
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
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: const Color(0xFFC63628),
        ),
      );
    }
  }

  void _abrirModalFiltros() {
    String? tempOrdenar = _ordenarPor;
    String? tempTamanho = _tamanhoSelecionado;
    String? tempTipo = _tipoAnuncio;
    int? tempCor = _corIndexSelecionada;

    const opcoesOrdenar = [
      'Melhor estado',
      'Mais usados',
      'Recentes',
      'Antigos',
    ];
    const opcoesTamanho = ['XXS', 'XS', 'S', 'M', 'L', 'XL', 'XXL'];
    const opcoesTipo = ['Doação', 'Troca', 'Empréstimo'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 110,
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: AppColors.socialBgGrey,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),

                    // 1. Ordenar por
                    const Text(
                      'Ordenar por',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: opcoesOrdenar.map((opcao) {
                        final isSelected = tempOrdenar == opcao;
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              tempOrdenar = isSelected ? null : opcao;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.textDark
                                    : AppColors.borderGrey.withValues(
                                        alpha: 0.7,
                                      ),
                                width: isSelected ? 1.3 : 1,
                              ),
                            ),
                            child: Text(
                              opcao,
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
                    const SizedBox(height: 18),
                    Divider(
                      color: AppColors.socialBgGrey.withValues(alpha: 0.7),
                    ),
                    const SizedBox(height: 14),

                    // 2. Tamanho
                    const Text(
                      'Tamanho',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: opcoesTamanho.map((tam) {
                        final isSelected = tempTamanho == tam;
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              tempTamanho = isSelected ? null : tam;
                            });
                          },
                          child: Container(
                            width: 42,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF4A424D)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF4A424D)
                                    : AppColors.borderGrey.withValues(
                                        alpha: 0.7,
                                      ),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              tam,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textDark,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Divider(
                      color: AppColors.socialBgGrey.withValues(alpha: 0.7),
                    ),
                    const SizedBox(height: 14),

                    // 3. Tipo de anúncio
                    const Text(
                      'Tipo de anúncio',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: opcoesTipo.map((tipo) {
                        final isSelected = tempTipo == tipo;
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              tempTipo = isSelected ? null : tipo;
                            });
                          },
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
                                        alpha: 0.7,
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
                    const SizedBox(height: 18),
                    Divider(
                      color: AppColors.socialBgGrey.withValues(alpha: 0.7),
                    ),
                    const SizedBox(height: 14),

                    // 4. Cor
                    const Text(
                      'Cor',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_opcoesCores.length, (index) {
                        final isSelected = tempCor == index;
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              tempCor = isSelected ? null : index;
                            });
                          },
                          child: Container(
                            width: 38,
                            height: 36,
                            decoration: BoxDecoration(
                              color: _opcoesCores[index],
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
                    const SizedBox(height: 32),

                    // 5. Botão Limpar filtros
                    SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () {
                          setModalState(() {
                            tempOrdenar = null;
                            tempTamanho = null;
                            tempTipo = null;
                            tempCor = null;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryPurple,
                          side: const BorderSide(
                            color: AppColors.primaryPurple,
                            width: 1.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Limpar filtros',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 6. Botão Filtrar
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _ordenarPor = tempOrdenar;
                            _tamanhoSelecionado = tempTamanho;
                            _tipoAnuncio = tempTipo;
                            _corIndexSelecionada = tempCor;
                          });
                          Navigator.pop(modalContext);
                          _carregarProdutos();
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
                          'Filtrar',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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

  @override
  Widget build(BuildContext context) {
    final ativosCount = _filtrosAtivosCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            // 1. Cabeçalho (< | Título Centrado)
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
                    widget.categoriaNome,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 2. Tabs Horizontais das Subcategorias
            if (_tabs.length > 1) ...[
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 22.0),
                  itemCount: _tabs.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 24),
                  itemBuilder: (context, index) {
                    final tab = _tabs[index];
                    final isSelected = _selectedTab == tab;

                    return GestureDetector(
                      onTap: () {
                        if (_selectedTab == tab) return;
                        setState(() {
                          _selectedTab = tab;
                        });
                        _carregarProdutos();
                      },
                      behavior: HitTestBehavior.opaque,
                      child: IntrinsicWidth(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              tab,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppColors.primaryPurple
                                    : AppColors.hintGrey,
                              ),
                            ),
                            const SizedBox(height: 6),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 2.5,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryPurple
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
            ],

            // 3. Barra de Pesquisa Arredondada
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22.0),
              child: TextField(
                controller: _searchController,
                onChanged: _onPesquisaChanged,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 14.5,
                ),
                decoration: InputDecoration(
                  hintText: 'Pesquisar',
                  hintStyle: const TextStyle(
                    color: AppColors.hintGrey,
                    fontSize: 14.5,
                  ),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              _onPesquisaChanged('');
                            },
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.textDark,
                              size: 20,
                            ),
                          )
                        : const Icon(
                            Icons.search,
                            color: AppColors.textDark,
                            size: 22,
                          ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 13,
                    horizontal: 20,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(
                      color: AppColors.borderGrey.withValues(alpha: 0.7),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(
                      color: AppColors.primaryPurple,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 4. Botão "Filtros"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22.0),
              child: OutlinedButton.icon(
                onPressed: _abrirModalFiltros,
                icon: const Icon(
                  Icons.filter_alt,
                  size: 18,
                  color: AppColors.primaryPurple,
                ),
                label: Text(
                  ativosCount > 0 ? 'Filtros ($ativosCount)' : 'Filtros',
                  style: const TextStyle(
                    color: AppColors.primaryPurple,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: ativosCount > 0
                      ? AppColors.primaryPurple.withValues(alpha: 0.08)
                      : null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  side: BorderSide(
                    color: ativosCount > 0
                        ? AppColors.primaryPurple
                        : AppColors.borderGrey.withValues(alpha: 0.7),
                    width: ativosCount > 0 ? 1.3 : 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 5. Grelha de Produtos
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
                              onPressed: _carregarProdutos,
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
                      onRefresh: _carregarProdutos,
                      color: AppColors.primaryPurple,
                      child: _produtos.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(top: 110),
                              children: const [
                                Icon(
                                  Icons.checkroom_outlined,
                                  size: 48,
                                  color: AppColors.hintGrey,
                                ),
                                SizedBox(height: 12),
                                Center(
                                  child: Text(
                                    'Nenhum artigo encontrado nesta categoria.',
                                    style: TextStyle(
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
                              itemCount: _produtos.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    childAspectRatio: 0.63,
                                  ),
                              itemBuilder: (context, index) {
                                final item = _produtos[index];
                                return _ProdutoCard(
                                  item: item,
                                  onFavoriteToggle: () =>
                                      _alternarFavorito(item),
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ArtigoDetalheScreen(anuncio: item),
                                      ),
                                    );
                                    _carregarProdutos(silencioso: true);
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

class _ProdutoCard extends StatelessWidget {
  final AnuncioItem item;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onTap;

  const _ProdutoCard({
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
