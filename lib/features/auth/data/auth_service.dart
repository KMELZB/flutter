import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get changementsUtilisateur => _auth.authStateChanges();

  User? get utilisateurCourant => _auth.currentUser;

  Future<String?> inscription({
    required String email,
    required String motDePasse,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: motDePasse,
      );
      return null;
    } on FirebaseAuthException catch (erreur) {
      return _messageLisible(erreur);
    } catch (erreur) {
      return 'Une erreur est survenue : $erreur';
    }
  }

  Future<String?> connexion({
    required String email,
    required String motDePasse,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: motDePasse,
      );
      return null;
    } on FirebaseAuthException catch (erreur) {
      return _messageLisible(erreur);
    } catch (erreur) {
      return 'Une erreur est survenue : $erreur';
    }
  }

  Future<void> deconnexion() async {
    await _auth.signOut();
  }

  String _messageLisible(FirebaseAuthException erreur) {
    if (erreur.code == 'invalid-email') {
      return 'L\'adresse email n\'est pas valide.';
    } else if (erreur.code == 'email-already-in-use') {
      return 'Un compte existe déjà avec cette adresse email.';
    } else if (erreur.code == 'weak-password') {
      return 'Le mot de passe doit contenir au moins 6 caractères.';
    } else if (erreur.code == 'invalid-credential' ||
        erreur.code == 'wrong-password' ||
        erreur.code == 'user-not-found') {
      return 'Email ou mot de passe incorrect.';
    } else if (erreur.code == 'network-request-failed') {
      return 'Pas de connexion internet.';
    } else if (erreur.code == 'too-many-requests') {
      return 'Trop de tentatives. Réessaye dans quelques minutes.';
    } else {
      return 'Connexion impossible (${erreur.code}).';
    }
  }
}
