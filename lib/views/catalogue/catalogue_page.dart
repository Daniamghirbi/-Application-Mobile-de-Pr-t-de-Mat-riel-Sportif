import 'package:flutter/material.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/utils/firebase_config.dart';
import 'package:pretdematerielsportif/services/firestore_service.dart';

class CataloguePage extends StatefulWidget {
  const CataloguePage({super.key});
  @override
  State<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends State<CataloguePage> {
  String _category = 'Tout';
  String _availability = 'Tous';
  String _query = '';
  final _items = const [
    Equipment(
      'Ballon de football',
      'Football',
      'Disponible',
      Icons.sports_soccer_rounded,
      Color(0xFFE6F3E8),
      '4.8',
    ),
    Equipment(
      'Raquette de tennis',
      'Tennis',
      'Disponible',
      Icons.sports_tennis_rounded,
      Color(0xFFFFF2D9),
      '4.7',
    ),
    Equipment(
      'Ballon de basket',
      'Basketball',
      'Emprunté',
      Icons.sports_basketball_rounded,
      Color(0xFFFFE8DD),
      '4.9',
    ),
    Equipment(
      'Tapis de yoga',
      'Fitness',
      'Disponible',
      Icons.self_improvement_rounded,
      Color(0xFFE8EAFE),
      '4.6',
    ),
    Equipment(
      'Plots d’entraînement',
      'Football',
      'Disponible',
      Icons.flag_rounded,
      Color(0xFFE3F2F0),
      '4.5',
    ),
    Equipment(
      'Filet de volleyball',
      'Volleyball',
      'Disponible',
      Icons.sports_volleyball_rounded,
      Color(0xFFFFE8EF),
      '4.8',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final categories = [
      'Tout',
      'Football',
      'Tennis',
      'Basketball',
      'Fitness',
      'Volleyball',
    ];
    final availabilityOptions = ['Tous', 'Disponibles', 'Indisponibles'];
    final filtered = _items
        .where(
          (item) =>
              (_category == 'Tout' || item.category == _category) &&
              (item.name.toLowerCase().contains(_query.toLowerCase()) ||
                  item.category.toLowerCase().contains(_query.toLowerCase())) &&
              (_availability == 'Tous' ||
                  (_availability == 'Disponibles'
                      ? item.status == 'Disponible'
                      : item.status != 'Disponible')),
        )
        .toList();
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          const TitleBlock(
            eyebrow: 'LE CATALOGUE DU CLUB',
            title: 'Du matériel pour chaque sport',
            subtitle:
                'Trouvez l’équipement qu’il vous faut et vérifiez sa disponibilité.',
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: 'Rechercher un équipement…',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE6EBE6)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE6EBE6)),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              for (final category in categories)
                FilterChip(
                  label: Text(category),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                  showCheckmark: false,
                  selectedColor: const Color(0xFFDDEFE2),
                  side: BorderSide(
                    color: _category == category
                        ? kGreen
                        : const Color(0xFFE3E9E3),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Disponibilité :',
                style: TextStyle(color: kMuted, fontWeight: FontWeight.w600),
              ),
              for (final option in availabilityOptions)
                FilterChip(
                  label: Text(option),
                  selected: _availability == option,
                  onSelected: (_) => setState(() => _availability = option),
                  showCheckmark: false,
                  selectedColor: const Color(0xFFDDEFE2),
                  side: BorderSide(
                    color: _availability == option
                        ? kGreen
                        : const Color(0xFFE3E9E3),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            '${filtered.length} équipements',
            style: const TextStyle(
              color: kMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 900
                  ? 3
                  : constraints.maxWidth > 560
                  ? 2
                  : 1;
              final width =
                  (constraints.maxWidth - (columns - 1) * 13) / columns;
              return Wrap(
                spacing: 13,
                runSpacing: 13,
                children: [
                  for (final item in filtered)
                    SizedBox(
                      width: width,
                      child: _EquipmentCard(item: item),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class Equipment {
  const Equipment(
    this.name,
    this.category,
    this.status,
    this.icon,
    this.color,
    this.rating,
  );
  final String name, category, status, rating;
  final IconData icon;
  final Color color;
}

class _EquipmentCard extends StatelessWidget {
  const _EquipmentCard({required this.item});
  final Equipment item;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 106,
          decoration: BoxDecoration(
            color: item.color,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(child: Icon(item.icon, color: kGreen, size: 49)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                item.name,
                style: const TextStyle(
                  color: kInk,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            const Icon(Icons.star_rounded, size: 17, color: Color(0xFFF3AB37)),
            Text(
              item.rating,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              item.category,
              style: const TextStyle(color: kMuted, fontSize: 12),
            ),
            const Spacer(),
            _Availability(status: item.status),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: item.status == 'Disponible'
                ? () async {
                    if (!FirebaseConfig.isConfigured) {
                      showNotice(
                        context,
                        'Mode démo : le prêt ne sera pas enregistré.',
                      );
                      return;
                    }
                    try {
                      await FirestoreService.requestLoan(
                        equipmentName: item.name,
                      );
                      if (context.mounted) {
                        showNotice(context, 'Demande de prêt enregistrée.');
                      }
                    } catch (error) {
                      if (context.mounted) {
                        showNotice(context, 'Échec de la demande : $error');
                      }
                    }
                  }
                : null,
            child: Text(
              item.status == 'Disponible' ? 'Réserver' : 'Indisponible',
            ),
          ),
        ),
      ],
    ),
  );
}

class _Availability extends StatelessWidget {
  const _Availability({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final available = status == 'Disponible';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: available ? const Color(0xFFE7F4EA) : const Color(0xFFFFF0E6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: available ? kGreen : const Color(0xFFB36A25),
        ),
      ),
    );
  }
}
