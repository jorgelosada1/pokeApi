// lib/screens/team/team_screen.dart

import 'package:flutter/material.dart';
import 'package:pokemon_app/team_manager.dart';
import 'package:pokemon_app/utils/app_theme.dart';
// 🚀 CORRECCIÓN CLAVE: Necesitamos importar el modelo completo para acceder a la clase Stat
import 'package:pokemon_app/models/pokemon_model.dart'; 
import 'package:pokemon_app/services/pokemon_service.dart'; // Necesario para EvolutionItem

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  // Escucha los cambios en el TeamManager
  void _updateTeam() {
    // Si el widget sigue montado, actualizamos la UI
    if (mounted) { 
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    // Suscribirse a los cambios del manager cuando se inicializa la pantalla
    TeamManager().addListener(_updateTeam);
  }

  @override
  void dispose() {
    // Desuscribirse al salir para evitar memory leaks
    TeamManager().removeListener(_updateTeam);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final team = TeamManager().team;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Equipo Pokémon'),
        backgroundColor: AppTheme.primaryDark,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Indicador de Progreso del Equipo
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Miembros: ${team.length} / ${TeamManager.maxTeamSize}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                // Botón para limpiar todo el equipo (UX)
                if (team.isNotEmpty)
                  TextButton.icon(
                    icon: const Icon(Icons.clear_all, color: Colors.red),
                    label: const Text('Limpiar Equipo', style: TextStyle(color: Colors.red)),
                    onPressed: () {
                      // Eliminar todos los miembros y forzar la actualización
                      team.clear(); 
                      TeamManager().notifyListeners(); 
                    },
                  )
              ],
            ),
          ),
          
          Expanded(
            child: team.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.catching_pokemon, size: 50, color: Colors.grey),
                        SizedBox(height: 10),
                        Text('¡Tu equipo está vacío! Atrapa algunos Pokémon.'),
                      ],
                    ),
                  )
                : ListView.builder( 
                    itemCount: team.length,
                    itemBuilder: (context, index) {
                      final pokemon = team[index];
                      return _buildTeamCard(pokemon); // Usamos el widget de tarjeta elegante
                    },
                  ),
          ),
        ],
      ),
    );
  }
  
  // 💡 Widget auxiliar para mostrar una barra de stat clave (usada en la tarjeta)
  Widget _buildStatIndicator(String name, int value, Color color) {
    const int maxValue = 150;
    return Row(
      children: [
        SizedBox(width: 60, child: Text('$name: $value', style: const TextStyle(fontSize: 14))),
        const SizedBox(width: 10),
        Expanded(
          child: LinearProgressIndicator(
            value: (value > maxValue ? maxValue : value) / maxValue,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 5,
          ),
        ),
      ],
    );
  }

  // 💡 Nuevo Widget: Tarjeta de Perfil Elegante
  Widget _buildTeamCard(Pokemon pokemon) {
    final Color typeColor = AppTheme.getTypeColor(pokemon.types.first);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: typeColor.withOpacity(0.1),
          ),
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Imagen
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Image.network(
                  pokemon.imageUrl,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 15),
              
              // Detalles y Estadísticas Clave
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pokemon.name,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: typeColor),
                    ),
                    Text('#${pokemon.id.toString().padLeft(3, '0')} | ${pokemon.types.join(', ')}', 
                         style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 8),
                    // Muestra la estadística clave (HP)
                    _buildStatIndicator('HP', pokemon.stats.firstWhere((s) => s.name == 'hp', orElse: () => const Stat(name: 'hp', value: 0)).value, typeColor),
                  ],
                ),
              ),
              
              // Botón de Eliminación Rápida
              IconButton(
                icon: const Icon(Icons.delete_forever, size: 30),
                color: Colors.red.shade600,
                onPressed: () {
                  TeamManager().removePokemon(pokemon);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}