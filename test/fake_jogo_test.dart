import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/game/fakes/fake_cpu.dart';
import 'package:lig4/game/fakes/fake_jogo.dart';
import 'package:lig4/game/game_contract.dart';

void main() {
  test('ficha cai na linha mais baixa e a vez alterna', () {
    final jogo = FakeJogo();
    expect(jogo.vez, Peca.vermelha);
    expect(jogo.jogar(3), JogoLig4.linhas - 1);
    expect(jogo.celula(JogoLig4.linhas - 1, 3), Peca.vermelha);
    expect(jogo.vez, Peca.azul);
    expect(jogo.jogar(3), JogoLig4.linhas - 2);
  });

  test('fake cpu escolhe coluna válida', () async {
    final jogo = FakeJogo();
    for (var i = 0; i < JogoLig4.linhas; i++) {
      jogo.jogar(0);
    }
    final coluna = await FakeCpu(atraso: Duration.zero).escolherColuna(jogo);
    expect(coluna, isNot(0));
    expect(jogo.podeJogar(coluna), isTrue);
  });
}
