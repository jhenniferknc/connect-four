import 'package:material_ui/material_ui.dart';

import '../game/game_contract.dart';

abstract final class Cores {
  static const vermelha = Color(0xFFE53935);
  static const azul = Color(0xFF1E88E5);
  static const tabuleiro = Color(0xFF263238);
  static const vazia = Color(0xFFECEFF1);
  static const destaque = Color(0xFFFFD54F);

  static Color daPeca(Peca peca) => switch (peca) {
        Peca.vermelha => vermelha,
        Peca.azul => azul,
        Peca.vazia => vazia,
      };
}
