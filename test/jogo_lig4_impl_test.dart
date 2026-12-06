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
