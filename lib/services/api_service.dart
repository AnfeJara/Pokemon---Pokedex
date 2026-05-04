import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon_model.dart';

class ApiService {
  static const String _baseUrl = 'https://pokeapi.co/api/v2';
  static const int defaultLimit = 100;

  static Future<List<PokemonListItem>> fetchPokemonList({
    int limit = defaultLimit,
    int offset = 0,
  }) async {
    final uri = Uri.parse('$_baseUrl/pokemon?limit=$limit&offset=$offset');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Error fetching pokemon list: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List;
    return results
        .map((item) => PokemonListItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<PokemonModel> fetchPokemonDetail(int id) async {
    final uri = Uri.parse('$_baseUrl/pokemon/$id');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Error fetching pokemon $id: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return PokemonModel.fromJson(data);
  }

  static Future<PokemonModel> fetchPokemonByName(String name) async {
    final uri = Uri.parse('$_baseUrl/pokemon/$name');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Error fetching pokemon $name: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return PokemonModel.fromJson(data);
  }
}
