// lib/models/pokemon_list_item.dart

class PokemonListItem {
  final String name;
  final String url; // URL para obtener los detalles completos luego

  const PokemonListItem({
    required this.name,
    required this.url,
  });

  factory PokemonListItem.fromJson(Map<String, dynamic> json) {
    return PokemonListItem(
      name: json['name'] as String,
      url: json['url'] as String,
    );
  }
}