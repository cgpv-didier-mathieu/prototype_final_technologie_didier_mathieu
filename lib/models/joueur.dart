class Joueur {
  final int? id;
  final String nom;
  final String prenom;
  final int numero;
  final String position;
  final int age;

  // Statistiques individuelles
  final int matchsJoues;
  final int buts;
  final int passes;

  Joueur({
    this.id,
    required this.nom,
    required this.prenom,
    required this.numero,
    required this.position,
    required this.age,
    this.matchsJoues = 0,
    this.buts = 0,
    this.passes = 0,
  });

  // Calculer automatiquement les points
  int get points => buts + passes;

  // Transformer un joueur en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'numero': numero,
      'position': position,
      'age': age,
      'matchsJoues': matchsJoues,
      'buts': buts,
      'passes': passes,
    };
  }

  // Créer un joueur à partir des données SQLite
  factory Joueur.fromMap(Map<String, dynamic> map) {
    return Joueur(
      id: map['id'],
      nom: map['nom'],
      prenom: map['prenom'],
      numero: map['numero'],
      position: map['position'],
      age: map['age'],
      matchsJoues: map['matchsJoues'] ?? 0,
      buts: map['buts'] ?? 0,
      passes: map['passes'] ?? 0,
    );
  }
}
