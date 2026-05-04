import 'package:flutter/material.dart';
import '../models/pokemon_model.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import '../services/firestore_service.dart';
import '../utils/type_colors.dart';

class PokemonDetailScreen extends StatelessWidget {
  const PokemonDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pokemonId = ModalRoute.of(context)!.settings.arguments as int;

    return FutureBuilder<PokemonModel>(
      future: ApiService.fetchPokemonDetail(pokemonId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF1A1A2E),
            body: Center(
              child: CircularProgressIndicator(color: Colors.red),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: const Color(0xFF1A1A2E),
            appBar: AppBar(backgroundColor: const Color(0xFF16213E)),
            body: Center(
              child: Text(
                'Error cargando pokémon: ${snapshot.error}',
                style: const TextStyle(color: Colors.white54),
              ),
            ),
          );
        }

        final pokemon = snapshot.data!;
        // Mark as seen in Firestore (fire-and-forget)
        FirestoreService.markAsSeen(pokemon);

        final primaryType = pokemon.primaryType;
        final typeColor = TypeColors.fromName(primaryType);

        return Scaffold(
          backgroundColor: const Color(0xFF1A1A2E),
          body: CustomScrollView(
            slivers: [
              _HeroSliverAppBar(pokemon: pokemon, typeColor: typeColor),
              SliverToBoxAdapter(
                child: _DetailBody(pokemon: pokemon, typeColor: typeColor),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Hero SliverAppBar ─────────────────────────────────────────────────────────

class _HeroSliverAppBar extends StatelessWidget {
  final PokemonModel pokemon;
  final Color typeColor;

  const _HeroSliverAppBar({required this.pokemon, required this.typeColor});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: typeColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        FutureBuilder<bool>(
          future: FavoritesService.isFavorite(pokemon.id),
          builder: (context, snap) {
            final isFav = snap.data ?? false;
            return IconButton(
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: Colors.white,
              ),
              onPressed: () async {
                await FavoritesService.toggleFavorite(pokemon.id);
                // Rebuild by navigating to trigger FutureBuilder refresh
                // ignore: use_build_context_synchronously
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isFav ? 'Eliminado de favoritos' : 'Añadido a favoritos',
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            );
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Gradient background
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: TypeColors.gradientFromType(pokemon.primaryType),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            // Decorative circle
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            // Pokemon sprite centered with text overlay
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                    Image.network(
                      pokemon.spriteUrl,
                      width: 140,
                      height: 140,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.catching_pokemon,
                        size: 80,
                        color: Colors.white54,
                      ),
                    ),
                    // Shiny label overlay
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '✨ Ver shiny',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '#${pokemon.id.toString().padLeft(3, '0')}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
        title: Text(
          _capitalize(pokemon.name),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// ── Detail Body ───────────────────────────────────────────────────────────────

class _DetailBody extends StatelessWidget {
  final PokemonModel pokemon;
  final Color typeColor;

  const _DetailBody({required this.pokemon, required this.typeColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Types row
          _SectionTitle(title: 'Tipos', color: typeColor),
          const SizedBox(height: 8),
          Row(
            children: pokemon.types
                .map((t) => _TypeChip(type: t.name))
                .toList(),
          ),

          const SizedBox(height: 24),

          // Physical info
          _SectionTitle(title: 'Info Física', color: typeColor),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _InfoCard(
                  label: 'Altura',
                  value: '${(pokemon.height / 10).toStringAsFixed(1)} m',
                  icon: Icons.height,
                  color: typeColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InfoCard(
                  label: 'Peso',
                  value: '${(pokemon.weight / 10).toStringAsFixed(1)} kg',
                  icon: Icons.fitness_center,
                  color: typeColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InfoCard(
                  label: 'Exp. Base',
                  value: '${pokemon.baseExperience}',
                  icon: Icons.star,
                  color: typeColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Stats
          _SectionTitle(title: 'Estadísticas Base', color: typeColor),
          const SizedBox(height: 8),
          ...pokemon.stats.map((stat) => _StatBar(stat: stat, color: typeColor)),

          const SizedBox(height: 24),

          // Abilities
          _SectionTitle(title: 'Habilidades', color: typeColor),
          const SizedBox(height: 8),
          ...pokemon.abilities.map((a) => _AbilityRow(ability: a)),

          const SizedBox(height: 32),

          // Add to team button
          _AddToTeamButton(pokemon: pokemon, typeColor: typeColor),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  final Color color;

  const _SectionTitle({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String type;

  const _TypeChip({required this.type});

  @override
  Widget build(BuildContext context) {
    final color = TypeColors.fromName(type);
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.5), blurRadius: 6),
        ],
      ),
      child: Text(
        type.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _InfoCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  final PokemonStat stat;
  final Color color;

  const _StatBar({required this.stat, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = (stat.baseStat / 255).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              _formatStatName(stat.name),
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '${stat.baseStat}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: pct,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: _statColor(pct),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: _statColor(pct).withOpacity(0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _statColor(double pct) {
    if (pct < 0.33) return Colors.red;
    if (pct < 0.66) return Colors.orange;
    return Colors.green;
  }

  String _formatStatName(String name) {
    final map = {
      'hp': 'HP',
      'attack': 'Ataque',
      'defense': 'Defensa',
      'special-attack': 'Atq. Esp.',
      'special-defense': 'Def. Esp.',
      'speed': 'Velocidad',
    };
    return map[name] ?? name;
  }
}

class _AbilityRow extends StatelessWidget {
  final PokemonAbility ability;

  const _AbilityRow({required this.ability});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(
            ability.isHidden ? Icons.visibility_off : Icons.auto_awesome,
            color: ability.isHidden ? Colors.white38 : Colors.amber,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _capitalize(ability.name.replaceAll('-', ' ')),
              style: TextStyle(
                color: ability.isHidden ? Colors.white38 : Colors.white,
                fontSize: 14,
              ),
            ),
          ),
          if (ability.isHidden)
            const Text(
              'Oculta',
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
        ],
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _AddToTeamButton extends StatelessWidget {
  final PokemonModel pokemon;
  final Color typeColor;

  const _AddToTeamButton({required this.pokemon, required this.typeColor});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: FirestoreService.isInTeam(pokemon.id),
      builder: (context, snapshot) {
        final inTeam = snapshot.data ?? false;

        return GestureDetector(
          onTap: () async {
            try {
              if (inTeam) {
                await FirestoreService.removeFromTeam(pokemon.id);
                // ignore: use_build_context_synchronously
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Eliminado del equipo')),
                );
              } else {
                await FirestoreService.addToTeam(pokemon);
                // ignore: use_build_context_synchronously
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Añadido al equipo')),
                );
              }
            } catch (e) {
              // ignore: use_build_context_synchronously
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.toString())),
              );
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: inTeam ? Colors.red.shade800 : typeColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: typeColor.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  inTeam ? Icons.remove_circle_outline : Icons.add_circle_outline,
                  color: Colors.white,
                ),
                const SizedBox(width: 10),
                Text(
                  inTeam ? 'Quitar del equipo' : 'Añadir al equipo',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
