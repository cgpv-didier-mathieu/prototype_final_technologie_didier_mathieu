import 'package:material_ui/material_ui.dart';

import '../models/joueur.dart';
import '../database/database_helper.dart';
import '../theme/style_hockey.dart';

class PageModifierJoueur extends StatefulWidget {
  final Joueur joueur;

  const PageModifierJoueur({super.key, required this.joueur});

  @override
  State<PageModifierJoueur> createState() => _PageModifierJoueurState();
}

class _PageModifierJoueurState extends State<PageModifierJoueur> {
  late final TextEditingController controleurNom;
  late final TextEditingController controleurPrenom;
  late final TextEditingController controleurNumero;
  late final TextEditingController controleurAge;

  late final TextEditingController controleurMatchs;

  late final TextEditingController controleurButs;
  late final TextEditingController controleurPasses;

  late final TextEditingController controleurVictoires;
  late final TextEditingController controleurDefaites;
  late final TextEditingController controleurButsAccordes;
  late final TextEditingController controleurArrets;

  late String position;

  String? messageErreur;

  @override
  void initState() {
    super.initState();

    final joueur = widget.joueur;

    controleurNom = TextEditingController(text: joueur.nom);
    controleurPrenom = TextEditingController(text: joueur.prenom);
    controleurNumero = TextEditingController(text: joueur.numero.toString());
    controleurAge = TextEditingController(text: joueur.age.toString());

    controleurMatchs = TextEditingController(
      text: joueur.matchsJoues.toString(),
    );

    controleurButs = TextEditingController(text: joueur.buts.toString());
    controleurPasses = TextEditingController(text: joueur.passes.toString());

    controleurVictoires = TextEditingController(
      text: joueur.victoires.toString(),
    );
    controleurDefaites = TextEditingController(
      text: joueur.defaites.toString(),
    );
    controleurButsAccordes = TextEditingController(
      text: joueur.butsAccordes.toString(),
    );
    controleurArrets = TextEditingController(text: joueur.arrets.toString());

    position = joueur.position;
  }

  // Effacer le message lorsqu'un champ est modifié.
  void effacerErreur() {
    if (messageErreur != null) {
      setState(() {
        messageErreur = null;
      });
    }
  }

  @override
  void dispose() {
    controleurNom.dispose();
    controleurPrenom.dispose();
    controleurNumero.dispose();
    controleurAge.dispose();

    controleurMatchs.dispose();
    controleurButs.dispose();
    controleurPasses.dispose();

    controleurVictoires.dispose();
    controleurDefaites.dispose();
    controleurButsAccordes.dispose();
    controleurArrets.dispose();

    super.dispose();
  }

  Future<void> modifierJoueur() async {
    final nom = controleurNom.text.trim();
    final prenom = controleurPrenom.text.trim();
    final numero = int.tryParse(controleurNumero.text);
    final age = int.tryParse(controleurAge.text);
    final matchs = int.tryParse(controleurMatchs.text);

    final buts = int.tryParse(controleurButs.text);
    final passes = int.tryParse(controleurPasses.text);

    final victoires = int.tryParse(controleurVictoires.text);
    final defaites = int.tryParse(controleurDefaites.text);
    final butsAccordes = int.tryParse(controleurButsAccordes.text);
    final arrets = int.tryParse(controleurArrets.text);

    if (nom.isEmpty || prenom.isEmpty) {
      setState(() {
        messageErreur = 'Veuillez entrer le prénom et le nom du joueur.';
      });
      return;
    }

    if (numero == null || age == null || matchs == null) {
      setState(() {
        messageErreur =
            'Veuillez entrer des nombres valides dans les champs numériques.';
      });
      return;
    }

    if (numero < 0 || age < 0 || matchs < 0) {
      setState(() {
        messageErreur =
            'Les valeurs numériques doivent être positives ou égales à zéro.';
      });
      return;
    }

    if (position == 'Gardien') {
      if (victoires == null ||
          defaites == null ||
          butsAccordes == null ||
          arrets == null) {
        setState(() {
          messageErreur = 'Veuillez entrer des nombres valides pour les statistiques du gardien.';
        });
        return;
      }

      if (victoires < 0 || defaites < 0 || butsAccordes < 0 || arrets < 0) {
        setState(() {
          messageErreur =
              'Les statistiques doivent être positives ou égales à zéro.';
        });
        return;
      }
    } else {
      if (buts == null || passes == null) {
        setState(() {
          messageErreur = 'Veuillez entrer des nombres valides pour les buts et les passes.';
        });
        return;
      }

      if (buts < 0 || passes < 0) {
        setState(() {
          messageErreur =
              'Les statistiques doivent être positives ou égales à zéro.';
        });
        return;
      }
    }

    final joueurModifie = Joueur(
      id: widget.joueur.id,
      nom: nom,
      prenom: prenom,
      numero: numero,
      position: position,
      age: age,
      matchsJoues: matchs,

      // Conserver les statistiques des deux types de joueurs.
      buts: buts ?? widget.joueur.buts,
      passes: passes ?? widget.joueur.passes,
      victoires: victoires ?? widget.joueur.victoires,
      defaites: defaites ?? widget.joueur.defaites,
      butsAccordes: butsAccordes ?? widget.joueur.butsAccordes,
      arrets: arrets ?? widget.joueur.arrets,
    );

    await DatabaseHelper.instance.modifierJoueur(joueurModifie);

    if (!mounted) return;

    Navigator.pop(context, joueurModifie);
  }

  Widget champStatistique(String titre, TextEditingController controleur) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controleur,
        keyboardType: TextInputType.number,
        onChanged: (_) => effacerErreur(),
        decoration: InputDecoration(
          labelText: titre,
          prefixIcon: const Icon(Icons.bar_chart),
        ),
      ),
    );
  }

  Widget afficherErreur() {
    if (messageErreur == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: StyleHockey.rouge.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: StyleHockey.rouge),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: StyleHockey.rouge),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              messageErreur!,
              style: const TextStyle(
                color: StyleHockey.rouge,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier un joueur')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informations du joueur',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: StyleHockey.bleuMarine,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controleurPrenom,
                      onChanged: (_) => effacerErreur(),
                      decoration: const InputDecoration(
                        labelText: 'Prénom',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controleurNom,
                      onChanged: (_) => effacerErreur(),
                      decoration: const InputDecoration(
                        labelText: 'Nom',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controleurNumero,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => effacerErreur(),
                      decoration: const InputDecoration(
                        labelText: 'Numéro',
                        prefixIcon: Icon(Icons.numbers),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controleurAge,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => effacerErreur(),
                      decoration: const InputDecoration(
                        labelText: 'Âge',
                        prefixIcon: Icon(Icons.cake_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: position,
                      decoration: const InputDecoration(
                        labelText: 'Position',
                        prefixIcon: Icon(Icons.sports_hockey),
                      ),
                      items: ['Attaquant', 'Défenseur', 'Gardien'].map((
                        valeur,
                      ) {
                        return DropdownMenuItem(
                          value: valeur,
                          child: Text(valeur),
                        );
                      }).toList(),
                      onChanged: (valeur) {
                        if (valeur != null) {
                          setState(() {
                            position = valeur;
                            messageErreur = null;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statistiques individuelles',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: StyleHockey.bleuMarine,
                      ),
                    ),
                    const SizedBox(height: 16),
                    champStatistique('Matchs joués', controleurMatchs),
                    if (position == 'Gardien') ...[
                      champStatistique('Victoires', controleurVictoires),
                      champStatistique('Défaites', controleurDefaites),
                      champStatistique('Buts accordés', controleurButsAccordes),
                      champStatistique('Arrêts', controleurArrets),
                    ] else ...[
                      champStatistique('Buts', controleurButs),
                      champStatistique('Passes', controleurPasses),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            afficherErreur(),
            ElevatedButton.icon(
              onPressed: modifierJoueur,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Enregistrer les modifications'),
            ),
          ],
        ),
      ),
    );
  }
}
