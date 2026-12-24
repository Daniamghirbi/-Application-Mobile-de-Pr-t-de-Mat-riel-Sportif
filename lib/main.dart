import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:pretdematerielsportif/services/maintenance_service.dart';
import 'package:pretdematerielsportif/services/message_service.dart';
import 'package:pretdematerielsportif/services/membre_service.dart';
import 'package:pretdematerielsportif/services/evenement_service.dart';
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
            messageService: MessageService(),
            membreService: MembreService(),
            evenementService: EvenementService(),
            maintenanceService: MaintenanceService(),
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
    required this.messageService,
    required this.membreService,
    required this.evenementService,
    required this.maintenanceService,
  });
  final AuthService authService;
  final MaterielService materielService;
  final EmpruntService empruntService;
  final MessageService messageService;
  final MembreService membreService;
  final EvenementService evenementService;
  final MaintenanceService maintenanceService;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: materielService),
      RepositoryProvider.value(value: empruntService),
      RepositoryProvider.value(value: messageService),
      RepositoryProvider.value(value: membreService),
      RepositoryProvider.value(value: evenementService),
      RepositoryProvider.value(value: maintenanceService),
    ],
    child: BlocProvider(
      create: (_) => AuthCubit(authService),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SportAssociatif',
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        // Heure et batterie lisibles en mode clair comme en mode sombre.
        builder: (context, page) => AnnotatedRegion<SystemUiOverlayStyle>(
          value:
              (Theme.of(context).brightness == Brightness.dark
                      ? SystemUiOverlayStyle.light
                      : SystemUiOverlayStyle.dark)
                  .copyWith(statusBarColor: Colors.transparent),
          child: page!,
        ),
        home: const AuthGate(),
      ),
    ),
  );
}

ThemeData _theme(Brightness luminosite) => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: luminosite == Brightness.dark
      ? kCanvasSombre
      : kCanvas,
  colorScheme: ColorScheme.fromSeed(seedColor: kGreen, brightness: luminosite),
);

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
