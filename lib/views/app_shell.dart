import 'package:flutter/material.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/utils/firebase_config.dart';
import 'package:pretdematerielsportif/services/auth_service.dart';
import 'package:pretdematerielsportif/views/auth/login_page.dart';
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
    final wide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide)
              NavigationRail(
                selectedIndex: _index
                    .clamp(0, _destinations.length - 1)
                    .toInt(),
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
                    roleLabel: _index == 6 ? 'Administrateur' : 'Membre',
                    onNotification: () =>
                        showNotice(context, 'Aucune nouvelle notification'),
                    onOpenProfile: () => setState(() => _index = 5),
                    onOpenAdmin: () => setState(() => _index = 6),
                    onSignOut: () async {
                      if (FirebaseConfig.isConfigured) {
                        await AuthService.signOut();
                      }
                      if (!context.mounted) return;
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute<void>(
                          builder: (_) => const LoginPage(),
                        ),
                        (route) => false,
                      );
                    },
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

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.roleLabel,
    required this.onNotification,
    required this.onOpenProfile,
    required this.onOpenAdmin,
    required this.onSignOut,
  });
  final String roleLabel;
  final VoidCallback onNotification;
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
          const BrandMark(),
          const Spacer(),
          IconButton(
            tooltip: 'Notifications',
            onPressed: onNotification,
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            tooltip: 'Ouvrir un espace',
            onSelected: (value) {
              if (value == 'profile') onOpenProfile();
              if (value == 'admin') onOpenAdmin();
              if (value == 'logout') onSignOut();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'profile', child: Text('Mon espace membre')),
              PopupMenuItem(
                value: 'admin',
                child: Text('Espace administrateur'),
              ),
              PopupMenuDivider(),
              PopupMenuItem(value: 'logout', child: Text('Se déconnecter')),
            ],
            child: const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFE6F2E8),
              child: Text(
                'MS',
                style: TextStyle(
                  color: kGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            roleLabel,
            style: TextStyle(color: kInk, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

void openTab(BuildContext context, int index) {
  final shell = context.findAncestorStateOfType<_AppShellState>();
  shell?.selectTab(index);
}
