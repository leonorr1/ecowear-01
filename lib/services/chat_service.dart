import 'dart:async' as async;
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'auth_service.dart';

class ChatService {
  // Listar todas as conversas do utilizador (GET /api/chat)
  static async.Future<List<Map<String, dynamic>>> listarConversas() async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Precisas de iniciar sessão para ver as conversas.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/chat');
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      if (data is! List) {
        throw const FormatException(
          'A resposta do servidor para as conversas não é uma lista.',
        );
      }

      return data.map((item) {
        if (item is Map<String, dynamic>) return item;
        throw const FormatException(
          'A resposta do servidor contém uma conversa inválida.',
        );
      }).toList();
    }

    if (data is Map<String, dynamic>) {
      throw Exception(data['message'] ?? 'Erro ao carregar conversas.');
    }
    throw Exception('Erro ao carregar conversas (${response.statusCode}).');
  }

  // Iniciar ou obter conversa existente sobre um anúncio (POST /api/chat)
  static async.Future<Map<String, dynamic>> iniciarOuObterConversa({
    required String anuncioId,
    String? mensagemInicial,
  }) async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Precisas de iniciar sessão para enviar uma proposta.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/chat');
    final body = <String, dynamic>{'anuncioId': anuncioId};
    if (mensagemInicial != null && mensagemInicial.trim().isNotEmpty) {
      body['mensagemInicial'] = mensagemInicial.trim();
    }

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200 || response.statusCode == 201) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erro ao iniciar conversa.');
    }
  }

  // Obter histórico de mensagens de uma conversa (GET /api/chat/:id)
  static async.Future<Map<String, dynamic>> obterMensagens(
    String conversaId,
  ) async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Sessão expirada.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/chat/$conversaId');
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erro ao abrir conversa.');
    }
  }

  // Enviar mensagem de texto numa conversa (POST /api/chat/:id/mensagens)
  static async.Future<Map<String, dynamic>> enviarMensagem({
    required String conversaId,
    required String texto,
  }) async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Sessão expirada.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/chat/$conversaId/mensagens');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'texto': texto.trim()}),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 201) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erro ao enviar mensagem.');
    }
  }
}
