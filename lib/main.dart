import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MonApplication());
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Accueil')),
        body: const Center(
          child: Text('Bienvenue dans mon application de hockey !'),
        ),
      ),
    );
  }
}
