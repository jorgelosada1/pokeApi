import 'package:flutter/material.dart';
import 'package:pokemon_app/models/pokemon_list_item.dart';
import 'package:pokemon_app/services/pokemon_service.dart';
import 'package:pokemon_app/widgets/pokemon_card_with_details.dart'; 
// 🚀 NUEVA IMPORTACIÓN: Para el botón de equipo
import 'package:pokemon_app/screens/team/team_screen.dart';
// 💡 Asegúrate de importar EvolutionItem ya que se usa en _filterList
import 'package:pokemon_app/services/pokemon_service.dart'; 

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Lista Maestra (Todos los Pokémon) y Lista Filtrada (La que se muestra)
  List<PokemonListItem> _masterList = [];
  List<PokemonListItem> _filteredList = [];
  
  final TextEditingController _searchController = TextEditingController();
  final PokemonService _pokemonService = PokemonService();
  
  // Controlador para PageView
  late PageController _pageController;
  int _currentPageIndex = 0;

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchMasterList();
    _searchController.addListener(_filterList);
    _pageController = PageController(initialPage: 0); 
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterList);
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _fetchMasterList() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await _pokemonService.fetchPokemonList();
      setState(() {
        _masterList = list;
        _filteredList = list;
        _isLoading = false;
        _resetPageView();
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }
  
  // 🚀 FUNCIÓN CLAVE: Filtrado Asíncrono por Cadena de Evolución
  void _filterList() async {
    final query = _searchController.text.toLowerCase();

    if (query.isEmpty) {
      setState(() {
        _filteredList = _masterList;
        _resetPageView();
      });
      return;
    }

    // 1. Encontramos coincidencias iniciales (para obtener un nombre de referencia)
    final List<PokemonListItem> nameMatches = _masterList
        .where((pokemon) => pokemon.name.toLowerCase().contains(query))
        .toList();
        
    if (nameMatches.isEmpty) {
        setState(() {
            _filteredList = [];
            _resetPageView();
        });
        return;
    }

    // 2. Usamos el primer Pokémon coincidente para encontrar la URL de su cadena
    final String? chainUrl = await _pokemonService.fetchEvolutionChainUrlByName(
      nameMatches.first.name.toLowerCase(),
    );

    if (chainUrl == null) {
      // Fallback: si falla la cadena, mostramos el filtro simple
      setState(() {
        _filteredList = nameMatches;
        _resetPageView();
      });
      return;
    }

    // 3. Obtenemos los nombres de la cadena de evolución completa
    final List<EvolutionItem> evolutionItems = await _pokemonService.fetchEvolutionChain(chainUrl);
    final List<String> evolutionNames = evolutionItems.map((e) => e.name.toLowerCase()).toList();

    // 4. Filtramos la lista maestra para incluir SOLO los Pokémon de esa cadena
    final List<PokemonListItem> chainMatches = _masterList
        .where((pokemon) => evolutionNames.contains(pokemon.name.toLowerCase()))
        .toList();

    setState(() {
      _filteredList = chainMatches;
      _resetPageView();
    });
  }

  // Función auxiliar para restablecer la vista de paginación
  void _resetPageView() {
    _currentPageIndex = 0;
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  // Función para cambiar de página (usada por las flechas)
  void _goToPage(int pageIndex) {
    if (pageIndex >= 0 && pageIndex < _filteredList.length) {
      _pageController.animateToPage(
        pageIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokédex Inteligente'),
        centerTitle: true,
        actions: [
          // 🚀 BOTÓN AÑADIDO: Navegación a TeamScreen
          IconButton(
            icon: const Icon(Icons.group),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const TeamScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchMasterList,
          ),
        ],
      ),
      body: Column(
        children: [
          // Campo de Búsqueda
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar Pokémon o Evolución...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
              ),
            ),
          ),
          
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_error != null) {
      return Center(
        child: Text('Error: $_error', style: const TextStyle(color: Colors.red)),
      );
    }
    
    if (_filteredList.isEmpty) {
      return Center(
        child: Text(
          _searchController.text.isEmpty 
              ? 'No hay Pokémon cargados.' 
              : 'No se encontraron resultados para "${_searchController.text}".',
        ),
      );
    }

    // PageView y Controles de Navegación
    return Column(
      children: [
        // Vista Paginada (Muestra 1 Pokémon a la vez)
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _filteredList.length,
            onPageChanged: (index) {
              setState(() {
                _currentPageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final listItem = _filteredList[index];
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50.0, vertical: 20),
                  child: PokemonCardWithDetails(listItem: listItem),
                ),
              );
            },
          ),
        ),

        // Controles de Navegación (Flechas)
        Padding(
          padding: const EdgeInsets.only(bottom: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Botón Atrás
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, size: 30),
                color: _currentPageIndex > 0 ? Theme.of(context).primaryColor : Colors.grey,
                onPressed: _currentPageIndex > 0 
                    ? () => _goToPage(_currentPageIndex - 1) 
                    : null,
              ),
              
              const SizedBox(width: 20),
              
              // Indicador de Posición
              Text(
                '${_currentPageIndex + 1} / ${_filteredList.length}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              
              const SizedBox(width: 20),
              
              // Botón Adelante
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, size: 30),
                color: _currentPageIndex < _filteredList.length - 1 ? Theme.of(context).primaryColor : Colors.grey,
                onPressed: _currentPageIndex < _filteredList.length - 1
                    ? () => _goToPage(_currentPageIndex + 1)
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}