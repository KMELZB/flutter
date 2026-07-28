import 'package:flutter/material.dart';

import '../../../../core/utils/format_prix.dart';
import '../../models/jeu.dart';
import 'badge_info.dart';

class CarteJeu extends StatelessWidget {
  final Jeu jeu;
  final VoidCallback onVoir;

  const CarteJeu({super.key, required this.jeu, required this.onVoir});

  Widget _imageDeSecours(bool compact) {
    return Container(
      color: Colors.deepPurple.shade900,
      alignment: Alignment.center,
      child: Icon(
        Icons.videogame_asset,
        size: compact ? 32 : 56,
        color: Colors.white24,
      ),
    );
  }

  Widget _imageDeFond(bool compact) {
    if (jeu.imageUrl.isEmpty) {
      return _imageDeSecours(compact);
    }

    return Image.network(
      jeu.imageUrl,
      fit: BoxFit.cover,
      errorBuilder:
          (BuildContext context, Object erreur, StackTrace? trace) =>
              _imageDeSecours(compact),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints contraintes) {
        final bool compact = contraintes.maxWidth < 200;

        return ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 10 : 16),
          child: Stack(
            children: [
              Positioned.fill(child: _imageDeFond(compact)),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black54, Colors.black87],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(compact ? 6 : 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        jeu.nom,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 13 : 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: compact ? 6 : 14),
                      ElevatedButton(
                        onPressed: onVoir,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black87,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 10 : 24,
                            vertical: compact ? 4 : 10,
                          ),
                          textStyle: TextStyle(
                            fontSize: compact ? 11 : 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: const Text('Voir'),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: compact ? 5 : 10,
                left: compact ? 5 : 10,
                child: BadgeInfo(
                  icone: Icons.sports_esports,
                  texte: jeu.genre,
                  couleur: Colors.deepPurple,
                  compact: compact,
                ),
              ),
              Positioned(
                top: compact ? null : 10,
                bottom: compact ? 5 : null,
                right: compact ? 5 : 10,
                child: BadgeInfo(
                  icone: jeu.estGratuit ? Icons.card_giftcard : Icons.euro,
                  texte: prixFormate(jeu.prix),
                  couleur: jeu.estGratuit
                      ? Colors.green.shade700
                      : Colors.black87,
                  compact: compact,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
