// Certaines parties du code ont été inspiré ou copié de l'ia.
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

// Dialogue des paramètres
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

  // Contrôleur de la barre de recherche
  final TextEditingController controleurRecherche = TextEditingController();

  // Position sélectionnée dans le filtre
  String positionSelectionnee = 'Toutes';

  @override
  void initState() {
    super.initState();
    joueursFuture = DatabaseHelper.instance.obtenirJoueurs();
  }

  @override
  void dispose() {
    controleurRecherche.dispose();
    super.dispose();
  }

  // Actualiser la liste des joueurs
  void _rafraichirJoueurs() {
    setState(() {
      joueursFuture = DatabaseHelper.instance.obtenirJoueurs();
    });
  }

  // Réinitialiser la recherche et le filtre
  void _reinitialiserFiltres() {
    setState(() {
      controleurRecherche.clear();
      positionSelectionnee = 'Toutes';
    });
  }

  // Filtrer les joueurs selon le nom et la position
  List<Joueur> filtrerJoueurs(List<Joueur> joueurs) {
    final recherche = controleurRecherche.text.toLowerCase().trim();

    return joueurs.where((joueur) {
      final nomComplet = '${joueur.prenom} ${joueur.nom}'.toLowerCase();

      final correspondRecherche = nomComplet.contains(recherche);

      final correspondPosition =
          positionSelectionnee == 'Toutes' ||
          joueur.position == positionSelectionnee;

      return correspondRecherche && correspondPosition;
    }).toList();
  }

  // Calculer les statistiques générales de l'équipe
  Map<String, int> calculerStatistiquesEquipe(List<Joueur> joueurs) {
    int totalButs = 0;
    int totalPasses = 0;
    int totalMatchs = 0;

    for (final joueur in joueurs) {
      if (joueur.position != 'Gardien') {
        totalButs += joueur.buts;
        totalPasses += joueur.passes;
      }

      if (joueur.matchsJoues > totalMatchs) {
        totalMatchs = joueur.matchsJoues;
      }
    }

    return {
      'joueurs': joueurs.length,
      'matchs': totalMatchs,
      'buts': totalButs,
      'passes': totalPasses,
      'points': totalButs + totalPasses,
    };
  }

  // Afficher une statistique individuelle
  Widget afficherStatistique(String titre, int valeur) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$valeur',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 4),

        Text(titre, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  // Rectangle des statistiques générales
  Widget afficherStatistiquesEquipe(List<Joueur> joueurs) {
    final statistiques = calculerStatistiquesEquipe(joueurs);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistiques de l\'équipe',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: afficherStatistique(
                    'Joueurs',
                    statistiques['joueurs']!,
                  ),
                ),

                Expanded(
                  child: afficherStatistique(
                    'Matchs joués',
                    statistiques['matchs']!,
                  ),
                ),

                Expanded(
                  child: afficherStatistique('Buts', statistiques['buts']!),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: afficherStatistique('Passes', statistiques['passes']!),
                ),

                Expanded(
                  child: afficherStatistique('Points', statistiques['points']!),
                ),

                const Expanded(child: SizedBox()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Barre de recherche
  Widget afficherBarreRecherche() {
    return TextField(
      controller: controleurRecherche,
      decoration: const InputDecoration(
        labelText: 'Rechercher un joueur',
        hintText: 'Entrer un prénom ou un nom',
        prefixIcon: Icon(Icons.search),
        border: OutlineInputBorder(),
      ),
      onChanged: (valeur) {
        setState(() {});
      },
    );
  }

  // Filtre par position
  Widget afficherFiltrePosition() {
    return DropdownButtonFormField<String>(
      initialValue: positionSelectionnee,
      decoration: const InputDecoration(
        labelText: 'Filtrer par position',
        border: OutlineInputBorder(),
      ),
      items: const [
        DropdownMenuItem(value: 'Toutes', child: Text('Toutes les positions')),
        DropdownMenuItem(value: 'Attaquant', child: Text('Attaquant')),
        DropdownMenuItem(value: 'Défenseur', child: Text('Défenseur')),
        DropdownMenuItem(value: 'Gardien', child: Text('Gardien')),
      ],
      onChanged: (nouvellePosition) {
        if (nouvellePosition != null) {
          setState(() {
            positionSelectionnee = nouvellePosition;
          });
        }
      },
    );
  }

  // Ouvrir les paramètres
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

            const SizedBox(height: 16),

            Expanded(
              child: FutureBuilder<List<Joueur>>(
                future: joueursFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Une erreur est survenue lors du chargement des joueurs.',
                      ),
                    );
                  }

                  final joueurs = snapshot.data ?? [];

                  // Appliquer les filtres
                  final joueursFiltres = filtrerJoueurs(joueurs);

                  return Column(
                    children: [
                      // Statistiques de toute l'équipe
                      afficherStatistiquesEquipe(joueurs),

                      const SizedBox(height: 12),

                      const Text(
                        'Liste des joueurs',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Barre de recherche
                      afficherBarreRecherche(),

                      const SizedBox(height: 12),

                      // Filtre et bouton de réinitialisation
                      Row(
                        children: [
                          Expanded(child: afficherFiltrePosition()),

                          const SizedBox(width: 8),

                          TextButton(
                            onPressed: _reinitialiserFiltres,
                            child: const Text('Réinitialiser'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Liste des joueurs filtrés
                      Expanded(
                        child: joueurs.isEmpty
                            ? const Center(
                                child: Text('Aucun joueur pour le moment.'),
                              )
                            : joueursFiltres.isEmpty
                            ? const Center(child: Text('Aucun joueur trouvé.'))
                            : ListView.builder(
                                itemCount: joueursFiltres.length,
                                itemBuilder: (context, index) {
                                  final joueur = joueursFiltres[index];

                                  return ListTile(
                                    leading: CircleAvatar(
                                      child: Text('${joueur.numero}'),
                                    ),

                                    title: Text(
                                      '${joueur.prenom} ${joueur.nom}',
                                    ),

                                    subtitle: Text(
                                      '${joueur.position} • ${joueur.age} ans',
                                    ),

                                    onTap: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              PageDetailsJoueur(joueur: joueur),
                                        ),
                                      );

                                      if (!mounted) return;

                                      _rafraichirJoueurs();
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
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
