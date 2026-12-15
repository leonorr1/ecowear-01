import 'dart:async' as async;
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_config.dart';

class AuthService {
  static const String _tokenKey = 'ecowear_token';
  static const String _userKey = 'ecowear_user';

  static async.Future<Map<String, dynamic>> register({
    required String nome,
    required String email,
    required String password,
    String campus = 'Campus P.Porto',
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/register');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nome': nome.trim(),
        'email': email.trim(),
        'password': password,
        'campus': campus,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 201) {
      await _guardarSessao(data);
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erro ao criar conta.');
    }
  }

  static async.Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email.trim(), 'password': password}),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      await _guardarSessao(data);
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erro ao iniciar sessão.');
    }
  }

  static async.Future<void> _guardarSessao(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    if (data['token'] != null) {
      await prefs.setString(_tokenKey, data['token'].toString());
    }
    await prefs.setString(_userKey, jsonEncode(data));
  }

  static async.Future<String?> obterToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static async.Future<Map<String, dynamic>?> obterUtilizadorLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(_userKey);
    if (userString == null) return null;
    return jsonDecode(userString) as Map<String, dynamic>;
  }

  static async.Future<void> guardarUtilizadorLocal(
    Map<String, dynamic> user,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
  }

  static async.Future<Map<String, dynamic>> atualizarPerfil({
    required String nome,
    required String email,
    XFile? avatar,
  }) async {
    final token = await obterToken();
    if (token == null) {
      throw Exception('Sessão expirada. Inicia sessão novamente.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/auth/perfil');
    final request = http.MultipartRequest('PUT', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['nome'] = nome.trim()
      ..fields['email'] = email.trim();

    if (avatar != null) {
      final nomeFicheiro = avatar.name.toLowerCase();
      final subtipo = nomeFicheiro.endsWith('.png')
          ? 'png'
          : nomeFicheiro.endsWith('.webp')
          ? 'webp'
          : 'jpeg';

      final mediaType = MediaType('image', subtipo);

      if (kIsWeb) {
        final bytes = await avatar.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'avatar',
            bytes,
            filename: avatar.name,
            contentType: mediaType,
          ),
        );
      } else {
        request.files.add(
          await http.MultipartFile.fromPath(
            'avatar',
            avatar.path,
            filename: avatar.name,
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
        'Erro no servidor (${response.statusCode}). Verifica a rota PUT /api/auth/perfil.',
      );
    }

    if (response.statusCode == 200 && data is Map<String, dynamic>) {
      final userAtualizado = (data['user'] as Map<String, dynamic>?) ?? data;
      await guardarUtilizadorLocal(userAtualizado);
      return userAtualizado;
    }

    final mensagem = data is Map<String, dynamic>
        ? data['message']?.toString()
        : null;
    throw Exception(mensagem ?? 'Erro ao atualizar perfil.');
  }

  static async.Future<void> terminarSessao() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  static async.Future<void> logout() async {
    await terminarSessao();
  }
}
