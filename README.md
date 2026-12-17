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

- Flutter 3.50 ou superior (Dart 3.14 ou superior), com a pasta `bin` do Flutter no PATH
- Android Studio, com Android SDK, Android SDK Command-line Tools e um emulador, para rodar no Android
- Android NDK 28.2.13676358 (veja [Problemas comuns](#problemas-comuns))
- Xcode em um Mac, para rodar no iOS
- Google Chrome, para rodar na web (opcional, útil durante o desenvolvimento)

## Preparando o ambiente Android

1. Instale o [Android Studio](https://developer.android.com/studio) no local padrão. Na primeira abertura, escolha a instalação **Standard**. Ela baixa o Android SDK e cria um emulador.
2. No Android Studio, abra **More Actions → SDK Manager → SDK Tools**, marque **Android SDK Command-line Tools (latest)** e clique em **Apply**.
3. Se nenhum emulador tiver sido criado, abra **More Actions → Virtual Device Manager** e crie um (por exemplo, um Pixel com a imagem de sistema mais recente).
4. Confira o ambiente:

   ```
   flutter doctor
   ```

   A linha **Android toolchain** deve aparecer com `[√]`. O aviso sobre o Visual Studio pode ser ignorado, porque ele só é necessário para apps de Windows.

## Como rodar

### No Android (emulador)

```
flutter pub get
flutter emulators                      # lista os emuladores disponíveis
flutter emulators --launch <id>        # liga o emulador, por exemplo Medium_Phone_API_37.0
flutter devices                        # mostra o id do emulador ligado, por exemplo emulator-5554
flutter run -d <id-do-dispositivo>
```

Espere o Android terminar de ligar antes de rodar o `flutter run`. A primeira compilação demora alguns minutos, porque o Gradle baixa as dependências. Com o app aberto, aperte `r` no terminal para atualizar após mudar o código (hot reload) ou `q` para sair.

### Em um celular Android

Ative as **Opções do desenvolvedor** e a **Depuração USB** no celular, conecte o cabo e aceite a autorização. O aparelho aparece em `flutter devices`. Depois, rode `flutter run -d <id>`.

### Na web

```
flutter run -d chrome
```

Se o terminal mostrar `O pipe está sendo fechado` ou `The Dart compiler exited unexpectedly`, use `flutter run -d web-server` e abra no Chrome o endereço exibido.

## Testes

```
flutter test
```

## Gerar o APK

```
flutter build apk --release
```

O arquivo fica em `build/app/outputs/flutter-apk/app-release.apk`.

## Problemas comuns

| Sintoma | Solução |
|---|---|
| `flutter` não é reconhecido no PowerShell | Adicione a pasta `bin` do Flutter (por exemplo `C:\src\flutter\bin`) ao PATH do usuário e reabra o VS Code ou o terminal |
| `flutter run` só lista Chrome e Edge | O emulador está desligado. Ligue-o com `flutter emulators --launch <id>` ou pelo Device Manager do Android Studio |
| `Android sdkmanager did not install NDK 28.2.13676358` | As ferramentas novas do Android não instalam o NDK sozinhas. Instale-o manualmente: no Android Studio, abra **SDK Manager → SDK Tools**, marque **Show Package Details** e selecione **NDK (Side by side) 28.2.13676358**. Pela linha de comando, use `android sdk install ndk/28.2.13676358` (o executável fica em `cmdline-tools\latest\bin`) |
| `flutter doctor --android-licenses` diz que `--licenses` não é mais necessário | Nada a fazer, porque as ferramentas novas não exigem mais aceitar as licenças |
| Logs `Skipped N frames!` no emulador | Normal no modo debug em emulador. Não é erro |

## Estrutura

| Caminho | Conteúdo |
|---|---|
| `lib/game/game_contract.dart` | Contrato entre a lógica e a interface: `Peca`, `Resultado`, `JogoLig4` e `Cpu` |
| `lib/game/jogo_lig4_impl.dart` | Regras do jogo: gravidade, alternância de turnos, vitória e empate |
| `lib/game/cpu_impl.dart` | CPU com Minimax e poda alfa-beta, executada em um isolate separado (na web, na própria thread) |
| `lib/game/fakes/` | Implementações falsas do contrato, usadas no desenvolvimento da interface |
| `lib/ui/tela_jogo.dart` | Tela principal: fluxo da partida, vez da CPU, fim de jogo, placar e nova partida |
| `lib/ui/tabuleiro.dart` | Grade 7×6. Tocar numa coluna joga nela, e as fichas vencedoras ficam destacadas |
| `lib/ui/placar.dart` | Placar de vitórias do humano e da CPU, e de empates |
| `lib/ui/cores.dart` | Cores das fichas e do tabuleiro |
| `lib/main.dart` | Ponto de entrada do app |
| `web/` | Arquivos da plataforma web, usados para testar no navegador |
| `test/` | Testes unitários e de widget |

## CPU

A CPU usa o algoritmo Minimax com poda alfa-beta e olha 6 jogadas à frente. Para avaliar uma posição, ela pontua cada sequência possível de 4 casas e dá preferência à coluna central. Ela sempre aproveita uma vitória imediata e bloqueia a vitória imediata do oponente. A dificuldade muda com o parâmetro `profundidade` de `CpuImpl`.

## Equipe

| Integrante | Responsabilidade |
|---|---|
| [Jhennifer Kelly](https://github.com/jhenniferknc) | Lógica do jogo, CPU e testes |
| [Joyce Gregório](https://github.com/joycegregorio) | Interface, fluxo da partida e placar |
