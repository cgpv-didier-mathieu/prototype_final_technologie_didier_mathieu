import 'package:material_ui/material_ui.dart';

import '../models/joueur.dart';
import '../database/database_helper.dart';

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

  late String position;

  @override
  void initState() {
    super.initState();

    // Remplir les champs avec les informations actuelles
    controleurNom = TextEditingController(text: widget.joueur.nom);

    controleurPrenom = TextEditingController(text: widget.joueur.prenom);

    controleurNumero = TextEditingController(
      text: widget.joueur.numero.toString(),
    );

    controleurAge = TextEditingController(text: widget.joueur.age.toString());

    position = widget.joueur.position;
  }

  @override
  void dispose() {
    controleurNom.dispose();
    controleurPrenom.dispose();
    controleurNumero.dispose();
    controleurAge.dispose();
    super.dispose();
  }

  Future<void> modifierJoueur() async {
    final nom = controleurNom.text.trim();
    final prenom = controleurPrenom.text.trim();
    final numero = int.tryParse(controleurNumero.text);
    final age = int.tryParse(controleurAge.text);

    if (nom.isEmpty || prenom.isEmpty || numero == null || age == null) {
      return;
    }

    // Conserver les statistiques existantes
    final joueurModifie = Joueur(
      id: widget.joueur.id,
      nom: nom,
      prenom: prenom,
      numero: numero,
      position: position,
      age: age,
      matchsJoues: widget.joueur.matchsJoues,
      buts: widget.joueur.buts,
      passes: widget.joueur.passes,
    );

    await DatabaseHelper.instance.modifierJoueur(joueurModifie);

    if (!mounted) return;

    Navigator.pop(context, joueurModifie);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier un joueur')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controleurPrenom,
              decoration: const InputDecoration(labelText: 'Prénom'),
            ),
            TextField(
              controller: controleurNom,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: controleurNumero,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Numéro'),
            ),
            TextField(
              controller: controleurAge,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Âge'),
            ),
            DropdownButtonFormField<String>(
              initialValue: position,
              decoration: const InputDecoration(labelText: 'Position'),
              items: ['Attaquant', 'Défenseur', 'Gardien'].map((valeur) {
                return DropdownMenuItem(value: valeur, child: Text(valeur));
              }).toList(),
              onChanged: (valeur) {
                if (valeur != null) {
                  setState(() {
                    position = valeur;
                  });
                }
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: modifierJoueur,
              child: const Text('Enregistrer les modifications'),
            ),
          ],
        ),
      ),
    );
  }
}
