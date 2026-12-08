class Joueur {
  final int? id;
  final String nom;
  final String prenom;
  final int numero;
  final String position;
  final int age;

  // Statistiques communes
  final int matchsJoues;

  // Statistiques des joueurs
  final int buts;
  final int passes;

  // Statistiques des gardiens
  final int victoires;
  final int defaites;
  final int butsAccordes;
  final int arrets;
  int get tirsRecus => arrets + butsAccordes;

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
    this.victoires = 0,
    this.defaites = 0,
    this.butsAccordes = 0,
    this.arrets = 0,
  });

  int get points => buts + passes;

  double get pourcentageArrets {
    if (tirsRecus == 0) return 0;
    return (arrets / tirsRecus) * 100;
  }

  // Transforme en map pour SQLite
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
      'victoires': victoires,
      'defaites': defaites,
      'butsAccordes': butsAccordes,
      'arrets': arrets,
      'tirsRecus': tirsRecus,
    };
  }

  // Transforme de map en objet joueur pour l'appli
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
      victoires: map['victoires'] ?? 0,
      defaites: map['defaites'] ?? 0,
      butsAccordes: map['butsAccordes'] ?? 0,
      arrets: map['arrets'] ?? 0,
    );
  }
}
