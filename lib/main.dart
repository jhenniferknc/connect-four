import 'package:material_ui/material_ui.dart';

import 'game/cpu_impl.dart';
import 'game/jogo_lig4_impl.dart';
import 'ui/tela_jogo.dart';

void main() {
  runApp(const Lig4App());
}

class Lig4App extends StatelessWidget {
  const Lig4App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lig 4',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue)),
      home: TelaJogo(jogo: JogoLig4Impl(), cpu: CpuImpl()),
    );
  }
}
