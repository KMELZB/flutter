import 'package:flutter/material.dart';

class BadgeInfo extends StatelessWidget {
  final IconData icone;
  final String texte;
  final Color couleur;
  final bool compact;

  const BadgeInfo({
    super.key,
    required this.icone,
    required this.texte,
    required this.couleur,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: compact ? 90 : 220),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 5 : 8,
          vertical: compact ? 2 : 4,
        ),
        decoration: BoxDecoration(
          color: couleur,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: compact ? 10 : 14, color: Colors.white),
            SizedBox(width: compact ? 2 : 4),
            Flexible(
              child: Text(
                texte,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 9 : 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
