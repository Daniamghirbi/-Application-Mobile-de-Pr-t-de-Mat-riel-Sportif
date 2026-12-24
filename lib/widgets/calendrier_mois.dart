import 'package:flutter/material.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/utils/helpers.dart';
import 'package:pretdematerielsportif/widgets/common.dart';

/// Calendrier d'un mois ; un point marque les jours de [marques].
class CalendrierMois extends StatefulWidget {
  const CalendrierMois({
    super.key,
    required this.marques,
    required this.selection,
    required this.onSelection,
  });

  /// Jours marqués, au format de [jourId].
  final Set<String> marques;
  final DateTime? selection;

  /// Reçoit `null` quand le jour choisi est touché une seconde fois.
  final ValueChanged<DateTime?> onSelection;

  @override
  State<CalendrierMois> createState() => _CalendrierMoisState();
}

class _CalendrierMoisState extends State<CalendrierMois> {
  DateTime _mois = DateTime(DateTime.now().year, DateTime.now().month);

  void _changer(int ecart) =>
      setState(() => _mois = DateTime(_mois.year, _mois.month + ecart));

  @override
  Widget build(BuildContext context) {
    final textes = MaterialLocalizations.of(context);
    final nbJours = DateUtils.getDaysInMonth(_mois.year, _mois.month);
    final vides = _mois.weekday - 1;
    return SurfaceCard(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Mois précédent',
                onPressed: () => _changer(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  textes.formatMonthYear(_mois),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Mois suivant',
                onPressed: () => _changer(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Row(
            children: [
              for (final jour in const ['L', 'M', 'M', 'J', 'V', 'S', 'D'])
                Expanded(
                  child: Text(
                    jour,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.muted, fontSize: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var debut = 1 - vides; debut <= nbJours; debut += 7)
            Row(
              children: [
                for (var jour = debut; jour < debut + 7; jour++)
                  Expanded(
                    child: jour < 1 || jour > nbJours
                        ? const SizedBox(height: 44)
                        : _case(DateTime(_mois.year, _mois.month, jour)),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _case(DateTime jour) {
    final choisi = DateUtils.isSameDay(jour, widget.selection);
    final marque = widget.marques.contains(jourId(jour));
    final aujourdhui = DateUtils.isSameDay(jour, DateTime.now());
    final couleur = choisi ? Colors.white : context.ink;
    return Semantics(
      label: '${formatDate(jour)}${marque ? ', événement prévu' : ''}',
      button: true,
      selected: choisi,
      excludeSemantics: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => widget.onSelection(choisi ? null : jour),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: choisi ? kGreen : null,
            border: aujourdhui ? Border.all(color: context.accent) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${jour.day}',
                style: TextStyle(
                  color: couleur,
                  fontSize: 13,
                  fontWeight: marque ? FontWeight.w800 : FontWeight.w400,
                ),
              ),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: !marque
                      ? Colors.transparent
                      : choisi
                      ? Colors.white
                      : context.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
