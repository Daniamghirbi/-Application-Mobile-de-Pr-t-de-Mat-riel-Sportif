import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';
import 'package:pretdematerielsportif/utils/firebase_config.dart';
import 'package:pretdematerielsportif/services/auth_service.dart';
import 'package:pretdematerielsportif/views/app_shell.dart';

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
        showNotice(
          context,
          'Firebase non configuré : création de compte indisponible.',
        );
        return;
      }
      showNotice(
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
        showNotice(context, message);
        return;
      } catch (error) {
        if (!mounted) return;
        showNotice(context, 'Impossible d’enregistrer : $error');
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
      backgroundColor: kCanvas,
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
                        child: BrandMark(),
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
        const BrandMark(),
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
            color: kInk,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Connectez-vous à votre espace membre.',
          style: TextStyle(color: kMuted, fontSize: 14),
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
            color: kInk,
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
            color: kInk,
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
                  activeColor: kGreen,
                ),
                const Text(
                  'Se souvenir de moi',
                  style: TextStyle(color: kMuted, fontSize: 12),
                ),
              ],
            );
            final forgot = TextButton(
              onPressed: () => showNotice(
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
              backgroundColor: kGreen,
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
          style: TextStyle(color: kMuted, fontSize: 12),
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
            style: TextStyle(color: kMuted, fontSize: 10),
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
      color: kInk,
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
    borderSide: const BorderSide(color: kGreen, width: 1.5),
  ),
);
