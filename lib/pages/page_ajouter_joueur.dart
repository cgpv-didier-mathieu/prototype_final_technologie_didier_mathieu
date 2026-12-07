import 'package:material_ui/material_ui.dart';

import '../models/joueur.dart';
import '../database/database_helper.dart';

class PageAjouterJoueur extends StatefulWidget {
  const PageAjouterJoueur({super.key});

  @override
  State<PageAjouterJoueur> createState() => _PageAjouterJoueurState();
}

class _PageAjouterJoueurState extends State<PageAjouterJoueur> {
  final controleurNom = TextEditingController();
  final controleurPrenom = TextEditingController();
  final controleurNumero = TextEditingController();
  final controleurAge = TextEditingController();

  String position = 'Attaquant';

  @override
  void dispose() {
    controleurNom.dispose();
    controleurPrenom.dispose();
    controleurNumero.dispose();
    controleurAge.dispose();
    super.dispose();
  }

  Future<void> ajouterJoueur() async {
    final nom = controleurNom.text.trim();
    final prenom = controleurPrenom.text.trim();
    final numero = int.tryParse(controleurNumero.text);
    final age = int.tryParse(controleurAge.text);

    if (nom.isEmpty || prenom.isEmpty || numero == null || age == null) {
      return;
    }

    final joueur = Joueur(
      nom: nom,
      prenom: prenom,
      numero: numero,
      position: position,
      age: age,
    );

    await DatabaseHelper.instance.ajouterJoueur(joueur);

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un joueur')),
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
              decoration: const InputDecoration(labelText: 'Age'),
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
              onPressed: ajouterJoueur,
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
