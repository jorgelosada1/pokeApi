// lib/widgets/pokemon_card_with_details.dart (Corregido)

import 'package:flutter/material.dart';
import 'package:pokemon_app/models/pokemon_list_item.dart';
import 'package:pokemon_app/models/pokemon_model.dart';
import 'package:pokemon_app/services/pokemon_service.dart';
import 'package:pokemon_app/widgets/pokemon_card.dart';

// Este Widget es un wrapper que obtiene los detalles completos (Pokemon)
// solo cuando la tarjeta se está mostrando.
class PokemonCardWithDetails extends StatelessWidget {
  final PokemonListItem listItem;
  // 💡 Este campo no es 'const' de tiempo de compilación, por eso el constructor no puede ser const.
  final PokemonService _pokemonService = PokemonService(); 

  // 🛠️ Constructor Corregido: Quitamos 'const'
  PokemonCardWithDetails({super.key, required this.listItem}); 

  @override
  Widget build(BuildContext context) {
    // Usamos FutureBuilder para cargar los detalles COMPLETOS (Pokemon)
    return FutureBuilder<Pokemon>(
      // Pasamos la URL del objeto ligero para obtener los detalles completos
      future: _pokemonService.fetchPokemonDetails(listItem.url), 
      builder: (context, snapshot) {
        
        // 1. Estado de Error
        if (snapshot.hasError) {
          return const Center(
            child: Icon(Icons.error_outline, color: Colors.red, size: 40),
          );
        }
        
        // 2. Estado de Cargando
        if (snapshot.connectionState == ConnectionState.waiting || !snapshot.hasData) {
          // Muestra un placeholder o indicador de carga
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 8),
                  Text(listItem.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        }
        
        // 3. Estado de Datos Listos
        // Una vez que los detalles están listos, renderizamos el PokemonCard original
        return PokemonCard(pokemon: snapshot.data!);
      },
    );
  }
}