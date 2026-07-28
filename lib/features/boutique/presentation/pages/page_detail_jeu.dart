import 'package:flutter/material.dart';

import '../../../../core/utils/format_prix.dart';
import '../../../souhaits/data/souhaits_service.dart';
import '../../models/jeu.dart';
import '../widgets/badge_info.dart';
import '../widgets/carte_jeu.dart';

class PageDetailJeu extends StatefulWidget {
  final Jeu jeu;
  final List<Jeu> catalogue;

  const PageDetailJeu({super.key, required this.jeu, required this.catalogue});

  @override
  State<PageDetailJeu> createState() => _PageDetailJeuState();
}

class _PageDetailJeuState extends State<PageDetailJeu> {
  final SouhaitsService _souhaitsService = SouhaitsService();
  late final Stream<List<Jeu>> _fluxSouhaits;
  bool _enCours = false;

  @override
  void initState() {
    super.initState();
    _fluxSouhaits = _souhaitsService.ecouterLesSouhaits();
  }

  List<Jeu> _recommandations() {
    return widget.catalogue
        .where((Jeu autre) => autre.id != widget.jeu.id)
        .take(3)
        .toList();
  }

  Future<void> _basculerLeSouhait(bool dejaPresent) async {
    setState(() => _enCours = true);

    final String? erreur = dejaPresent
        ? await _souhaitsService.retirer(widget.jeu.id)
        : await _souhaitsService.ajouter(widget.jeu);

    if (!mounted) {
      return;
    }

    setState(() => _enCours = false);

    final String message = dejaPresent
        ? '${widget.jeu.nom} a été retiré de ta liste de souhaits'
        : '${widget.jeu.nom} a été ajouté à ta liste de souhaits';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(erreur ?? message),
        backgroundColor: erreur == null ? Colors.green : Colors.red,
      ),
    );
  }

  void _ouvrirLaFiche(Jeu jeu) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) =>
            PageDetailJeu(jeu: jeu, catalogue: widget.catalogue),
      ),
    );
  }

  Widget _imageEnGrand() {
    if (widget.jeu.imageUrl.isEmpty) {
      return _imageDeSecours();
    }

    return Image.network(
      widget.jeu.imageUrl,
      height: 220,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder:
          (BuildContext context, Object erreur, StackTrace? trace) =>
              _imageDeSecours(),
    );
  }

  Widget _imageDeSecours() {
    return Container(
      height: 220,
      width: double.infinity,
      color: Colors.deepPurple.shade900,
      alignment: Alignment.center,
      child: const Icon(
        Icons.videogame_asset,
        size: 72,
        color: Colors.white24,
      ),
    );
  }

  Widget _etiquettePlateforme(String plateforme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.deepPurple.shade200),
      ),
      child: Text(
        plateforme,
        style: TextStyle(fontSize: 12, color: Colors.deepPurple.shade900),
      ),
    );
  }

  Widget _boutonSouhait() {
    return StreamBuilder<List<Jeu>>(
      stream: _fluxSouhaits,
      builder: (BuildContext context, AsyncSnapshot<List<Jeu>> instantane) {
        final List<Jeu> souhaits = instantane.data ?? <Jeu>[];
        final bool dejaPresent = souhaits.any(
          (Jeu souhait) => souhait.id == widget.jeu.id,
        );

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _enCours ? null : () => _basculerLeSouhait(dejaPresent),
            style: ElevatedButton.styleFrom(
              backgroundColor: dejaPresent
                  ? Colors.red.shade700
                  : Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: Icon(
              dejaPresent ? Icons.favorite : Icons.favorite_border,
            ),
            label: Text(
              dejaPresent
                  ? 'Retirer de ma liste de souhaits'
                  : 'Ajouter à ma liste de souhaits',
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Jeu> recommandations = _recommandations();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: Text(widget.jeu.nom),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _imageEnGrand(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.jeu.nom,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        BadgeInfo(
                          icone: Icons.sports_esports,
                          texte: widget.jeu.genre,
                          couleur: Colors.deepPurple,
                        ),
                        const SizedBox(width: 8),
                        BadgeInfo(
                          icone: widget.jeu.estGratuit
                              ? Icons.card_giftcard
                              : Icons.euro,
                          texte: prixFormate(widget.jeu.prix),
                          couleur: widget.jeu.estGratuit
                              ? Colors.green.shade700
                              : Colors.black87,
                        ),
                        const Spacer(),
                        const Icon(Icons.star, size: 18, color: Colors.amber),
                        Text(
                          ' ${widget.jeu.note.toStringAsFixed(1)} / 5',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.jeu.plateformes
                          .map(_etiquettePlateforme)
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          widget.jeu.multijoueur ? Icons.group : Icons.person,
                          size: 18,
                          color: Colors.deepPurple,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.jeu.multijoueur
                              ? 'Multijoueur disponible'
                              : 'Solo uniquement',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.jeu.description,
                        style: const TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _boutonSouhait(),
                    if (recommandations.isNotEmpty) ...[
                      const SizedBox(height: 28),
                      const Text(
                        'Jeux recommandés',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.72,
                        children: recommandations.map((Jeu recommandation) {
                          return CarteJeu(
                            jeu: recommandation,
                            onVoir: () => _ouvrirLaFiche(recommandation),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
