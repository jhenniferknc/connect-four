# Connect Four

Essa é uma implementação do Lig 4 (Connect Four) para Android e iOS, feito em Flutter. 

## Regras

- O tabuleiro tem 7 colunas e 6 linhas, com 42 casas no total.
- O humano joga com as fichas **vermelhas** e sempre começa. A CPU joga com as **azuis**.
- Na sua vez, o jogador escolhe uma coluna e a ficha cai na linha livre mais baixa.
- Vence quem alinhar primeiro 4 fichas da sua cor na horizontal, na vertical ou na diagonal.
- Se as 42 casas forem preenchidas sem que ninguém alinhe 4 fichas, a partida termina empatada.
- O app mostra o vencedor ao fim de cada partida e mantém um placar com as vitórias de cada jogador.

## Requisitos

- Flutter 3.50 ou superior (Dart 3.14 ou superior)
- Android SDK, para rodar no Android
- Xcode em um Mac, para rodar no iOS

## Como rodar

```
flutter pub get
flutter run
```

## Testes

```
flutter test
```

## Gerar o APK

```
flutter build apk --release
```

O arquivo fica em `build/app/outputs/flutter-apk/app-release.apk`.

## Estrutura

| Caminho | Conteúdo |
|---|---|
| `lib/game/game_contract.dart` | Contrato entre a lógica e a interface: `Peca`, `Resultado`, `JogoLig4` e `Cpu` |
| `lib/game/jogo_lig4_impl.dart` | Regras do jogo: gravidade, alternância de turnos, vitória e empate |
| `lib/game/cpu_impl.dart` | CPU com Minimax e poda alfa-beta, executada em um isolate separado |
| `lib/game/fakes/` | Implementações falsas do contrato, usadas no desenvolvimento da interface |
| `lib/main.dart` | Ponto de entrada do app |
| `test/` | Testes unitários e de widget |

## CPU

A CPU usa o algoritmo Minimax com poda alfa-beta e olha 6 jogadas à frente. Para avaliar uma posição, ela pontua cada sequência possível de 4 casas e dá preferência à coluna central. Ela sempre aproveita uma vitória imediata e bloqueia a vitória imediata do oponente. A dificuldade muda com o parâmetro `profundidade` de `CpuImpl`.

## Equipe

| Integrante | Responsabilidade |
|---|---|
| [Jhennifer Kelly](https://github.com/jhenniferknc) | Lógica do jogo, CPU e testes |
| [Joyce Gregório](https://github.com/joycegregorio) | Interface, fluxo da partida e placar |
