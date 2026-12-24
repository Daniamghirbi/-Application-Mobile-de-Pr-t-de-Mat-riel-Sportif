import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/views/accueil/home_page.dart';
import 'package:pretdematerielsportif/views/catalogue/catalogue_page.dart';
import 'package:pretdematerielsportif/views/emprunts/loans_page.dart';
import 'package:pretdematerielsportif/views/evenements/events_page.dart';
import 'package:pretdematerielsportif/views/messagerie/messages_page.dart';
import 'package:pretdematerielsportif/views/profil/profile_page.dart';
import 'package:pretdematerielsportif/views/admin/admin_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  /// Un administrateur choisit d'abord son espace ; un membre n'a pas ce choix.
  bool _espaceChoisi = false;

  void selectTab(int index) => setState(() => _index = index);

  static const _pages = [
    HomePage(),
    CataloguePage(),
    LoansPage(),
    EventsPage(),
    MessagesPage(),
    MemberProfilePage(),
    AdminGate(),
  ];
  static const _destinations = [
    (Icons.grid_view_rounded, 'Accueil'),
    (Icons.sports_tennis_rounded, 'Matériel'),
    (Icons.swap_horiz_rounded, 'Emprunts'),
    (Icons.event_available_rounded, 'Événements'),
    (Icons.chat_bubble_outline_rounded, 'Messages'),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    if (auth.isAdmin && !_espaceChoisi) {
      return _ChoixEspacePage(
        nom: auth.membre?.nom ?? '',
        onChoisir: (index) => setState(() {
          _index = index;
          _espaceChoisi = true;
        }),
      );
    }
    final wide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide)
              NavigationRail(
                selectedIndex: _index < _destinations.length ? _index : null,
                onDestinationSelected: (value) =>
                    setState(() => _index = value),
                labelType: NavigationRailLabelType.all,
                backgroundColor: Colors.white,
                leading: const Padding(
                  padding: EdgeInsets.fromLTRB(8, 22, 8, 30),
                  child: BrandMark(compact: true),
                ),
                destinations: [
                  for (final item in _destinations)
                    NavigationRailDestination(
                      icon: Icon(item.$1),
                      label: Text(item.$2),
                    ),
                ],
              ),
            Expanded(
              child: Column(
                children: [
                  _TopBar(
                    initials: auth.membre?.initiales ?? '?',
                    isAdmin: auth.isAdmin,
                    espaceAdmin: auth.isAdmin && _index == 6,
                    onOpenProfile: () => setState(() => _index = 5),
                    onOpenAdmin: () => setState(() => _index = 6),
                    onSignOut: context.read<AuthCubit>().signOut,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: KeyedSubtree(
                        key: ValueKey(_index),
                        child: _pages[_index],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              // Aucun onglet surligné dans le profil et l'espace admin.
              indicatorColor: _index < _destinations.length
                  ? null
                  : Colors.transparent,
              selectedIndex: _index.clamp(0, _destinations.length - 1).toInt(),
              onDestinationSelected: (value) => setState(() => _index = value),
              destinations: [
                for (final item in _destinations)
                  NavigationDestination(icon: Icon(item.$1), label: item.$2),
              ],
            ),
    );
  }
}

/// Affiché après la connexion d'un administrateur.
class _ChoixEspacePage extends StatelessWidget {
  const _ChoixEspacePage({required this.nom, required this.onChoisir});
  final String nom;
  final ValueChanged<int> onChoisir;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BrandMark(),
                const SizedBox(height: 28),
                TitleBlock(
                  eyebrow: 'BIENVENUE',
                  title: 'Bonjour $nom',
                  subtitle: 'Quel espace voulez-vous ouvrir ?',
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => onChoisir(6),
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  label: const Text('Espace administrateur'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => onChoisir(0),
                  icon: const Icon(Icons.person_outline_rounded),
                  label: const Text('Espace membre'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: context.read<AuthCubit>().signOut,
                  child: const Text('Se déconnecter'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.initials,
    required this.isAdmin,
    required this.espaceAdmin,
    required this.onOpenProfile,
    required this.onOpenAdmin,
    required this.onSignOut,
  });
  final String initials;
  final bool isAdmin;

  /// L'écran affiché est l'espace administrateur.
  final bool espaceAdmin;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenAdmin;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE9EDE9))),
      ),
      child: Row(
        children: [
          const Expanded(child: BrandMark()),

          const SizedBox(width: 8),
          PopupMenuButton<String>(
            tooltip: 'Ouvrir un espace',
            onSelected: (value) {
              if (value == 'profile') onOpenProfile();
              if (value == 'admin') onOpenAdmin();
              if (value == 'logout') onSignOut();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: Text('Mon espace membre'),
              ),
              if (isAdmin)
                const PopupMenuItem(
                  value: 'admin',
                  child: Text('Espace administrateur'),
                ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Text('Se déconnecter'),
              ),
            ],
            child: CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFE6F2E8),
              child: Text(
                initials,
                style: const TextStyle(
                  color: kGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          if (MediaQuery.sizeOf(context).width >= 600) ...[
            const SizedBox(width: 10),
            Text(
              espaceAdmin ? 'Administrateur' : 'Membre',
              style: const TextStyle(color: kInk, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }
}

void openTab(BuildContext context, int index) {
  final shell = context.findAncestorStateOfType<_AppShellState>();
  shell?.selectTab(index);
}
