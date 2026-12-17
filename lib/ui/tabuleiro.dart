import 'package:material_ui/material_ui.dart';

import '../game/game_contract.dart';
import 'cores.dart';

class Tabuleiro extends StatelessWidget {
  final JogoLig4 jogo;
  final bool habilitado;
  final ValueChanged<int> aoTocarColuna;

  const Tabuleiro({
    super.key,
    required this.jogo,
    required this.habilitado,
    required this.aoTocarColuna,
  });

  @override
  Widget build(BuildContext context) {
    final vencedoras = jogo.celulasVencedoras.toSet();
    return Material(
      color: Cores.tabuleiro,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            for (var c = 0; c < JogoLig4.colunas; c++)
              Expanded(
                child: InkWell(
                  key: ValueKey('coluna_$c'),
                  onTap: habilitado && jogo.podeJogar(c)
                      ? () => aoTocarColuna(c)
                      : null,
                  child: Column(
                    children: [
                      for (var l = 0; l < JogoLig4.linhas; l++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Celula(
                              key: ValueKey('celula_${l}_$c'),
                              peca: jogo.celula(l, c),
                              destacada: vencedoras.contains((l, c)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class Celula extends StatelessWidget {
  final Peca peca;
  final bool destacada;

  const Celula({super.key, required this.peca, this.destacada = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Cores.daPeca(peca),
        border: destacada
            ? Border.all(color: Cores.destaque, width: 4)
            : null,
      ),
    );
  }
}
