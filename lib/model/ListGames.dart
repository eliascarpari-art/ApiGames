import 'dart:convert';

import 'character.dart';

class ListGames {
  final List<Character> games;

  ListGames(this.games);

  ListGames.fromJson(List<dynamic> json)
      : games = json
      .map((item) => Character.fromJson(item))
      .toList();
}