import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/jeu.dart';

String _texteDepuis(dynamic valeur, String defaut) {
  if (valeur == null) {
    return defaut;
  }

  final String texte = valeur.toString().trim();

  return texte.isEmpty ? defaut : texte;
}

bool _booleenDepuis(dynamic valeur) {
  if (valeur is bool) {
    return valeur;
  }

  if (valeur is String) {
    return valeur.trim().toLowerCase() == 'true';
  }

  return false;
}

double _nombreDepuis(dynamic valeur) {
  if (valeur is num) {
    return valeur.toDouble();
  }

  if (valeur is String) {
    return double.tryParse(valeur.trim().replaceAll(',', '.')) ?? 0;
  }

  return 0;
}

List<String> _plateformesDepuis(dynamic valeur) {
  if (valeur is List) {
    return valeur
        .map((dynamic plateforme) => plateforme.toString().trim())
        .where((String plateforme) => plateforme.isNotEmpty)
        .toList();
  }

  if (valeur is String) {
    return valeur
        .split(RegExp(r'[/,;]'))
        .map((String plateforme) => plateforme.trim())
        .where((String plateforme) => plateforme.isNotEmpty)
        .toList();
  }

  return <String>[];
}

Jeu jeuDepuisDonnees(String id, Map<String, dynamic> donnees) {
  return Jeu(
    id: id,
    nom: _texteDepuis(donnees['nom'], 'Sans nom'),
    description: _texteDepuis(donnees['description'], ''),
    plateformes: _plateformesDepuis(donnees['plateformes']),
    multijoueur: _booleenDepuis(donnees['multijoueur']),
    prix: _nombreDepuis(donnees['prix']),
    note: _nombreDepuis(donnees['note']),
    genre: _texteDepuis(donnees['genre'], 'Autre'),
    imageUrl: _texteDepuis(donnees['image_url'], ''),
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
