import 'game_contract.dart';

class JogoLig4Impl implements JogoLig4 {
  late List<List<Peca>> _tabuleiro;
  Peca _vez = Peca.vermelha;
  Resultado _resultado = Resultado.emAndamento;
  List<(int, int)> _celulasVencedoras = [];

  JogoLig4Impl() {
    reiniciar();
  }

  @override
  Peca celula(int linha, int coluna) => _tabuleiro[linha][coluna];

  @override
  Peca get vez => _vez;

  @override
  Resultado get resultado => _resultado;

  @override
  List<(int, int)> get celulasVencedoras =>
      List.unmodifiable(_celulasVencedoras);

  @override
  bool podeJogar(int coluna) =>
      _resultado == Resultado.emAndamento &&
      coluna >= 0 &&
      coluna < JogoLig4.colunas &&
      _tabuleiro[0][coluna] == Peca.vazia;

  @override
  int jogar(int coluna) {
    if (!podeJogar(coluna)) {
      throw StateError('Jogada inválida na coluna $coluna');
    }
    final linha = _linhaLivre(coluna);
    _tabuleiro[linha][coluna] = _vez;
    final alinhadas = _celulasAlinhadas(linha, coluna);
    if (alinhadas.isNotEmpty) {
      _celulasVencedoras = alinhadas;
      _resultado = _vez == Peca.vermelha
          ? Resultado.vitoriaVermelha
          : Resultado.vitoriaAzul;
    } else if (_tabuleiroCheio()) {
      _resultado = Resultado.empate;
    } else {
      _vez = _vez == Peca.vermelha ? Peca.azul : Peca.vermelha;
    }
    return linha;
  }

  @override
  void reiniciar() {
    _tabuleiro = List.generate(
      JogoLig4.linhas,
      (_) => List.filled(JogoLig4.colunas, Peca.vazia),
    );
    _vez = Peca.vermelha;
    _resultado = Resultado.emAndamento;
    _celulasVencedoras = [];
  }

  int _linhaLivre(int coluna) {
    var linha = JogoLig4.linhas - 1;
    while (_tabuleiro[linha][coluna] != Peca.vazia) {
      linha--;
    }
    return linha;
  }

  bool _tabuleiroCheio() => _tabuleiro[0].every((p) => p != Peca.vazia);

  static const _direcoes = [(0, 1), (1, 0), (1, 1), (1, -1)];

  List<(int, int)> _celulasAlinhadas(int linha, int coluna) {
    final peca = _tabuleiro[linha][coluna];
    final resultado = <(int, int)>{};
    for (final (dl, dc) in _direcoes) {
      final linhaAtual = [
        ..._percorrer(linha, coluna, -dl, -dc, peca).reversed,
        (linha, coluna),
        ..._percorrer(linha, coluna, dl, dc, peca),
      ];
      if (linhaAtual.length >= 4) {
        resultado.addAll(linhaAtual);
      }
    }
    return resultado.toList();
  }

  List<(int, int)> _percorrer(
    int linha,
    int coluna,
    int dl,
    int dc,
    Peca peca,
  ) {
    final celulas = <(int, int)>[];
    var l = linha + dl;
    var c = coluna + dc;
    while (l >= 0 &&
        l < JogoLig4.linhas &&
        c >= 0 &&
        c < JogoLig4.colunas &&
        _tabuleiro[l][c] == peca) {
      celulas.add((l, c));
      l += dl;
      c += dc;
    }
    return celulas;
  }
}
