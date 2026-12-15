import 'dart:async' as async;
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import 'api_config.dart';
import 'auth_service.dart';

class AnuncioService {
  static String resolverImagemUrl(String? caminho) {
    if (caminho == null || caminho.isEmpty) return '';
    if (caminho.startsWith('http')) return caminho;
    return '${ApiConfig.uploadsBaseUrl}$caminho';
  }

  static async.Future<List<Map<String, dynamic>>> listarAnuncios({
    String? categoria,
    String? subcategoria,
    String? tamanho,
    String? tipoAnuncio,
    String? cor,
    String? pesquisa,
    String? vendedor,
    String? ordenar,
  }) async {
    final queryParams = <String, String>{};
    if (categoria != null && categoria.isNotEmpty && categoria != 'Todos') {
      queryParams['categoria'] = categoria;
    }
    if (subcategoria != null &&
        subcategoria.isNotEmpty &&
        subcategoria != 'Tudo') {
      queryParams['subcategoria'] = subcategoria;
    }
    if (tamanho != null && tamanho.isNotEmpty) {
      queryParams['tamanho'] = tamanho;
    }
    if (tipoAnuncio != null && tipoAnuncio.isNotEmpty) {
      queryParams['tipoAnuncio'] = tipoAnuncio;
    }
    if (cor != null && cor.isNotEmpty) queryParams['cor'] = cor;
    if (pesquisa != null && pesquisa.isNotEmpty) {
      queryParams['pesquisa'] = pesquisa;
    }
    if (vendedor != null && vendedor.isNotEmpty) {
      queryParams['vendedor'] = vendedor;
    }
    if (ordenar != null && ordenar.isNotEmpty) {
      queryParams['ordenar'] = ordenar;
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/anuncios')
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final lista = jsonDecode(response.body) as List<dynamic>;
      return lista
          .cast<Map<String, dynamic>>()
          .where((item) => (item['status']?.toString() ?? 'Ativo') == 'Ativo')
          .toList();
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(data['message'] ?? 'Erro ao carregar anúncios.');
  }

  static async.Future<List<Map<String, dynamic>>> listarMeusAnuncios() async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Precisas de iniciar sessão para ver os teus anúncios.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/anuncios/meus');
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final lista = jsonDecode(response.body) as List<dynamic>;
      return lista.cast<Map<String, dynamic>>();
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(data['message'] ?? 'Erro ao carregar os teus anúncios.');
  }

  static async.Future<Map<String, dynamic>> alterarEstadoAnuncio({
    required String anuncioId,
    required String estado,
  }) async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Sessão expirada.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/anuncios/$anuncioId/estado');
    final response = await http.patch(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'estado': estado}),
    );

    dynamic data;
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Erro no servidor (${response.statusCode}). Verifica a rota PATCH /anuncios/:id/estado.',
      );
    }

    if (response.statusCode == 200 && data is Map<String, dynamic>) {
      return data;
    }

    final mensagem = data is Map<String, dynamic>
        ? data['message']?.toString()
        : null;
    throw Exception(mensagem ?? 'Erro ao atualizar estado do anúncio.');
  }

  static async.Future<void> eliminarAnuncio(String anuncioId) async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Sessão expirada.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/anuncios/$anuncioId');
    final response = await http.delete(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(data['message'] ?? 'Erro ao eliminar anúncio.');
    }
  }

  static async.Future<bool> toggleFavorito(String anuncioId) async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Precisas de iniciar sessão para guardar favoritos.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/anuncios/$anuncioId/favorito');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      return data['isFavorito'] == true;
    }

    throw Exception(data['message'] ?? 'Erro ao atualizar favorito.');
  }

  static async.Future<Set<String>> obterIdsFavoritos() async {
    final token = await AuthService.obterToken();
    if (token == null) return {};

    final uri = Uri.parse('${ApiConfig.baseUrl}/anuncios/favoritos');
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final lista = jsonDecode(response.body) as List<dynamic>;
      return lista.map((item) => item['_id'].toString()).toSet();
    }

    return {};
  }

  static async.Future<Map<String, dynamic>> criarAnuncio({
    required String titulo,
    required String descricao,
    required String localizacao,
    required String tipoAnuncio,
    required String categoria,
    String subcategoria = 'Tudo',
    required String tamanho,
    required String estadoArtigo,
    required String marca,
    required String cor,
    List<XFile> imagens = const [],
  }) async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Precisas de iniciar sessão para publicar um anúncio.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/anuncios');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields.addAll({
        'titulo': titulo.trim(),
        'descricao': descricao.trim(),
        'localizacao': localizacao.trim(),
        'tipoAnuncio': tipoAnuncio,
        'categoria': categoria,
        'subcategoria': subcategoria,
        'tamanho': tamanho,
        'estadoArtigo': estadoArtigo,
        'marca': marca,
        'cor': cor,
      });

    for (final img in imagens) {
      final nomeFicheiro = img.name.toLowerCase();
      final subtipo = nomeFicheiro.endsWith('.png')
          ? 'png'
          : nomeFicheiro.endsWith('.webp')
          ? 'webp'
          : 'jpeg';

      final mediaType = MediaType('image', subtipo);

      if (kIsWeb) {
        final bytes = await img.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'imagens',
            bytes,
            filename: img.name,
            contentType: mediaType,
          ),
        );
      } else {
        request.files.add(
          await http.MultipartFile.fromPath(
            'imagens',
            img.path,
            filename: img.name,
            contentType: mediaType,
          ),
        );
      }
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 201) return data;
    throw Exception(data['message'] ?? 'Erro ao publicar anúncio.');
  }

  static async.Future<Map<String, dynamic>> editarAnuncio({
    required String anuncioId,
    required String titulo,
    required String descricao,
    required String localizacao,
    required String tipoAnuncio,
    required String categoria,
    required String subcategoria,
    required String tamanho,
    required String estadoArtigo,
    required String marca,
    required String cor,
    List<String> imagensExistentes = const [],
    List<XFile> novasImagens = const [],
  }) async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    final caminhosMantidos = imagensExistentes.map((url) {
      if (url.startsWith(ApiConfig.uploadsBaseUrl)) {
        return url.replaceFirst(ApiConfig.uploadsBaseUrl, '');
      }
      return url;
    }).toList();

    final uri = Uri.parse('${ApiConfig.baseUrl}/anuncios/$anuncioId');
    final request = http.MultipartRequest('PUT', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields.addAll({
        'titulo': titulo.trim(),
        'descricao': descricao.trim(),
        'localizacao': localizacao.trim(),
        'tipoAnuncio': tipoAnuncio,
        'categoria': categoria,
        'subcategoria': subcategoria,
        'tamanho': tamanho,
        'estadoArtigo': estadoArtigo,
        'marca': marca,
        'cor': cor,
        'imagensExistentes': jsonEncode(caminhosMantidos),
      });

    for (final imagem in novasImagens) {
      final nomeFicheiro = imagem.name.toLowerCase();
      final subtipo = nomeFicheiro.endsWith('.png')
          ? 'png'
          : nomeFicheiro.endsWith('.webp')
          ? 'webp'
          : 'jpeg';
      final mediaType = MediaType('image', subtipo);

      if (kIsWeb) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'imagens',
            await imagem.readAsBytes(),
            filename: imagem.name,
            contentType: mediaType,
          ),
        );
      } else {
        request.files.add(
          await http.MultipartFile.fromPath(
            'imagens',
            imagem.path,
            filename: imagem.name,
            contentType: mediaType,
          ),
        );
      }
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    dynamic data;
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Erro no servidor (${response.statusCode}). Verifica a rota PUT /api/anuncios/:id.',
      );
    }

    if (response.statusCode == 200 && data is Map<String, dynamic>) {
      return data;
    }

    final mensagem =
        data is Map<String, dynamic> ? data['message']?.toString() : null;
    throw Exception(mensagem ?? 'Erro ao atualizar anúncio.');
  }

  // Listar os objetos completos dos anúncios favoritos do utilizador (GET /api/anuncios/favoritos)
  static async.Future<List<Map<String, dynamic>>> listarFavoritos() async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Precisas de iniciar sessão para ver os teus favoritos.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/anuncios/favoritos');
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final lista = jsonDecode(response.body) as List<dynamic>;
      return lista.cast<Map<String, dynamic>>();
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(data['message'] ?? 'Erro ao carregar favoritos.');
  }
}
