import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/jeu.dart';

Jeu jeuDepuisDonnees(String id, Map<String, dynamic> donnees) {
  final List<dynamic> plateformesBrutes =
      donnees['plateformes'] as List<dynamic>? ?? <dynamic>[];

  return Jeu(
    id: id,
    nom: donnees['nom'] as String? ?? 'Sans nom',
    description: donnees['description'] as String? ?? '',
    plateformes: plateformesBrutes
        .map((dynamic plateforme) => plateforme.toString())
        .toList(),
    multijoueur: donnees['multijoueur'] as bool? ?? false,
    prix: (donnees['prix'] as num? ?? 0).toDouble(),
    note: (donnees['note'] as num? ?? 0).toDouble(),
    genre: donnees['genre'] as String? ?? 'Autre',
    imageUrl: donnees['image_url'] as String? ?? '',
  );
}

class JeuxSource {
  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection('games');

  Stream<List<Jeu>> ecouterLesJeux() {
    return _collection.snapshots().map((
      QuerySnapshot<Map<String, dynamic>> instantane,
    ) {
      return instantane.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> document) =>
                jeuDepuisDonnees(document.id, document.data()),
          )
          .toList();
    });
  }
}
