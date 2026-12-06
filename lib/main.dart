import 'package:material_ui/material_ui.dart';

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
      home: const Scaffold(
        body: Center(child: Text('Lig 4')),
      ),
    );
  }
}
