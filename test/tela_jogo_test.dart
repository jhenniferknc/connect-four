import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/game/fakes/fake_jogo.dart';
import 'package:lig4/game/game_contract.dart';
import 'package:lig4/game/jogo_lig4_impl.dart';
import 'package:lig4/ui/tabuleiro.dart';
import 'package:lig4/ui/tela_jogo.dart';
import 'package:material_ui/material_ui.dart';

class CpuRoteiro implements Cpu {
  final List<int> colunas;
  int chamadas = 0;

  CpuRoteiro(this.colunas);

  @override
  Future<int> escolherColuna(JogoLig4 jogo) async => colunas[chamadas++];
}

class CpuControlada implements Cpu {
  Completer<int>? pendente;

  @override
  Future<int> escolherColuna(JogoLig4 jogo) {
    pendente = Completer<int>();
    return pendente!.future;
  }
}

Future<void> montar(WidgetTester tester, JogoLig4 jogo, Cpu cpu) async {
  await tester.pumpWidget(
    MaterialApp(home: TelaJogo(jogo: jogo, cpu: cpu)),
  );
}

Future<void> tocarColuna(WidgetTester tester, int coluna) async {
  await tester.tap(find.byKey(ValueKey('coluna_$coluna')));
  await tester.pumpAndSettle();
}

Peca pecaNaTela(WidgetTester tester, int linha, int coluna) =>
    tester.widget<Celula>(find.byKey(ValueKey('celula_${linha}_$coluna'))).peca;

String textoDe(WidgetTester tester, String chave) =>
    tester.widget<Text>(find.byKey(ValueKey(chave))).data!;

void main() {
  testWidgets('começa com tabuleiro vazio, placar zerado e vez do humano',
      (tester) async {
    await montar(tester, JogoLig4Impl(), CpuRoteiro([]));

    expect(find.byType(Celula), findsNWidgets(42));
    for (var l = 0; l < JogoLig4.linhas; l++) {
      for (var c = 0; c < JogoLig4.colunas; c++) {
        expect(pecaNaTela(tester, l, c), Peca.vazia);
      }
    }
    expect(textoDe(tester, 'placar_humano'), '0');
    expect(textoDe(tester, 'placar_cpu'), '0');
    expect(textoDe(tester, 'placar_empates'), '0');
    expect(textoDe(tester, 'status'), 'Sua vez: escolha uma coluna');
  });

  testWidgets('ficha vermelha cai na linha mais baixa e a CPU responde',
      (tester) async {
    final cpu = CpuRoteiro([3]);
    await montar(tester, JogoLig4Impl(), cpu);

    await tocarColuna(tester, 3);

    expect(pecaNaTela(tester, 5, 3), Peca.vermelha);
    expect(pecaNaTela(tester, 4, 3), Peca.azul);
    expect(cpu.chamadas, 1);
    expect(textoDe(tester, 'status'), 'Sua vez: escolha uma coluna');
  });

  testWidgets('bloqueia o humano enquanto a CPU pensa', (tester) async {
    final cpu = CpuControlada();
    await montar(tester, JogoLig4Impl(), cpu);

    await tocarColuna(tester, 0);
    expect(textoDe(tester, 'status'), 'CPU pensando…');

    await tocarColuna(tester, 1);
    expect(pecaNaTela(tester, 5, 1), Peca.vazia);

    cpu.pendente!.complete(6);
    await tester.pumpAndSettle();
    expect(pecaNaTela(tester, 5, 6), Peca.azul);
    expect(textoDe(tester, 'status'), 'Sua vez: escolha uma coluna');
  });

  testWidgets('humano vence, placar soma e a CPU não joga mais',
      (tester) async {
    final cpu = CpuRoteiro([1, 1, 1]);
    final jogo = JogoLig4Impl();
    await montar(tester, jogo, cpu);

    for (var i = 0; i < 4; i++) {
      await tocarColuna(tester, 0);
    }

    expect(textoDe(tester, 'status'), 'Você venceu!');
    expect(textoDe(tester, 'placar_humano'), '1');
    expect(textoDe(tester, 'placar_cpu'), '0');
    expect(cpu.chamadas, 3);
    for (final (l, c) in jogo.celulasVencedoras) {
      expect(tester.widget<Celula>(find.byKey(ValueKey('celula_${l}_$c'))).destacada,
          isTrue);
    }

    await tocarColuna(tester, 2);
    expect(pecaNaTela(tester, 5, 2), Peca.vazia);
  });

  testWidgets('CPU vence e o placar da CPU soma', (tester) async {
    await montar(tester, JogoLig4Impl(), CpuRoteiro([1, 1, 1, 1]));

    for (final c in [0, 2, 3, 5]) {
      await tocarColuna(tester, c);
    }

    expect(textoDe(tester, 'status'), 'A CPU venceu!');
    expect(textoDe(tester, 'placar_cpu'), '1');
    expect(textoDe(tester, 'placar_humano'), '0');
  });

  testWidgets('tabuleiro cheio termina em empate', (tester) async {
    final roteiro = [
      for (var c = 0; c < JogoLig4.colunas; c++)
        for (var i = 0; i < 3; i++) c,
    ];
    await montar(tester, FakeJogo(), CpuRoteiro(roteiro));

    for (final c in roteiro) {
      await tocarColuna(tester, c);
    }

    expect(textoDe(tester, 'status'), 'Empate!');
    expect(textoDe(tester, 'placar_empates'), '1');
  });

  testWidgets('nova partida limpa o tabuleiro e mantém o placar',
      (tester) async {
    await montar(tester, JogoLig4Impl(), CpuRoteiro([1, 1, 1, 1, 1, 1]));
    for (var i = 0; i < 4; i++) {
      await tocarColuna(tester, 0);
    }
    expect(textoDe(tester, 'placar_humano'), '1');

    await tester.tap(find.text('Nova partida'));
    await tester.pumpAndSettle();

    expect(pecaNaTela(tester, 5, 0), Peca.vazia);
    expect(pecaNaTela(tester, 5, 1), Peca.vazia);
    expect(textoDe(tester, 'placar_humano'), '1');
    expect(textoDe(tester, 'status'), 'Sua vez: escolha uma coluna');

    await tocarColuna(tester, 4);
    expect(pecaNaTela(tester, 5, 4), Peca.vermelha);
  });

  testWidgets('resposta atrasada da CPU é ignorada após nova partida',
      (tester) async {
    final cpu = CpuControlada();
    await montar(tester, JogoLig4Impl(), cpu);

    await tocarColuna(tester, 0);
    final antiga = cpu.pendente!;
    await tester.tap(find.text('Nova partida'));
    await tester.pumpAndSettle();

    antiga.complete(3);
    await tester.pumpAndSettle();

    expect(pecaNaTela(tester, 5, 3), Peca.vazia);
    expect(textoDe(tester, 'status'), 'Sua vez: escolha uma coluna');
  });

  testWidgets('zerar placar volta tudo a zero', (tester) async {
    await montar(tester, JogoLig4Impl(), CpuRoteiro([1, 1, 1]));
    for (var i = 0; i < 4; i++) {
      await tocarColuna(tester, 0);
    }
    expect(textoDe(tester, 'placar_humano'), '1');

    await tester.tap(find.byTooltip('Zerar placar'));
    await tester.pumpAndSettle();

    expect(textoDe(tester, 'placar_humano'), '0');
  });

  testWidgets('falha da CPU permite tentar de novo', (tester) async {
    final cpu = CpuControlada();
    await montar(tester, JogoLig4Impl(), cpu);

    await tocarColuna(tester, 0);
    cpu.pendente!.completeError(Exception('falhou'));
    await tester.pumpAndSettle();
    expect(textoDe(tester, 'status'), 'A CPU não conseguiu jogar.');

    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    cpu.pendente!.complete(2);
    await tester.pumpAndSettle();

    expect(pecaNaTela(tester, 5, 2), Peca.azul);
    expect(textoDe(tester, 'status'), 'Sua vez: escolha uma coluna');
  });
}
