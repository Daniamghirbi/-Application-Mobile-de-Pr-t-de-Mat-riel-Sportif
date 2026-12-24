import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pretdematerielsportif/services/emprunt_service.dart';
import 'package:pretdematerielsportif/services/materiel_service.dart';
import 'package:pretdematerielsportif/services/auth_service.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/utils/firebase_config.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/views/auth/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var ready = false;
  try {
    ready = await FirebaseConfig.initialize();
  } catch (error) {
    debugPrint('Initialisation Firebase impossible : $error');
  }
  runApp(
    ready
        ? SportAssociatifApp(
            authService: AuthService(),
            materielService: MaterielService(),
            empruntService: EmpruntService(),
          )
        : const _FirebaseUnavailableApp(),
  );
}

class SportAssociatifApp extends StatelessWidget {
  const SportAssociatifApp({
    super.key,
    required this.authService,
    required this.materielService,
    required this.empruntService,
  });
  final AuthService authService;
  final MaterielService materielService;
  final EmpruntService empruntService;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: materielService),
      RepositoryProvider.value(value: empruntService),
    ],
    child: BlocProvider(
      create: (_) => AuthCubit(authService),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SportAssociatif',
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: kCanvas,
          colorScheme: ColorScheme.fromSeed(seedColor: kGreen),
        ),
        home: const AuthGate(),
      ),
    ),
  );
}

class _FirebaseUnavailableApp extends StatelessWidget {
  const _FirebaseUnavailableApp();

  @override
  Widget build(BuildContext context) => const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Firebase n’est pas disponible sur cet appareil.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}
