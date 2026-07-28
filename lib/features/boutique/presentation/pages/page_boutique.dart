import 'package:flutter/material.dart';

import '../../data/jeux_source.dart';
import '../../models/jeu.dart';
import '../widgets/carte_jeu.dart';
import 'page_detail_jeu.dart';

class PageBoutique extends StatefulWidget {
  const PageBoutique({super.key});

  @override
  State<PageBoutique> createState() => _PageBoutiqueState();
}

class _PageBoutiqueState extends State<PageBoutique> {
  late final Stream<List<Jeu>> _fluxJeux;

  @override
  void initState() {
    super.initState();
    _fluxJeux = JeuxSource().ecouterLesJeux();
  }

  void _ouvrirLaFiche(Jeu jeu, List<Jeu> catalogue) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) =>
            PageDetailJeu(jeu: jeu, catalogue: catalogue),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Jeu>>(
      stream: _fluxJeux,
      builder: (BuildContext context, AsyncSnapshot<List<Jeu>> instantane) {
        if (instantane.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 56, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Impossible de charger la boutique.\n${instantane.error}',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        if (!instantane.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final List<Jeu> jeux = instantane.data!;

        if (jeux.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Aucun jeu dans la boutique pour le moment.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: jeux.length,
          itemBuilder: (BuildContext context, int index) {
            final Jeu jeu = jeux[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SizedBox(
                height: 190,
                child: CarteJeu(
                  jeu: jeu,
                  onVoir: () => _ouvrirLaFiche(jeu, jeux),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
