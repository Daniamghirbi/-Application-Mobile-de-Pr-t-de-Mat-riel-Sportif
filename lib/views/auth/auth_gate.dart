import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/services/message_service.dart';
import 'package:pretdematerielsportif/view_models/message_cubit.dart';
import 'package:pretdematerielsportif/services/membre_service.dart';
import 'package:pretdematerielsportif/view_models/membre_cubit.dart';
import 'package:pretdematerielsportif/services/evenement_service.dart';
import 'package:pretdematerielsportif/view_models/evenement_cubit.dart';
import 'package:pretdematerielsportif/services/emprunt_service.dart';
import 'package:pretdematerielsportif/view_models/emprunt_cubit.dart';
import 'package:pretdematerielsportif/services/materiel_service.dart';
import 'package:pretdematerielsportif/view_models/materiel_cubit.dart';
import 'package:pretdematerielsportif/utils/validators.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/views/app_shell.dart';
import 'package:pretdematerielsportif/views/auth/login_page.dart';
import 'package:pretdematerielsportif/widgets/common.dart';

/// Choisit l'écran selon la session et affiche les messages du [AuthCubit].
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthCubit, AuthState>(
    listenWhen: (_, state) => state.message != null,
    listener: (context, state) => showNotice(context, state.message!),
    buildWhen: (before, after) =>
        before.status != after.status ||
        before.isAdmin != after.isAdmin ||
        before.busy != after.busy,
    builder: (context, state) => switch (state.status) {
      AuthStatus.loading => const _Loading(),
      AuthStatus.signedOut => const LoginPage(),
      AuthStatus.signedIn => MultiBlocProvider(
        // Recrée les flux si le compte ou son rôle change.
        key: ValueKey((state.membre!.uid, state.isAdmin)),
        providers: [
          BlocProvider(
            create: (context) => MessageCubit(context.read<MessageService>()),
          ),
          BlocProvider(
            create: (context) => MembreCubit(context.read<MembreService>()),
          ),
          BlocProvider(
            create: (context) =>
                EvenementCubit(context.read<EvenementService>()),
          ),
          BlocProvider(
            create: (context) => MaterielCubit(context.read<MaterielService>()),
          ),
          BlocProvider(
            create: (context) =>
                EmpruntCubit(context.read<EmpruntService>(), state.membre!),
          ),
        ],
        child: const AppShell(),
      ),
      // Pendant une inscription, le profil arrive juste après le compte.
      AuthStatus.profileMissing =>
        state.busy ? const _Loading() : const _CompleteProfilePage(),
    },
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _CompleteProfilePage extends StatefulWidget {
  const _CompleteProfilePage();

  @override
  State<_CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<_CompleteProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const TitleBlock(
              eyebrow: 'VOTRE COMPTE',
              title: 'Complétez votre profil',
              subtitle: 'Votre profil membre n’a pas pu être chargé.',
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nom complet'),
              validator: Validators.obligatoire,
            ),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Téléphone'),
              validator: Validators.telephone,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                context.read<AuthCubit>().createProfile(
                  name: _name.text,
                  phone: _phone.text,
                );
              },
              child: const Text('Enregistrer'),
            ),
            TextButton(
              onPressed: context.read<AuthCubit>().signOut,
              child: const Text('Se déconnecter'),
            ),
          ],
        ),
      ),
    ),
  );
}
