import 'package:material_ui/material_ui.dart';

import '../models/joueur.dart';
import '../database/database_helper.dart';
import '../theme/style_hockey.dart';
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

    if (!mounted) return;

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
            style: TextButton.styleFrom(foregroundColor: StyleHockey.rouge),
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [StyleHockey.bleuMarine, StyleHockey.bleu],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 43,
                    backgroundColor: Colors.white,
                    child: Text(
                      '${joueurActuel.numero}',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: StyleHockey.bleuMarine,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${joueurActuel.prenom} ${joueurActuel.nom}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      joueurActuel.position,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${joueurActuel.age} ans',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Statistiques individuelles',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: StyleHockey.bleuMarine,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: carteStatistique(
                    'Matchs joués',
                    '${joueurActuel.matchsJoues}',
                    Icons.sports_hockey,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: estGardien
                      ? carteStatistique(
                          'Victoires',
                          '${joueurActuel.victoires}',
                          Icons.emoji_events_outlined,
                        )
                      : carteStatistique(
                          'Buts',
                          '${joueurActuel.buts}',
                          Icons.sports_score,
                        ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: estGardien
                      ? carteStatistique(
                          'Défaites',
                          '${joueurActuel.defaites}',
                          Icons.trending_down,
                        )
                      : carteStatistique(
                          'Passes',
                          '${joueurActuel.passes}',
                          Icons.assistant,
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: estGardien
                      ? carteStatistique(
                          'Buts accordés',
                          '${joueurActuel.butsAccordes}',
                          Icons.sports_score,
                        )
                      : carteStatistique(
                          'Points',
                          '${joueurActuel.points}',
                          Icons.star_outline,
                        ),
                ),
              ],
            ),
            if (estGardien) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: carteStatistique(
                      'Arrêts',
                      '${joueurActuel.arrets}',
                      Icons.pan_tool_alt_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: carteStatistique(
                      'Tirs reçus',
                      '${joueurActuel.tirsRecus}',
                      Icons.sports_hockey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              carteStatistique(
                'Pourcentage d’arrêts',
                (joueurActuel.pourcentageArrets / 100).toStringAsFixed(3),
                Icons.percent,
              ),
            ],
            const SizedBox(height: 26),
            ElevatedButton.icon(
              onPressed: modifierJoueur,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Modifier le joueur'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: supprimerJoueur,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Supprimer le joueur'),
              style: OutlinedButton.styleFrom(
                foregroundColor: StyleHockey.rouge,
                side: const BorderSide(color: StyleHockey.rouge),
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget carteStatistique(String titre, String valeur, IconData icone) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
        child: Column(
          children: [
            Icon(icone, color: StyleHockey.bleu, size: 24),
            const SizedBox(height: 10),
            Text(
              valeur,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: StyleHockey.bleuMarine,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              titre,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: StyleHockey.gris),
            ),
          ],
        ),
      ),
    );
  }
}
