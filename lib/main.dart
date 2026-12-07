import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const HockeyManagerApp());
}

class HockeyManagerApp extends StatefulWidget {
  const HockeyManagerApp({super.key});

  @override
  State<HockeyManagerApp> createState() => _HockeyManagerAppState();
}

class _HockeyManagerAppState extends State<HockeyManagerApp> {
  String? nomUtilisateur;
  bool chargement = true;

  @override
  void initState() {
    super.initState();
    chargerNom();
  }

  // Vérifier si un nom existe déjà
  Future<void> chargerNom() async {
    final preferences = SharedPreferencesAsync();

    final nom = await preferences.getString('nom_utilisateur');

    setState(() {
      nomUtilisateur = nom;
      chargement = false;
    });
  }

  // Sauvegarder le nom
  Future<void> sauvegarderNom(String nom) async {
    final preferences = SharedPreferencesAsync();

    await preferences.setString('nom_utilisateur', nom);

    setState(() {
      nomUtilisateur = nom;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: chargement
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : nomUtilisateur == null
          ? PageBienvenue(onNomEnregistre: sauvegarderNom)
          : PageAccueil(nom: nomUtilisateur!),
    );
  }
}

// Page demandant le nom
class PageBienvenue extends StatefulWidget {
  final Future<void> Function(String) onNomEnregistre;

  const PageBienvenue({super.key, required this.onNomEnregistre});

  @override
  State<PageBienvenue> createState() => _PageBienvenueState();
}

class _PageBienvenueState extends State<PageBienvenue> {
  final TextEditingController controleurNom = TextEditingController();

  @override
  void dispose() {
    controleurNom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Bienvenue dans Hockey Manager !'),

              TextField(
                controller: controleurNom,
                decoration: const InputDecoration(labelText: 'Votre nom'),
              ),

              ElevatedButton(
                onPressed: () async {
                  final nom = controleurNom.text.trim();

                  if (nom.isNotEmpty) {
                    await widget.onNomEnregistre(nom);
                  }
                },
                child: const Text('Continuer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Page d'accueil
class PageAccueil extends StatelessWidget {
  final String nom;

  const PageAccueil({super.key, required this.nom});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hockey Manager')),
      body: Center(child: Text('Bienvenue $nom !')),
    );
  }
}
