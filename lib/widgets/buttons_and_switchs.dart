// Bibliothèques de boutons et switchs standards que je pourrai utiliser un peu partout.

import 'package:flutter/material.dart';

// ----- CircularFloatingButton ----- //
// Permet de créer un bouton rond avec une ombre sous le cercle du bouton.
// Child est un widget à qui l'on va relier une fonctionnalité lorsque l'on va appuyer dessus.
// Cela dit on pourrait juste incruster des images/icônes sans que ce soit forcément un bouton cliquable...
class CircularFloatingButton extends StatelessWidget
{
  final Widget child;

  const CircularFloatingButton({super.key, required this.child});

  @override
  Widget build(BuildContext context)
  {
    final theme = Theme.of(context);

    return Container
    (
      width: 48,
      height: 48,
      decoration: BoxDecoration
      (
        shape: BoxShape.circle,
        color: theme.colorScheme.surface.withValues(alpha: 0.9),
        boxShadow:
        [
          BoxShadow
          (
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      // ClipOval Center pour que l'effet de vague (InkWell) reste confiné dans le cercle
      // ClipRRect fonctionne mieux pour des boutons rectangulaires comme dit...
      child: ClipOval(child: Center(child: child)),
    );
  }
}


// ----- CustomSwitch ----- //
// Crée un switch on/off "classique". On peut choisir la couleur quand il est actif.
// Sinon le bouton sera attribué à la couleur tertiaire du thème.
// Dans le cas de mon calculateur c'est du gris.
class CustomSwitch extends StatelessWidget
{
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? activeColor;

  const CustomSwitch
  (
    {
      super.key,
      required this.value,
      required this.onChanged,
      this.activeColor,
    }
  );

  @override
  Widget build(BuildContext context)
  {
    final theme = Theme.of(context);
    final primaryColor = activeColor ?? theme.colorScheme.primary;

    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer
      (
        duration: const Duration(milliseconds: 200),
        width: 50,
        height: 28,
        padding: const EdgeInsets.all(3.0),
        decoration: BoxDecoration
        (
          borderRadius: BorderRadius.circular(14),
          // Fond coloré si "on", fond "gris" si "off"
          color: value ? primaryColor : theme.colorScheme.tertiary,
        ),
        child: AnimatedAlign
        (
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          // La bulle glisse à droite si true, à gauche si false
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container
          (
            width: 22,
            height: 22,
            decoration: const BoxDecoration
            (
              shape: BoxShape.circle,
              color: Colors.white, // Couleur de la bille
            ),
          ),
        ),
      ),
    );
  }
}





