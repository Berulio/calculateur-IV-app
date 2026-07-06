import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context)
  {
    return Scaffold
    (
      appBar: AppBar(title: const Text("Aide & FAQ")), // La flèche de retour apparaît automatiquement !
      body: SingleChildScrollView
      (
        padding: const EdgeInsets.all(16.0),
        child: Column
        (
          crossAxisAlignment: CrossAxisAlignment.start,
          children:
          [
            Text
            (
              "Foire Aux Questions",
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // Question 1
            ExpansionTile
            (
              leading: Icon(Icons.light_mode, color: Colors.grey),
              title: Text("Comment passer en thème système ?"),
              children:
              [
                Padding
                (
                  padding: EdgeInsets.all(16.0),
                  child: Text("Il faut maintenir l'icône de changement de thème :\n☀️ = thème clair\n🌙 = thème sombre\n🅰️ = automatique (suit les préférences du système)\nPar défaut l'appli est réglée sur la sélection automatique."),
                ),
              ],
            ),

            // Question 2
            const ExpansionTile
            (
              leading: Icon(Icons.wifi_off, color: Colors.grey),
              title: Text("L'application fonctionne-t-elle hors ligne ?"),
              children:
              [
                Padding
                (
                  padding: EdgeInsets.all(16.0),
                  child: Text("Oui. Une fois que l'appli est installée il n'y a pas besoin de connexion pour l'utiliser ou quoique ce soit d'autre...\nExcepté pour télécharger une nouvelle version ou faire une mise à jour bien sûr."),
                ),
              ],
            ),

            // Question 3
            const ExpansionTile
            (
              leading: Icon(Icons.analytics, color: Colors.grey),
              title: Text("D'où viennent les données ?"),
              children:
              [
                Padding
                (
                  padding: EdgeInsets.all(16.0),
                  child: Text("De PokeAPI.\nQuant aux formules de calcul elles sont trouvables sur Pokepedia.\nUn grand merci au prof de maths sur Reddit qui a potassé les formules d'IV et les a ajustées pour avoir les bons arrondis."),
                ),
              ],
            ),

            // Question 4
            const ExpansionTile
            (
              leading: Icon(Icons.language, color: Colors.grey),
              title: Text("Y aura-t-il d'autres langues supportées ?"),
              children:
              [
                Padding
                (
                  padding: EdgeInsets.all(16.0),
                  child: Text("Je ne sais pas. Je trouve qu'il existe assez de calculateurs en anglais déjà.\nPour les autres langues, cela pourrait être envisageable si jamais il y a de la demande."),
                ),
              ],
            ),

            // Question 5
            const ExpansionTile
            (
              leading: Icon(Icons.videogame_asset, color: Colors.grey),
              title: Text("Quels jeux sont supportés ? Et y aura-t-il d'autres jeux supportés dans le futur ?"),
              children:
              [
                Padding
                (
                  padding: EdgeInsets.all(16.0),
                  child: Text("Pour l'instant tous les jeux à partir de la 3ème génération jusqu'à la 9ème.\nJe pense que l'appli pourra être mise à jour dès qu'une nouvelle génération sortira.\nQuant aux autres jeux, oui je pourrais y réfléchir."),
                ),
              ],
            ),
            
            // Question 6
            const ExpansionTile
            (
              leading: Icon(Icons.bolt, color: Colors.grey),
              title: Text("Où sont les formes spéciales comme les méga-évolutions ?"),
              children:
              [
                Padding
                (
                  padding: EdgeInsets.all(16.0),
                  child: Text("Absentes.\nInitialement j'avais créé ce calculateur pour moi, lorsque je capturais un pokémon sauvage, et je pense que l'on ne capture pas de formes spéciales dans la nature comme ça.\nJe n'avais même pas prévu de mettre les EVs, mais puisqu'ils étaient déjà dans les formules, alors autant les mettre. Je pourrai me pencher sur l'ajout des formes spéciales dans le futur."),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}