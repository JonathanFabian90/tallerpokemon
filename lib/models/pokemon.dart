// lib/models/pokemon.dart
//
// FASE 1 — El Modelo
// ─────────────────────────────────────────────────────────────────────────────
// Este archivo define las clases que representan los datos de un Pokémon.
// No hace llamadas a la API — solo estructura y mapea datos.
//
// Al terminar esta fase deberías poder crear un Pokemon así:
//
//   final p = Pokemon.fromJson(jsonMap);
//   p.mostrar();
//
// ─────────────────────────────────────────────────────────────────────────────

// ── Clase auxiliar ────────────────────────────────────────────────────────────
// Representa un stat individual (hp, attack, defense, etc.)
class PokemonStat {
  final String nombre;
  final int valor;

  PokemonStat(this.nombre, this.valor);
}

class PokemonAbility {
  final String nombre;

  PokemonAbility(this.nombre);
}

class PokemonTypes {
  final String nombre;

  PokemonTypes(this.nombre);
}

// ── Clase principal ───────────────────────────────────────────────────────────
class Pokemon {
  late int _id;

  late String _name;

  late int _height;

  late int _weight;

  late int _baseExperience;

  late List<PokemonTypes> _types;

  late List<PokemonStat> _stats;

  late List<PokemonAbility> _abilities;

  // ── Constructor nombrado ───────────────────────────────────────────────────

  Pokemon.fromJson(Map<String, dynamic> json) {
    _id = json['id'];
    _name = json['name'];
    _height = json['height'];
    _weight = json['weight'];
    _baseExperience = json['base_experience'];
    _types = (json['types'] as List)
        .map((t) => PokemonTypes(t['type']['name'] as String))
        .toList();

    _stats = (json['stats'] as List)
        .map(
          (s) =>
              PokemonStat(s['stat']['name'] as String, s['base_stat'] as int),
        )
        .toList();

    _abilities = (json['abilities'] as List)
        .map((a) => PokemonAbility(a['ability']['name'] as String))
        .toList();
  }

  int get id => _id;
  String get name => _name;
  int get height => _height;
  int get weight => _weight;
  int get baseExperience => _baseExperience;
  List<PokemonTypes> get types => _types;
  List<PokemonStat> get stats => _stats;
  List<PokemonAbility> get abilities => _abilities;

  // ── Método privado para las barras ───────────────────────────────────────

  String _barra(int valor) {
    int bloques = (valor / 10).round();
    return '█' * bloques + '░' * (16 - bloques);
  }

  // ── Método mostrar() ──────────────────────────────────────────────────────

  void mostrar() {
    final alturaM = _height / 10;

    final pesoKg = _weight / 10;

    print('╔══════════════════════════════════════╗');

    print('║  #$_id — ${_name.toUpperCase()}');

    print(
      '║  Altura: ${alturaM}m   Peso: ${pesoKg}kg   XP base: $_baseExperience',
    );

    print('║');

    print('║  Tipos:       ${_types.map((t) => t.nombre).join(", ")}');

    print('║  Habilidades: ${_abilities.map((a) => a.nombre).join(", ")}');

    print('║');

    print('║  Stats:');

    for (final stat in _stats) {
      final nombre = stat.nombre.padRight(10);

      final valor = stat.valor.toString().padLeft(3);

      print('║    $nombre $valor  ${_barra(stat.valor)}');
    }

    print('╚══════════════════════════════════════╝');
  }
}

void main() {
  final json = {
    'id': 25,
    'name': 'pikachu',
    'height': 4,
    'weight': 60,
    'base_experience': 112,
    'types': [
      {
        'slot': 1,
        'type': {'name': 'electric'},
      },
    ],
    'stats': [
      {
        'base_stat': 35,
        'stat': {'name': 'hp'},
      },
      {
        'base_stat': 55,
        'stat': {'name': 'attack'},
      },
      {
        'base_stat': 40,
        'stat': {'name': 'defense'},
      },
      {
        'base_stat': 50,
        'stat': {'name': 'speed'},
      },
    ],
    'abilities': [
      {
        'ability': {'name': 'static'},
        'is_hidden': false,
      },
      {
        'ability': {'name': 'lightning-rod'},
        'is_hidden': true,
      },
    ],
  };

  final p = Pokemon.fromJson(json);
  p.mostrar();
}
