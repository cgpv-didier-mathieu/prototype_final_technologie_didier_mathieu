class Joueur {
  final int? id;
  final String nom;
  final String prenom;
  final int numero;
  final String position;
  final int age;

  Joueur({
    this.id,
    required this.nom,
    required this.prenom,
    required this.numero,
    required this.position,
    required this.age,
  });

  // Transformer un joueur en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'numero': numero,
      'position': position,
      'age': age,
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
    );
  }
}
