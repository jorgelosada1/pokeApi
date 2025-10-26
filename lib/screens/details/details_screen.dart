import 'package:flutter/material.dart';
import 'package:pokemon_app/models/pokemon_model.dart';
import 'package:pokemon_app/utils/app_theme.dart';
import 'package:pokemon_app/services/pokemon_service.dart'; 
// 🚀 NUEVA IMPORTACIÓN: Para el manejo del equipo
import 'package:pokemon_app/team_manager.dart'; 

class DetailsScreen extends StatefulWidget {
  final Pokemon pokemon;
  const DetailsScreen({super.key, required this.pokemon});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final PokemonService _pokemonService = PokemonService();
  late Future<Map<String, dynamic>> _speciesFuture;
  
  // 💡 Nuevo: Suscribirse a los cambios del TeamManager para actualizar el FAB
  final TeamManager _teamManager = TeamManager();

  @override
  void initState() {
    super.initState();
    _speciesFuture = _pokemonService.fetchPokemonSpecies(widget.pokemon.id);
    // Escuchar el manager para forzar la reconstrucción cuando el equipo cambie (ej: en otra pantalla)
    _teamManager.addListener(_onTeamChanged);
  }

  @override
  void dispose() {
    _teamManager.removeListener(_onTeamChanged);
    super.dispose();
  }
  
  void _onTeamChanged() {
    setState(() {}); // Actualiza el estado local para reflejar el cambio en el botón FAB
  }

  // 💡 NUEVO: Método para añadir/quitar y mostrar Snackbar
  void _toggleTeamMembership(BuildContext context) {
    final pokemon = widget.pokemon;
    final String message;
    final manager = _teamManager; // Usamos la instancia del manager

    if (manager.isPokemonInTeam(pokemon)) {
      manager.removePokemon(pokemon);
      message = '${pokemon.name} ha sido eliminado del equipo.';
    } else if (manager.team.length < TeamManager.maxTeamSize) {
      manager.addPokemon(pokemon);
      message = '${pokemon.name} ha sido añadido al equipo!';
    } else {
      message = 'El equipo ya está lleno (Máximo ${TeamManager.maxTeamSize} Pokémon).';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color typeColor = AppTheme.getTypeColor(widget.pokemon.types.first);
    // Verifica si ya está en el equipo para cambiar el icono/color
    final isAlreadyInTeam = _teamManager.isPokemonInTeam(widget.pokemon); 

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pokemon.name),
        backgroundColor: typeColor,
      ),
      // 🚀 FloatingActionButton para añadir/quitar del equipo
      floatingActionButton: FloatingActionButton(
        onPressed: () => _toggleTeamMembership(context),
        backgroundColor: isAlreadyInTeam ? Colors.red.shade700 : typeColor,
        child: Icon(
          isAlreadyInTeam ? Icons.delete_forever : Icons.add,
          color: Colors.white,
        ),
      ),
      body: ListView(
        children: <Widget>[
          _buildHeader(context, typeColor),
          _buildStatsSection(context, typeColor),
          _buildEvolutionSection(context, typeColor),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  // =========================================================================
  // WIDGETS MODULARES PRIVADOS (Sección Stats Modificada)
  // =========================================================================

  Widget _buildHeader(BuildContext context, Color typeColor) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Hero( 
          tag: 'pokemon-${widget.pokemon.id}', 
          child: Image.network(
            widget.pokemon.imageUrl,
            height: 200,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: widget.pokemon.types.map((type) => _buildTypeChip(type)).toList(),
        ),
        const SizedBox(height: 10),
        Text('ID: #${widget.pokemon.id.toString().padLeft(3, '0')}', style: const TextStyle(fontSize: 18, color: Colors.grey)),
        const SizedBox(height: 5),
        Text('Peso: ${widget.pokemon.weight / 10} kg', style: const TextStyle(fontSize: 16)),
        Text('Altura: ${widget.pokemon.height / 10} m', style: const TextStyle(fontSize: 16)),
        const Divider(height: 40, thickness: 1),
      ],
    );
  }
  
  Widget _buildTypeChip(String type) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Chip(
        label: Text(
          type.toUpperCase(),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.getTypeColor(type),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      ),
    );
  }

  // 🚀 Sección de estadísticas con DATOS REALES
  Widget _buildStatsSection(BuildContext context, Color typeColor) {
    final List<Stat> stats = widget.pokemon.stats;
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Estadísticas Base', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: typeColor)),
          const SizedBox(height: 15),
          ...stats.map((stat) => _buildStatBar(_formatStatName(stat.name), stat.value, typeColor)).toList(),
          const Divider(height: 40, thickness: 1),
        ],
      ),
    );
  }
  
  // 💡 Helper para formatear nombres de estadísticas
  String _formatStatName(String rawName) {
    switch (rawName) {
      case 'hp':
        return 'HP';
      case 'attack':
        return 'Attack';
      case 'defense':
        return 'Defense';
      case 'special-attack':
        return 'Sp. Atk';
      case 'special-defense':
        return 'Sp. Def';
      case 'speed':
        return 'Speed';
      default:
        return rawName.toUpperCase();
    }
  }

  Widget _buildStatBar(String name, int value, Color color) {
    const int maxValue = 150; 
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(name, style: TextStyle(fontWeight: FontWeight.bold, color: color))),
          const SizedBox(width: 10),
          Expanded(
            child: LinearProgressIndicator(
              value: (value > maxValue ? maxValue : value) / maxValue, 
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
          const SizedBox(width: 10),
          Text(value.toString().padLeft(3, '0'), style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
  
  Widget _buildEvolutionSection(BuildContext context, Color typeColor) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cadena de Evolución', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: typeColor)),
          const SizedBox(height: 15),
          
          FutureBuilder<Map<String, dynamic>>(
            future: _speciesFuture,
            builder: (context, speciesSnapshot) {
              if (speciesSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (speciesSnapshot.hasError || speciesSnapshot.data == null || speciesSnapshot.data!['evolution_chain'] == null) {
                return const Text('No se pudo cargar la especie de Pokémon.', style: TextStyle(color: Colors.red));
              }
              
              final String evolutionChainUrl = speciesSnapshot.data!['evolution_chain']['url'];

              return FutureBuilder<List<EvolutionItem>>( 
                future: _pokemonService.fetchEvolutionChain(evolutionChainUrl),
                builder: (context, evolutionSnapshot) {
                  if (evolutionSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (evolutionSnapshot.hasError || evolutionSnapshot.data == null) {
                    return const Text('No se pudo cargar la cadena de evolución.', style: TextStyle(color: Colors.red));
                  }
                  
                  final List<EvolutionItem> evolutions = evolutionSnapshot.data!;

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal, 
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: evolutions.expand((item) => [
                        Column(
                          children: [
                            Image.network(
                              item.imageUrl,
                              height: 80, 
                              width: 80,
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const SizedBox(height: 80, width: 80, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
                              },
                            ),
                            Text(item.name, style: const TextStyle(fontSize: 14)),
                          ],
                        ),
                        if (evolutions.indexOf(item) < evolutions.length - 1)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.0),
                            child: Icon(Icons.arrow_forward, color: Colors.grey),
                          ),
                      ]).toList(),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}