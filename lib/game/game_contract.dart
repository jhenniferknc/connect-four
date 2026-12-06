enum Peca { vazia, vermelha, azul }

enum Resultado { emAndamento, vitoriaVermelha, vitoriaAzul, empate }

abstract class JogoLig4 {
  static const linhas = 6;
  static const colunas = 7;

  Peca celula(int linha, int coluna);
  Peca get vez;
  Resultado get resultado;
  List<(int, int)> get celulasVencedoras;
  bool podeJogar(int coluna);
  int jogar(int coluna);
  void reiniciar();
}

abstract class Cpu {
  Future<int> escolherColuna(JogoLig4 jogo);
}
