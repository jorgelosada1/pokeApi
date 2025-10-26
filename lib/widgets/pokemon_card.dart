// lib/widgets/pokemon_card.dart

import 'package:flutter/material.dart';
import 'package:pokemon_app/models/pokemon_model.dart'; 
import 'package:pokemon_app/screens/details/details_screen.dart'; 
import 'package:pokemon_app/utils/app_theme.dart'; 

// Widget reutilizable para mostrar cada Pokémon en la lista
class PokemonCard extends StatelessWidget {
  final Pokemon pokemon;
  
  const PokemonCard({super.key, required this.pokemon});

  @override
  Widget build(BuildContext context) {
    // Aplicar Color Temático a la Tarjeta
    final Color typeColor = AppTheme.getTypeColor(pokemon.types.first);

    return Card(
      // Usamos el color del tipo con poca opacidad para un fondo sutil
      color: typeColor.withOpacity(0.1), 
      elevation: 8, // 🚀 DISEÑO: Aumentamos la elevación
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), // 🚀 DISEÑO: Bordes más redondeados
      child: InkWell( // InkWell proporciona un efecto visual al tocar
        onTap: () {
          // IMPLEMENTACIÓN DE LA NAVEGACIÓN
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailsScreen(pokemon: pokemon), // Navega a la pantalla de detalles
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(12.0), // Aumentamos el padding
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround, // 🚀 DISEÑO: Distribuir mejor el espacio
            children: <Widget>[
              
              // 1. Tipos (NUEVO)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: pokemon.types.map((type) => _buildTypeChip(type)).toList(),
              ),
              const SizedBox(height: 10),

              // 2. Imagen del Pokémon con Hero Widget
              Expanded(
                child: Hero( 
                  tag: 'pokemon-${pokemon.id}', // Tag único para la animación
                  child: Image.network(
                    pokemon.imageUrl,
                    fit: BoxFit.contain,
                    height: 150, // Lo dejamos en un tamaño grande para la vista
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(typeColor), // Indicador de carga temático
                        ),
                      ); 
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.error, size: 50, color: Colors.red);
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: 8), 
              
              // 3. ID (Número de Pokémon)
              Text(
                '#${pokemon.id.toString().padLeft(3, '0')}', // Formato: #001
                style: const TextStyle(
                  fontSize: 16, // Aumentamos tamaño
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              
              // 4. Nombre
              Text(
                pokemon.name,
                style: TextStyle(
                  fontSize: 24, // 🚀 DISEÑO: Nombre más grande y audaz
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryDark, 
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // 💡 Widget auxiliar para los chips de tipo
  Widget _buildTypeChip(String type) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Chip(
        label: Text(
          type.toUpperCase(),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
        ),
        backgroundColor: AppTheme.getTypeColor(type),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      ),
    );
  }
}