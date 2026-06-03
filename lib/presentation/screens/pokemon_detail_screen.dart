// lib/screens/pokemon_detail_screen.dart
//
// TALLER — Pantalla de Detalle Pokémon
// ─────────────────────────────────────────────────────────────────────────────
// Construirás esta pantalla paso a paso, fase por fase.
// Cada fase introduce un widget nuevo sobre lo que ya existe.
//
// Para correr el proyecto:
//   flutter run
//
// Al terminar todas las fases, la pantalla se verá así:
//
//   ╔══════════════════════════════════╗
//   ║  AppBar: "Pokédex"  [← back]    ║
//   ╠══════════════════════════════════╣
//   ║                                  ║
//   ║         [imagen del poke]        ║
//   ║                                  ║
//   ║   ┌──────────────────────────┐   ║
//   ║   │ #025                     │   ║
//   ║   │ PIKACHU          ⚡electric│   ║
//   ║   │                          │   ║
//   ║   │ Altura: 0.4m             │   ║
//   ║   │ Peso:   6.0kg            │   ║
//   ║   │ XP base: 112             │   ║
//   ║   │                          │   ║
//   ║   │ ── Stats ──              │   ║
//   ║   │ hp      ████████░░ 35    │   ║
//   ║   │ attack  █████████░ 55    │   ║
//   ║   └──────────────────────────┘   ║
//   ║                                  ║
//   ╚══════════════════════════════════╝
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../../models/pokemon.dart';
import '../../services/poke_service.dart';

// ── Colores del tema Pokédex ──────────────────────────────────────────────────
const kPokeRed = Color(0xFFCC0000);
const kPokeYellow = Color(0xFFFFCC00);
const kBgDark = Color(0xFF1A1A2E);
const kCardBg = Color(0xFF16213E);
const kTextLight = Color(0xFFE0E0E0);
const kTextMuted = Color(0xFF9E9E9E);


// ─────────────────────────────────────────────────────────────────────────────
// FASE 1 — Punto de entrada
// ─────────────────────────────────────────────────────────────────────────────
// Reemplaza el contenido de tu lib/main.dart con esto para arrancar:
//
//   void main() => runApp(const PokedexApp());
//
//   class PokedexApp extends StatelessWidget {
//     const PokedexApp({super.key});
//     @override
//     Widget build(BuildContext context) {
//       return MaterialApp(
//         title: 'Pokédex',
//         debugShowCheckedModeBanner: false,
//         theme: ThemeData.dark().copyWith(
//           scaffoldBackgroundColor: kBgDark,
//           appBarTheme: const AppBarTheme(
//             backgroundColor: kPokeRed,
//             foregroundColor: Colors.white,
//             elevation: 0,
//           ),
//         ),
//         home: const PokemonDetailScreen(pokemon: kPikachuData),
//       );
//     }
//   }

// ─────────────────────────────────────────────────────────────────────────────
// FASE 2–8 — PokemonDetailScreen (StatefulWidget)
// ─────────────────────────────────────────────────────────────────────────────
class PokemonDetailScreen extends StatefulWidget {
  final String idONombre;
  const PokemonDetailScreen({super.key, required this.idONombre});

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  Pokemon? _pokemon;
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarPokemon();
  }

  Future<void> _cargarPokemon() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final json = await PokeService().obtenerPokemon(widget.idONombre);
      setState(() {
        _pokemon = Pokemon.fromJson(json);
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pokédex',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(color: kPokeYellow),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 64),
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(color: kTextLight)),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _cargarPokemon,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    final imageUrl =
        'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/${_pokemon!.id}.png';

    return SingleChildScrollView(
      child: Column(
        children: [
          Center(
            child: Image.network(
              imageUrl,
              height: 220,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const SizedBox(
                  height: 220,
                  child: Center(
                    child: CircularProgressIndicator(color: kPokeYellow),
                  ),
                );
              },
              errorBuilder: (context, error, stack) => const Icon(
                Icons.catching_pokemon,
                size: 80,
                color: kPokeYellow,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${_pokemon!.id.toString().padLeft(3, '0')}',
                  style: const TextStyle(
                    color: kTextMuted,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      _pokemon!.name.toUpperCase(),
                      style: const TextStyle(
                        color: kTextLight,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Row(
                      children: _pokemon!.types
                          .map((t) => Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: _TypeChip(type: t.nombre),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: kCardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _InfoItem(
                      label: 'Altura',
                      value: '${(_pokemon!.height / 10).toStringAsFixed(1)}m',
                    ),
                    _InfoItem(
                      label: 'Peso',
                      value: '${(_pokemon!.weight / 10).toStringAsFixed(1)}kg',
                    ),
                    _InfoItem(
                      label: 'XP base',
                      value: '${_pokemon!.baseExperience}',
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(color: Colors.white12),
                ),
                const Text(
                  'Stats',
                  style: TextStyle(
                    color: kTextMuted,
                    fontSize: 13,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                ..._pokemon!.stats.map(
                  (s) => _StatBar(name: s.nombre, value: s.valor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FASE 3 — Image: mostrar la imagen del Pokémon
// ─────────────────────────────────────────────────────────────────────────────
// Reemplaza el body del Scaffold con esto:
//
// body: Column(
//   children: [
//     // TODO FASE 3: agrega la imagen del Pokémon desde la URL
//     // Usa Image.network() con:
//     //   - url: pokemon.imageUrl
//     //   - height: 220
//     //   - fit: BoxFit.contain
//     //   - loadingBuilder para mostrar CircularProgressIndicator mientras carga
//     //   - errorBuilder para mostrar Icon(Icons.error) si falla
//   ],
// ),
//
// PISTA Image.network con loadingBuilder:
//
// Image.network(
//   pokemon.imageUrl,
//   height: 220,
//   fit: BoxFit.contain,
//   loadingBuilder: (context, child, progress) {
//     if (progress == null) return child;
//     return const SizedBox(
//       height: 220,
//       child: Center(child: CircularProgressIndicator(color: kPokeYellow)),
//     );
//   },
//   errorBuilder: (context, error, stack) =>
//     const Icon(Icons.catching_pokemon, size: 80, color: kPokeYellow),
// )

// ─────────────────────────────────────────────────────────────────────────────
// FASE 4 — Padding + Text: nombre e ID
// ─────────────────────────────────────────────────────────────────────────────
// Agrega debajo de la imagen, dentro del Column:
//
// Padding(
//   padding: const EdgeInsets.symmetric(horizontal: 24),
//   child: Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       // TODO FASE 4a: muestra el ID con formato '#025'
//       // Usa Text con:
//       //   - '#${pokemon.id.toString().padLeft(3, '0')}'
//       //   - color: kTextMuted, fontSize: 14
//
//       // TODO FASE 4b: muestra el nombre en mayúsculas
//       // Usa Text con:
//       //   - pokemon.name.toUpperCase()
//       //   - fontSize: 32, fontWeight: bold, color: kTextLight
//
//       // TODO FASE 4c: muestra los tipos como Chips de color
//       // Usa Row + _TypeChip (widget personalizado — Fase 6)
//     ],
//   ),
// )

// ─────────────────────────────────────────────────────────────────────────────
// FASE 5 — Container: tarjeta de estadísticas
// ─────────────────────────────────────────────────────────────────────────────
// Agrega debajo del Padding de nombre, dentro del Column:
//
// Container(
//   margin: const EdgeInsets.all(24),
//   padding: const EdgeInsets.all(20),
//   decoration: BoxDecoration(
//     color: kCardBg,
//     borderRadius: BorderRadius.circular(16),
//     border: Border.all(color: Colors.white12),
//   ),
//   child: Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       // TODO FASE 5a: fila de datos básicos
//       // Muestra altura, peso y XP en una Row con tres _InfoItem (Fase 6)
//
//       // TODO FASE 5b: separador
//       // Padding(
//       //   padding: const EdgeInsets.symmetric(vertical: 16),
//       //   child: Divider(color: Colors.white12),
//       // )
//
//       // TODO FASE 5c: sección de stats
//       // Text('Stats', style: TextStyle(color: kTextMuted, fontSize: 13))
//       // Luego por cada stat en pokemon.stats:
//       //   _StatBar(name: stat['name'], value: stat['value'])  ← Fase 6
//     ],
//   ),
// )

// ─────────────────────────────────────────────────────────────────────────────
// FASE 6 — Widgets Personalizados
// ─────────────────────────────────────────────────────────────────────────────
// Crea estos tres widgets personalizados abajo en este mismo archivo.
// Cada uno es un StatelessWidget.

// ── Widget 1: _TypeChip ───────────────────────────────────────────────────────
// Muestra el tipo del Pokémon como una pastilla de color.
// Uso: _TypeChip(type: 'electric')
// Salida visual:  ⚡ electric  (fondo amarillo, texto oscuro)
//
// Colores sugeridos por tipo:
//   fire     → Colors.deepOrange
//   water    → Colors.blue
//   electric → Colors.amber
//   grass    → Colors.green
//   psychic  → Colors.pink
//   normal   → Colors.grey
//   (default → Colors.purple)
//
// TODO: implementa _TypeChip

class _TypeChip extends StatelessWidget {
  final String type;

  const _TypeChip({required this.type});

  Color _colorForType(String type) {
    switch (type) {
      case 'fire':
        return Colors.deepOrange;
      case 'water':
        return Colors.blue;
      case 'electric':
        return Colors.amber;
      case 'grass':
        return Colors.green;
      case 'psychic':
        return Colors.pink;
      case 'normal':
        return Colors.grey;
      default:
        return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _colorForType(type),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        type,
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ── Widget 2: _InfoItem ────────────────────────────────────────────────────────
// Muestra un dato con su etiqueta arriba y valor abajo.
// Uso: _InfoItem(label: 'Altura', value: '0.4m')
// Salida visual:
//   Altura        ← label pequeño gris
//   0.4m          ← value grande blanco

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;

  const _InfoItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: kTextMuted)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: kTextLight,
          ),
        ),
      ],
    );
  }
}

// ── Widget 3: _StatBar ────────────────────────────────────────────────────────
// Muestra el nombre de un stat + una barra de progreso + el valor numérico.
// Uso: _StatBar(name: 'hp', value: 35)
// Salida visual:
//   hp    ████████░░░░░░░░  35

class _StatBar extends StatelessWidget {
  final String name;
  final int value;

  const _StatBar({required this.name, required this.value});

  Color _barColor() {
    if (value >= 80) return Colors.green;
    if (value >= 50) return Colors.amber;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              name,
              style: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 12),
            ),
          ),

          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value / 150,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation(_barColor()),
                minHeight: 8,
              ),
            ),
          ),

          const SizedBox(width: 8),

          SizedBox(
            width: 32,
            child: Text(
              value.toString(),
              textAlign: TextAlign.right,
              style: const TextStyle(color: Color(0xFFE0E0E0), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FASE 7 — Scroll + integración completa
// ─────────────────────────────────────────────────────────────────────────────
// La pantalla puede quedarse sin espacio en dispositivos pequeños.
// Envuelve el Column del body en un SingleChildScrollView:
//
// body: SingleChildScrollView(
//   child: Column(
//     children: [
//       // ... todo el contenido de las fases anteriores
//     ],
//   ),
// ),

// ─────────────────────────────────────────────────────────────────────────────
// FASE 8 (RETO) — Conectar con la PokéAPI
// ─────────────────────────────────────────────────────────────────────────────
// Convierte PokemonDetailScreen en StatefulWidget y:
//
// 1. Recibe un String idONombre en lugar de PokemonData
// 2. En initState() llama a tu PokeService.obtenerPokemon()
//    (del taller anterior en Dart)
// 3. Mientras carga → muestra CircularProgressIndicator centrado
// 4. Si hay error → muestra un mensaje con botón de reintentar
// 5. Si cargó → muestra la pantalla completa con los datos reales
//
// La pantalla de inicio (home en main.dart) podría tener un
// TextField para escribir el nombre y un botón que navega a
// PokemonDetailScreen con Navigator.push()
