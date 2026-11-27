import 'package:flutter/material.dart';

import '../components/game_card.dart';
import '../model/character.dart';
import '../service/gameService.dart';
import '../components/game_card.dart';
import 'game_detail.dart';

// valor enviado para a API -> texto mostrado na tela
const Map<String, String> sortOptions = {
  'relevance': 'Relevância',
  'popularity': 'Popularidade',
  'release-date': 'Mais recentes',
  'alphabetical': 'Ordem alfabética',
};

const Map<String, String> platformOptions = {
  'all': 'Todas as plataformas',
  'pc': 'PC (Windows)',
  'browser': 'Navegador',
};

// tags aceitas pela API (parâmetro category / tag)
const List<String> tagOptions = [
  'mmorpg',
  'shooter',
  'strategy',
  'moba',
  'racing',
  'sports',
  'social',
  'sandbox',
  'open-world',
  'survival',
  'pvp',
  'pve',
  'zombie',
  'anime',
  'fantasy',
  'sci-fi',
  'fighting',
  'action-rpg',
  'battle-royale',
  'card',
  'horror',
  'mmofps',
  'tower-defense',
  '3d',
  '2d',
];

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int selectedIndex = 0;

  final TextEditingController searchController = TextEditingController();
  final GameService service = GameService();

  List<Character> games = [];
  bool isLoading = true;
  String errorMessage = '';


  String selectedPlatform = 'all';
  String selectedSort = 'relevance';
  final Set<String> selectedTags = {};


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


  Future<void> carregarGames() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final data = await service.getGames(
        platform: selectedPlatform,
        tags: selectedTags.toList(),
        sortBy: selectedSort,
      );
      games = data.map((json) => Character.fromJson(json)).toList();
    } catch (e) {
      errorMessage = 'Erro ao carregar jogos';
      print('Erro ao carregar jogos: $e');
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }



  bool isFavorite(Character game) => favorites.containsKey(game.id);

  void toggleFavorite(Character game) {
    setState(() {
      if (favorites.containsKey(game.id)) {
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




  List<Character> filteredGames() {
    final query = searchController.text.toLowerCase();

    return games
        .where((game) => game.title.toLowerCase().contains(query))
        .toList();
  }

  bool get hasActiveFilters =>
      selectedPlatform != 'all' ||
          selectedSort != 'relevance' ||
          selectedTags.isNotEmpty ||
          searchController.text.isNotEmpty;

  void clearFilters() {
    selectedPlatform = 'all';
    selectedSort = 'relevance';
    selectedTags.clear();
    searchController.clear();
    carregarGames();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.sports_esports, color: Colors.blueAccent),
          ),
        ],
      ),
      body: selectedIndex == 0 ? buildHome() : buildFavorites(),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1A1A1A),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Início',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: favorites.isNotEmpty,
              label: Text('${favorites.length}'),
              child: const Icon(Icons.favorite),
            ),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }

  Widget buildHome() {
    final filtered = filteredGames();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Explore jogos',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Busca por título
          TextField(
            controller: searchController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Pesquisar jogos...',
              hintStyle: const TextStyle(color: Colors.grey),
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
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
          const SizedBox(height: 16),

          // Tags (marque uma ou mais)
          buildTagChips(),
          const SizedBox(height: 12),

          // Plataforma + botão Ordenar
          Row(
            children: [
              Expanded(child: buildPlatformDropdown()),
              const SizedBox(width: 12),
              buildSortButton(),
            ],
          ),
          const SizedBox(height: 16),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.only(top: 60),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 60),
              child: Center(
                child: Column(
                  children: [
                    Text(
                      errorMessage,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: carregarGames,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            )
          else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Jogos disponíveis',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      if (hasActiveFilters)
                        TextButton(
                          onPressed: clearFilters,
                          child: const Text('Limpar'),
                        ),
                      Text(
                        '${filtered.length} jogos',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GameGrid(
                games: filtered,
                isFavorite: isFavorite,
                onTap: openDetails,
                onFavorite: toggleFavorite,
                emptyMessage: 'Nenhum jogo encontrado com esses filtros.',
              ),
            ],
        ],
      ),
    );
  }

  Widget buildTagChips() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tagOptions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tag = tagOptions[index];
          final selected = selectedTags.contains(tag);

          return FilterChip(
            label: Text(tag),
            selected: selected,
            showCheckmark: false,
            selectedColor: Colors.blueAccent,
            backgroundColor: const Color(0xFF252525),
            side: BorderSide.none,
            labelStyle: TextStyle(
              color: selected ? Colors.white : Colors.grey,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
            onSelected: (_) {
              if (selected) {
                selectedTags.remove(tag);
              } else {
                selectedTags.add(tag);
              }
              carregarGames();
            },
          );
        },
      ),
    );
  }

  Widget buildPlatformDropdown() {
    return Container(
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
          icon: const Icon(Icons.devices, color: Colors.grey, size: 20),
          style: const TextStyle(color: Colors.white, fontSize: 14),
          items: platformOptions.entries
              .map(
                (e) => DropdownMenuItem<String>(
              value: e.key,
              child: Text(e.value, overflow: TextOverflow.ellipsis),
            ),
          )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              selectedPlatform = value;
              carregarGames();
            }
          },
        ),
      ),
    );
  }

  // Botão Ordenar: abre um menu e chama a API com o sort-by escolhido
  Widget buildSortButton() {
    return PopupMenuButton<String>(
      color: const Color(0xFF252525),
      onSelected: (value) {
        selectedSort = value;
        carregarGames();
      },
      itemBuilder: (context) {
        return sortOptions.entries
            .map(
              (e) => PopupMenuItem<String>(
            value: e.key,
            child: Text(
              e.value,
              style: TextStyle(
                color: e.key == selectedSort
                    ? Colors.blueAccent
                    : Colors.white,
              ),
            ),
          ),
        )
            .toList();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.blueAccent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sort, color: Colors.white, size: 20),
            SizedBox(width: 6),
            Text(
              'Ordenar',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFavorites() {
    final list = favorites.values.toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Seus favoritos',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${list.length} jogos',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GameGrid(
            games: list,
            isFavorite: isFavorite,
            onTap: openDetails,
            onFavorite: toggleFavorite,
            emptyMessage:
            'Você ainda não favoritou nenhum jogo.\nToque no coração de um card na tela Início.',
          ),
        ],
      ),
    );
  }
}