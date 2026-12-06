import '../game_contract.dart';

class FakeJogo implements JogoLig4 {
  late List<List<Peca>> _tabuleiro;
  Peca _vez = Peca.vermelha;
  Resultado _resultado = Resultado.emAndamento;
  List<(int, int)> _celulasVencedoras = [];

  FakeJogo() {
    reiniciar();
  }

  @override
  Peca celula(int linha, int coluna) => _tabuleiro[linha][coluna];

  @override
  Peca get vez => _vez;

  @override
  Resultado get resultado => _resultado;

  @override
  List<(int, int)> get celulasVencedoras => List.unmodifiable(_celulasVencedoras);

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
    var linha = JogoLig4.linhas - 1;
    while (_tabuleiro[linha][coluna] != Peca.vazia) {
      linha--;
    }
    _tabuleiro[linha][coluna] = _vez;
    _vez = _vez == Peca.vermelha ? Peca.azul : Peca.vermelha;
    if (_tabuleiro[0].every((p) => p != Peca.vazia)) {
      _resultado = Resultado.empate;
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

  void forcarResultado(Resultado resultado, [List<(int, int)> celulas = const []]) {
    _resultado = resultado;
    _celulasVencedoras = List.of(celulas);
  }
}
