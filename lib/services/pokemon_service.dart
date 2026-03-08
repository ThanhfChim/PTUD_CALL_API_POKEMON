import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/pokemon.dart';

class PokemonService {
  static const String _baseUrl = 'https://pokeapi.co/api/v2/pokemon';

  Future<List<Pokemon>> fetchPokemons({int limit = 30}) async {
    try {
      final listResponse = await http
          .get(Uri.parse('$_baseUrl?limit=$limit'))
          .timeout(const Duration(seconds: 12));

      if (listResponse.statusCode != 200) {
        throw Exception('Cannot load pokemon list (${listResponse.statusCode}).');
      }

      final listJson = jsonDecode(listResponse.body) as Map<String, dynamic>;
      final results = listJson['results'] as List<dynamic>? ?? [];
      final detailFutures = results.map((entry) async {
        final item = entry as Map<String, dynamic>;
        final detailUrl = item['url'] as String?;
        if (detailUrl == null || detailUrl.isEmpty) {
          return null;
        }

        try {
          final detailResponse = await http
              .get(Uri.parse(detailUrl))
              .timeout(const Duration(seconds: 12));

          if (detailResponse.statusCode != 200) {
            return null;
          }

          final detailJson = jsonDecode(detailResponse.body) as Map<String, dynamic>;
          return Pokemon.fromJson(detailJson);
        } catch (_) {
          return null;
        }
      });

      final pokemons = await Future.wait(detailFutures);
      return pokemons.whereType<Pokemon>().toList();
    } catch (error) {
      throw Exception('Network error when loading PokeAPI data. ($error)');
    }
  }
}
