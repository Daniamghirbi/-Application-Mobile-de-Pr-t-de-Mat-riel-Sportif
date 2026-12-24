import 'package:flutter/material.dart';
import 'package:pretdematerielsportif/models/materiel.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';

IconData iconeCategorie(String categorie) => switch (categorie) {
  'Football' => Icons.sports_soccer_rounded,
  'Tennis' => Icons.sports_tennis_rounded,
  'Basketball' => Icons.sports_basketball_rounded,
  'Volleyball' => Icons.sports_volleyball_rounded,
  'Fitness' => Icons.self_improvement_rounded,
  'Randonnée' => Icons.hiking_rounded,
  _ => Icons.sports_rounded,
};

/// Fiche résumée d'un matériel ; [actions] contient les boutons de l'écran.
class MaterielCard extends StatelessWidget {
  const MaterielCard({
    super.key,
    required this.materiel,
    required this.actions,
  });
  final Materiel materiel;
  final Widget actions;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFE6F3E8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(iconeCategorie(materiel.categorie), color: kGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    materiel.nom,
                    style: const TextStyle(
                      color: kInk,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${materiel.categorie} · ${materiel.reference} · ${materiel.etat.libelle}',
                    style: const TextStyle(color: kMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (materiel.description.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(materiel.description, style: const TextStyle(color: kInk)),
        ],
        const SizedBox(height: 10),
        Text(
          materiel.empruntable ? 'Disponible au prêt' : 'Indisponible',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: materiel.empruntable ? kGreen : const Color(0xFFB36A25),
          ),
        ),
        const SizedBox(height: 8),
        actions,
      ],
    ),
  );
}
