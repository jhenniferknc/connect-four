import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/game/cpu_impl.dart';
import 'package:lig4/game/game_contract.dart';
import 'package:lig4/game/jogo_lig4_impl.dart';

void main() {
  late JogoLig4Impl jogo;
  final cpu = CpuImpl();

  setUp(() => jogo = JogoLig4Impl());

  void jogarSequencia(List<int> colunas) {
    for (final c in colunas) {
      jogo.jogar(c);
    }
  }

  test('aproveita a vitória imediata', () async {
    jogarSequencia([0, 6, 1, 6, 0, 6, 0]);
    expect(jogo.vez, Peca.azul);
    expect(await cpu.escolherColuna(jogo), 6);
  });

  test('bloqueia a vitória imediata do oponente', () async {
    jogarSequencia([0, 6, 1, 6, 2]);
    expect(jogo.vez, Peca.azul);
    expect(await cpu.escolherColuna(jogo), 3);
  });

  test('prefere vencer a bloquear', () async {
    jogarSequencia([0, 6, 1, 6, 0, 6, 2]);
    expect(jogo.vez, Peca.azul);
    expect(await cpu.escolherColuna(jogo), 6);
  });

  test('nunca escolhe coluna cheia', () async {
    jogarSequencia([3, 3, 3, 3, 3, 3, 0]);
    final coluna = await cpu.escolherColuna(jogo);
    expect(coluna, isNot(3));
    expect(jogo.podeJogar(coluna), isTrue);
  });

  test('lança erro com a partida encerrada', () async {
    jogarSequencia([0, 0, 1, 1, 2, 2, 3]);
    expect(cpu.escolherColuna(jogo), throwsStateError);
  });

  test('vence jogadores aleatórios', () async {
    final cpuRapida = CpuImpl(profundidade: 4);
    final random = Random(42);
    for (var partida = 0; partida < 5; partida++) {
      jogo.reiniciar();
      while (jogo.resultado == Resultado.emAndamento) {
        if (jogo.vez == Peca.vermelha) {
          final validas = [
            for (var c = 0; c < JogoLig4.colunas; c++)
              if (jogo.podeJogar(c)) c,
          ];
          jogo.jogar(validas[random.nextInt(validas.length)]);
        } else {
          jogo.jogar(await cpuRapida.escolherColuna(jogo));
        }
      }
      expect(jogo.resultado, Resultado.vitoriaAzul);
    }
  });

  group('Minimax', () {
    test('rejeita grade com tamanho errado', () {
      expect(() => Minimax([0, 0, 0]), throwsArgumentError);
    });

    test('abre pelo centro no tabuleiro vazio', () {
      final grade = List.filled(JogoLig4.linhas * JogoLig4.colunas, 0);
      expect(Minimax(grade).melhorColuna(6), 3);
    });
  });
}
