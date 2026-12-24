import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/services/evenement_service.dart';
import 'package:pretdematerielsportif/services/materiel_service.dart';
import 'package:pretdematerielsportif/view_models/evenement_cubit.dart';
import 'package:pretdematerielsportif/view_models/materiel_cubit.dart';
import 'package:pretdematerielsportif/views/catalogue/catalogue_page.dart';
import 'package:pretdematerielsportif/views/evenements/events_page.dart';

/// Consultation sans compte : matériel disponible et événements.
class VisiteurPage extends StatefulWidget {
  const VisiteurPage({super.key});

  @override
  State<VisiteurPage> createState() => _VisiteurPageState();
}

class _VisiteurPageState extends State<VisiteurPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            MaterielCubit(context.read<MaterielService>(), visiteur: true),
      ),
      BlocProvider(
        create: (context) => EvenementCubit(context.read<EvenementService>()),
      ),
    ],
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Visiteur'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Se connecter'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _index == 0 ? const CataloguePage() : const EventsPage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.sports_tennis_rounded),
            label: 'Matériel',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_available_rounded),
            label: 'Événements',
          ),
        ],
      ),
    ),
  );
}
