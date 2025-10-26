// lib/models/pokemon_model.dart (Modificado)

// Nueva Clase para manejar cada estadística (HP, Attack, etc.)
class Stat {
  final String name;
  final int value;

  const Stat({required this.name, required this.value});

  // Constructor para mapear el JSON de la API
  factory Stat.fromJson(Map<String, dynamic> json) {
    // Tomamos el nombre y el valor base
    return Stat(
      name: json['stat']['name'] as String,
      value: json['base_stat'] as int,
    );
  }
}

class Pokemon {
  final int id;
  final String name;
  final String imageUrl;
  final List<String> types; 
  final int weight;
  final int height;
  // 💡 NUEVO: Lista de Estadísticas
  final List<Stat> stats; // Aquí guardaremos los datos reales

  const Pokemon({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.types,
    required this.weight,
    required this.height,
    required this.stats, // Requerido en el constructor
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    // ... (Sprite, ID, Name, Types, Weight, Height se mantienen igual) ...

    // 💡 NUEVO: Mapeo de Estadísticas
    final List<dynamic> statJson = json['stats'];
    final List<Stat> stats = statJson.map((s) => Stat.fromJson(s)).toList();

    // ... (El resto del factory se mantiene igual) ...
    
    // ⚠️ Asegúrate de incluir 'stats' en el retorno
    final String highQualitySprite = json['sprites']['other']['official-artwork']['front_default'] ?? 
                                     json['sprites']['front_default'];

    return Pokemon(
      id: json['id'] as int,
      name: (json['name'] as String).replaceFirst(
          (json['name'] as String)[0], (json['name'] as String)[0].toUpperCase()),
      imageUrl: highQualitySprite,
      types: (json['types'] as List)
          .map((typeJson) => typeJson['type']['name'] as String)
          .toList(),
      weight: json['weight'] as int,
      height: json['height'] as int,
      stats: stats, // 🚀 AÑADIDO
    );
  }
}