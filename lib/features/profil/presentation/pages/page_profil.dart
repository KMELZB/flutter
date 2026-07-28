import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../auth/data/auth_service.dart';
import '../../../boutique/models/jeu.dart';
import '../../../boutique/presentation/pages/page_detail_jeu.dart';
import '../../../boutique/presentation/widgets/carte_jeu.dart';
import '../../../souhaits/data/souhaits_service.dart';

class PageProfil extends StatefulWidget {
  const PageProfil({super.key});

  @override
  State<PageProfil> createState() => _PageProfilState();
}

class _PageProfilState extends State<PageProfil> {
  final AuthService _authService = AuthService();
  final SouhaitsService _souhaitsService = SouhaitsService();
  late final Stream<List<Jeu>> _fluxSouhaits;

  @override
  void initState() {
    super.initState();
    _fluxSouhaits = _souhaitsService.ecouterLesSouhaits();
  }

  void _demanderLaDeconnexion() {
    showDialog(
      context: context,
      builder: (BuildContext contexteModale) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment quitter GameStore ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexteModale),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(contexteModale);
              _authService.deconnexion();
            },
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }

  void _ouvrirLaFiche(Jeu jeu, List<Jeu> souhaits) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) =>
            PageDetailJeu(jeu: jeu, catalogue: souhaits),
      ),
    );
  }

  String _dateLisible(DateTime? date) {
    if (date == null) {
      return 'Inconnue';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Widget _ligneInformation(IconData icone, String libelle, String valeur) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 18, color: Colors.deepPurple),
          const SizedBox(width: 10),
          Text(
            '$libelle : ',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              valeur,
              style: const TextStyle(fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _carteInformations(User utilisateur) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.deepPurple.shade100, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: Colors.deepPurple,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person,
                  size: 30,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  utilisateur.email ?? 'Sans email',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _ligneInformation(
            Icons.badge,
            'Identifiant',
            utilisateur.uid,
          ),
          _ligneInformation(
            Icons.calendar_today,
            'Compte créé le',
            _dateLisible(utilisateur.metadata.creationTime),
          ),
          _ligneInformation(
            Icons.verified_user,
            'Méthode',
            'Email / mot de passe',
          ),
        ],
      ),
    );
  }

  Widget _listeDesSouhaits() {
    return StreamBuilder<List<Jeu>>(
      stream: _fluxSouhaits,
      builder: (BuildContext context, AsyncSnapshot<List<Jeu>> instantane) {
        if (instantane.hasError) {
          return Text('Impossible de charger la liste : ${instantane.error}');
        }

        if (!instantane.hasData) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final List<Jeu> souhaits = instantane.data!;

        if (souhaits.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              children: [
                Icon(Icons.favorite_border, size: 40, color: Colors.grey),
                SizedBox(height: 10),
                Text(
                  'Ta liste de souhaits est vide.\nAjoute un jeu depuis sa fiche.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return Column(
          children: souhaits.map((Jeu jeu) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SizedBox(
                height: 190,
                child: CarteJeu(
                  jeu: jeu,
                  onVoir: () => _ouvrirLaFiche(jeu, souhaits),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? utilisateur = _authService.utilisateurCourant;

    if (utilisateur == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _carteInformations(utilisateur),
        const SizedBox(height: 28),
        const Text(
          'Ma liste de souhaits',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _listeDesSouhaits(),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _demanderLaDeconnexion,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Se déconnecter'),
          ),
        ),
      ],
    );
  }
}
