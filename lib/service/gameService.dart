import 'dart:convert';
import 'package:http/http.dart' as http;

class GameService {
  final String baseUrl = 'https://www.freetogame.com/api';



// função buscar detralhe do jogo
  Future<Map<String, dynamic>> getGameDetails(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/game?id=$id'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Erro ao buscar detalhes do jogo');
  }



  //função para procurar todos os jogos
  Future<List<dynamic>> getGames() async {
    final response = await http.get(
      Uri.parse('$baseUrl/games'),
    );

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar jogos');
    }

    final data = jsonDecode(response.body);

    if (data is! List) {
      return [];
    }

    return List<dynamic>.from(data);
  }



  // filtra plataforma
  Future<List<dynamic>> filterByPlatform(String platform) async {
    final url = Uri.parse('$baseUrl/games').replace(
      queryParameters: {'platform': platform},
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Erro ao filtrar plataforma');
    }

    final data = jsonDecode(response.body);

    return data is List ? data : [];
  }

  // filtra categoria
  Future<List<dynamic>> filterByCategory(String category) async {
    final url = Uri.parse('$baseUrl/games').replace(
      queryParameters: {'category': category},
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Erro ao filtrar categoria');
    }

    final data = jsonDecode(response.body);

    return data is List ? data : [];
  }



  // ordenação
  Future<List<dynamic>> getGamesSorted({
    required String sortBy,
    String? platform,
    String? category,
  }) async {
    Map<String, String> parametros = {
      'sort-by': sortBy,
    };

    if (platform != null) {
      parametros['platform'] = platform;
    }

    if (category != null) {
      parametros['category'] = category;
    }

    final url = Uri.parse('$baseUrl/games').replace(
      queryParameters: parametros,
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Erro ao ordenar jogos');
    }

    final data = jsonDecode(response.body);

    if (data is List) {
      return data;
    }

    return [];
  }



}