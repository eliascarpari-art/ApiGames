
import 'package:flutter/material.dart';
import '../model/character.dart';
import '../components/game_card.dart';

class FavoritesPage extends StatelessWidget {
  final List<Character> favorites;
  final bool Function(Character) isFavorite;
  final void Function(Character) onFavorite;
  final void Function(Character) onTap;

  const FavoritesPage({
    super.key,
    required this.favorites,
    required this.isFavorite,
    required this.onFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
        title: const Text('Meus Favoritos'),
        centerTitle: true,

      ),
      body: favorites.isEmpty
          ? const Center(
        child: Text('Você ainda não tem jogos favoritos.'),
      )
          : Padding(
        padding: const EdgeInsets.all(16),
        child: GameGrid(
          games: favorites,
          isFavorite: isFavorite,
          onFavorite: onFavorite,
          onTap: onTap,
          emptyMessage: 'Nenhum favorito encontrado',
        ),
      ),
    );
  }
}
