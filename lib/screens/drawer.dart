import 'package:flutter/material.dart';
import 'package:iv_calc_app/definitions.dart' as df;
import 'package:url_launcher/url_launcher.dart' as url_launcher;
import 'package:iv_calc_app/widgets/buttons_and_switchs.dart' as btn_sw;
import 'help.dart' as help;

class SettingsDrawer extends StatelessWidget
{
  final bool showStatsRange;
  final ValueChanged<bool> onChangeShowStatsRange;
  final bool showEVs;
  final ValueChanged<bool> onChangeShowEVs;

  const SettingsDrawer
  (
    {
      super.key,
      required this.showStatsRange,
      required this.onChangeShowStatsRange,
      required this.showEVs,
      required this.onChangeShowEVs
    }
  );

  @override
  Widget build(BuildContext context)
  {
    return Drawer
    (
      child: SafeArea
      (
        child: SingleChildScrollView
        (
          // backgroundColor: Theme.of(context).brightness == Brightness.dark ? df.pitchBlack : df.darkSnow,
          child: Column
          (
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children:
            [
              // L'en-tête du menu
              DrawerHeader
              (
                decoration: BoxDecoration
                (
                  color: Theme.of(context).brightness == Brightness.dark ? df.pitchBlack : df.blueDarker,
                  border: Border
                  (
                    bottom: BorderSide
                    (
                      color: Theme.of(context).colorScheme.primary,
                      width: 1.0
                    )
                  ),
                ),
                child: Column
                (
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:
                  [
                    Icon
                    (
                      (Theme.of(context).brightness == Brightness.dark ? Icons.wine_bar_rounded : Icons.menu_book_rounded),
                      color: Theme.of(context).brightness == Brightness.dark ? df.red : df.snowWhite,
                      size: 40
                    ),
                    const SizedBox(height: 12),
                    Text(
                      Theme.of(context).brightness == Brightness.dark ? " Menu ? Oui menu." : "MENUUU !! ARRH !!!!",
                      style: TextStyle
                      (
                        color: Theme.of(context).brightness == Brightness.dark ? df.notSoWhite : df.snowWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),

              // Option 1 : Plages de stats
              ListTile
              (
                leading: const Icon(Icons.straighten),
                title: const Text("Afficher les plages de stats possibles"),
                trailing: btn_sw.CustomSwitch
                (
                  value: showStatsRange,
                  onChanged: onChangeShowStatsRange,
                  activeColor: df.green,
                ),
                onTap: ()
                {
                  () => onChangeShowStatsRange(!showStatsRange);
                },
              ),

              // Option 2: EVs 
              ListTile
              (
                leading: const Icon(Icons.ev_station),
                title: const Text("Afficher les EVs"),
                trailing: btn_sw.CustomSwitch
                (
                  value: showEVs,
                  onChanged: onChangeShowEVs,
                  activeColor: df.green,
                ),
                onTap: ()
                {
                  () => onChangeShowEVs(!showEVs);
                },
              ),

              // Option 3 : Help
              ListTile
              (
                leading: const Icon(Icons.help_outline),
                title: const Text("Aide"),
                trailing: const Icon(Icons.keyboard_arrow_right),
                onTap: ()
                {
                  Navigator.pop(context); // On ferme le menu
                  
                  // 2. On pousse la nouvelle page sur la pile
                  Navigator.push
                  (
                    context,
                    MaterialPageRoute
                    (
                      builder: (context) => const help.HelpScreen(),
                    ),
                  );
                },
              ),

              // Option 4 : Ko-Fi
              ListTile
              (
                // leading: const Icon(Icons.coffee, color: df.chocolat),
                leading: SizedBox
                (
                  width: 24, // On force une largeur pour que ce soit propre
                  height: 24, // On force une hauteur identique
                  child: Image.asset
                  (
                    'assets/kofi_logo.png',
                    fit: BoxFit.contain, // Pour que l'image rentre bien dans le cadre
                  ),
                ),
                title: const Text("Vous aimez l'appli ?"),
                subtitle: const Text("J'aime les chocolats chauds vous savez ? ;)"),
                subtitleTextStyle: TextStyle(fontSize: 9, color: Theme.of(context).colorScheme.onSurface),
                onTap: () {
                  Navigator.pop(context); // On ferme le menu
                  _launchCoffeeUrl(df.kofi);
                },
              ),

              // const Spacer(), // Pousse le reste tout en bas du menu. à éviter avec une listview ou un scrollview

              // Pied de page avec la version de ton appli
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Version 1.0.0",
                  style: TextStyle
                  (
                    color: Theme.of(context).brightness == Brightness.dark ? df.notSoWhite : df.blueDarker,
                    fontSize: 12,
                    fontFamily: 'monospace'
                  ),
                  textAlign: TextAlign.center,
                )
              )
            ]
          )
        )
      )
    );
  }

  // Helpers
  // 💡 Cette fonction prend l'adresse web et demande au téléphone de l'ouvrir
  Future<void> _launchCoffeeUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    
    // On vérifie si le package arrive à lancer l'URL
    if (!await url_launcher.launchUrl(url, mode: url_launcher.LaunchMode.externalApplication)) {
      throw Exception('Impossible d\'ouvrir le lien : $urlString');
    }
}

}