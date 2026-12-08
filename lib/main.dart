// Certaines parties du code ont été inspirées ou copiées de l'IA.
// Style de l'application entièrement généré par ChatGPT.
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/joueur.dart';
import 'database/database_helper.dart';
import 'pages/page_ajouter_joueur.dart';
import 'pages/page_details_joueur.dart';
import 'theme/style_hockey.dart';

void main() {
  runApp(const HockeyManagerApp());
}

// Widget principal de l'application.
// StatefulWidget permet de modifier son contenu lorsque les données changent.
class HockeyManagerApp extends StatefulWidget {
  const HockeyManagerApp({super.key});

  @override
  State<HockeyManagerApp> createState() => _HockeyManagerAppState();
}

class _HockeyManagerAppState extends State<HockeyManagerApp> {
  String? nomUtilisateur;
  String? nomEquipe;

  bool chargement = true;

  // initState() est exécuté une seule fois lorsque le widget est créé.
  @override
  void initState() {
    super.initState();

    chargerProfil();
  }

  // Charger le nom de l'utilisateur et celui de son équipe.
  Future<void> chargerProfil() async {
    final preferences = SharedPreferencesAsync();

    final nom = await preferences.getString('nom_utilisateur');
    final equipe = await preferences.getString('nom_equipe');

    // setState() indique à Flutter que les données ont changé.
    // Flutter va donc reconstruire l'interface.
    if (!mounted) return;

    setState(() {
      nomUtilisateur = nom;
      nomEquipe = equipe;
      chargement = false;
    });
  }

  // Sauvegarder le nom de l'utilisateur et celui de son équipe.
  Future<void> sauvegarderProfil(String nom, String equipe) async {
    final preferences = SharedPreferencesAsync();

    await preferences.setString('nom_utilisateur', nom);
    await preferences.setString('nom_equipe', equipe);

    // Mise à jour des variables utilisées dans l'application.
    if (!mounted) return;

    setState(() {
      nomUtilisateur = nom;
      nomEquipe = equipe;
    });
  }

  // Construction de l'interface principale.
  @override
  Widget build(BuildContext context) {
    final profilComplet = nomUtilisateur != null && nomEquipe != null;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: StyleHockey.theme,
      // Affiche un écran de chargement pendant la récupération du profil.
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

// -----------------------------------------------------------------------------
// PAGE DE BIENVENUE
// Cette page demande le nom de l'utilisateur et celui de son équipe.
// -----------------------------------------------------------------------------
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

  // Construction de l'interface de bienvenue.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [StyleHockey.bleuMarine, StyleHockey.bleu],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 38,
                      backgroundColor: StyleHockey.bleuClair,
                      child: Icon(
                        Icons.sports_hockey,
                        size: 42,
                        color: StyleHockey.bleuMarine,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Hockey Manager',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: StyleHockey.bleuMarine,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Gérez votre équipe et suivez ses performances.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: StyleHockey.gris),
                    ),
                    const SizedBox(height: 28),
                    TextField(
                      controller: controleurNom,
                      decoration: const InputDecoration(
                        labelText: 'Votre nom',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controleurEquipe,
                      decoration: const InputDecoration(
                        labelText: 'Le nom de votre équipe',
                        prefixIcon: Icon(Icons.shield_outlined),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final nom = controleurNom.text.trim();
                        final equipe = controleurEquipe.text.trim();

                        if (nom.isNotEmpty && equipe.isNotEmpty) {
                          await widget.onProfilEnregistre(nom, equipe);
                        }
                      },
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Continuer'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// DIALOGUE DES PARAMÈTRES
// Cette fenêtre permet de modifier le nom de l'utilisateur et son équipe.
// -----------------------------------------------------------------------------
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
  // late signifie que les contrôleurs seront initialisés plus tard,
  // avant leur utilisation.
  late final TextEditingController controleurNom;
  late final TextEditingController controleurEquipe;

  @override
  void initState() {
    super.initState();

    controleurNom = TextEditingController(text: widget.nomActuel);
    controleurEquipe = TextEditingController(text: widget.equipeActuelle);
  }

  // Libère les contrôleurs lorsque le dialogue est fermé.
  @override
  void dispose() {
    controleurNom.dispose();
    controleurEquipe.dispose();
    super.dispose();
  }

  // Construction de la fenêtre des paramètres.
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
            decoration: const InputDecoration(
              labelText: 'Votre nom',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controleurEquipe,
            decoration: const InputDecoration(
              labelText: 'Le nom de votre équipe',
              prefixIcon: Icon(Icons.shield_outlined),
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

// -----------------------------------------------------------------------------
// PAGE D'ACCUEIL
// Affiche le profil, les statistiques, la recherche et la liste des joueurs.
// -----------------------------------------------------------------------------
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

  final TextEditingController controleurRecherche = TextEditingController();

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

  // Actualiser la liste des joueurs en récupérant les données de la base.
  void _rafraichirJoueurs() {
    setState(() {
      joueursFuture = DatabaseHelper.instance.obtenirJoueurs();
    });
  }

  // Remettre la recherche et le filtre à leur valeur par défaut.
  void _reinitialiserFiltres() {
    setState(() {
      controleurRecherche.clear();
      positionSelectionnee = 'Toutes';
    });
  }

  // Filtrer les joueurs selon le texte recherché et leur position.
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

  // Calculer les statistiques générales de l'équipe.
  Map<String, int> calculerStatistiquesEquipe(List<Joueur> joueurs) {
    int totalButs = 0;
    int totalPasses = 0;
    int totalMatchs = 0;

    for (final joueur in joueurs) {
      if (joueur.position != 'Gardien') {
        totalButs += joueur.buts;
        totalPasses += joueur.passes;
      }

      // Garde le plus grand nombre de matchs joués par un joueur.
      // Cela sert ici d'estimation du nombre de matchs de l'équipe.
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

  // Créer l'affichage d'une statistique individuelle.
  Widget afficherStatistique(String titre, int valeur) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$valeur',
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: StyleHockey.bleuMarine,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          titre,
          style: const TextStyle(fontSize: 12, color: StyleHockey.gris),
        ),
      ],
    );
  }

  // Créer le rectangle qui contient les statistiques générales de l'équipe.
  Widget afficherStatistiquesEquipe(List<Joueur> joueurs) {
    final statistiques = calculerStatistiquesEquipe(joueurs);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.bar_chart, color: StyleHockey.bleu),
                SizedBox(width: 8),
                Text(
                  'Statistiques de l\'équipe',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: StyleHockey.bleuMarine,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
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
            const Divider(height: 28),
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

  // Construire la barre de recherche des joueurs.
  Widget afficherBarreRecherche() {
    return TextField(
      controller: controleurRecherche,
      decoration: const InputDecoration(
        labelText: 'Rechercher un joueur',
        hintText: 'Entrer un prénom ou un nom',
        prefixIcon: Icon(Icons.search),
      ),
      onChanged: (valeur) {
        // Reconstruit l'interface pour appliquer la recherche.
        setState(() {});
      },
    );
  }

  // Construire le menu déroulant qui permet de filtrer par position.
  Widget afficherFiltrePosition() {
    return DropdownButtonFormField<String>(
      initialValue: positionSelectionnee,
      decoration: const InputDecoration(labelText: 'Filtrer par position'),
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

  // Ouvrir la fenêtre des paramètres.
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

  // Construction de l'interface de la page d'accueil.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.equipe),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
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
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  colors: [StyleHockey.bleuMarine, StyleHockey.bleu],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 27,
                    backgroundColor: Colors.white24,
                    child: Icon(
                      Icons.sports_hockey,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bonjour ${widget.nom} !',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Prêt pour le prochain match ?',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Expanded permet au contenu de prendre l'espace disponible.
            Expanded(
              // FutureBuilder construit l'interface selon le résultat
              // de la récupération des joueurs dans la base de données.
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

                  // Récupère les joueurs.
                  // Si aucune donnée n'est disponible, utilise une liste vide.
                  final joueurs = snapshot.data ?? [];

                  // Applique les filtres à la liste des joueurs.
                  final joueursFiltres = filtrerJoueurs(joueurs);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      afficherStatistiquesEquipe(joueurs),
                      const SizedBox(height: 20),
                      const Text(
                        'Effectif de l\'équipe',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: StyleHockey.bleuMarine,
                        ),
                      ),
                      const SizedBox(height: 12),
                      afficherBarreRecherche(),
                      const SizedBox(height: 10),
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
                      const SizedBox(height: 10),
                      Expanded(
                        child: joueurs.isEmpty
                            ? const Center(
                                child: Text('Aucun joueur pour le moment.'),
                              )
                            : joueursFiltres.isEmpty
                            ? const Center(child: Text('Aucun joueur trouvé.'))
                            : ListView.builder(
                                itemCount: joueursFiltres.length,

                                // Construit chaque élément de la liste.
                                itemBuilder: (context, index) {
                                  // Récupère le joueur correspondant à l'index.
                                  final joueur = joueursFiltres[index];

                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 7,
                                          ),
                                      leading: CircleAvatar(
                                        backgroundColor: StyleHockey.bleuClair,
                                        child: Text(
                                          '${joueur.numero}',
                                          style: const TextStyle(
                                            color: StyleHockey.bleuMarine,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        '${joueur.prenom} ${joueur.nom}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: StyleHockey.bleuMarine,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${joueur.position} • ${joueur.age} ans',
                                      ),
                                      trailing: const Icon(
                                        Icons.chevron_right,
                                        color: StyleHockey.bleu,
                                      ),
                                      onTap: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                PageDetailsJoueur(
                                                  joueur: joueur,
                                                ),
                                          ),
                                        );

                                        // Vérifie que la page d'accueil existe
                                        // toujours avant de mettre à jour son état.
                                        if (!mounted) return;

                                        _rafraichirJoueurs();
                                      },
                                    ),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PageAjouterJoueur()),
          );

          if (!mounted) return;

          _rafraichirJoueurs();
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
      ),
    );
  }
}
