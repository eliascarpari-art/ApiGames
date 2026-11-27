import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/game_card.dart';
import '../model/character.dart';
import '../service/gameService.dart';

class GameDetailPage extends StatefulWidget {
  const GameDetailPage({
    super.key,
    required this.game,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final Character game;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  State<GameDetailPage> createState() => _GameDetailPageState();
}

class _GameDetailPageState extends State<GameDetailPage> {
  final GameService service = GameService();

  late bool isFavorite;
  late Future<Map<String, dynamic>> detailsFuture;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.isFavorite;
    detailsFuture = service.getGameDetails(widget.game.id);
  }

  void toggleFavorite() {
    widget.onToggleFavorite();
    setState(() {
      isFavorite = !isFavorite;
    });
  }

  void reload() {
    setState(() {
      detailsFuture = service.getGameDetails(widget.game.id);
    });
  }

  // Abre o link do jogo no navegador
  Future<void> abrirLink() async {
    final Uri url = Uri.parse(widget.game.gameUrl);

    final bool abriu = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!abriu && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
        title: Text(game.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FavoriteButton(
              isFavorite: isFavorite,
              onTap: toggleFavorite,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GameImage(
              url: game.thumbnail,
              width: double.infinity,
              height: 200,
            ),
            const SizedBox(height: 16),
            Text(
              game.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${game.genre}  •  ${game.platform}',
              style: const TextStyle(color: Colors.blueAccent, fontSize: 15),
            ),
            const SizedBox(height: 16),
            Text(
              game.shortDescription,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 20),

            // Botão para abrir o link do jogo
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: abrirLink,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Jogar agora'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Informações',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            infoLine('Publisher', game.publisher),
            infoLine('Desenvolvedor', game.developer),
            infoLine('Lançamento', game.releaseDate),
            const SizedBox(height: 24),

            // Informações que vêm do endpoint /game?id=...
            FutureBuilder<Map<String, dynamic>>(
              future: detailsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return Column(
                    children: [
                      const Text(
                        'Não foi possível carregar mais detalhes.',
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: reload,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  );
                }

                final data = snapshot.data!;
                final String status = data['status'] ?? '';
                final String description = data['description'] ?? '';
                final List screenshots = data['screenshots'] ?? [];
                final requirements = data['minimum_system_requirements'];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (status.isNotEmpty) infoLine('Status', status),

                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Sobre o jogo',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                    ],

                    if (screenshots.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const Text(
                        'Screenshots',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 150,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: screenshots.length,
                          itemBuilder: (context, index) {
                            final String url =
                                screenshots[index]['image'] ?? '';

                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: GameImage(
                                url: url,
                                width: 250,
                                height: 150,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            );
                          },
                        ),
                      ),
                    ],

                    if (requirements != null) ...[
                      const SizedBox(height: 24),
                      const Text(
                        'Requisitos mínimos',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      infoLine('Sistema', requirements['os']),
                      infoLine('Processador', requirements['processor']),
                      infoLine('Memória', requirements['memory']),
                      infoLine('Placa de vídeo', requirements['graphics']),
                      infoLine('Armazenamento', requirements['storage']),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Uma linha "Título: valor"
  Widget infoLine(String label, dynamic value) {
    final String text =
    (value == null || value.toString().isEmpty) ? '-' : value.toString();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(text, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}