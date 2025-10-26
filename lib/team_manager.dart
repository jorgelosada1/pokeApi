// lib/team_manager.dart (Nuevo archivo)

import 'package:flutter/material.dart';
import 'package:pokemon_app/models/pokemon_model.dart';

// Manager simple para el estado del equipo (usa ChangeNotifier para notificar cambios)
class TeamManager extends ChangeNotifier {
  // Lista privada de Pokémon en el equipo
  final List<Pokemon> _team = [];
  static const int maxTeamSize = 6; // Límite de Pokémon

  // Getter para acceder a la lista
  List<Pokemon> get team => _team;

  // Verifica si un Pokémon ya está en el equipo
  bool isPokemonInTeam(Pokemon pokemon) {
    return _team.any((p) => p.id == pokemon.id);
  }

  // Agrega un Pokémon al equipo (si hay espacio)
  void addPokemon(Pokemon pokemon) {
    if (_team.length < maxTeamSize && !isPokemonInTeam(pokemon)) {
      _team.add(pokemon);
      notifyListeners(); // Notifica a los widgets que están escuchando
    }
  }

  // Elimina un Pokémon del equipo
  void removePokemon(Pokemon pokemon) {
    _team.removeWhere((p) => p.id == pokemon.id);
    notifyListeners();
  }
  
  // Implementación del patrón Singleton para fácil acceso global
  static final TeamManager _instance = TeamManager._internal();
  factory TeamManager() => _instance;
  TeamManager._internal();
}