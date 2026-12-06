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
    final linha = _linhaLivre(coluna);
    _tabuleiro[linha][coluna] = _vez;
    _vez = _vez == Peca.vermelha ? Peca.azul : Peca.vermelha;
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
}
