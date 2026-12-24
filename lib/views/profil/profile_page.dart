import 'package:flutter/material.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';

class MemberProfilePage extends StatefulWidget {
  const MemberProfilePage({super.key});

  @override
  State<MemberProfilePage> createState() => _MemberProfilePageState();
}

class _MemberProfilePageState extends State<MemberProfilePage> {
  final _sports = <String>{'Football', 'Tennis'};
  final _favorites = <String>{'Ballon de basket', 'Tapis de yoga'};

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          const TitleBlock(
            eyebrow: 'VOTRE COMPTE',
            title: 'Mon espace membre',
            subtitle: 'Profil, préférences sportives et historique personnel.',
          ),
          const SizedBox(height: 18),
          SurfaceCard(
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 29,
                  backgroundColor: Color(0xFFE6F3E8),
                  child: Text(
                    'MS',
                    style: TextStyle(
                      color: kGreen,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Membre du club',
                        style: TextStyle(
                          color: kInk,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'membre@club.fr',
                        style: TextStyle(color: kMuted, fontSize: 12),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Membre depuis septembre 2024 · Niveau intermédiaire',
                        style: TextStyle(color: kMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      showNotice(context, 'Modification du profil (démo)'),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Modifier'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'Mes sports', trailing: 'Préférences'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final sport in [
                'Football',
                'Tennis',
                'Basketball',
                'Fitness',
                'Volleyball',
              ])
                FilterChip(
                  label: Text(sport),
                  selected: _sports.contains(sport),
                  showCheckmark: false,
                  selectedColor: const Color(0xFFDDEFE2),
                  onSelected: (selected) => setState(() {
                    if (selected) {
                      _sports.add(sport);
                    } else {
                      _sports.remove(sport);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeading(
            title: 'Historique des emprunts',
            trailing: '3 derniers',
          ),
          const SizedBox(height: 10),
          const _HistoryTile(
            icon: Icons.sports_soccer_rounded,
            item: 'Ballon de football',
            date: 'Retour effectué · 12 octobre 2026',
            status: 'Rendu',
          ),
          const SizedBox(height: 8),
          const _HistoryTile(
            icon: Icons.sports_tennis_rounded,
            item: 'Raquette de tennis',
            date: 'Retour effectué · 28 septembre 2026',
            status: 'Rendu',
          ),
          const SizedBox(height: 8),
          const _HistoryTile(
            icon: Icons.sports_basketball_rounded,
            item: 'Ballon de basket',
            date: 'Emprunté · 15 octobre 2026',
            status: 'En cours',
          ),
          const SizedBox(height: 20),
          const SectionHeading(
            title: 'Ma liste de souhaits',
            trailing: 'Enregistrés',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final favorite in _favorites)
                Chip(
                  avatar: const Icon(
                    Icons.bookmark_rounded,
                    color: kGreen,
                    size: 17,
                  ),
                  label: Text(favorite),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => setState(() => _favorites.remove(favorite)),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 17),
                label: const Text('Ajouter un équipement'),
                onPressed: () => showNotice(
                  context,
                  'Ajoutez un équipement depuis le catalogue.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SurfaceCard(
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFFB87927),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recommandé pour vous',
                        style: TextStyle(
                          color: kInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Des accessoires de football selon vos sports favoris.',
                        style: TextStyle(color: kMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => showNotice(
                    context,
                    'Recommandations basées sur vos préférences (démo)',
                  ),
                  child: const Text('Voir'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => showNotice(
              context,
              'Signalement transmis au responsable (démo)',
            ),
            icon: const Icon(Icons.report_problem_outlined),
            label: const Text('Signaler un matériel défectueux'),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.icon,
    required this.item,
    required this.date,
    required this.status,
  });
  final IconData icon;
  final String item, date, status;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFE8F3EB),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: kGreen, size: 20),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item,
                style: const TextStyle(
                  color: kInk,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(date, style: const TextStyle(color: kMuted, fontSize: 11)),
            ],
          ),
        ),
        Text(
          status,
          style: const TextStyle(
            color: kGreen,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ],
    ),
  );
}
