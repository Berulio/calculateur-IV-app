import 'package:flutter/material.dart';
import 'package:iv_calc_app/definitions.dart' as df;

class AnimatedCalculateButton extends StatefulWidget
{
  final VoidCallback onPressed;

  const AnimatedCalculateButton({super.key, required this.onPressed});

  @override
  State<AnimatedCalculateButton> createState() => _AnimatedCalculateButtonState();
}

class _AnimatedCalculateButtonState extends State<AnimatedCalculateButton> with SingleTickerProviderStateMixin
{
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState()
  {
    super.initState();
    _controller = AnimationController
    (
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    // L'animation réduit la taille à 92% lors du clic pour l'effet de rebond
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose()
  {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() async
  {
    await _controller.forward(); // S'enfonce
    await _controller.reverse(); // Revient à sa taille d'origine
    widget.onPressed();          // Exécute la logique de calcul
  }

  @override
  Widget build(BuildContext context)
  {
    return GestureDetector
    (
      onTap: _handleTap,
      child: ScaleTransition
      (
        scale: _scaleAnimation,
        child: Container
        (
          width: double.infinity,
          height: 55,
          decoration: BoxDecoration
          (
            color: (Theme.of(context).brightness == Brightness.dark ? df.red : df.blueDarker),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Row
          (
            mainAxisSize: MainAxisSize.min, // Aligne bien au centre du bouton
            children:
            [
              Icon
              (
                Icons.analytics,
                color: Theme.of(context).colorScheme.onPrimary,
                size: 20,
              ),
              SizedBox(width: 8), // Petit espace de 8 pixels entre l'icône et le texte
              Text(
                "CALCULER :D",
                style: TextStyle
                (
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


















// class SettingsDrawer extends StatelessWidget {
//   const SettingsDrawer({super.key});

//   @override
//   Widget build(BuildContext context) {


//     // Bouton évaluer
//     ElevatedButton.icon(
//       onPressed: _calculateIv,
//       icon: const Icon(Icons.analytics, color: Colors.white),
//       label: const Text("CALCULER L'ÉVALUATION", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
//       style: ElevatedButton.styleFrom(
//         backgroundColor: Colors.redAccent,
//         padding: const EdgeInsets.symmetric(vertical: 15),
//       ),
//     ),
//   }