// Certaines parties du code sont inspirées par ChatGPT et modifiées par moi.
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/joueur.dart';
import 'database/database_helper.dart';
import 'pages/page_ajouter_joueur.dart';
import 'pages/page_details_joueur.dart';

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
  String? nomEquipe;
  bool chargement = true;

  @override
  void initState() {
    super.initState();
    chargerProfil();
  }

  // Charger le nom et l'équipe s'ils existent
  Future<void> chargerProfil() async {
    final preferences = SharedPreferencesAsync();

    final nom = await preferences.getString('nom_utilisateur');
    final equipe = await preferences.getString('nom_equipe');

    setState(() {
      nomUtilisateur = nom;
      nomEquipe = equipe;
      chargement = false;
    });
  }

  // Sauvegarder le nom et l'équipe ensemble
  Future<void> sauvegarderProfil(String nom, String equipe) async {
    final preferences = SharedPreferencesAsync();

    await preferences.setString('nom_utilisateur', nom);
    await preferences.setString('nom_equipe', equipe);

    setState(() {
      nomUtilisateur = nom;
      nomEquipe = equipe;
    });
  }

  @override
  Widget build(BuildContext context) {
    final profilComplet = nomUtilisateur != null && nomEquipe != null;

    return MaterialApp(
      home: chargement
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : !profilComplet
          ? PageBienvenue(onProfilEnregistre: sauvegarderProfil)
          : PageAccueil(
              nom: nomUtilisateur!,
              equipe: nomEquipe!,
              onProfilModifie: sauvegarderProfil,
            ),
    );
  }
}

// Page demandant le nom et l'équipe
class PageBienvenue extends StatefulWidget {
  final Future<void> Function(String nom, String equipe) onProfilEnregistre;

  const PageBienvenue({super.key, required this.onProfilEnregistre});

  @override
  State<PageBienvenue> createState() => _PageBienvenueState();
}

class _PageBienvenueState extends State<PageBienvenue> {
  final TextEditingController controleurNom = TextEditingController();
  final TextEditingController controleurEquipe = TextEditingController();

  @override
  void dispose() {
    controleurNom.dispose();
    controleurEquipe.dispose();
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
              TextField(
                controller: controleurEquipe,
                decoration: const InputDecoration(
                  labelText: 'Le nom de votre équipe',
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final nom = controleurNom.text.trim();
                  final equipe = controleurEquipe.text.trim();

                  if (nom.isNotEmpty && equipe.isNotEmpty) {
                    await widget.onProfilEnregistre(nom, equipe);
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

class DialogueParametres extends StatefulWidget {
  final String nomActuel;
  final String equipeActuelle;

  const DialogueParametres({
    super.key,
    required this.nomActuel,
    required this.equipeActuelle,
  });

  @override
  State<DialogueParametres> createState() => _DialogueParametresState();
}

class _DialogueParametresState extends State<DialogueParametres> {
  late final TextEditingController controleurNom;
  late final TextEditingController controleurEquipe;

  @override
  void initState() {
    super.initState();
    controleurNom = TextEditingController(text: widget.nomActuel);
    controleurEquipe = TextEditingController(text: widget.equipeActuelle);
  }

  @override
  void dispose() {
    controleurNom.dispose();
    controleurEquipe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Paramètres'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controleurNom,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Votre nom'),
          ),
          TextField(
            controller: controleurEquipe,
            decoration: const InputDecoration(
              labelText: 'Le nom de votre équipe',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () {
            final nom = controleurNom.text.trim();
            final equipe = controleurEquipe.text.trim();

            if (nom.isNotEmpty && equipe.isNotEmpty) {
              Navigator.pop(context, (nom: nom, equipe: equipe));
            }
          },
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}

// Page d'accueil
class PageAccueil extends StatefulWidget {
  final String nom;
  final String equipe;
  final Future<void> Function(String nom, String equipe) onProfilModifie;

  const PageAccueil({
    super.key,
    required this.nom,
    required this.equipe,
    required this.onProfilModifie,
  });

  @override
  State<PageAccueil> createState() => _PageAccueilState();
}

class _PageAccueilState extends State<PageAccueil> {
  late Future<List<Joueur>> joueursFuture;

  @override
  void initState() {
    super.initState();
    joueursFuture = DatabaseHelper.instance.obtenirJoueurs();
  }

  void _rafraichirJoueurs() {
    setState(() {
      joueursFuture = DatabaseHelper.instance.obtenirJoueurs();
    });
  }

  Future<void> _ouvrirParametres() async {
    final resultat = await showDialog<({String nom, String equipe})>(
      context: context,
      builder: (context) => DialogueParametres(
        nomActuel: widget.nom,
        equipeActuelle: widget.equipe,
      ),
    );

    if (resultat != null &&
        (resultat.nom != widget.nom || resultat.equipe != widget.equipe)) {
      await widget.onProfilModifie(resultat.nom, resultat.equipe);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gestion de ${widget.equipe}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Paramètres',
            onPressed: _ouvrirParametres,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bonjour ${widget.nom} !'),
            const Text(
              'Liste des joueurs',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: FutureBuilder<List<Joueur>>(
                future: joueursFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final joueurs = snapshot.data ?? [];

                  if (joueurs.isEmpty) {
                    return const Center(
                      child: Text('Aucun joueur pour le moment.'),
                    );
                  }

                  return ListView.builder(
                    itemCount: joueurs.length,
                    itemBuilder: (context, index) {
                      final joueur = joueurs[index];

                      return ListTile(
                        leading: CircleAvatar(child: Text('${joueur.numero}')),
                        title: Text('${joueur.prenom} ${joueur.nom}'),
                        subtitle: Text(
                          '${joueur.position} • ${joueur.age} ans',
                        ),
                        onTap: () async {
                          final resultat = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PageDetailsJoueur(joueur: joueur),
                            ),
                          );

                          // Actualiser la liste si un joueur a été supprimé
                          if (resultat == true) {
                            setState(() {
                              joueursFuture = DatabaseHelper.instance
                                  .obtenirJoueurs();
                            });
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PageAjouterJoueur()),
          );

          if (!mounted) return;
          _rafraichirJoueurs();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
