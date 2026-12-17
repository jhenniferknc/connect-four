import 'package:material_ui/material_ui.dart';

import '../game/game_contract.dart';
import 'cores.dart';
import 'placar.dart';
import 'tabuleiro.dart';

class TelaJogo extends StatefulWidget {
  final JogoLig4 jogo;
  final Cpu cpu;

  const TelaJogo({super.key, required this.jogo, required this.cpu});

  @override
  State<TelaJogo> createState() => _TelaJogoState();
}

class _TelaJogoState extends State<TelaJogo> {
  int _vitoriasHumano = 0;
  int _vitoriasCpu = 0;
  int _empates = 0;
  bool _cpuPensando = false;
  bool _falhaCpu = false;

  int _partida = 0;

  late final JogoLig4 _jogo = widget.jogo;
  late final Cpu _cpu = widget.cpu;

  bool get _emAndamento => _jogo.resultado == Resultado.emAndamento;

  bool get _vezDoHumano =>
      _emAndamento && !_cpuPensando && !_falhaCpu && _jogo.vez == Peca.vermelha;

  void _aoTocarColuna(int coluna) {
    if (!_vezDoHumano || !_jogo.podeJogar(coluna)) return;
    setState(() => _jogo.jogar(coluna));
    if (_emAndamento) {
      _vezDaCpu();
    } else {
      _registrarFim();
    }
  }

  Future<void> _vezDaCpu() async {
    final partida = _partida;
    setState(() {
      _cpuPensando = true;
      _falhaCpu = false;
    });
    try {
      final coluna = await _cpu.escolherColuna(_jogo);
      if (!mounted || partida != _partida) return;
      setState(() {
        _jogo.jogar(coluna);
        _cpuPensando = false;
      });
      if (!_emAndamento) _registrarFim();
    } catch (_) {
      if (!mounted || partida != _partida) return;
      setState(() {
        _cpuPensando = false;
        _falhaCpu = true;
      });
    }
  }

  void _registrarFim() {
    setState(() {
      switch (_jogo.resultado) {
        case Resultado.vitoriaVermelha:
          _vitoriasHumano++;
        case Resultado.vitoriaAzul:
          _vitoriasCpu++;
        case Resultado.empate:
          _empates++;
        case Resultado.emAndamento:
          break;
      }
    });
  }

  void _novaPartida() {
    setState(() {
      _partida++;
      _cpuPensando = false;
      _falhaCpu = false;
      _jogo.reiniciar();
    });
  }

  void _zerarPlacar() {
    setState(() {
      _vitoriasHumano = 0;
      _vitoriasCpu = 0;
      _empates = 0;
    });
  }

  (String, Color) get _status => switch (_jogo.resultado) {
        Resultado.vitoriaVermelha => ('Você venceu!', Cores.vermelha),
        Resultado.vitoriaAzul => ('A CPU venceu!', Cores.azul),
        Resultado.empate => ('Empate!', Colors.grey.shade700),
        Resultado.emAndamento when _falhaCpu => (
            'A CPU não conseguiu jogar.',
            Colors.grey.shade700
          ),
        Resultado.emAndamento when _cpuPensando => (
            'CPU pensando…',
            Cores.azul
          ),
        Resultado.emAndamento => ('Sua vez: escolha uma coluna', Cores.vermelha),
      };

  @override
  Widget build(BuildContext context) {
    final (mensagem, cor) = _status;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lig 4'),
        actions: [
          IconButton(
            tooltip: 'Zerar placar',
            icon: const Icon(Icons.restart_alt),
            onPressed: _zerarPlacar,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Placar(
                    vitoriasHumano: _vitoriasHumano,
                    vitoriasCpu: _vitoriasCpu,
                    empates: _empates,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    mensagem,
                    key: const ValueKey('status'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: cor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: AspectRatio(
                      aspectRatio: JogoLig4.colunas / JogoLig4.linhas,
                      child: Tabuleiro(
                        jogo: _jogo,
                        habilitado: _vezDoHumano,
                        aoTocarColuna: _aoTocarColuna,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      if (_falhaCpu)
                        OutlinedButton(
                          onPressed: _vezDaCpu,
                          child: const Text('Tentar de novo'),
                        ),
                      _emAndamento
                          ? OutlinedButton(
                              onPressed: _novaPartida,
                              child: const Text('Nova partida'),
                            )
                          : FilledButton(
                              onPressed: _novaPartida,
                              child: const Text('Nova partida'),
                            ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
