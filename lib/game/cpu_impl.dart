import 'dart:isolate';

import 'game_contract.dart';

class CpuImpl implements Cpu {
  static const _naWeb = bool.fromEnvironment('dart.library.js_interop');

  final int profundidade;

  CpuImpl({this.profundidade = 6}) : assert(profundidade > 0);

  @override
  Future<int> escolherColuna(JogoLig4 jogo) async {
    if (jogo.resultado != Resultado.emAndamento) {
      throw StateError('Partida encerrada');
    }
    final eu = jogo.vez;
    final grade = [
      for (var l = 0; l < JogoLig4.linhas; l++)
        for (var c = 0; c < JogoLig4.colunas; c++)
          _codigo(jogo.celula(l, c), eu),
    ];
    final prof = profundidade;
    if (_naWeb) {
      // Isolate.run não existe no navegador: calcula na própria thread,
      // depois de uma pausa curta para a tela mostrar "CPU pensando…".
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return Minimax(grade).melhorColuna(prof);
    }
    return Isolate.run(() => Minimax(grade).melhorColuna(prof));
  }

  static int _codigo(Peca peca, Peca eu) {
    if (peca == Peca.vazia) return Minimax.vazio;
    return peca == eu ? Minimax.eu : Minimax.oponente;
  }
}

class Minimax {
  static const vazio = 0;
  static const eu = 1;
  static const oponente = 2;

  static const _linhas = JogoLig4.linhas;
  static const _colunas = JogoLig4.colunas;
  static const _total = _linhas * _colunas;
  static const _vitoria = 1000000;
  static const _infinito = 1 << 30;
  static const _ordem = [3, 2, 4, 1, 5, 0, 6];
  static const _direcoes = [(0, 1), (1, 0), (1, 1), (1, -1)];
  static final List<List<int>> _janelas = _gerarJanelas();

  final List<int> _grade;
  final List<int> _topo = List.filled(_colunas, -1);
  int _jogadas = 0;

  Minimax(List<int> grade) : _grade = List.of(grade) {
    if (_grade.length != _total) {
      throw ArgumentError('Grade deve ter $_total células');
    }
    for (var c = 0; c < _colunas; c++) {
      for (var l = _linhas - 1; l >= 0; l--) {
        if (_grade[l * _colunas + c] == vazio) {
          _topo[c] = l;
          break;
        }
      }
    }
    _jogadas = _grade.where((p) => p != vazio).length;
  }

  int melhorColuna(int profundidade) {
    var melhor = -1;
    var melhorValor = -_infinito;
    var alfa = -_infinito;
    for (final c in _ordem) {
      if (_topo[c] < 0) continue;
      final l = _jogar(c, eu);
      final valor = _venceu(l, c, eu)
          ? _vitoria + profundidade
          : -_negamax(profundidade - 1, -_infinito, -alfa, oponente);
      _desfazer(c);
      if (melhor == -1 || valor > melhorValor) {
        melhorValor = valor;
        melhor = c;
      }
      if (valor > alfa) alfa = valor;
    }
    if (melhor == -1) {
      throw StateError('Nenhuma coluna disponível');
    }
    return melhor;
  }

  int _negamax(int profundidade, int alfa, int beta, int jogador) {
    if (_jogadas == _total) return 0;
    if (profundidade == 0) {
      return jogador == eu ? _avaliar() : -_avaliar();
    }
    final outro = jogador == eu ? oponente : eu;
    var melhor = -_infinito;
    for (final c in _ordem) {
      if (_topo[c] < 0) continue;
      final l = _jogar(c, jogador);
      final valor = _venceu(l, c, jogador)
          ? _vitoria + profundidade
          : -_negamax(profundidade - 1, -beta, -alfa, outro);
      _desfazer(c);
      if (valor > melhor) melhor = valor;
      if (melhor > alfa) alfa = melhor;
      if (alfa >= beta) break;
    }
    return melhor;
  }

  int _jogar(int coluna, int jogador) {
    final linha = _topo[coluna];
    _grade[linha * _colunas + coluna] = jogador;
    _topo[coluna]--;
    _jogadas++;
    return linha;
  }

  void _desfazer(int coluna) {
    _topo[coluna]++;
    _grade[_topo[coluna] * _colunas + coluna] = vazio;
    _jogadas--;
  }

  bool _venceu(int linha, int coluna, int jogador) {
    for (final (dl, dc) in _direcoes) {
      var total = 1;
      for (final sentido in const [1, -1]) {
        var l = linha + dl * sentido;
        var c = coluna + dc * sentido;
        while (l >= 0 &&
            l < _linhas &&
            c >= 0 &&
            c < _colunas &&
            _grade[l * _colunas + c] == jogador) {
          total++;
          l += dl * sentido;
          c += dc * sentido;
        }
      }
      if (total >= 4) return true;
    }
    return false;
  }

  int _avaliar() {
    var pontos = 0;
    const centro = _colunas ~/ 2;
    for (var l = 0; l < _linhas; l++) {
      final p = _grade[l * _colunas + centro];
      if (p == eu) pontos += 3;
      if (p == oponente) pontos -= 3;
    }
    for (final janela in _janelas) {
      var meus = 0;
      var deles = 0;
      for (final i in janela) {
        final p = _grade[i];
        if (p == eu) meus++;
        if (p == oponente) deles++;
      }
      if (meus > 0 && deles > 0) continue;
      if (meus == 3) pontos += 5;
      if (meus == 2) pontos += 2;
      if (deles == 3) pontos -= 5;
      if (deles == 2) pontos -= 2;
    }
    return pontos;
  }

  static List<List<int>> _gerarJanelas() {
    final janelas = <List<int>>[];
    for (var l = 0; l < _linhas; l++) {
      for (var c = 0; c < _colunas; c++) {
        for (final (dl, dc) in _direcoes) {
          final fimL = l + dl * 3;
          final fimC = c + dc * 3;
          if (fimL < 0 || fimL >= _linhas || fimC < 0 || fimC >= _colunas) {
            continue;
          }
          janelas.add([
            for (var k = 0; k < 4; k++) (l + dl * k) * _colunas + (c + dc * k),
          ]);
        }
      }
    }
    return janelas;
  }
}
