import 'package:flutter/material.dart';

// ----- ThemeSwitcher ----- //
// Widget permettant de switcher entre un thème sombre et un thème clair.
// Permet aussi de choisir selon les préférences du système.
class ThemeSwitcher extends StatelessWidget
{
  final ThemeMode currentThemeMode;
  final ValueChanged<ThemeMode> onThemeChanged;

  const ThemeSwitcher
  (
    {
    super.key,
    required this.currentThemeMode,
    required this.onThemeChanged,
    }
  );

  @override
  Widget build(BuildContext context)
  {
    final IconData icon;

    final bool isPlatformDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;

    switch (currentThemeMode)
    {
      case ThemeMode.light:
        icon = Icons.sunny;
        break;
      case ThemeMode.dark:
        icon = Icons.mode_night;
        break;
      case ThemeMode.system:
        icon = Icons.brightness_auto;
        break;
    }

    return GestureDetector
    (
      onTap: ()
      {
        if (currentThemeMode == ThemeMode.light) {onThemeChanged(ThemeMode.dark);}
        else if (currentThemeMode == ThemeMode.dark) {onThemeChanged(ThemeMode.light);}
        else {onThemeChanged(isPlatformDark ? ThemeMode.light : ThemeMode.dark);}
      },
      // De base le longPress était attribué à l'apprition de tooltips quand on maintient le bouton.
      // Je le réutilise pour attribuer le passage en mode "thème comme selon le système"
      onLongPress: ()
      {
        onThemeChanged(ThemeMode.system);
        
        // La SnackBar (bannière pop-up en bas de l'écran) sert de confirmation visuelle pour l'activation du mode auto
        ScaffoldMessenger.of(context).showSnackBar
        (
          const SnackBar
          (
            content: Text('Thème configuré sur le mode Système ⚙️'),
            duration: Duration(seconds: 1),
          ),
        );
      },
      child: AnimatedSwitcher
      (
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) {return ScaleTransition(scale: animation, child: child);},
        child: Icon
        (
          icon,
          key: ValueKey<IconData>(icon),
          color: currentThemeMode == ThemeMode.system ? Colors.amber : Theme.of(context).colorScheme.onSurface, 
        ),
      ),
    );
  }
}