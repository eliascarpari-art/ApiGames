import 'dart:convert';
import 'package:http/http.dart' as http;

class GameService {
  final String baseUrl = 'https://www.freetogame.com/api';


  Future<List<dynamic>> getGames({
    String platform = 'all',
    List<String> tags = const [],
    String sortBy = 'relevance',
  }) async {
    final bool usaFilter = tags.length >= 2;
    Uri url;

    if (usaFilter) {
      url = Uri.parse('$baseUrl/filter').replace(queryParameters: {
        'tag': tags.join('.'),
        'platform': platform,
      });
    } else {
      final params = <String, String>{
        'platform': platform,
        'sort-by': sortBy,
      };
      if (tags.length == 1) {
        params['category'] = tags.first;
      }
      url = Uri.parse('$baseUrl/games').replace(queryParameters: params);
    }

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar jogos');
    }

    final decoded = jsonDecode(response.body);

    // Quando não acha nenhum jogo, a API devolve um objeto em vez de lista
    if (decoded is! List) {
      return [];
    }

    final List<dynamic> list = List<dynamic>.from(decoded);

    if (usaFilter) {
      if (sortBy == 'alphabetical') {
        list.sort((a, b) => a['title']
            .toString()
            .toLowerCase()
            .compareTo(b['title'].toString().toLowerCase()));
      } else if (sortBy == 'release-date') {
        list.sort((a, b) => b['release_date']
            .toString()
            .compareTo(a['release_date'].toString()));
      }
    }

    return list;
  }

  Future<Map<String, dynamic>> getGameDetails(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/game?id=$id'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Erro ao buscar detalhes do jogo');
  }
}