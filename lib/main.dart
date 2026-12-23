import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'utils/firebase_config.dart';
import 'models/emprunt.dart';
import 'models/evenement_sportif.dart';
import 'models/maintenance.dart';
import 'models/message.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseConfig.initialize();
  runApp(const SportAssociatifApp());
}

const _green = Color(0xFF16794B);
const _ink = Color(0xFF182820);
const _muted = Color(0xFF6E7C73);
const _canvas = Color(0xFFF5F7F4);

class SportAssociatifApp extends StatelessWidget {
  const SportAssociatifApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SportAssociatif',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _canvas,
        colorScheme: ColorScheme.fromSeed(seedColor: _green),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _createAccount = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    if (!FirebaseConfig.isConfigured) {
      if (_createAccount) {
        _showNotice(
          context,
          'Firebase non configuré : création de compte indisponible.',
        );
        return;
      }
      _showNotice(
        context,
        'Mode démo : aucune authentification ni sauvegarde active.',
      );
    } else {
      try {
        if (_createAccount) {
          await AuthService.createAccount(
            name: _nameController.text,
            phone: _phoneController.text.trim(),
            email: _emailController.text,
            password: _passwordController.text,
          );
        } else {
          await AuthService.signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
        }
      } on FirebaseAuthException catch (error) {
        final message = switch (error.code) {
          'email-already-in-use' => 'Cette adresse e-mail est déjà utilisée.',
          'invalid-email' => 'Adresse e-mail invalide.',
          'weak-password' =>
            'Le mot de passe doit contenir au moins 8 caractères.',
          'user-not-found' ||
          'wrong-password' ||
          'invalid-credential' => 'E-mail ou mot de passe incorrect.',
          _ => 'Échec de connexion : ${error.message ?? error.code}',
        };
        if (!mounted) return;
        _showNotice(context, message);
        return;
      } catch (error) {
        if (!mounted) return;
        _showNotice(context, 'Impossible d’enregistrer : $error');
        return;
      }
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AppShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 760;
                  final welcome = _WelcomePanel();
                  final form = _LoginForm(
                    formKey: _formKey,
                    nameController: _nameController,
                    phoneController: _phoneController,
                    emailController: _emailController,
                    passwordController: _passwordController,
                    confirmPasswordController: _confirmPasswordController,
                    createAccount: _createAccount,
                    obscurePassword: _obscurePassword,
                    rememberMe: _rememberMe,
                    onTogglePassword: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    onRememberChanged: (value) =>
                        setState(() => _rememberMe = value),
                    onSignIn: _signIn,
                    onToggleMode: () => setState(() {
                      _createAccount = !_createAccount;
                      _formKey.currentState?.reset();
                    }),
                  );
                  if (wide) {
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x10000000),
                            blurRadius: 30,
                            offset: Offset(0, 14),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Row(
                        children: [
                          Expanded(child: welcome),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(42),
                              child: form,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: _BrandMark(),
                      ),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: form,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 590),
    padding: const EdgeInsets.all(44),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF125C3B), Color(0xFF22895A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const _BrandMark(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'L’ESPRIT DU CLUB, EN UN SEUL ESPACE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  letterSpacing: .7,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Le sport se partage.',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 34,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Retrouvez votre matériel, vos activités et les membres de votre association.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: .82),
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
            const _WelcomeFeature(
              icon: Icons.inventory_2_outlined,
              text: 'Un catalogue de matériel toujours à portée de main',
            ),
            const SizedBox(height: 15),
            const _WelcomeFeature(
              icon: Icons.event_available_outlined,
              text: 'Vos emprunts et événements au même endroit',
            ),
            const SizedBox(height: 15),
            const _WelcomeFeature(
              icon: Icons.groups_2_outlined,
              text: 'Une communauté sportive qui bouge ensemble',
            ),
          ],
        ),
        Text(
          'SPORT ASSOCIATIF  ·  ESPACE MEMBRE',
          style: TextStyle(
            color: Colors.white.withValues(alpha: .65),
            fontSize: 10,
            letterSpacing: 1,
          ),
        ),
      ],
    ),
  );
}

class _WelcomeFeature extends StatelessWidget {
  const _WelcomeFeature({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: const Color(0xFFB9E2C6), size: 21),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
      ),
    ],
  );
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.formKey,
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.createAccount,
    required this.obscurePassword,
    required this.rememberMe,
    required this.onTogglePassword,
    required this.onRememberChanged,
    required this.onSignIn,
    required this.onToggleMode,
  });
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool createAccount;
  final bool obscurePassword;
  final bool rememberMe;
  final VoidCallback onTogglePassword;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onSignIn;
  final VoidCallback onToggleMode;

  @override
  Widget build(BuildContext context) => Form(
    key: formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          createAccount ? 'Creer un compte' : 'Bon retour !',
          style: const TextStyle(
            color: _ink,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Connectez-vous à votre espace membre.',
          style: TextStyle(color: _muted, fontSize: 14),
        ),
        const SizedBox(height: 22),
        if (createAccount) ...[
          const _FormLabel('Nom complet'),
          const SizedBox(height: 8),
          TextFormField(
            controller: nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(
              hint: 'Votre nom',
              icon: Icons.person_outline_rounded,
            ),
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? 'Le nom est obligatoire'
                : null,
          ),
          const SizedBox(height: 14),
          const _FormLabel('Numero de telephone'),
          const SizedBox(height: 8),
          TextFormField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.next,
            maxLength: 8,
            decoration: _inputDecoration(
              hint: '8 chiffres',
              icon: Icons.phone_outlined,
            ).copyWith(counterText: ''),
            validator: (value) =>
                RegExp(r'^\d{8}$').hasMatch(value?.trim() ?? '')
                ? null
                : 'Entrez exactement 8 chiffres',
          ),
          const SizedBox(height: 14),
        ],
        const Text(
          'Adresse e-mail',
          style: TextStyle(
            color: _ink,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          decoration: _inputDecoration(
            hint: 'vous@exemple.com',
            icon: Icons.mail_outline_rounded,
          ),
          validator: (value) {
            final email = value?.trim() ?? '';
            if (!email.contains('@') || !email.contains('.')) {
              return 'Entrez une adresse e-mail valide';
            }
            return null;
          },
        ),
        const SizedBox(height: 17),
        const Text(
          'Mot de passe',
          style: TextStyle(
            color: _ink,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: passwordController,
          obscureText: obscurePassword,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => onSignIn(),
          decoration:
              _inputDecoration(
                hint: 'Votre mot de passe',
                icon: Icons.lock_outline_rounded,
              ).copyWith(
                suffixIcon: IconButton(
                  onPressed: onTogglePassword,
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
          validator: (value) =>
              (value?.length ?? 0) < 8 ? '8 caracteres minimum' : null,
        ),
        if (createAccount) ...[
          const SizedBox(height: 14),
          const _FormLabel('Confirmer le mot de passe'),
          const SizedBox(height: 8),
          TextFormField(
            controller: confirmPasswordController,
            obscureText: obscurePassword,
            decoration: _inputDecoration(
              hint: 'Retapez le mot de passe',
              icon: Icons.lock_reset_outlined,
            ),
            validator: (value) => value != passwordController.text
                ? 'Les mots de passe ne correspondent pas'
                : null,
          ),
        ],
        const SizedBox(height: 9),
        LayoutBuilder(
          builder: (context, constraints) {
            final remember = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: rememberMe,
                  onChanged: (value) => onRememberChanged(value ?? false),
                  activeColor: _green,
                ),
                const Text(
                  'Se souvenir de moi',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            );
            final forgot = TextButton(
              onPressed: () => _showNotice(
                context,
                'La récupération sera reliée à Firebase Auth.',
              ),
              child: const Text('Mot de passe oublié ?'),
            );
            if (constraints.maxWidth < 500) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  remember,
                  Align(alignment: Alignment.centerRight, child: forgot),
                ],
              );
            }
            return Row(children: [remember, const Spacer(), forgot]);
          },
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 50,
          child: FilledButton.icon(
            onPressed: onSignIn,
            icon: const Icon(Icons.login_rounded, size: 18),
            label: Text(createAccount ? 'Creer mon compte' : 'Se connecter'),
            style: FilledButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          createAccount
              ? 'Vous avez deja un compte ?'
              : 'Nouveau dans le club ?',
          textAlign: TextAlign.center,
          style: TextStyle(color: _muted, fontSize: 12),
        ),
        TextButton(
          onPressed: onToggleMode,
          child: Text(
            createAccount ? 'Se connecter' : 'Creer un compte membre',
          ),
        ),
        const SizedBox(height: 8),
        if (!FirebaseConfig.isConfigured)
          const Text(
            'Mode démonstration : la connexion Firebase n’est pas encore configurée.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 10),
          ),
      ],
    ),
  );
}

class _FormLabel extends StatelessWidget {
  const _FormLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: _ink,
      fontSize: 12,
      fontWeight: FontWeight.w700,
    ),
  );
}

InputDecoration _inputDecoration({
  required String hint,
  required IconData icon,
}) => InputDecoration(
  hintText: hint,
  prefixIcon: Icon(icon, size: 19),
  filled: true,
  fillColor: const Color(0xFFFAFBFA),
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: Color(0xFFE2E8E3)),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: Color(0xFFE2E8E3)),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: _green, width: 1.5),
  ),
);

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
    _AdminGate(),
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
                  child: _BrandMark(compact: true),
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
                        _showNotice(context, 'Aucune nouvelle notification'),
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
          const _BrandMark(),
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
                  color: _green,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            roleLabel,
            style: TextStyle(color: _ink, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: _green,
        borderRadius: BorderRadius.circular(11),
      ),
      child: const Icon(
        Icons.sports_soccer_rounded,
        color: Colors.white,
        size: 20,
      ),
    );
    if (compact) return mark;
    return Row(
      children: [
        mark,
        const SizedBox(width: 10),
        const Text(
          'Sport',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        const Text(
          'Associatif',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: _green,
          ),
        ),
      ],
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(30, 28, 30, 40),
        children: [
          const Text(
            'JEUDI 16 OCTOBRE',
            style: TextStyle(
              color: _muted,
              letterSpacing: 1.1,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bienvenue 👋',
            style: TextStyle(
              fontSize: 30,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Prêt à bouger ? Voici votre espace sportif.',
            style: TextStyle(color: _muted, fontSize: 15),
          ),
          const SizedBox(height: 24),
          _HeroCard(onExplore: () => _selectTab(context, 1)),
          const SizedBox(height: 26),
          const _SectionHeading(
            title: 'Votre activité',
            trailing: 'Cette semaine',
          ),
          const SizedBox(height: 13),
          LayoutBuilder(
            builder: (context, constraints) {
              final count = constraints.maxWidth > 720 ? 3 : 1;
              final width = (constraints.maxWidth - (count - 1) * 13) / count;
              return Wrap(
                spacing: 13,
                runSpacing: 13,
                children: [
                  SizedBox(
                    width: width,
                    child: const _StatCard(
                      icon: Icons.inventory_2_outlined,
                      number: '02',
                      label: 'Emprunts en cours',
                      tint: Color(0xFFE8F3EB),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: const _StatCard(
                      icon: Icons.event_outlined,
                      number: '01',
                      label: 'Événement à venir',
                      tint: Color(0xFFFFF1DF),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: const _StatCard(
                      icon: Icons.bookmark_border_rounded,
                      number: '01',
                      label: 'Réservation en attente',
                      tint: Color(0xFFEAF0FA),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 27),
          const _SectionHeading(
            title: 'À découvrir',
            trailing: 'Voir le catalogue',
          ),
          const SizedBox(height: 13),
          const _EquipmentRow(),
          const SizedBox(height: 24),
          const _NextEventCard(),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onExplore});
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(27),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF146A43), Color(0xFF22895A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'LA VIE DU CLUB, SIMPLIFIÉE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      letterSpacing: .9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'Le bon matériel.\nLe bon moment.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 27,
                    height: 1.16,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Réservez, empruntez et retrouvez la communauté.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .82),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onExplore,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                  label: const Text('Explorer le matériel'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _green,
                  ),
                ),
              ],
            ),
          ),
          if (MediaQuery.sizeOf(context).width > 620) ...[
            const SizedBox(width: 18),
            Container(
              width: 118,
              height: 118,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.sports_handball_rounded,
                color: Colors.white,
                size: 74,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.number,
    required this.label,
    required this.tint,
  });
  final IconData icon;
  final String number;
  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: _green, size: 21),
        ),
        const SizedBox(width: 13),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              number,
              style: const TextStyle(
                color: _ink,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
          ],
        ),
      ],
    ),
  );
}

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
    _Equipment(
      'Ballon de football',
      'Football',
      'Disponible',
      Icons.sports_soccer_rounded,
      Color(0xFFE6F3E8),
      '4.8',
    ),
    _Equipment(
      'Raquette de tennis',
      'Tennis',
      'Disponible',
      Icons.sports_tennis_rounded,
      Color(0xFFFFF2D9),
      '4.7',
    ),
    _Equipment(
      'Ballon de basket',
      'Basketball',
      'Emprunté',
      Icons.sports_basketball_rounded,
      Color(0xFFFFE8DD),
      '4.9',
    ),
    _Equipment(
      'Tapis de yoga',
      'Fitness',
      'Disponible',
      Icons.self_improvement_rounded,
      Color(0xFFE8EAFE),
      '4.6',
    ),
    _Equipment(
      'Plots d’entraînement',
      'Football',
      'Disponible',
      Icons.flag_rounded,
      Color(0xFFE3F2F0),
      '4.5',
    ),
    _Equipment(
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
    return _PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          const _TitleBlock(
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
                        ? _green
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
                style: TextStyle(color: _muted, fontWeight: FontWeight.w600),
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
                        ? _green
                        : const Color(0xFFE3E9E3),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            '${filtered.length} équipements',
            style: const TextStyle(
              color: _muted,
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

class _Equipment {
  const _Equipment(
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
  final _Equipment item;
  @override
  Widget build(BuildContext context) => _SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 106,
          decoration: BoxDecoration(
            color: item.color,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(child: Icon(item.icon, color: _green, size: 49)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                item.name,
                style: const TextStyle(
                  color: _ink,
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
              style: const TextStyle(color: _muted, fontSize: 12),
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
                      _showNotice(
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
                        _showNotice(context, 'Demande de prêt enregistrée.');
                      }
                    } catch (error) {
                      if (context.mounted) {
                        _showNotice(context, 'Échec de la demande : $error');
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
          color: available ? _green : const Color(0xFFB36A25),
        ),
      ),
    );
  }
}

class LoansPage extends StatelessWidget {
  const LoansPage({super.key});
  @override
  Widget build(BuildContext context) => _PageFrame(
    child: ListView(
      padding: const EdgeInsets.all(28),
      children: [
        const _TitleBlock(
          eyebrow: 'VOTRE MATÉRIEL',
          title: 'Emprunts & réservations',
          subtitle: 'Suivez vos prêts et retrouvez les dates de retour.',
        ),
        const SizedBox(height: 20),
        const _LoansFromFirestore(),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () =>
              _showNotice(context, 'Ouverture du lecteur QR (démo)'),
          icon: const Icon(Icons.qr_code_scanner_rounded),
          label: const Text('Scanner un QR code pour le retour'),
        ),
      ],
    ),
  );
}

class _LoansFromFirestore extends StatelessWidget {
  const _LoansFromFirestore();

  @override
  Widget build(BuildContext context) {
    if (!FirebaseConfig.isConfigured) {
      return const _SurfaceCard(
        child: Text(
          'La connexion Firebase est requise pour afficher vos prêts.',
        ),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirestoreService.watchMemberLoans(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _SurfaceCard(
            child: Text('Impossible de charger vos prêts : ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final loans =
            snapshot.data!.docs
                .map((doc) => Emprunt.fromMap(doc.id, doc.data()))
                .toList()
              ..sort((a, b) => b.datePret.compareTo(a.datePret));
        final pendingLoans = loans
            .where((loan) => loan.statut.toLowerCase() == 'en attente')
            .toList();
        final activeLoans = loans
            .where(
              (loan) => ![
                'en attente',
                'refusé',
                'retourné',
              ].contains(loan.statut.toLowerCase()),
            )
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionHeading(
              title: 'Emprunts en cours',
              trailing:
                  '${activeLoans.length} élément${activeLoans.length == 1 ? '' : 's'}',
            ),
            const SizedBox(height: 12),
            if (activeLoans.isEmpty)
              const _SurfaceCard(
                child: Text('Aucun emprunt accepté pour le moment.'),
              )
            else
              for (var i = 0; i < activeLoans.length; i++) ...[
                _MemberLoanRecord(loan: activeLoans[i]),
                if (i < activeLoans.length - 1) const SizedBox(height: 12),
              ],
            const SizedBox(height: 23),
            _SectionHeading(
              title: 'Réservations en attente',
              trailing:
                  '${pendingLoans.length} demande${pendingLoans.length == 1 ? '' : 's'}',
            ),
            const SizedBox(height: 12),
            if (pendingLoans.isEmpty)
              const _SurfaceCard(child: Text('Aucune demande en attente.'))
            else
              for (var i = 0; i < pendingLoans.length; i++) ...[
                _MemberLoanRecord(loan: pendingLoans[i]),
                if (i < pendingLoans.length - 1) const SizedBox(height: 12),
              ],
          ],
        );
      },
    );
  }
}

class _MemberLoanRecord extends StatelessWidget {
  const _MemberLoanRecord({required this.loan});
  final Emprunt loan;

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (loan.statut.toLowerCase()) {
      'approuvé' || 'actif' || 'retourné' => _green,
      'refusé' || 'en retard' => const Color(0xFFB5473B),
      _ => const Color(0xFFB56A2A),
    };
    return _SurfaceCard(
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFE6F3E8),
            child: Icon(Icons.sports_outlined, color: _green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loan.materielNom,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Demandé le ${_date(loan.datePret)} · retour prévu le ${_date(loan.dateRetourPrevue)}',
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              loan.statut,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  late final Future<bool> _isAdmin = AuthService.hasAdminRole();

  Future<void> _addEvent() async {
    final draft = await showDialog<_EventDraft>(
      context: context,
      builder: (_) => const _EventFormDialog(),
    );
    if (draft == null) return;
    try {
      await FirestoreService.createEvent(
        EvenementSportif(
          id: '',
          titre: draft.titre,
          discipline: draft.discipline,
          lieu: draft.lieu,
          date: draft.date,
        ),
      );
    } catch (error) {
      if (mounted) _showNotice(context, 'Échec de la création : $error');
    }
  }

  @override
  Widget build(BuildContext context) => _PageFrame(
    child: ListView(
      padding: const EdgeInsets.all(28),
      children: [
        const _TitleBlock(
          eyebrow: 'LA VIE DU CLUB',
          title: 'Événements sportifs',
          subtitle: 'Découvrez les prochaines activités et inscrivez-vous.',
        ),
        const SizedBox(height: 18),
        FutureBuilder<bool>(
          future: _isAdmin,
          builder: (context, adminSnapshot) => adminSnapshot.data == true
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: _addEvent,
                    icon: const Icon(Icons.add),
                    label: const Text('Créer un événement'),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirestoreService.watchEvents(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _SurfaceCard(
                child: Text(
                  'Impossible de charger les événements : ${snapshot.error}',
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final events = snapshot.data!.docs
                .map((doc) => EvenementSportif.fromMap(doc.id, doc.data()))
                .toList();
            if (events.isEmpty) {
              return const _SurfaceCard(
                child: Text('Aucun événement planifié pour le moment.'),
              );
            }
            return Column(
              children: [
                for (final event in events) ...[
                  _EventCard(event: event),
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ],
    ),
  );
}

class _EventDraft {
  const _EventDraft(this.titre, this.discipline, this.lieu, this.date);
  final String titre;
  final String discipline;
  final String lieu;
  final DateTime date;
}

class _EventFormDialog extends StatefulWidget {
  const _EventFormDialog();

  @override
  State<_EventFormDialog> createState() => _EventFormDialogState();
}

class _EventFormDialogState extends State<_EventFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titre = TextEditingController();
  final _discipline = TextEditingController();
  final _lieu = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);

  @override
  void dispose() {
    _titre.dispose();
    _discipline.dispose();
    _lieu.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Champ obligatoire.' : null;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Créer un événement'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titre,
              decoration: const InputDecoration(labelText: 'Titre'),
              validator: _required,
            ),
            TextFormField(
              controller: _discipline,
              decoration: const InputDecoration(
                labelText: 'Sport / discipline',
              ),
              validator: _required,
            ),
            TextFormField(
              controller: _lieu,
              decoration: const InputDecoration(labelText: 'Lieu'),
              validator: _required,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () async {
                      final value = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (value != null) setState(() => _date = value);
                    },
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text('${_date.day}/${_date.month}/${_date.year}'),
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final value = await showTimePicker(
                      context: context,
                      initialTime: _time,
                    );
                    if (value != null) setState(() => _time = value);
                  },
                  icon: const Icon(Icons.schedule),
                  label: Text(_time.format(context)),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(
            context,
            _EventDraft(
              _titre.text.trim(),
              _discipline.text.trim(),
              _lieu.text.trim(),
              DateTime(
                _date.year,
                _date.month,
                _date.day,
                _time.hour,
                _time.minute,
              ),
            ),
          );
        },
        child: const Text('Enregistrer'),
      ),
    ],
  );
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});
  final EvenementSportif event;

  IconData get _icon {
    final sport = event.discipline.toLowerCase();
    if (sport.contains('tennis')) return Icons.sports_tennis_rounded;
    if (sport.contains('course') || sport.contains('run')) {
      return Icons.directions_run_rounded;
    }
    return Icons.sports_soccer_rounded;
  }

  Color get _tint => event.discipline.toLowerCase().contains('tennis')
      ? const Color(0xFFFFF2D9)
      : const Color(0xFFE6F3E8);

  @override
  Widget build(
    BuildContext context,
  ) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirestoreService.watchEventParticipants(event.id),
    builder: (context, snapshot) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final participants = snapshot.data?.docs ?? const [];
      final registered =
          uid != null && participants.any((document) => document.id == uid);
      final eventDate = event.date;
      return _SurfaceCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 58,
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: _tint,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                children: [
                  Text(
                    '${eventDate.day}',
                    style: const TextStyle(
                      fontSize: 21,
                      color: _green,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${eventDate.month.toString().padLeft(2, '0')}/${eventDate.year}',
                    style: const TextStyle(
                      color: _green,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.titre,
                    style: const TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${event.discipline} · ${event.lieu} · ${TimeOfDay.fromDateTime(eventDate).format(context)}',
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(_icon, size: 15, color: _green),
                      const SizedBox(width: 5),
                      Text(
                        '${participants.length} participant(s)',
                        style: const TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            OutlinedButton(
              onPressed: uid == null || !snapshot.hasData
                  ? null
                  : () async {
                      try {
                        await FirestoreService.setEventRegistration(
                          eventId: event.id,
                          registered: registered,
                        );
                      } catch (error) {
                        if (context.mounted) {
                          _showNotice(
                            context,
                            'Inscription impossible : $error',
                          );
                        }
                      }
                    },
              child: Text(registered ? 'Annuler' : 'Participer'),
            ),
          ],
        ),
      );
    },
  );
}

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final content = _controller.text.trim();
    if (content.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await FirestoreService.sendMessage(content);
      _controller.clear();
    } catch (error) {
      if (mounted) _showNotice(context, 'Message non envoyé : $error');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => _PageFrame(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _TitleBlock(
            eyebrow: 'COMMUNAUTÉ',
            title: 'Messagerie du club',
            subtitle: 'Échangez avec les membres et suivez les annonces.',
          ),
          const SizedBox(height: 18),
          Expanded(
            child: _SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xFFE6F3E8),
                        child: Icon(Icons.groups_rounded, color: _green),
                      ),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Groupe du club',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: _ink,
                            ),
                          ),
                          Text(
                            'Messages en direct',
                            style: TextStyle(fontSize: 11, color: _muted),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 25),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirestoreService.watchMessages(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Impossible de charger les messages. Vérifie les règles Firestore.\\n${snapshot.error}',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final messages = snapshot.data!.docs
                            .map((doc) => Message.fromMap(doc.id, doc.data()))
                            .toList();
                        if (messages.isEmpty) {
                          return const Center(
                            child: Text('Aucun message. Écris le premier !'),
                          );
                        }
                        final uid = FirebaseAuth.instance.currentUser?.uid;
                        return ListView.builder(
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final message = messages[index];
                            return _MessageBubble(
                              text: message.contenu,
                              author: message.auteurNom,
                              time: TimeOfDay.fromDateTime(
                                message.dateEnvoi,
                              ).format(context),
                              mine: message.uid == uid,
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: 'Écrire un message…',
                            filled: true,
                            fillColor: _canvas,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _sending ? null : _send,
                        icon: _sending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.text,
    required this.author,
    required this.time,
    required this.mine,
  });

  final String text;
  final String author;
  final String time;
  final bool mine;

  @override
  Widget build(BuildContext context) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      constraints: const BoxConstraints(maxWidth: 360),
      decoration: BoxDecoration(
        color: mine ? const Color(0xFFE4F1E7) : const Color(0xFFF1F3F1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mine ? 'Vous' : author,
            style: const TextStyle(
              color: _green,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(color: _ink, fontSize: 13)),
          const SizedBox(height: 4),
          Text(time, style: const TextStyle(color: _muted, fontSize: 10)),
        ],
      ),
    ),
  );
}

class _NextEventCard extends StatelessWidget {
  const _NextEventCard();
  @override
  Widget build(BuildContext context) => _SurfaceCard(
    child: Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1DF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.emoji_events_outlined,
            color: Color(0xFFB87927),
          ),
        ),
        const SizedBox(width: 13),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PROCHAIN RENDEZ-VOUS',
                style: TextStyle(
                  color: _muted,
                  fontSize: 10,
                  letterSpacing: .7,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Tournoi amical · Dimanche 18 oct.',
                style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: _muted),
      ],
    ),
  );
}

class _EquipmentRow extends StatelessWidget {
  const _EquipmentRow();

  @override
  Widget build(BuildContext context) {
    const items = [
      _Equipment(
        'Ballon de football',
        'Football',
        'Disponible',
        Icons.sports_soccer_rounded,
        Color(0xFFE6F3E8),
        '4.8',
      ),
      _Equipment(
        'Raquette de tennis',
        'Tennis',
        'Disponible',
        Icons.sports_tennis_rounded,
        Color(0xFFFFF2D9),
        '4.7',
      ),
      _Equipment(
        'Tapis de yoga',
        'Fitness',
        'Disponible',
        Icons.self_improvement_rounded,
        Color(0xFFE8EAFE),
        '4.6',
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 700
            ? 3
            : constraints.maxWidth > 450
            ? 2
            : 1;
        final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: _SurfaceCard(
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: item.color,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(item.icon, color: _green, size: 25),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Disponible · ★ 4.8',
                              style: TextStyle(color: _muted, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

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
    return _PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          const _TitleBlock(
            eyebrow: 'VOTRE COMPTE',
            title: 'Mon espace membre',
            subtitle: 'Profil, préférences sportives et historique personnel.',
          ),
          const SizedBox(height: 18),
          _SurfaceCard(
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 29,
                  backgroundColor: Color(0xFFE6F3E8),
                  child: Text(
                    'MS',
                    style: TextStyle(
                      color: _green,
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
                          color: _ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'membre@club.fr',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Membre depuis septembre 2024 · Niveau intermédiaire',
                        style: TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      _showNotice(context, 'Modification du profil (démo)'),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Modifier'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _SectionHeading(title: 'Mes sports', trailing: 'Préférences'),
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
          const _SectionHeading(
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
          const _SectionHeading(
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
                    color: _green,
                    size: 17,
                  ),
                  label: Text(favorite),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => setState(() => _favorites.remove(favorite)),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 17),
                label: const Text('Ajouter un équipement'),
                onPressed: () => _showNotice(
                  context,
                  'Ajoutez un équipement depuis le catalogue.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SurfaceCard(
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
                          color: _ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Des accessoires de football selon vos sports favoris.',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => _showNotice(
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
            onPressed: () => _showNotice(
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
  Widget build(BuildContext context) => _SurfaceCard(
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFE8F3EB),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: _green, size: 20),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(date, style: const TextStyle(color: _muted, fontSize: 11)),
            ],
          ),
        ),
        Text(
          status,
          style: const TextStyle(
            color: _green,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ],
    ),
  );
}

class _AdminGate extends StatefulWidget {
  const _AdminGate();

  @override
  State<_AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<_AdminGate> {
  late final Future<bool> _access = AuthService.hasAdminRole();

  @override
  Widget build(BuildContext context) {
    // Keep the dashboard visible for UI preview before Firebase is configured.
    if (!FirebaseConfig.isConfigured) return const AdminDashboardPage();
    return FutureBuilder<bool>(
      future: _access,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data == true) return const AdminDashboardPage();
        return _PageFrame(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: _SurfaceCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_outline, color: _green, size: 36),
                    const SizedBox(height: 12),
                    const Text(
                      'Accès réservé à l’administrateur',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Le rôle admin doit être attribué au compte dans Firebase.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => _selectTab(context, 0),
                      child: const Text('Retour à l’accueil'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        Icons.inventory_2_outlined,
        'Inventaire',
        'Ajouter, modifier, importer/exporter',
      ),
      (
        Icons.people_outline_rounded,
        'Membres',
        'Valider les inscriptions et gérer les accès',
      ),
      (
        Icons.swap_horiz_rounded,
        'Prêts',
        'Gérer les prêts et consulter les statistiques',
      ),
      (
        Icons.build_outlined,
        'Maintenance',
        'Suivre les réparations et l’état du matériel',
      ),
      (
        Icons.rate_review_outlined,
        'Contenu',
        'Modérer les avis et les messages',
      ),
    ];
    return _PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          const _TitleBlock(
            eyebrow: 'GESTION DU CLUB',
            title: 'Tableau de bord admin',
            subtitle: 'Vue d’ensemble du matériel et des activités du club.',
          ),
          const SizedBox(height: 18),
          const _AdminOverview(),
          const SizedBox(height: 22),
          const _SectionHeading(
            title: 'Fiches des prêts',
            trailing: 'Membre · matériel · dates',
          ),
          const SizedBox(height: 10),
          const _AdminLoanRecords(),
          const SizedBox(height: 22),
          const _SectionHeading(
            title: 'Outils de gestion',
            trailing: 'Administration',
          ),
          const SizedBox(height: 10),
          for (final action in actions) ...[
            _AdminAction(
              icon: action.$1,
              title: action.$2,
              detail: action.$3,
              onTap: () {
                if (action.$2 == 'Maintenance') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MaintenanceManagementPage(),
                    ),
                  );
                } else {
                  _showNotice(
                    context,
                    '${action.$2} · action de démonstration',
                  );
                }
              },
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton.icon(
            onPressed: () =>
                _showNotice(context, 'Rapport d’utilisation (démo)'),
            icon: const Icon(Icons.download_outlined),
            label: const Text('Générer le rapport d’utilisation'),
          ),
        ],
      ),
    );
  }
}

class MaintenanceManagementPage extends StatefulWidget {
  const MaintenanceManagementPage({super.key});

  @override
  State<MaintenanceManagementPage> createState() =>
      _MaintenanceManagementPageState();
}

class _MaintenanceManagementPageState extends State<MaintenanceManagementPage> {
  Future<void> _addMaintenance() async {
    final draft = await showDialog<_MaintenanceDraft>(
      context: context,
      builder: (_) => const _MaintenanceFormDialog(),
    );
    if (draft == null) return;
    try {
      await FirestoreService.createMaintenance(
        materielNom: draft.materielNom,
        description: draft.description,
        cout: draft.cout,
      );
    } catch (error) {
      if (mounted) _showNotice(context, 'Échec de l’enregistrement : $error');
    }
  }

  Future<void> _finishMaintenance(Maintenance maintenance) async {
    try {
      await FirestoreService.finishMaintenance(maintenance.id);
    } catch (error) {
      if (mounted) _showNotice(context, 'Impossible de mettre à jour : $error');
    }
  }

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) => _PageFrame(
    child: ListView(
      padding: const EdgeInsets.all(28),
      children: [
        const _TitleBlock(
          eyebrow: 'SUIVI DU MATÉRIEL',
          title: 'Maintenance',
          subtitle: 'Enregistre les réparations et suis leur avancement.',
        ),
        const SizedBox(height: 18),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: _addMaintenance,
            icon: const Icon(Icons.add),
            label: const Text('Signaler une réparation'),
          ),
        ),
        const SizedBox(height: 18),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirestoreService.watchMaintenances(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _SurfaceCard(
                child: Text(
                  'Impossible de charger les réparations. Vérifie les règles Firestore de la collection maintenance.\n${snapshot.error}',
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final records = snapshot.data!.docs
                .map((doc) => Maintenance.fromMap(doc.id, doc.data()))
                .toList();
            if (records.isEmpty) {
              return const _SurfaceCard(
                child: Text('Aucune réparation enregistrée.'),
              );
            }
            return Column(
              children: [
                for (final maintenance in records) ...[
                  _SurfaceCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.build_outlined, color: _green),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                maintenance.materielNom,
                                style: const TextStyle(
                                  color: _ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(maintenance.description),
                              const SizedBox(height: 5),
                              Text(
                                'Début : ${_date(maintenance.dateDebut)}${maintenance.dateFin == null ? '' : ' · Fin : ${_date(maintenance.dateFin!)}'}${maintenance.cout == null ? '' : ' · ${maintenance.cout!.toStringAsFixed(2)}'}',
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              maintenance.statut,
                              style: TextStyle(
                                color: maintenance.dateFin == null
                                    ? const Color(0xFFB56A2A)
                                    : _green,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            if (maintenance.dateFin == null)
                              TextButton(
                                onPressed: () =>
                                    _finishMaintenance(maintenance),
                                child: const Text('Terminer'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ],
    ),
  );
}

class _MaintenanceDraft {
  const _MaintenanceDraft(this.materielNom, this.description, this.cout);
  final String materielNom;
  final String description;
  final double? cout;
}

class _MaintenanceFormDialog extends StatefulWidget {
  const _MaintenanceFormDialog();

  @override
  State<_MaintenanceFormDialog> createState() => _MaintenanceFormDialogState();
}

class _MaintenanceFormDialogState extends State<_MaintenanceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _materiel = TextEditingController();
  final _description = TextEditingController();
  final _cout = TextEditingController();

  @override
  void dispose() {
    _materiel.dispose();
    _description.dispose();
    _cout.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Nouvelle réparation'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _materiel,
              decoration: const InputDecoration(labelText: 'Matériel'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Indique le matériel concerné.'
                  : null,
            ),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description'),
              minLines: 2,
              maxLines: 4,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Décris la réparation.'
                  : null,
            ),
            TextFormField(
              controller: _cout,
              decoration: const InputDecoration(labelText: 'Coût (facultatif)'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) =>
                  value != null &&
                      value.trim().isNotEmpty &&
                      double.tryParse(value.replaceAll(',', '.')) == null
                  ? 'Saisis un coût valide.'
                  : null,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          final rawCost = _cout.text.trim().replaceAll(',', '.');
          Navigator.pop(
            context,
            _MaintenanceDraft(
              _materiel.text.trim(),
              _description.text.trim(),
              rawCost.isEmpty ? null : double.parse(rawCost),
            ),
          );
        },
        child: const Text('Enregistrer'),
      ),
    ],
  );
}

class _AdminOverview extends StatelessWidget {
  const _AdminOverview();

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(
    BuildContext context,
  ) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirestoreService.watchLoans(),
    builder: (context, loanSnapshot) {
      if (loanSnapshot.hasError) {
        return _SurfaceCard(
          child: Text('Erreur de lecture des prêts : ${loanSnapshot.error}'),
        );
      }
      if (!loanSnapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }

      final loans = loanSnapshot.data!.docs
          .map((doc) => Emprunt.fromMap(doc.id, doc.data()))
          .toList();
      final pendingLoans = loans
          .where((loan) => loan.statut.toLowerCase() == 'en attente')
          .toList();
      final activeLoans = loans.where((loan) {
        return [
          'approuvé',
          'actif',
          'emprunté',
          'en cours',
        ].contains(loan.statut.toLowerCase());
      }).toList();
      final overdueLoans = activeLoans
          .where((loan) => loan.dateRetourPrevue.isBefore(DateTime.now()))
          .toList();

      return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirestoreService.watchMembers(),
        builder: (context, memberSnapshot) {
          if (memberSnapshot.hasError) {
            return _SurfaceCard(
              child: Text(
                'Erreur de lecture des membres : ${memberSnapshot.error}',
              ),
            );
          }
          if (!memberSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final activeMembers = memberSnapshot.data!.docs.where((document) {
            return (document.data()['statut'] as String? ?? '').toLowerCase() ==
                'actif';
          }).length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final count = constraints.maxWidth > 760
                      ? 3
                      : constraints.maxWidth > 500
                      ? 2
                      : 1;
                  final width =
                      (constraints.maxWidth - (count - 1) * 12) / count;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: width,
                        child: _AdminMetric(
                          icon: Icons.sports_soccer_rounded,
                          value: '${activeLoans.length}',
                          label: 'Prêts actifs',
                          tint: const Color(0xFFE6F3E8),
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _AdminMetric(
                          icon: Icons.groups_outlined,
                          value: '$activeMembers',
                          label: 'Membres actifs',
                          tint: const Color(0xFFE8EAFE),
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _AdminMetric(
                          icon: Icons.bookmark_border_rounded,
                          value: '${pendingLoans.length}',
                          label: 'Demandes en attente',
                          tint: const Color(0xFFFFF1DF),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              _SectionHeading(
                title: 'Alertes à traiter',
                trailing:
                    '${pendingLoans.length + overdueLoans.length} en attente',
              ),
              const SizedBox(height: 10),
              if (pendingLoans.isEmpty && overdueLoans.isEmpty)
                const _SurfaceCard(child: Text('Aucune alerte à traiter.')),
              for (final loan in pendingLoans) ...[
                _AdminAlert(
                  icon: Icons.bookmark_border_rounded,
                  title: 'Demande à valider',
                  detail:
                      '${loan.membreNom} · ${loan.materielNom} · demande du ${_date(loan.datePret)}',
                  color: _green,
                ),
                const SizedBox(height: 8),
              ],
              for (final loan in overdueLoans) ...[
                _AdminAlert(
                  icon: Icons.schedule_rounded,
                  title: 'Retour en retard',
                  detail:
                      '${loan.membreNom} · ${loan.materielNom} · échéance ${_date(loan.dateRetourPrevue)}',
                  color: const Color(0xFFB56A2A),
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      );
    },
  );
}

class _AdminLoanRecords extends StatelessWidget {
  const _AdminLoanRecords();

  @override
  Widget build(BuildContext context) {
    if (!FirebaseConfig.isConfigured) {
      return const _SurfaceCard(
        child: Text(
          'Configurez Firebase pour afficher les fiches de prêts enregistrées.',
          style: TextStyle(color: _muted),
        ),
      );
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirestoreService.watchLoans(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _SurfaceCard(
            child: Text('Erreur de lecture des prêts : ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const _SurfaceCard(
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final loans = snapshot.data!.docs;
        if (loans.isEmpty) {
          return const _SurfaceCard(
            child: Text(
              'Aucun prêt enregistré.',
              style: TextStyle(color: _muted),
            ),
          );
        }
        return Column(
          children: [
            for (final loan in loans) ...[
              _AdminLoanCard(id: loan.id, data: loan.data()),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}

class _AdminLoanCard extends StatelessWidget {
  const _AdminLoanCard({required this.id, required this.data});
  final String id;
  final Map<String, dynamic> data;

  Future<void> _changeStatus(BuildContext context, String status) async {
    try {
      await FirestoreService.updateLoanStatus(loanId: id, status: status);
      if (context.mounted) _showNotice(context, 'Statut du prêt mis à jour.');
    } catch (error) {
      if (context.mounted) {
        _showNotice(context, 'Échec de la mise à jour : $error');
      }
    }
  }

  String _date(Object? value) {
    DateTime? date;
    if (value is Timestamp) date = value.toDate();
    if (value is DateTime) date = value;
    if (date == null) return '—';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) => _SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data['membreNom'] as String? ?? 'Membre',
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          '${data['membreTelephone'] ?? ''} · ${data['materielNom'] ?? 'Matériel'}',
          style: const TextStyle(color: _muted, fontSize: 12),
        ),
        const SizedBox(height: 5),
        Text(
          'Prêt : ${_date(data['datePret'])}    Retour prévu : ${_date(data['dateRetourPrevue'])}',
          style: const TextStyle(color: _muted, fontSize: 11),
        ),
        const SizedBox(height: 5),
        Text(
          'Statut : ${data['statut'] ?? 'en attente'}',
          style: const TextStyle(
            color: _green,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
        if (data['statut'] == 'en attente') ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: () => _changeStatus(context, 'approuvé'),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Valider'),
              ),
              TextButton.icon(
                onPressed: () => _changeStatus(context, 'refusé'),
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Refuser'),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}

class _AdminMetric extends StatelessWidget {
  const _AdminMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.tint,
  });
  final IconData icon;
  final String value, label;
  final Color tint;
  @override
  Widget build(BuildContext context) => _SurfaceCard(
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: _green),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: _ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
          ],
        ),
      ],
    ),
  );
}

class _AdminAlert extends StatelessWidget {
  const _AdminAlert({
    required this.icon,
    required this.title,
    required this.detail,
    required this.color,
  });
  final IconData icon;
  final String title, detail;
  final Color color;
  @override
  Widget build(BuildContext context) => _SurfaceCard(
    child: Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(detail, style: const TextStyle(color: _muted, fontSize: 11)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _AdminAction extends StatelessWidget {
  const _AdminAction({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });
  final IconData icon;
  final String title, detail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _SurfaceCard(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          Icon(icon, color: _green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: _muted),
        ],
      ),
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.trailing});
  final String title, trailing;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        title,
        style: const TextStyle(
          color: _ink,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
      const Spacer(),
      Text(
        trailing,
        style: const TextStyle(
          color: _green,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });
  final String eyebrow, title, subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow,
        style: const TextStyle(
          color: _green,
          fontSize: 10,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 7),
      Text(
        title,
        style: const TextStyle(
          color: _ink,
          fontSize: 27,
          fontWeight: FontWeight.w800,
          height: 1.15,
        ),
      ),
      const SizedBox(height: 6),
      Text(subtitle, style: const TextStyle(color: _muted, fontSize: 13)),
    ],
  );
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFE8ECE8)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 9,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: child,
  );
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1120),
      child: child,
    ),
  );
}

void _selectTab(BuildContext context, int index) {
  final shell = context.findAncestorStateOfType<_AppShellState>();
  shell?.selectTab(index);
}

void _showNotice(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ),
  );
}
