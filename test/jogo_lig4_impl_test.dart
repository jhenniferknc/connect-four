import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/game/game_contract.dart';
import 'package:lig4/game/jogo_lig4_impl.dart';

void main() {
  late JogoLig4Impl jogo;
  const ultimaLinha = JogoLig4.linhas - 1;

  setUp(() => jogo = JogoLig4Impl());

  group('estado inicial', () {
    test('tabuleiro começa vazio', () {
      for (var l = 0; l < JogoLig4.linhas; l++) {
        for (var c = 0; c < JogoLig4.colunas; c++) {
          expect(jogo.celula(l, c), Peca.vazia);
        }
      }
    });

    test('vermelha começa e partida está em andamento', () {
      expect(jogo.vez, Peca.vermelha);
      expect(jogo.resultado, Resultado.emAndamento);
      expect(jogo.celulasVencedoras, isEmpty);
    });
  });

  group('jogar', () {
    test('ficha cai na linha mais baixa livre', () {
      expect(jogo.jogar(2), ultimaLinha);
      expect(jogo.jogar(2), ultimaLinha - 1);
      expect(jogo.jogar(5), ultimaLinha);
      expect(jogo.celula(ultimaLinha, 2), Peca.vermelha);
      expect(jogo.celula(ultimaLinha - 1, 2), Peca.azul);
      expect(jogo.celula(ultimaLinha, 5), Peca.vermelha);
    });

    test('vez alterna entre vermelha e azul', () {
      jogo.jogar(0);
      expect(jogo.vez, Peca.azul);
      jogo.jogar(1);
      expect(jogo.vez, Peca.vermelha);
    });

    test('coluna cheia não aceita jogada', () {
      for (var i = 0; i < JogoLig4.linhas; i++) {
        jogo.jogar(3);
      }
      expect(jogo.podeJogar(3), isFalse);
      expect(() => jogo.jogar(3), throwsStateError);
    });

    test('coluna fora do tabuleiro não aceita jogada', () {
      expect(jogo.podeJogar(-1), isFalse);
      expect(jogo.podeJogar(JogoLig4.colunas), isFalse);
      expect(() => jogo.jogar(-1), throwsStateError);
      expect(() => jogo.jogar(JogoLig4.colunas), throwsStateError);
    });

    test('jogada inválida não altera o estado', () {
      for (var i = 0; i < JogoLig4.linhas; i++) {
        jogo.jogar(3);
      }
      final vezAntes = jogo.vez;
      expect(() => jogo.jogar(3), throwsStateError);
      expect(jogo.vez, vezAntes);
    });
  });

  group('vitória', () {
    void jogarSequencia(List<int> colunas) {
      for (final c in colunas) {
        jogo.jogar(c);
      }
    }

    test('horizontal', () {
      jogarSequencia([0, 0, 1, 1, 2, 2, 3]);
      expect(jogo.resultado, Resultado.vitoriaVermelha);
      expect(
        jogo.celulasVencedoras,
        unorderedEquals([(5, 0), (5, 1), (5, 2), (5, 3)]),
      );
    });

    test('vertical', () {
      jogarSequencia([0, 1, 0, 1, 0, 1, 0]);
      expect(jogo.resultado, Resultado.vitoriaVermelha);
      expect(
        jogo.celulasVencedoras,
        unorderedEquals([(5, 0), (4, 0), (3, 0), (2, 0)]),
      );
    });

    test('diagonal ascendente', () {
      jogarSequencia([0, 1, 1, 2, 3, 2, 2, 3, 3, 6, 3]);
      expect(jogo.resultado, Resultado.vitoriaVermelha);
      expect(
        jogo.celulasVencedoras,
        unorderedEquals([(5, 0), (4, 1), (3, 2), (2, 3)]),
      );
    });

    test('diagonal descendente', () {
      jogarSequencia([6, 5, 5, 4, 3, 4, 4, 3, 3, 0, 3]);
      expect(jogo.resultado, Resultado.vitoriaVermelha);
      expect(
        jogo.celulasVencedoras,
        unorderedEquals([(5, 6), (4, 5), (3, 4), (2, 3)]),
      );
    });

    test('azul também vence', () {
      jogarSequencia([0, 1, 0, 1, 0, 1, 6, 1]);
      expect(jogo.resultado, Resultado.vitoriaAzul);
      expect(
        jogo.celulasVencedoras,
        unorderedEquals([(5, 1), (4, 1), (3, 1), (2, 1)]),
      );
    });

    test('sequência de 5 marca as 5 células', () {
      jogarSequencia([0, 0, 1, 1, 3, 3, 4, 4, 2]);
      expect(jogo.resultado, Resultado.vitoriaVermelha);
      expect(jogo.celulasVencedoras, hasLength(5));
    });

    test('3 em linha ainda não vence', () {
      jogarSequencia([0, 0, 1, 1, 2]);
      expect(jogo.resultado, Resultado.emAndamento);
      expect(jogo.celulasVencedoras, isEmpty);
    });

    test(
      'após a vitória nenhuma jogada é aceita e a vez fica com o vencedor',
      () {
        jogarSequencia([0, 0, 1, 1, 2, 2, 3]);
        expect(jogo.vez, Peca.vermelha);
        for (var c = 0; c < JogoLig4.colunas; c++) {
          expect(jogo.podeJogar(c), isFalse);
        }
        expect(() => jogo.jogar(5), throwsStateError);
      },
    );

    test('reiniciar limpa a vitória', () {
      jogarSequencia([0, 0, 1, 1, 2, 2, 3]);
      jogo.reiniciar();
      expect(jogo.resultado, Resultado.emAndamento);
      expect(jogo.celulasVencedoras, isEmpty);
      expect(jogo.podeJogar(0), isTrue);
    });
  });

  group('empate', () {
    const sequenciaEmpate = [
      4,
      3,
      6,
      0,
      1,
      4,
      5,
      5,
      1,
      1,
      5,
      0,
      1,
      6,
      0,
      1,
      5,
      5,
      1,
      0,
      4,
      6,
      3,
      2,
      6,
      6,
      0,
      4,
      6,
      5,
      2,
      0,
      4,
      2,
      4,
      2,
      2,
      2,
      3,
      3,
      3,
      3,
    ];
    const sequenciaVitoriaNaUltima = [
      5,
      6,
      6,
      2,
      1,
      4,
      4,
      3,
      2,
      0,
      2,
      2,
      6,
      1,
      0,
      0,
      2,
      4,
      3,
      4,
      0,
      5,
      1,
      5,
      2,
      3,
      3,
      4,
      5,
      0,
      1,
      6,
      5,
      3,
      6,
      5,
      6,
      1,
      3,
      1,
      4,
      0,
    ];

    test('tabuleiro cheio sem 4 alinhadas termina empatado', () {
      for (var i = 0; i < sequenciaEmpate.length; i++) {
        expect(jogo.resultado, Resultado.emAndamento);
        jogo.jogar(sequenciaEmpate[i]);
      }
      expect(jogo.resultado, Resultado.empate);
      expect(jogo.celulasVencedoras, isEmpty);
      for (var c = 0; c < JogoLig4.colunas; c++) {
        expect(jogo.podeJogar(c), isFalse);
      }
    });

    test('vitória na última casa vale mais que empate', () {
      for (final c in sequenciaVitoriaNaUltima) {
        jogo.jogar(c);
      }
      expect(jogo.resultado, Resultado.vitoriaAzul);
      expect(jogo.celulasVencedoras, isNotEmpty);
    });

    test('reiniciar limpa o empate', () {
      for (final c in sequenciaEmpate) {
        jogo.jogar(c);
      }
      jogo.reiniciar();
      expect(jogo.resultado, Resultado.emAndamento);
      expect(jogo.podeJogar(0), isTrue);
    });
  });

  test('reiniciar limpa o tabuleiro e devolve a vez à vermelha', () {
    jogo.jogar(0);
    jogo.jogar(1);
    jogo.jogar(2);
    jogo.reiniciar();
    expect(jogo.vez, Peca.vermelha);
    expect(jogo.celula(ultimaLinha, 0), Peca.vazia);
    expect(jogo.celula(ultimaLinha, 2), Peca.vazia);
  });
}
