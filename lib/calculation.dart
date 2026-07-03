// Calculations functions

import "definitions.dart" as df;

//////////////////////////////////////////// FUNCTIONS ////////////////////////////////////////////
// There are no magic numbers. These are the actual formulas
(int, bool) hpCalLoIV({required int lvl, required int hp, required int bhp, int ev = 0, required df.StatName sname})
{
  bool flag = false;
  int iv = ((hp-lvl-10)*(100/lvl)-(ev/4).floor()-(2*bhp)).ceil();

  // Que fait ce bloc de code ? 
  // Si lvl du pkmn != 1 alors je vais vérifier si son IV (plage basse) est dans la plage 0-31.
  // Si oui, alors le flag sera mis à False (donc is NOT out of bounds), si l'IV sort de la plage
  // alors le flag sera mis à true (donc oui, is out of bounds).
  // Dans le cas d'un pkmn niveau 1 les stats n'ont parfois pas assez de variations observables
  // donc il se peut que le calcul d'IV le mette out of bounds de toute manière... Donc pour la
  // plage d'IV basse j'ai décidé de fixer à false le flag.
  // La variation de l'état du flag se fera donc en fonction de l'IV haute.
  if (lvl != 1) {flag = boundChk(iv);}

  return (iv < 0 ? 0 : (iv > 31 ? 31 : iv), flag);
}

(int, bool) hpCalHiIV({required int lvl, required int hp, required int bhp, int ev = 0, required bool isOutOfBounds, required df.StatName sname, required int ivLo})
{
  bool flag = false;
  int iv = ((hp-lvl-10+1)*(100/lvl)-(ev/4).floor()-(2*bhp)-1).ceil();

  // Pour continuer sur les explications du flag pour un pkmn niveau 1, on va vérifier si les 2 plages (haute et basse)
  // débordent du même côté (cela voudra dire que l'on a alors saisi des stats incorrectes, par exemple les 2 bornes
  // donnent toutes les deux 31+ ou 0-). Normalement un pkmn de niveau 1 avec une stat qui varie très peu (du coup une
  // possibilité de valeur commem Carapuce atk = 6 pour une nature à coef neutre sur l'atk) peut avoir un calcul d'IV qui
  // donne -54 et 51, et ce sera ok puisqu'on aura une borne à 0 et l'autre à 31.
  // Si par exemple on saisit atk = 7, le calcul donnera par exemple la borne basse à 38 et la borne haute à 76. Dans ce cas
  // les deux bornes seront hardcap à 31, et ce n'est pas bon, la stat saisie est invalide.
  // Pour un pkmn qui n'est pas au niveau 1, le calcul s'effectue normalement et on prend en compte la valeur du flag lors
  // du calcul de la plage basse. Si dans les deux cas on obtient True, c'est qu'on a saisi nawak --> stat invalide.
  // Remarque: pour calculer les IVs des PV il n'y a nul besoin de la Nature du pkmn. Les coefs modificateurs d'une nature
  // sont surtout existants sur les autres stats. La nature d'un pkmn n'influence pas ses PVs.
  if (lvl != 1) {flag = isOutOfBounds && boundChk(iv);}
  else
  {
    if ((ivLo == 0 && iv <= 0) || (ivLo == 31 && iv >= 31)) {flag = true;}
  }
  return (iv < 0 ? 0 : (iv > 31 ? 31 : iv), flag);
}

(int, bool) statCalLoIV({required int lvl, required int stat, required int bstat, required double nat, int ev = 0, required df.StatName sname})
{
  bool flag = false;
  int iv = ((stat/nat - 5).ceil()*100/lvl-(ev/4).floor()-2*bstat).ceil();

  // Comme les attributs de la classe IvData sont "final" on ne peut pas écrire dedans avec un isOutOfBounds = true. Non.
  // Il faut recréer l'objet avec la méthode copyWith, dans lequel on va passer les modifs en argument.
  // Askip la méthode copyWith est très optimisée en Dart et efficace, même si on fait des copies.
  // Mais cela me permet d'avoir des structures de données propres et immuables.
  if (lvl != 1) {flag = boundChk(iv);}

  return (iv < 0 ? 0 : (iv > 31 ? 31 : iv), flag);
}
(int, bool) statCalHiIV({required int lvl, required int stat, required int bstat, required double nat, int ev = 0, required bool isOutOfBounds, required df.StatName sname, required int ivLo})
{
  bool flag = false;
  int iv = ((((stat+1)/nat - 6).ceil()+1)*100/lvl-(ev/4).floor()-2*bstat-1).ceil();

  if (lvl != 1) {flag = isOutOfBounds && boundChk(iv);}
  else
  {
    if ((ivLo == 0 && iv <= 0) || (ivLo == 31 && iv >= 31)) {flag = true;}
  }
  return (iv < 0 ? 0 : (iv > 31 ? 31 : iv), flag);
}


// Pour calculer les plages min et max acceptables des stats saisies par l'utilisateur:
int hpCal({required int iv, required int bhp, required int lvl, int ev = 0})
{
  int val = (((2*bhp + iv + (ev/4).floor())*lvl)/100).floor() + lvl + 10;
  return val;
}

int statCal({required int iv, required int bhp, required int lvl, required double nat, int ev = 0})
{
  int val = ((((2*bhp + iv + (ev/4).floor())*lvl)/100 + 5).floor()*nat).floor();
  return val;
}

//////////////////////////////////////////// HELPERS ////////////////////////////////////////////
bool boundChk(int iv)
{
  return (iv < 0 || iv > 31) ? true : false;
}

