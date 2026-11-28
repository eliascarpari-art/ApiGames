
import 'package:flutter/material.dart';

import '../components/game_card.dart';
import '../model/character.dart';
import '../service/gameService.dart';
import 'favorite_page.dart';
import 'game_detail.dart';

const List<String> categories = [
  'mmorpg',
  'shooter',
  'strategy',
  'moba',
  'racing',
  'sports',
  'sandbox',
  'open-world',
  'survival',
  'zombie',
  'anime',
  'fantasy',
  'sci-fi',
  'fighting',
  'action-rpg',
  'battle-royale',
  'card',
  'horror',
];

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController searchController = TextEditingController();
  final GameService service = GameService();
  String selectedSort = 'relevance';

  List<Character> games = [];

  bool isLoading = true;
  String errorMessage = '';

  String selectedPlatform = 'all';
  String? selectedCategory;

  final Map<int, Character> favorites = {};

  @override
  void initState() {
    super.initState();
    carregarGames();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }


  Future<void> ordenarJogos(String sort) async {
    setState(() {
      selectedSort = sort;
    });

    carregarGames();
  }


  Future<void> carregarGames() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      List<dynamic> data = await service.getGamesSorted(
        sortBy: selectedSort,
        platform: selectedPlatform == 'all' ? null : selectedPlatform,
        category: selectedCategory,
      );

      List<Character> resultado = [];

      for (var json in data) {
        resultado.add(Character.fromJson(json));
      }

      if (!mounted) return;

      setState(() {
        games = resultado;
        isLoading = false;
      });

    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Erro ao carregar jogos.';
        isLoading = false;
      });

      print('Erro ao carregar jogos: $e');
    }
  }


  void selecionarCategoria(String category) {
    setState(() {
      if (selectedCategory == category) {
        selectedCategory = null;
      } else {
        selectedCategory = category;
      }
    });

    carregarGames();
  }


  Color corCategoria(String category) {
    if (selectedCategory == category) {
      return Colors.blueAccent;
    } else {
      return const Color(0xFF252525);
    }
  }


  Color corTextoCategoria(String category) {
    if (selectedCategory == category) {
      return Colors.white;
    } else {
      return Colors.grey;
    }
  }


  List<Character> filteredGames() {
    String pesquisa = searchController.text.toLowerCase();

    List<Character> resultado = [];

    for (var game in games) {
      if (game.title.toLowerCase().contains(pesquisa)) {
        resultado.add(game);
      }
    }

    return resultado;
  }


  bool isFavorite(Character game) {
    return favorites.containsKey(game.id);
  }


  void toggleFavorite(Character game) {
    setState(() {
      if (isFavorite(game)) {
        favorites.remove(game.id);
      } else {
        favorites[game.id] = game;
      }
    });
  }


  void openDetails(Character game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameDetailPage(
          game: game,
          isFavorite: isFavorite(game),
          onToggleFavorite: () => toggleFavorite(game),
        ),
      ),
    );
  }


  void openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FavoritesPage(
          favorites: favorites.values.toList(),
          isFavorite: isFavorite,
          onFavorite: toggleFavorite,
          onTap: openDetails,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Character> filtered = filteredGames();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),

      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [


            TextField(
              controller: searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Procurar jogos...',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Colors.grey,
                ),
                filled: true,
                fillColor: const Color(0xFF252525),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),

            const SizedBox(height: 20),


            const Text(
              'Categorias',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) =>
                const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  String category = categories[index];
                  bool selected = selectedCategory == category;

                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: Colors.blueAccent,
                    backgroundColor: corCategoria(category),
                    labelStyle: TextStyle(
                      color: corTextoCategoria(category),
                    ),
                    onSelected: (_) {
                      selecionarCategoria(category);
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 20),


            const Text(
              'Plataforma',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF252525),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedPlatform,
                  isExpanded: true,
                  dropdownColor: const Color(0xFF252525),
                  style: const TextStyle(color: Colors.white),
                  items: const [
                    DropdownMenuItem(
                      value: 'all',
                      child: Text('Todas as plataformas'),
                    ),
                    DropdownMenuItem(
                      value: 'pc',
                      child: Text('PC'),
                    ),
                    DropdownMenuItem(
                      value: 'browser',
                      child: Text('Navegador'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedPlatform = value;
                      });

                      carregarGames();
                    }
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),


            DropdownButton<String>(
              value: selectedSort,
              dropdownColor: const Color(0xFF1A1A1A),
              style: const TextStyle(color: Colors.white),
              items: const [
                DropdownMenuItem(
                  value: 'relevance',
                  child: Text('Relevância'),
                ),
                DropdownMenuItem(
                  value: 'alphabetical',
                  child: Text('Ordem alfabética'),
                ),
                DropdownMenuItem(
                  value: 'release-date',
                  child: Text('Data de lançamento'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  ordenarJogos(value);
                }
              },
            ),


            const Text(
              'Jogos disponíveis',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),


            Expanded(
              child: isLoading
                  ? const Center(
                child: CircularProgressIndicator(),
              )
                  : errorMessage.isNotEmpty
                  ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      errorMessage,
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: carregarGames,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              )
                  : GameGrid(
                games: filtered,
                isFavorite: isFavorite,
                onTap: openDetails,
                onFavorite: toggleFavorite,
                emptyMessage: 'Nenhum jogo encontrado.',
              ),
            ),
          ],
        ),
      ),


      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: ElevatedButton.icon(
          onPressed: openFavorites,
          icon: const Icon(Icons.favorite),
          label: const Text('Meus Favoritos'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(14),
          ),
        ),
      ),
    );
  }
}
