import 'package:flutter/material.dart';

import '../models/pokemon.dart';
import '../services/favorites_service.dart';
import '../services/pokemon_service.dart';
import 'pokemon_detail_screen.dart';

class PokemonGridScreen extends StatefulWidget {
  const PokemonGridScreen({super.key});

  @override
  State<PokemonGridScreen> createState() => _PokemonGridScreenState();
}

class _PokemonGridScreenState extends State<PokemonGridScreen> {
  final PokemonService _pokemonService = PokemonService();
  final FavoritesService _favoritesService = FavoritesService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<Pokemon>> _pokemonsFuture;
  String _searchQuery = '';
  List<int> _favoriteIds = [];
  bool _showFavoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _pokemonsFuture = _pokemonService.fetchPokemons(limit: 50);
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favs = await _favoritesService.getFavorites();
    if (mounted) {
      setState(() {
        _favoriteIds = favs;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() {
      _pokemonsFuture = _pokemonService.fetchPokemons(limit: 50);
    });
    _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TH3-Thân Việt Thành-2351160552'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_showFavoritesOnly ? Icons.favorite : Icons.favorite_border),
            color: _showFavoritesOnly ? Colors.red : null,
            onPressed: () {
              setState(() {
                _showFavoritesOnly = !_showFavoritesOnly;
              });
            },
            tooltip: 'Show Favorites',
          ),
        ],
      ),
      body: FutureBuilder<List<Pokemon>>(
        future: _pokemonsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 48, color: Colors.redAccent),
                    const SizedBox(height: 8),
                    Text(
                      'Cannot load Pokemon data.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _retry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final pokemons = snapshot.data ?? [];
          if (pokemons.isEmpty) {
            return const Center(child: Text('No Pokemon found.'));
          }

          final normalizedQuery = _searchQuery.trim().toLowerCase();
          var filteredPokemons = pokemons.where((pokemon) {
            final nameMatch = pokemon.name.toLowerCase().contains(normalizedQuery);
            final typeMatch = pokemon.types.any(
              (type) => type.toLowerCase().contains(normalizedQuery),
            );
            return nameMatch || typeMatch;
          }).toList();

          if (_showFavoritesOnly) {
            filteredPokemons = filteredPokemons
                .where((p) => _favoriteIds.contains(p.id))
                .toList();
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search by name or type',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                                _searchQuery = '';
                              });
                            },
                            icon: const Icon(Icons.clear),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: filteredPokemons.isEmpty
                    ? Center(
                        child: Text(_showFavoritesOnly
                            ? 'No favorite Pokemon found.'
                            : 'No matching Pokemon.'))
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final crossAxisCount = constraints.maxWidth > 900
                              ? 5
                              : constraints.maxWidth > 700
                              ? 4
                              : constraints.maxWidth > 500
                              ? 3
                              : 2;

                          return GridView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: filteredPokemons.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.78,
                            ),
                            itemBuilder: (context, index) {
                              final pokemon = filteredPokemons[index];
                              final isFavorite = _favoriteIds.contains(pokemon.id);
                              final type = pokemon.types.isNotEmpty ? pokemon.types.first : 'unknown';
                              final typeColor = _typeColor(type);

                              return Card(
                                elevation: 2,
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () async {
                                    await Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => PokemonDetailScreen(pokemon: pokemon),
                                      ),
                                    );
                                    _loadFavorites();
                                  },
                                  child: Stack(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Center(
                                                child: Hero(
                                                  tag: 'pokemon-${pokemon.id}',
                                                  child: Image.network(
                                                    pokemon.imageUrl,
                                                    fit: BoxFit.contain,
                                                    errorBuilder: (context, error, stackTrace) {
                                                      return const Icon(
                                                        Icons.catching_pokemon,
                                                        size: 48,
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              _capitalize(pokemon.name),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 16,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: typeColor.withOpacity(0.14),
                                                borderRadius: BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                _capitalize(type),
                                                style: TextStyle(
                                                  color: typeColor,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isFavorite)
                                        const Positioned(
                                          top: 8,
                                          right: 8,
                                          child: Icon(
                                            Icons.favorite,
                                            color: Colors.red,
                                            size: 20,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Color _typeColor(String type) {
  switch (type) {
    case 'grass':
      return Colors.green;
    case 'fire':
      return Colors.deepOrange;
    case 'water':
      return Colors.blue;
    case 'electric':
      return Colors.amber.shade800;
    case 'poison':
      return Colors.purple;
    case 'psychic':
      return Colors.pink;
    case 'ice':
      return Colors.cyan.shade700;
    case 'rock':
      return Colors.brown;
    case 'ground':
      return Colors.orange.shade700;
    case 'dragon':
      return Colors.indigo;
    default:
      return Colors.blueGrey;
  }
}

String _capitalize(String input) {
  if (input.isEmpty) {
    return input;
  }
  return '${input[0].toUpperCase()}${input.substring(1)}';
}
