import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

void main() => runApp(const PokemonApp());

class PokemonApp extends StatelessWidget {
  const PokemonApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.red, useMaterial3: true),
      home: const PokemonListPage(),
    );
  }
}

// Modelo con los 10 elementos requeridos (Actividad 1)
class Pokemon {
  final int id;                 // 1
  final String name;             // 2
  final String image;            // 3
  final int height;             // 4
  final int weight;             // 5
  final int baseExperience;     // 6
  final List<String> types;      // 7
  final List<String> abilities;  // 8
  final int hp;                 // 9
  final int attack;             // 10

  Pokemon({
    required this.id, required this.name, required this.image, required this.height,
    required this.weight, required this.baseExperience, required this.types,
    required this.abilities, required this.hp, required this.attack,
  });
}

class PokemonListPage extends StatefulWidget {
  const PokemonListPage({super.key});
  @override
  State<PokemonListPage> createState() => _PokemonListPageState();
}

class _PokemonListPageState extends State<PokemonListPage> {
  static const _pageSize = 5; // Paginación de 5 en 5 (Actividad 2)
  final PagingController<int, Pokemon> _pagingController = PagingController(firstPageKey: 0);

  @override
  void initState() {
    super.initState();
    _pagingController.addPageRequestListener((pageKey) {
      _fetchPage(pageKey);
    });
  }

  Future<void> _fetchPage(int offset) async {
    try {
      final response = await http.get(
        Uri.parse('https://pokeapi.co/api/v2/pokemon?limit=$_pageSize&offset=$offset'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List results = data['results'];
        List<Pokemon> newPokemons = [];

        for (var item in results) {
          final detailResponse = await http.get(Uri.parse(item['url']));
          if (detailResponse.statusCode == 200) {
            final pData = jsonDecode(detailResponse.body);
            newPokemons.add(Pokemon(
              id: pData['id'],
              name: pData['name'],
              image: pData['sprites']['front_default'] ?? '',
              height: pData['height'],
              weight: pData['weight'],
              baseExperience: pData['base_experience'] ?? 0,
              types: (pData['types'] as List).map((t) => t['type']['name'].toString()).toList(),
              abilities: (pData['abilities'] as List).map((a) => a['ability']['name'].toString()).toList(),
              hp: pData['stats'][0]['base_stat'],
              attack: pData['stats'][1]['base_stat'],
            ));
          }
        }

        final isLastPage = newPokemons.length < _pageSize;
        if (isLastPage) {
          _pagingController.appendLastPage(newPokemons);
        } else {
          final nextKey = offset + newPokemons.length;
          _pagingController.appendPage(newPokemons, nextKey);
        }
      }
    } catch (error) {
      _pagingController.error = error;
    }
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémones'), 
        backgroundColor: Colors.red, 
        foregroundColor: Colors.white
      ),
      body: PagedListView<int, Pokemon>(
        pagingController: _pagingController,
        builderDelegate: PagedChildBuilderDelegate<Pokemon>(
          itemBuilder: (context, pokemon, index) => Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              // ROW PRINCIPAL: Fuerza a que todo el contenido se distribuya horizontalmente
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  
                  // COLUMNA 1 (Izquierda): Identidad visual del Pokémon
                  SizedBox(
                    width: 90,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.network(
                          pokemon.image, 
                          width: 70, 
                          height: 70, 
                          errorBuilder: (_,__,___) => const Icon(Icons.catching_pokemon, size: 40)
                        ),
                        Text(
                          '#${pokemon.id}', 
                          style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.bold, fontSize: 12)
                        ),
                        Text(
                          pokemon.name.toUpperCase(), 
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  
                  const VerticalDivider(width: 16, thickness: 1),

                  // COLUMNA 2 (Centro): Características Físicas y Estadísticas básicas
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('📐 Altura: ${pokemon.height / 10} m', style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 2),
                        Text('⚖️ Peso: ${pokemon.weight / 10} kg', style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 2),
                        Text('❤️ HP: ${pokemon.hp}', style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 2),
                        Text('⚔️ Atk: ${pokemon.attack}', style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 2),
                        Text('⭐ Exp: ${pokemon.baseExperience}', style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),

                  const VerticalDivider(width: 16, thickness: 1),

                  // COLUMNA 3 (Derecha): Listas de Tipos y Habilidades
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Tipos:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                        const SizedBox(height: 2),
                        Wrap(
                          spacing: 4,
                          runSpacing: 2,
                          children: pokemon.types.map((type) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.red.withOpacity(0.3))
                            ),
                            child: Text(type, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
                          )).toList(),
                        ),
                        const SizedBox(height: 6),
                        const Text('Habilidades:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                        const SizedBox(height: 2),
                        Text(
                          pokemon.abilities.join(', '),
                          style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}