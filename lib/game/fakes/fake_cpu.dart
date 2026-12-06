import 'dart:math';

import '../game_contract.dart';

class FakeCpu implements Cpu {
  final Duration atraso;
  final Random _random;

  FakeCpu({this.atraso = const Duration(milliseconds: 500), Random? random})
      : _random = random ?? Random();

  @override
  Future<int> escolherColuna(JogoLig4 jogo) async {
    await Future.delayed(atraso);
    final validas = [
      for (var c = 0; c < JogoLig4.colunas; c++)
        if (jogo.podeJogar(c)) c,
    ];
    if (validas.isEmpty) {
      throw StateError('Nenhuma coluna disponível');
    }
    return validas[_random.nextInt(validas.length)];
  }
}
