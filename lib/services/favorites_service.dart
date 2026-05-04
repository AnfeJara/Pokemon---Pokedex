import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String _key = 'favorite_pokemon_ids';

  static Future<List<int>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key) ?? [];
    return stored.map(int.parse).toList();
  }

  static Future<bool> isFavorite(int pokemonId) async {
    final ids = await getFavoriteIds();
    return ids.contains(pokemonId);
  }

  static Future<void> addFavorite(int pokemonId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await getFavoriteIds();
    if (!ids.contains(pokemonId)) {
      ids.add(pokemonId);
      await prefs.setStringList(_key, ids.map((id) => id.toString()).toList());
    }
  }

  static Future<void> removeFavorite(int pokemonId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await getFavoriteIds();
    ids.remove(pokemonId);
    await prefs.setStringList(_key, ids.map((id) => id.toString()).toList());
  }

  static Future<void> toggleFavorite(int pokemonId) async {
    final fav = await isFavorite(pokemonId);
    if (fav) {
      await removeFavorite(pokemonId);
    } else {
      await addFavorite(pokemonId);
    }
  }
}
