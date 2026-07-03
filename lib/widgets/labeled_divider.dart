import 'package:flutter/material.dart';


// ----- LabeledDivider ----- //
// Permet de créer un séparateur qui ressemble à :
// [une grande ligne continue] [une string/un label] [une grande ligne continue]
// ------------------------------ Label AU cHoIx ------------------------------
class LabeledDivider extends StatelessWidget {
  final String label;
  final double thickness;
  final double indent;

  const LabeledDivider
  (
    {
    super.key,
    required this.label,
    this.thickness = 1.0, // Épaisseur de la ligne par défaut
    this.indent = 16.0,   // Espace entre les lignes et le texte par défaut
    }
  );

  @override
  Widget build(BuildContext context)
  {
    final theme = Theme.of(context);

    return Row
    (
      children:
      [
        // Ligne de gauche
        Expanded
        (
          child: Divider
          (
            thickness: thickness,
            color: theme.colorScheme.outline,
          ),
        ),
        
        // Texte central
        Padding
        (
          padding: EdgeInsets.symmetric(horizontal: indent),
          child: Text
          (
            label,
            style: TextStyle
            (
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 1.2,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        
        // Ligne de droite
        Expanded
        (
          child: Divider
          (
            thickness: thickness,
            color: theme.colorScheme.outline,
          ),
        ),
      ],
    );
  }
}