import 'package:material_ui/material_ui.dart';

import '../models/joueur.dart';
import '../database/database_helper.dart';
import 'page_modifier_joueur.dart';

class PageDetailsJoueur extends StatefulWidget {
  final Joueur joueur;

  const PageDetailsJoueur({super.key, required this.joueur});

  @override
  State<PageDetailsJoueur> createState() => _PageDetailsJoueurState();
}

class _PageDetailsJoueurState extends State<PageDetailsJoueur> {
  late Joueur joueurActuel;

  @override
  void initState() {
    super.initState();
    joueurActuel = widget.joueur;
  }

  Future<void> modifierJoueur() async {
    final resultat = await Navigator.push<Joueur>(
      context,
      MaterialPageRoute(
        builder: (context) => PageModifierJoueur(joueur: joueurActuel),
      ),
    );

    if (resultat != null) {
      setState(() {
        joueurActuel = resultat;
      });
    }
  }

  Future<void> supprimerJoueur() async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le joueur'),
        content: Text(
          'Voulez-vous vraiment supprimer ${joueurActuel.prenom} ${joueurActuel.nom} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmation == true) {
      await DatabaseHelper.instance.supprimerJoueur(joueurActuel.id!);

      if (!mounted) return;

      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estGardien = joueurActuel.position == 'Gardien';

    return Scaffold(
      appBar: AppBar(title: const Text('Fiche du joueur')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),

            CircleAvatar(
              radius: 45,
              child: Text(
                '${joueurActuel.numero}',
                style: const TextStyle(fontSize: 28),
              ),
            ),

            const SizedBox(height: 15),

            Text(
              '${joueurActuel.prenom} ${joueurActuel.nom}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              joueurActuel.position,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),

            Text('${joueurActuel.age} ans', textAlign: TextAlign.center),

            const SizedBox(height: 30),

            const Text(
              'Statistiques individuelles',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: carteStatistique(
                    'Matchs joués',
                    '${joueurActuel.matchsJoues}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: estGardien
                      ? carteStatistique(
                          'Victoires',
                          '${joueurActuel.victoires}',
                        )
                      : carteStatistique('Buts', '${joueurActuel.buts}'),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: estGardien
                      ? carteStatistique('Défaites', '${joueurActuel.defaites}')
                      : carteStatistique('Passes', '${joueurActuel.passes}'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: estGardien
                      ? carteStatistique(
                          'Buts accordés',
                          '${joueurActuel.butsAccordes}',
                        )
                      : carteStatistique('Points', '${joueurActuel.points}'),
                ),
              ],
            ),

            if (estGardien) ...[
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: carteStatistique('Arrêts', '${joueurActuel.arrets}'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: carteStatistique(
                      'Tirs reçus',
                      '${joueurActuel.tirsRecus}',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              carteStatistique(
                'Pourcentage d’arrêts',
                (joueurActuel.pourcentageArrets / 100).toStringAsFixed(3),
              ),
            ],

            const SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: modifierJoueur,
              icon: const Icon(Icons.edit),
              label: const Text('Modifier le joueur'),
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: supprimerJoueur,
              icon: const Icon(Icons.delete),
              label: const Text('Supprimer le joueur'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget carteStatistique(String titre, String valeur) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              valeur,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(titre),
          ],
        ),
      ),
    );
  }
}
