import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pokemon_app/models/pokemon_model.dart';
import 'package:pokemon_app/models/pokemon_list_item.dart';

// 💡 Nuevo Modelo para la Evolución (Definido aquí para simplificar el archivo de servicio)
class EvolutionItem {
  final String name;
  final String imageUrl;

  EvolutionItem({required this.name, required this.imageUrl});
}

class PokemonService {
  final String _baseUrl = 'https://pokeapi.co/api/v2/pokemon';
  final String _baseSpeciesUrl = 'https://pokeapi.co/api/v2/pokemon-species';

  // =========================================================================
  // 1. CARGA DE LA LISTA LIGERA (Hasta 700 Pokémon)
  // =========================================================================
  Future<List<PokemonListItem>> fetchPokemonList({int limit = 700}) async {
    final response = await http.get(Uri.parse('$_baseUrl?limit=$limit'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load base Pokémon list.');
    }

    final data = json.decode(response.body);
    final List<dynamic> results = data['results'];
    
    return results.map((json) => PokemonListItem.fromJson(json)).toList();
  }
  
  // =========================================================================
  // 2. CARGA DE DETALLES BAJO DEMANDA (Para PokemonCardWithDetails)
  // =========================================================================
  Future<Pokemon> fetchPokemonDetails(String url) async {
      final detailResponse = await http.get(Uri.parse(url));
      
      if (detailResponse.statusCode == 200) {
        final detailData = json.decode(detailResponse.body);
        return Pokemon.fromJson(detailData);
      } else {
        throw Exception('Failed to load Pokémon details from URL: $url');
      }
  }

  // =========================================================================
  // 3. CARGA DE LA ESPECIE (Para DetailsScreen)
  // =========================================================================
  Future<Map<String, dynamic>> fetchPokemonSpecies(int id) async {
    final response = await http.get(Uri.parse('$_baseSpeciesUrl/$id')); 

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load Pokémon species data for ID: $id');
    }
  }

  // =========================================================================
  // 4. BÚSQUEDA INTELIGENTE: Obtener URL de Cadena por Nombre (¡Nuevo para el filtro!)
  // =========================================================================
  Future<String?> fetchEvolutionChainUrlByName(String name) async {
    try {
      // 1. Obtener la ID del Pokémon por nombre
      final pokemonResponse = await http.get(Uri.parse('$_baseUrl/$name'));
      if (pokemonResponse.statusCode != 200) return null;
      final pokemonData = json.decode(pokemonResponse.body);
      final int id = pokemonData['id'];
  
      // 2. Usar la ID para obtener los datos de especie
      final speciesResponse = await http.get(Uri.parse('$_baseSpeciesUrl/$id'));
      if (speciesResponse.statusCode != 200) return null;
      final speciesData = json.decode(speciesResponse.body);
  
      // 3. Devolver la URL de la cadena
      return speciesData['evolution_chain']['url'] as String?;
    } catch (e) {
      // Manejo de errores si el Pokémon no existe o falla la API
      print('Error al buscar cadena de evolución por nombre: $e');
      return null;
    }
  }

  // =========================================================================
  // 5. CARGA DE LA CADENA DE EVOLUCIÓN (Devuelve List<EvolutionItem>)
  // =========================================================================
  Future<List<EvolutionItem>> fetchEvolutionChain(String evolutionChainUrl) async {
    final response = await http.get(Uri.parse(evolutionChainUrl));

    if (response.statusCode != 200) {
      throw Exception('Failed to load evolution chain.');
    }

    final data = json.decode(response.body);
    List<EvolutionItem> evolutionItems = [];

    // --- Lógica simplificada de recorrido asíncrono ---
    var current = data['chain'];
    while (current != null) {
        final String name = current['species']['name'];
        // 💡 Llama al helper async para obtener la imagen
        final String imageUrl = await _getPokemonImageUrl(name);
        
        evolutionItems.add(EvolutionItem(
            name: name.replaceFirst(name[0], name[0].toUpperCase()),
            imageUrl: imageUrl,
        ));
        
        // Mueve al siguiente elemento de la cadena
        current = (current['evolves_to'] as List).isNotEmpty ? current['evolves_to'][0] : null;
    }
    // --- Fin de Lógica ---

    return evolutionItems;
  }
  
  // =========================================================================
  // 6. Método auxiliar para obtener la URL de la imagen por nombre
  // =========================================================================
  Future<String> _getPokemonImageUrl(String name) async {
    final response = await http.get(Uri.parse('$_baseUrl/$name'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      // Usamos la imagen de alta calidad
      return data['sprites']['other']['official-artwork']['front_default'] ?? 
             data['sprites']['front_default'] as String;
    }
    return ''; 
  }
}