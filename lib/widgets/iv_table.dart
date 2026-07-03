import 'package:flutter/material.dart';
import 'package:iv_calc_app/definitions.dart' as df;

// ----- IvTable ----- //
// Widget principal, la table d'IVs diagnostic
class IvTable extends StatelessWidget
{
  final df.IvData ivData;

  const IvTable
  (
    {
      super.key,
      required this.ivData
    }
  );

  ///-------------------------------------- CONSTRUCTION --------------------------------------///
  @override
  Widget build(BuildContext context)
  {
    return Table
    (
      border: TableBorder.all
      (
        color: Theme.of(context).colorScheme.outlineVariant, 
        width: 1, 
        borderRadius: BorderRadius.circular(4),
      ),
      columnWidths: const
      {
        0: FlexColumnWidth(2),   // Statistique
        1: FlexColumnWidth(1.5), // IV Min
        2: FlexColumnWidth(1.5), // IV Max
      },
      children:
      [
        // Ligne d'En-tête (Header)
        _buildTableRow(context, ["Statistique", "IV Min", "IV Max"], isHeader: true),
        
        // Construction des autres lignes accueillant les résultats des calculs
        for (var stat in df.StatName.values)
          _buildStatRow(context, stat),
      ],
    );
  }

  ///---------------------------------- HELPERS CONSTRUCTION ----------------------------------///
  // Permet de créer les lignes du tableau et de les remplir correctement avec les valeurs données 
  TableRow _buildTableRow(BuildContext context, List<String> cells, {bool isHeader = false})
  {
    return TableRow
    (
      decoration: BoxDecoration
      (
        color: isHeader ? (Theme.of(context).brightness == Brightness.dark ? df.red.withAlpha(150) : df.blueDarker.withAlpha(200)) : Colors.transparent,
        borderRadius: isHeader ?  BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)) : BorderRadius.circular(0),
      ),
      children: cells.map((cell)
      {
        return Padding
        (
          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 6.0),
          child: Text
          (
            cell,
            textAlign: TextAlign.center,
            style: TextStyle
            (
              fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              color: isHeader ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurface,
              fontSize: isHeader ? 13 : 14,
            ),
          ),
        );
      }).toList(),
    );
  }

  // Permet de formater les données pour chaque stat
  TableRow _buildStatRow(BuildContext context, df.StatName stat)
  {
    final bool isInvalid = ivData.getFlag(stat); // on récupère le flag
    
    // on prépare le libellé propre de la stat
    final String statLabel = switch (stat)
    {
      df.StatName.pv => "Points de Vie (PV)",
      df.StatName.atk => "Attaque (Atq)",
      df.StatName.def => "Défense (Déf)",
      df.StatName.atkspe => "Attaque Spéciale (Atq. Spé.)",
      df.StatName.defspe => "Défense Spéciale (Déf. Spé.)",
      df.StatName.vit => "Vitesse (Vit)",
    };

    return _buildTableRow
    (
      context,
      [
        statLabel,
        isInvalid ? "-" : ivData.getMin(stat).toString(),
        isInvalid ? "-" : ivData.getMax(stat).toString(),
      ]
    );
  }
}


