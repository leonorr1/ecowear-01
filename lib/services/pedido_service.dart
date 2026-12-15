import 'dart:async' as async;
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'auth_service.dart';

class PedidoService {
  // Listar os pedidos efetuados pelo utilizador autenticado (GET /api/pedidos/meus)
  static async.Future<List<Map<String, dynamic>>> listarMeusPedidos() async {
    final token = await AuthService.obterToken();
    if (token == null) {
      throw Exception('Precisas de iniciar sessão para ver os teus pedidos.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/pedidos/meus');
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List) {
        return data.cast<Map<String, dynamic>>();
      }
      throw const FormatException('Formato de resposta inválido nos pedidos.');
    }

    // Fallback: se o backend usar as conversas de "interesses" como pedidos
    if (response.statusCode == 404) {
      final chatUri = Uri.parse('${ApiConfig.baseUrl}/chat');
      final chatResponse = await http.get(
        chatUri,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (chatResponse.statusCode == 200) {
        final conversas = jsonDecode(chatResponse.body) as List<dynamic>;
        return conversas
            .whereType<Map<String, dynamic>>()
            .where((c) => c['tipoLista'] == 'interesses')
            .toList();
      }
    }

    dynamic errorData;
    try {
      errorData = jsonDecode(response.body);
    } catch (_) {
      throw Exception('Erro ao carregar pedidos (${response.statusCode}).');
    }

    if (errorData is Map<String, dynamic>) {
      throw Exception(errorData['message'] ?? 'Erro ao carregar pedidos.');
    }
    throw Exception('Erro ao carregar pedidos.');
  }
}
