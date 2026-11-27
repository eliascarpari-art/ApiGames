import 'package:get/get.dart';

import '../model/character.dart';
import '../service/gameService.dart'; // ajuste para o nome real do seu arquivo

class CharacterController extends GetxController {
  final GameService service = GameService();

  final games = <Character>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadGames();
  }

  Future<void> loadGames() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final List<dynamic> data = await service.getGames();

      games.assignAll(
        data.map((json) => Character.fromJson(json)).toList(),
      );
    } catch (e) {
      errorMessage.value = 'Erro ao carregar jogos';
      print('Erro ao carregar jogos: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshGames() => loadGames();
}