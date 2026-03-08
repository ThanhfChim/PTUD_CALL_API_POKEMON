class Pokemon {
  const Pokemon({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.types,
    required this.heightDm,
    required this.weightHg,
    required this.baseExperience,
    required this.abilities,
    required this.stats,
    required this.moveCount,
  });

  final int id;
  final String name;
  final String imageUrl;
  final List<String> types;
  final int heightDm;
  final int weightHg;
  final int baseExperience;
  final List<String> abilities;
  final List<PokemonStat> stats;
  final int moveCount;

  double get heightInMeter => heightDm / 10;
  double get weightInKg => weightHg / 10;

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    final sprites = json['sprites'] as Map<String, dynamic>? ?? {};
    final other = sprites['other'] as Map<String, dynamic>? ?? {};
    final artwork = other['official-artwork'] as Map<String, dynamic>? ?? {};
    final imageUrl =
        (artwork['front_default'] as String?) ??
        (sprites['front_default'] as String?) ??
        '';

    final typesJson = json['types'] as List<dynamic>? ?? [];
    final parsedTypes = typesJson
        .map((e) => e as Map<String, dynamic>)
        .map((e) => e['type'] as Map<String, dynamic>? ?? {})
        .map((e) => e['name'] as String? ?? 'unknown')
        .toList();
    final abilitiesJson = json['abilities'] as List<dynamic>? ?? [];
    final parsedAbilities = abilitiesJson
        .map((e) => e as Map<String, dynamic>)
        .map((e) => e['ability'] as Map<String, dynamic>? ?? {})
        .map((e) => e['name'] as String? ?? 'unknown')
        .toList();

    final statsJson = json['stats'] as List<dynamic>? ?? [];
    final parsedStats = statsJson
        .map((e) => e as Map<String, dynamic>)
        .map((e) {
          final statInfo = e['stat'] as Map<String, dynamic>? ?? {};
          return PokemonStat(
            name: statInfo['name'] as String? ?? 'unknown',
            value: e['base_stat'] as int? ?? 0,
          );
        })
        .toList();

    final movesJson = json['moves'] as List<dynamic>? ?? [];

    return Pokemon(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'unknown',
      imageUrl: imageUrl,
      types: parsedTypes,
      heightDm: json['height'] as int? ?? 0,
      weightHg: json['weight'] as int? ?? 0,
      baseExperience: json['base_experience'] as int? ?? 0,
      abilities: parsedAbilities,
      stats: parsedStats,
      moveCount: movesJson.length,
    );
  }
}

class PokemonStat {
  const PokemonStat({required this.name, required this.value});

  final String name;
  final int value;
}
