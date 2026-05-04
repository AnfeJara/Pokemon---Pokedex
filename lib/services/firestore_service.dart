import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pokemon_model.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static CollectionReference get _seen => _db.collection('pokemons_vistos');
  static CollectionReference get _team => _db.collection('equipo');

  // ── pokemons_vistos ──────────────────────────────────────────────────────

  static Future<void> markAsSeen(PokemonModel pokemon) async {
    await _seen.doc(pokemon.id.toString()).set({
      'id': pokemon.id,
      'name': pokemon.name,
      'primaryType': pokemon.primaryType,
      'spriteUrl': pokemon.spriteUrl,
      'visitedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Stream<QuerySnapshot> seenStream() {
    return _seen.orderBy('visitedAt', descending: true).snapshots();
  }

  // ── equipo (max 6) ───────────────────────────────────────────────────────

  static Stream<QuerySnapshot> teamStream() {
    return _team.orderBy('slot').snapshots();
  }

  static Future<void> addToTeam(PokemonModel pokemon) async {
    final snapshot = await _team.get();
    if (snapshot.docs.length >= 6) {
      throw Exception('Tu equipo ya tiene 6 pokémons');
    }
    final slot = snapshot.docs.length + 1;
    await _team.doc(pokemon.id.toString()).set({
      'id': pokemon.id,
      'name': pokemon.name,
      'primaryType': pokemon.primaryType,
      'spriteUrl': pokemon.spriteUrl,
      'slot': slot,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> removeFromTeam(int pokemonId) async {
    await _team.doc(pokemonId.toString()).delete();
  }

  static Future<bool> isInTeam(int pokemonId) async {
    final doc = await _team.doc(pokemonId.toString()).get();
    return doc.exists;
  }

  // ── seeder (datos iniciales) ─────────────────────────────────────────────

  static Future<void> seedInitialData() async {
    final batch = _db.batch();

    final starterPokemon = [
      {'id': 1, 'name': 'bulbasaur', 'primaryType': 'grass', 'slot': 1},
      {'id': 4, 'name': 'charmander', 'primaryType': 'fire', 'slot': 2},
      {'id': 7, 'name': 'squirtle', 'primaryType': 'water', 'slot': 3},
      {'id': 25, 'name': 'pikachu', 'primaryType': 'electric', 'slot': 4},
      {'id': 39, 'name': 'jigglypuff', 'primaryType': 'normal', 'slot': 5},
      {'id': 52, 'name': 'meowth', 'primaryType': 'normal', 'slot': 6},
    ];

    for (final p in starterPokemon) {
      final id = p['id'] as int;
      final ref = _team.doc(id.toString());
      batch.set(ref, {
        ...p,
        'spriteUrl':
            'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png',
        'addedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }
}
