import 'package:material_ui/material_ui.dart';

import 'cores.dart';

class Placar extends StatelessWidget {
  final int vitoriasHumano;
  final int vitoriasCpu;
  final int empates;

  const Placar({
    super.key,
    required this.vitoriasHumano,
    required this.vitoriasCpu,
    required this.empates,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Item(
          rotulo: 'Você',
          valor: vitoriasHumano,
          cor: Cores.vermelha,
          chave: const ValueKey('placar_humano'),
        ),
        _Item(
          rotulo: 'Empates',
          valor: empates,
          cor: Colors.grey.shade600,
          chave: const ValueKey('placar_empates'),
        ),
        _Item(
          rotulo: 'CPU',
          valor: vitoriasCpu,
          cor: Cores.azul,
          chave: const ValueKey('placar_cpu'),
        ),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  final String rotulo;
  final int valor;
  final Color cor;
  final Key chave;

  const _Item({
    required this.rotulo,
    required this.valor,
    required this.cor,
    required this.chave,
  });

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Text(rotulo, style: texto.labelLarge?.copyWith(color: cor)),
          Text(
            '$valor',
            key: chave,
            style: texto.headlineMedium?.copyWith(
              color: cor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
