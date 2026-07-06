// Constants and definitions.

import 'package:flutter/material.dart';

////////////////////////////////// CONSTANTS //////////////////////////////////
const String dbPath = 'data';
const String dbName = 'pkmn.db';
const int versionMajor = 1;
const int versionMinor = 0;
const int versionFix = 1;
const String version = "$versionMajor.$versionMinor.$versionFix";
const String kofi = "https://ko-fi.com/aresberulio";
const String kofiLogo = "assets/kofi_logo.png";


// ----- Colors ----- //
const Color snowWhite = Color.fromRGBO(250, 250, 255, 1.0);
const Color darkSnow = Color.fromRGBO(240, 240, 245, 1.0);
const Color notSoWhite = Color.fromRGBO(200, 200, 200, 1.0);
const Color grey = Color.fromRGBO(50, 50, 50, 1.0);
const Color darkgrey = Color.fromRGBO(15, 15, 15, 1.0);
const Color pitchBlack = Color.fromRGBO(0, 0, 0, 1.0);

const Color red = Color.fromRGBO(150, 20, 20, 1.0);
const Color redAccent = Color.fromRGBO(185, 40, 40, 1.0);
const Color redLighter = Color.fromRGBO(210, 60, 60, 1.0);
const Color redDarker = Color.fromRGBO(100, 10, 10, 1.0);

const Color green = Color.fromRGBO(20, 200, 20, 1.0);
const Color darkGreen = Color.fromRGBO(20, 150, 20, 1.0);

const Color darkgold = Color.fromRGBO(210, 140, 0, 1.0);

const Color blue = Color.fromRGBO(0, 130, 190, 1.0);
const Color blueAccent = Color.fromRGBO(0, 155, 215, 1.0);
const Color blueDarker = Color.fromRGBO(0, 100, 160, 1.0);

const Color chocolat = Color.fromRGBO(175, 100, 60, 1.0);

////////////////////////////////// ENUMERATES //////////////////////////////////
enum StatName
{
  pv,
  atk,
  def,
  atkspe,
  defspe,
  vit
}

////////////////////////////////// MAPS //////////////////////////////////
const Map<String, Nature> catalogNature = {
  "Assuré" : Nature(multipliers: {StatName.atk: 0.9, StatName.def: 1.1}),
  "Bizarre": Nature(multipliers: {}), // Neutre
  "Brave"  : Nature(multipliers: {StatName.atk: 1.1, StatName.vit: 0.9}),
  "Calme"  : Nature(multipliers: {StatName.atk: 0.9, StatName.defspe: 1.1}),
  "Discret": Nature(multipliers: {StatName.atkspe: 1.1, StatName.vit: 0.9}),
  "Docile" : Nature(multipliers: {}), // Neutre
  "Doux"   : Nature(multipliers: {StatName.def: 0.9, StatName.atkspe: 1.1}),
  "Foufou" : Nature(multipliers: {StatName.atkspe: 1.1, StatName.defspe: 0.9}),
  "Gentil" : Nature(multipliers: {StatName.def: 0.9, StatName.defspe: 1.1}),
  "Hardi"  : Nature(multipliers: {}), // Neutre
  "Jovial" : Nature(multipliers: {StatName.atkspe: 0.9, StatName.vit: 1.1}),
  "Lâche"  : Nature(multipliers: {StatName.def: 1.1, StatName.defspe: 0.9}),
  "Malin"  : Nature(multipliers: {StatName.def: 1.1, StatName.atkspe: 0.9}),
  "Malpoli": Nature(multipliers: {StatName.defspe: 1.1, StatName.vit: 0.9}),
  "Mauvais": Nature(multipliers: {StatName.atk: 1.1, StatName.defspe: 0.9}),
  "Modeste": Nature(multipliers: {StatName.atk: 0.9, StatName.atkspe: 1.1}),
  "Naïf"   : Nature(multipliers: {StatName.defspe: 0.9, StatName.vit: 1.1}),
  "Pressé" : Nature(multipliers: {StatName.def: 0.9, StatName.vit: 1.1}),
  "Prudent": Nature(multipliers: {StatName.atkspe: 0.9, StatName.defspe: 1.1}),
  "Pudique": Nature(multipliers: {}), // Neutre
  "Relax"  : Nature(multipliers: {StatName.def: 1.1, StatName.vit: 0.9}),
  "Rigide" : Nature(multipliers: {StatName.atk: 1.1, StatName.atkspe: 0.9}),
  "Sérieux": Nature(multipliers: {}), // Neutre
  "Solo"   : Nature(multipliers: {StatName.atk: 1.1, StatName.def: 0.9}),
  "Timide" : Nature(multipliers: {StatName.atk: 0.9, StatName.vit: 1.1})
};

////////////////////////////////// CLASSES //////////////////////////////////
class IvData
{
  // double maps for secure inputs. Albeit a bit heavy to type...
  // underscores on attributes make them private.
  final Map<StatName, int> _ivsMin;
  final Map<StatName, int> _ivsMax;
  final Map<StatName, bool> _flags;

  // HOLY LA SYNTAXE POSSÉDÉE!
  // mais explication: les accolades servent à créer des paramètres nommés.
  //Sans eux on aurait simplement des paramètres positionnels et bon... bah tant qu'à faire du code magnifique... 
  IvData({Map<StatName, int>? minValues, Map<StatName, int>? maxValues, Map<StatName, bool>? flagsValues}) :
    _ivsMin = minValues ?? { for (var v in StatName.values) v: 0 },
    _ivsMax = maxValues ?? { for (var v in StatName.values) v: 31 },
    _flags = flagsValues ?? {for (var v in StatName.values) v : false};

  // LA MAGIE DART : Des getters avec l'opérateur "operator []"
  // Ça te permet d'écrire "monInstance.getMin(StatName.pv)" et de récupérer un 'int' NON-NULLABLE !
  int getMin(StatName stat) => _ivsMin[stat] ?? 0;
  int getMax(StatName stat) => _ivsMax[stat] ?? 31;
  bool getFlag(StatName stat) => _flags[stat] ?? false;
  // blbl.fold(0, ...) commence à zéro et parcourt chaque valeur en l'ajoutant à la somme accumulée.
  // fold suit le pattern suivant: maListe.fold(valeurInitiale, (accumulateur, elementCourant) => ...);
  int getTotalMax() => _ivsMax.values.fold(0, (somme, valeur) => somme + valeur);

  // 4. Ta méthode de modification propre (copyWith) qui recrée l'objet pour Flutter
  IvData copyWith({StatName? stat, int? newMin, int? newMax, bool? newFlag})
  {
    // On copie les anciennes maps pour ne pas faire de partage de pointeur foireux
    final Map<StatName, int> updatedMin = Map.from(_ivsMin);
    final Map<StatName, int> updatedMax = Map.from(_ivsMax);
    final Map<StatName, bool> updatedFlags = Map.from(_flags);

    if (stat != null) {
      if (newMin != null) updatedMin[stat] = newMin;
      if (newMax != null) updatedMax[stat] = newMax;
      if (newFlag != null) {updatedFlags[stat] = newFlag;}
    }
    return IvData(minValues: updatedMin, maxValues: updatedMax, flagsValues: updatedFlags);
  }
}

class Pokemon
{
  final int id;
  final String nom;
  
  // 💡 L'astuce est ici : On stocke les stats dans une Map indexée par l'enum !
  final Map<StatName, int> stats;

  Pokemon
  (
    {
    required this.id,
    required this.nom,
    required this.stats,
    }
  );

  // 🚀 Le cloneur du Pokémon entier
  Pokemon copyWith({Map<StatName, int>? newStats}) {
    return Pokemon
    (
      id: id,
      nom: nom,
      stats: newStats ?? stats,
    );
  }

  // Factory mis à jour pour convertir ta ligne SQL
  factory Pokemon.fromMap(Map<String, dynamic> map) 
  {
    return Pokemon(
      id: map['id'] ?? 0,
      nom: map['nom'] ?? 'Inconnu',
      stats:
      {
        StatName.pv: map['pv'] ?? 0,
        StatName.atk: map['atk'] ?? 0,
        StatName.def: map['def'] ?? 0,
        StatName.atkspe: map['atkspe'] ?? 0,
        StatName.defspe: map['defspe'] ?? 0,
        StatName.vit: map['vit'] ?? 0,
      },
    );
  }
}

class Nature {
  final Map<StatName, double> multipliers;

  const Nature({required this.multipliers});

  //=============================== class methods ===============================
  double getCoefficient(StatName stat) {
    // Si la stat n'est pas modifiée par la nature, elle vaut 1.0 par défaut ! 🛡️
    return multipliers[stat] ?? 1.0;
  }
}