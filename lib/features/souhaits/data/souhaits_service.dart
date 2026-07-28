import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../boutique/data/jeux_source.dart';
import '../../boutique/models/jeu.dart';

class SouhaitsService {
  CollectionReference<Map<String, dynamic>> _collection() {
    final String identifiant = FirebaseAuth.instance.currentUser!.uid;

    return FirebaseFirestore.instance
        .collection('utilisateurs')
        .doc(identifiant)
        .collection('souhaits');
  }

  Stream<List<Jeu>> ecouterLesSouhaits() {
    return _collection().snapshots().map((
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

  Future<String?> ajouter(Jeu jeu) async {
    try {
      await _collection().doc(jeu.id).set(jeu.versDonnees());
      return null;
    } catch (erreur) {
      return 'Impossible d\'ajouter le jeu : $erreur';
    }
  }

  Future<String?> retirer(String identifiantJeu) async {
    try {
      await _collection().doc(identifiantJeu).delete();
      return null;
    } catch (erreur) {
      return 'Impossible de retirer le jeu : $erreur';
    }
  }
}
