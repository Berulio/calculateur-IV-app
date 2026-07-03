import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'definitions.dart' as df;
import 'calculation.dart' as calc;
import 'screens/drawer.dart' as drawer;
import 'widgets/calculate_button.dart' as calc_btn;
import 'widgets/iv_table.dart' as iv_table;
import 'widgets/theme_switcher.dart' as thm_sw;
import 'widgets/labeled_divider.dart' as dvd;
import 'widgets/buttons_and_switchs.dart' as btn_sw;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PokemonDatabaseApp());
}

// is the main app "myApp"
class PokemonDatabaseApp extends StatefulWidget
{
  const PokemonDatabaseApp({super.key});

  @override
  State<PokemonDatabaseApp> createState() => _PokemonDatabaseApp();
}

class _PokemonDatabaseApp extends State<PokemonDatabaseApp>
{
  ThemeMode _themeMode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Calculateur d'IV",
      theme: ThemeData // defines light theme
      (
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: df.snowWhite,
        // ColorScheme distribue les couleurs automatiquement aux composants standards
        colorScheme: const ColorScheme.light
        (
          primary: df.blue,
          secondary: df.blueAccent,
          tertiary: df.notSoWhite,
          surface: df.darkSnow,
          surfaceContainer: df.darkSnow,
          outline: df.blue,
          outlineVariant: df.blueDarker,
          onSurface: df.blueDarker,
          onPrimary: df.snowWhite
        ),
      ),

      darkTheme: ThemeData // defines dark theme
      (
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: df.pitchBlack,
        colorScheme: const ColorScheme.dark
        (
          primary: df.red,
          secondary: df.redAccent,
          tertiary: df.grey,
          surface: df.darkgrey,
          surfaceContainer: df.darkgrey,
          outline: df.red,
          outlineVariant: df.redDarker,
          onSurface: df.notSoWhite,
          onPrimary: df.notSoWhite
        ),
      ),
      themeMode: _themeMode,
      themeAnimationDuration: Duration(milliseconds: 20),

      home: MainCalculatorScreen
      (
        // ici (quand on change de thème en appuyant sur le bouton de changement) on rafraîchit l'affichage
        currentThemeMode: _themeMode,
        onThemeChanged: (newMode) {
          setState(() {
            _themeMode = newMode; // setState() permet de redessiner tout l'écran à l'exception des RepaintBoundary()
          });
        },
      ),
    );
  }
}

// l'écran principal, là où il y a le calculateur
class MainCalculatorScreen extends StatefulWidget {
  final ThemeMode currentThemeMode; // variable indiquant le thème actuel
  final ValueChanged<ThemeMode> onThemeChanged; // indicateur de changement de thème

  const MainCalculatorScreen
  (
    {
      super.key,
      required this.currentThemeMode,
      required this.onThemeChanged,
    }
  );

  @override
  State<MainCalculatorScreen> createState() => _MainCalculatorScreenState();
}

class _MainCalculatorScreenState extends State<MainCalculatorScreen> {
  Database? _database;
  Timer? _debounce; // le timer sert pour la saisie du nom du pkmn
  df.Pokemon? _selectedPokemon;
  String _selectedNature = "Bizarre"; // La nature "Bizarre" est à coefficients neutres, ce qui en fait une excellente valeur par défaut
  List<String> _suggestions = [];
  
  // Chanps de saisie pour les statistiques du pkmn à évaluer
  final _searchController = TextEditingController();
  final _currentHpController = TextEditingController();
  final _currentAtkController = TextEditingController();
  final _currentDefController = TextEditingController();
  final _currentSpatkController = TextEditingController();
  final _currentSpdefController = TextEditingController();
  final _currentVitController = TextEditingController();

  // Le champ de saisie pour le niveau du pkmn à évaluer.
  // Il est lié au slider de niveau et est mis à jour en même temps que le curseur.
  final _levelController = TextEditingController();

  // Chanps de saisie pour les EVs du pkmn à évaluer
  final _currentHpControllerEV = TextEditingController();
  final _currentAtkControllerEV = TextEditingController();
  final _currentDefControllerEV = TextEditingController();
  final _currentSpatkControllerEV = TextEditingController();
  final _currentSpdefControllerEV = TextEditingController();
  final _currentVitControllerEV = TextEditingController();


  String _resultIv = "Sélectionnez un Pokémon et entrez ses stats actuelles";
  // gros pourcentage qui sert d'appréciation globale.
  // Ne remplace pas une fine analyse. C'est juste que ça fait plaisir à ajouter.
  double _ivPercentage = 0.0; 

  double _currentLevel = 50.0; // variable permettant de récupérer le niveau du pkmn à évaluer.
  df.IvData _ivData = df.IvData(); // structure permettant de récuper les IVs et de signaler une saisie incorrecte
  
  bool _showStatsRange = false; // variable servant à enregistrer l'état d'activation de l'option "montrer les plages de stats"
  bool _showEvs = false; // variable servant à enregistrer l'état d'activation de l'option "afficher les EVs" afin de les saisir manuellement

  @override
  void initState() {
    super.initState();
    _initDatabase();
    _levelController.text = "50";
  }

  // Initialisation et copie de la db SQLite depuis les Assets
  // Il faut cela dit disposer du format de db adéquat. Voir mon Github.
  Future<void> _initDatabase() async {
    var databasesPath = await getDatabasesPath();
    var path = join(databasesPath, "pkmn.db");

    // Vérifie si la BDD existe déjà localement sur le téléphone
    var exists = await databaseExists(path);

    if (!exists) {
      // print("📦 Copie de la base de données depuis les assets..."); // wolf: remplacer les prints
      try {
        await Directory(dirname(path)).create(recursive: true);
      } catch (_) {}
      
      // Lire le fichier depuis les assets du package
      ByteData data = await rootBundle.load(join("assets", "pkmn.db"));
      List<int> bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      
      // Écrire le fichier sur le stockage de l'appareil
      await File(path).writeAsBytes(bytes, flush: true);
    } else {
      // print("✅ Base de données déjà existante sur l'appareil."); // wolf: print
    }

    // Ouvrir la base de données
    _database = await openDatabase(path, readOnly: true);
  }

  // Recherche en temps réel pour l'autocomplétion
  Future<void> _searchPokemon(String query) async {
    if (_database == null || query.isEmpty) {
      setState(() => _suggestions = []);
      return;
    }

    // Requête SQL de recherche par nom (insensible à la casse)
    final List<Map<String, dynamic>> maps = await _database!.query(
      'pkmn_table',
      columns: ['nom'],
      where: 'nom LIKE ?',
      whereArgs: ['$query%'],
      limit: 5, // maximum 5 pkmn suggérés après que l'on tape
    );

    setState(() {
      _suggestions = List.generate(maps.length, (i) => maps[i]['nom'] as String);
    });
  }

  // Charger le Pokémon sélectionné depuis la BDD
  Future<void> _selectPokemon(String name) async {
    if (_database == null) return;

    final List<Map<String, dynamic>> maps = await _database!.query(
      'pkmn_table',
      where: 'nom = ?',
      whereArgs: [name],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      setState(() {
        _selectedPokemon = df.Pokemon.fromMap(maps.first);
        _searchController.text = name;
        _suggestions = [];
        _resultIv = "Stats de base chargées ! Entrez maintenant ses stats !";
      });
    }
  }

  // Fonction quand on bouge le Slider -> Met à jour le texte
  void _onSliderChanged(double newValue) {
    setState(() {
      _currentLevel = newValue;

      // On convertit le double en int pour ne pas afficher "50.0"
      _levelController.text = newValue.toInt().toString();
    });
  }

  // 3. Fonction quand on tape du texte -> Met à jour le Slider
  void _onTextChanged(String text) {
    final int? parsedLevel = int.tryParse(text);
    
    if (parsedLevel != null && parsedLevel >= 1 && parsedLevel <= 100) {
      setState(() {
        _currentLevel = parsedLevel.toDouble();
      });
    }
  }

  void _onSearchChanged(String query) {
    // 1. Si l'utilisateur tape une nouvelle lettre avant la fin des 300ms,
    // on annule le compte à rebours précédent.
    // Le compte à rebours sert à ne pas exécuter la fonction de recherche en permanence.
    // On laisse un délai de saisie entre chaque frappe, autrement cela fait juste lagger l'appli.
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // 2. On lance un nouveau compte à rebours de 300 millisecondes
    _debounce = Timer(const Duration(milliseconds: 300), () {
      // 3. Ce code ne s'exécutera QUE si l'utilisateur a arrêté de taper !
      _searchPokemon(query);
    });
  }

  // helper pour récupérer les valeurs dans les champs de saisie.
  // J'ai groupé la fonction getter pour les stats et les EVs en mettant un booléen
  // pour contrôler ce que je veux récupérer.
  TextEditingController _getControllerFor(df.StatName stat, {bool getForEVS = false})
  {
    if (!getForEVS)
    {
      return switch (stat) {
        df.StatName.pv => _currentHpController,
        df.StatName.atk => _currentAtkController,
        df.StatName.def => _currentDefController,
        df.StatName.atkspe => _currentSpatkController,
        df.StatName.defspe => _currentSpdefController,
        df.StatName.vit => _currentVitController,
      };
    }
    else
    {
      return switch (stat) {
        df.StatName.pv => _currentHpControllerEV,
        df.StatName.atk => _currentAtkControllerEV,
        df.StatName.def => _currentDefControllerEV,
        df.StatName.atkspe => _currentSpatkControllerEV,
        df.StatName.defspe => _currentSpdefControllerEV,
        df.StatName.vit => _currentVitControllerEV,
      };
    }
  }

  // helper for calculateIv
  df.IvData calculerTout(df.IvData oldData, int lvl, Map<df.StatName, int> inputStat, df.Pokemon pokemon, String nature, Map<df.StatName, int> inputEVs, bool showEvs)
  {
    // On crée une copie locale pour travailler
    df.IvData workingData = oldData;

    for (var sname in df.StatName.values)
    {
      final (int, bool) resultLo;
      final (int, bool) resultHi;

      // on choisit quelles fonctions appeler selon la stat passée en argument.
      // Les PVs ont une formule différente et ne dépendent pas de la nature du pkmn.
      if (sname == df.StatName.pv)
      {
        resultLo = calc.hpCalLoIV(lvl: lvl, hp: inputStat[sname]!, bhp: pokemon.stats[sname]!, sname: sname, ev: showEvs ? inputEVs[sname]! : 0);
        resultHi = calc.hpCalHiIV(lvl: lvl, hp: inputStat[sname]!, bhp: pokemon.stats[sname]!, isOutOfBounds: resultLo.$2, sname: sname, ivLo: resultLo.$1, ev: showEvs ? inputEVs[sname]! : 0);
      }
      else
      {
        resultLo = calc.statCalLoIV(lvl: lvl, stat: inputStat[sname]!, bstat: pokemon.stats[sname]!, nat: df.catalogNature[nature]!.getCoefficient(sname), sname: sname, ev: showEvs ? inputEVs[sname]! : 0);
        resultHi = calc.statCalHiIV(lvl: lvl, stat: inputStat[sname]!, bstat: pokemon.stats[sname]!, nat: df.catalogNature[nature]!.getCoefficient(sname), isOutOfBounds: resultLo.$2, sname: sname, ivLo: resultLo.$1, ev: showEvs ? inputEVs[sname]! : 0);
      }
      // On met à jour les données dans la copie que l'on va retourner pour assignation
      workingData = workingData.copyWith
      (
        stat: sname,
        newMin: resultLo.$1,
        newMax: resultHi.$1,
        newFlag: resultHi.$2,
      );
    }
    return workingData;
  }

  void _calculateIv()
  {
    if (_selectedPokemon == null) {
      setState(() => _resultIv = "❌ Veuillez d'abord choisir un Pokémon.");
      return;
    }

    setState(()
    {
      // Récupération des stats saisies par l'utilisateur
      final Map<df.StatName, int> inputFields = 
      {
        for (var stat in df.StatName.values)
          stat: int.tryParse(_getControllerFor(stat).text) ?? 0 // 0 est la valeur par défaut
      };

      // Récupération des EVs saisis par l'utilisateur
      final Map<df.StatName, int> inputFieldsEVs = 
      {
        for (var stat in df.StatName.values)
          stat: int.tryParse(_getControllerFor(stat, getForEVS: true).text) ?? 0 // 0 est la valeur par défaut
      };

      // big calculs ici avec le module calculation.dart
      _ivData = calculerTout(_ivData, _currentLevel.toInt(), inputFields, _selectedPokemon!, _selectedNature, inputFieldsEVs, _showEvs);

      final double percentage = (_ivData.getTotalMax() / (31*6)) * 100;

      _ivPercentage = percentage;
      
      // Les seuils choisis pour les appréciations sont totalement arbitraires.
      String appreciation = "";
      if (percentage == 100) {appreciation = "🔥 PARFAIT ! Un spécimen légendaire.";}
      else if (percentage >= 85) {appreciation = "✨ Stat de combat exceptionnelle !";}
      else if (percentage >= 65) {appreciation = "👍 Bon potentiel général.";}
      else if (percentage >= 50) {appreciation = "🧐 Plutôt moyen.";}
      else if (percentage > 30) {appreciation = "🫤 Pas incroyable...";}
      else {appreciation = "😭 Le pauvre n'a pas été béni par la nature !";}

      // Warning pour un pkmn de niveau 1 où les arrondis sur les stats mènent à une imprécision des calculs.
      if (_currentLevel == 1) {appreciation = "$appreciation\n⚠️ Le pokémon est au niveau 1, l'évaluation de ses IVs n'est pas super fiable.";}

      _resultIv = "$appreciation\n\n";
    });
  }

  ////////////////////////////////////////////////////////////////////////////////////////////////
  ///-------------------------------------- CONSTRUCTION --------------------------------------///
  ////////////////////////////////////////////////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context)
  {
    // On récupère la hauteur totale de l'écran de l'appareil
    final double screenHeight = MediaQuery.sizeOf(context).height;
    return Scaffold
    (
      // On attache le menu des paramètres au Scaffold (menu burger)
      drawer: drawer.SettingsDrawer
      (
        showStatsRange: _showStatsRange,
        onChangeShowStatsRange: (newValue) {setState(() {_showStatsRange = newValue;});},
        showEVs: _showEvs,
        onChangeShowEVs: (newValue) {setState(() {_showEvs = newValue;});},
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack
      (
        children:
        [
          // ----- Calque 1 : calculateur ----- //
          Positioned.fill
          (
            child: SingleChildScrollView
            (
              // /!\ TRÈS IMPORTANT : On met un gros padding en haut pour que le contenu 
              // initial ne commence pas CACHÉ sous les boutons flottants du calque 2.
              padding: EdgeInsets.only
              (
                top: MediaQuery.paddingOf(context).top + 80, // Safe Area + hauteur boutons
                left: 16.0,
                right: 16.0,
                bottom: 24.0,
              ),
              child: Column
              (
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children:
                [
                  // ----- BARRE DE RECHERCHE ----- //
                  TextField
                  (
                    controller: _searchController,
                    decoration: const InputDecoration
                    (
                      labelText: "Rechercher un Pokémon...",
                      prefixIcon: Icon(Icons.search), // icône de loupe
                      border: OutlineInputBorder(),
                    ),
                    onChanged: _onSearchChanged,
                  ),
                  
                  // ----- LISTE DES SUGGESTIONS ----- //
                  if (_suggestions.isNotEmpty)
                    ListView.builder
                    (
                      shrinkWrap: true, // pour que la liste ne prenne que la place dont elle a besoin et non tout l'écran
                      physics: const NeverScrollableScrollPhysics(), // on ne peut pas scroller dans la liste de suggestions
                      itemCount: _suggestions.length,
                      itemBuilder: (context, index)
                      {
                        return ListTile(
                          title: Text(_suggestions[index]),
                          onTap: () => _selectPokemon(_suggestions[index]),
                        );
                      },
                    ),
                    
                  const SizedBox(height: 20),

                  // ----- CHAMPS DE TEXTE - IVs ----- //
                  Column
                  (
                    children:
                    [
                      Row
                      (
                        children:
                        [
                          Expanded(child: _buildInputStat("PV", _currentHpController, _showStatsRange, df.StatName.pv, _selectedPokemon, _currentLevel.toInt(), _selectedNature)),
                          const SizedBox(width: 10),
                          Expanded(child: _buildInputStat("Attaque", _currentAtkController, _showStatsRange, df.StatName.atk, _selectedPokemon, _currentLevel.toInt(), _selectedNature)),
                          const SizedBox(width: 10),
                          Expanded(child: _buildInputStat("Défense", _currentDefController, _showStatsRange, df.StatName.def, _selectedPokemon, _currentLevel.toInt(), _selectedNature)),
                        ]
                      ),
                      const SizedBox(height: 10), // un peu d'espacement quand même
                      Row
                      (
                        children:
                        [
                          Expanded(child: _buildInputStat("Atq. Spé.", _currentSpatkController, _showStatsRange, df.StatName.atkspe, _selectedPokemon, _currentLevel.toInt(), _selectedNature)),
                          const SizedBox(width: 10),
                          Expanded(child: _buildInputStat("Déf. Spé.", _currentSpdefController, _showStatsRange, df.StatName.defspe, _selectedPokemon, _currentLevel.toInt(), _selectedNature)),
                          const SizedBox(width: 10),
                          Expanded(child: _buildInputStat("Vitesse", _currentVitController, _showStatsRange, df.StatName.vit, _selectedPokemon, _currentLevel.toInt(), _selectedNature)),
                        ]
                      )
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ----- CHAMPS DE TEXTE - EVs ----- //
                  if (_showEvs) ... // Le if s'applique à tous les widgets dans le bloc du if. Oui la syntaxe est cheloue on n'utilise pas d'accolades dans les widgets. 
                  [
                    Column
                    (
                      children:
                      [
                        const dvd.LabeledDivider(label: "EVs"),
                        const SizedBox(height: 10),
                        Row
                        (
                          children:
                          [
                            Expanded(child: _buildInputEV("PV", _currentHpControllerEV)),
                            const SizedBox(width: 10),
                            Expanded(child: _buildInputEV("Attaque", _currentAtkControllerEV)),
                            const SizedBox(width: 10),
                            Expanded(child: _buildInputEV("Défense", _currentDefControllerEV)),
                          ]
                        ),
                        const SizedBox(height: 10),
                        Row
                        (
                          children:
                          [
                            Expanded(child: _buildInputEV("Atq. Spé.", _currentSpatkControllerEV)),
                            const SizedBox(width: 10),
                            Expanded(child: _buildInputEV("Déf. Spé.", _currentSpdefControllerEV)),
                            const SizedBox(width: 10),
                            Expanded(child: _buildInputEV("Vitesse", _currentVitControllerEV)),
                          ]
                        ),
                        const SizedBox(height: 20)
                      ],
                    ),
                  ],

                  // ----- NIVEAU (SLIDER + TEXTFIELD) ----- //
                  Card // permet d'envelopper visuellement l'ensemble slider + textfield pour créer un ensemble visuel cohérent
                  (
                    child: Padding
                    (
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                      child: Row
                      (
                        children:
                        [
                          const Text("Niveau :", style: TextStyle(fontWeight: FontWeight.bold)),
                          Expanded // Le Slider prend le max d'espace dispo sur la ligne
                          (
                            child: RepaintBoundary // on ne repeint que le slider, inutile de repeindre tout l'écran
                            (
                              child: Slider
                              (
                                value: _currentLevel,
                                min: 1.0,
                                max: 100.0,
                                divisions: 99, // Un cran par niveau. L'animation pourrait sembler saccadée, mais parce que le curseur se déplace par pas de 1
                                label: _currentLevel.toInt().toString(),
                                inactiveColor: Theme.of(context).colorScheme.tertiary,
                                onChanged: _onSliderChanged, // appel à la fonction miroir: Quand on bnouge le slider, la boite de texte s'ajuste automatiquement
                              ),
                            ),
                          ),
                          
                          // La boîte de texte compacte à droite
                          SizedBox
                          (
                            width: 60,
                            child: TextField
                            (
                              controller: _levelController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              decoration: const InputDecoration
                              (
                                contentPadding: EdgeInsets.symmetric(vertical: 8),
                                border: OutlineInputBorder(),
                              ),
                              onChanged: _onTextChanged, // Rappel de la fonction miroir: quand on modifie la boite de texte, le slider s'ajuste à la bonne position
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // ----- NATURES ----- //
                  DropdownMenu<String>
                  (
                    initialSelection: _selectedNature,
                    label: const Text('Nature du Pokémon'),
                    expandedInsets: EdgeInsets.zero, // Pour qu'il prenne toute la largeur disponible
                    enableSearch: true,              // permet de TAPER pour chercher. Fonstion surtout pratique si on a un clavier.
                    enableFilter: true,              // Filtre la liste pendant la frappe.
                    menuHeight: screenHeight * 0.65, // que le menu déroulant n'occupe que 65% de l'écran, parce que tout l'écran c'est chiant.
                    
                    // On transforme notre enum en une liste d'éléments sélectionnables
                    dropdownMenuEntries: df.catalogNature.keys.map((String natureName)
                    {
                      return DropdownMenuEntry<String>
                      (
                        value: natureName,
                        label: natureName,
                      );
                    }).toList(),
                    // Quand l'utilisateur sélectionne une nature
                    onSelected: (String? newValue) {setState(() {_selectedNature = newValue!;});},
                  ),

                  const SizedBox(height: 15),

                  // ----- BOUTON CALCULER :D ----- //
                  calc_btn.AnimatedCalculateButton(onPressed: _calculateIv),
                  const SizedBox(height: 25),

                  // ----- AFFICHAGE PRINCIPAL : PKMN SELECTIONNÉ + TABLE DES IVs ----- //
                  if (_selectedPokemon != null) ...
                  [
                    Card
                    (
                      borderOnForeground: true,
                      shape: RoundedRectangleBorder
                      (
                        side: BorderSide
                        (
                          color: Theme.of(context).colorScheme.primary,
                          width: 1.5
                        ),
                        borderRadius: BorderRadius.circular(8)
                      ),
                      child: Padding
                      (
                        padding: const EdgeInsets.all(12.0),
                        child: Column
                        (
                          children:
                          [
                            Text
                            (
                              _selectedPokemon!.nom.toUpperCase(),
                              style: TextStyle
                              (
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary
                              ),
                            ),
                            const SizedBox(height: 8),
                            // --- TABLEAU DES IVs --- //
                            iv_table.IvTable(ivData: _ivData)
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ----- LE POURCENTAGE ENORME EN BAS POUR LE LOL ----- //
                  Card
                  (
                    elevation: 2,
                    child: Padding
                    (
                      padding: const EdgeInsets.all(16.0),
                      child: Column
                      (
                        children:
                        [
                          Text
                          (
                            "${_ivPercentage.toStringAsFixed(1)} %",
                            style: TextStyle
                            (
                              fontSize: 44, 
                              fontWeight: FontWeight.bold, 
                              color: Theme.of(context).brightness == Brightness.dark ?
                              (_ivPercentage == 100 ? Colors.amber : (_ivPercentage >= 65 ? df.green : (_ivPercentage <= 30 ? df.redAccent : df.notSoWhite))) : 
                              (_ivPercentage == 100 ? df.darkgold : (_ivPercentage >= 65 ? df.green : (_ivPercentage <= 30 ? df.redLighter : df.blue))),
                            ),
                          ),
                          Divider (color: Theme.of(context).colorScheme.tertiary),
                          const SizedBox(height: 10),
                          Text
                          (
                            _resultIv,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 14, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          // Calque 2 (premier plan) : boutons de fonction
          Positioned
          (
            top: MediaQuery.paddingOf(context).top + 8, // Respecte le Safe Area
            left: 12,
            right: 12,
            child: Row
            (
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children:
              [
                // ----- MENU BURGER ----- //
                btn_sw.CircularFloatingButton(
                  child: Builder
                  (
                    builder: (subContext) => IconButton
                    (
                      icon: Icon(Icons.fastfood_rounded, size: 24, color: Theme.of(context).colorScheme.onSurface),
                      onPressed: () => Scaffold.of(subContext).openDrawer(),
                    ),
                  ),
                ),

                // ----- BOUTON THEME ----- //
                btn_sw.CircularFloatingButton
                (
                  child: thm_sw.ThemeSwitcher
                  (
                    currentThemeMode: widget.currentThemeMode,
                    onThemeChanged: widget.onThemeChanged,
                  ),
                ),
              ],
            ),
          ),
        ]
      ),
    );
  }

  ////////////////////////////////////////////////////////////////////////////////////////////////
  ///---------------------------------- HELPERS CONSTRUCTION ----------------------------------///
  ////////////////////////////////////////////////////////////////////////////////////////////////

  // Helper pour construire les boites de texte pour la saisie des stats
  Widget _buildInputStat(String label, TextEditingController controller, bool showStatsRange, df.StatName sname, df.Pokemon? pokemon, int lvl, String nat) {
    return TextField
    (
      controller: controller,
      keyboardType: TextInputType.number, // appel du pavé numérique, normalement on ne peut pas saisir de lettres ou de nombres négatifs
      textInputAction: TextInputAction.next, // Transforme la touche du pavé numérique appelé (keyboard type au-dessus) "Entrée" en "Suivant"
      textAlign: TextAlign.center,
      decoration: InputDecoration
      (
        labelText: label,
        labelStyle: const TextStyle(fontSize: 11),
        helperText: (showStatsRange && (_selectedPokemon != null) ? formatRange(pokemon, lvl, sname, nat) : null),
        helperStyle: const TextStyle(fontSize: 9),
        border: const OutlineInputBorder(),
      ),
    );
  }

  // Helper pour construire les boites de texte pour la saisie des EVs
  Widget _buildInputEV(String label, TextEditingController controller)
  {
    return TextField
    (
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      textAlign: TextAlign.center,
      decoration: InputDecoration
      (
        labelText: label,
        labelStyle: const TextStyle(fontSize: 11),
        border: const OutlineInputBorder(),
      ),
    );
  }

  // Helper pour formatter les plages de stats si l'option "afficher les plages de stats" est activée
  String formatRange(df.Pokemon? pokemon, int lvl, df.StatName sname, String nat)
  {
    final String strRange;
    final int minStat, maxStat;

    if (pokemon != null)
    {
      if (sname == df.StatName.pv)
      {
        minStat = calc.hpCal(iv: 0, bhp: pokemon.stats[sname]!, lvl: lvl);
        maxStat = calc.hpCal(iv: 31, bhp: pokemon.stats[sname]!, lvl: lvl);
      }
      else
      {
        minStat = calc.statCal(iv: 0, bhp: pokemon.stats[sname]!, lvl: lvl, nat: df.catalogNature[nat]!.getCoefficient(sname));
        maxStat = calc.statCal(iv: 31, bhp: pokemon.stats[sname]!, lvl: lvl, nat: df.catalogNature[nat]!.getCoefficient(sname));
      }
      strRange = "$minStat - $maxStat";
    }
    else {strRange = "";}
    return strRange;
  }
}