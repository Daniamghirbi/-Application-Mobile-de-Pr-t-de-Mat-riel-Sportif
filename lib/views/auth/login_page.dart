import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretdematerielsportif/views/visiteur/visiteur_page.dart';
import 'package:pretdematerielsportif/view_models/auth_cubit.dart';
import 'package:pretdematerielsportif/utils/validators.dart';
import 'package:pretdematerielsportif/utils/constants.dart';
import 'package:pretdematerielsportif/widgets/common.dart';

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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<AuthCubit>();
    if (_createAccount) {
      cubit.createAccount(
        name: _nameController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      cubit.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }
  }

  void _resetPassword() {
    if (Validators.email(_emailController.text) != null) {
      showNotice(context, 'Saisissez d’abord votre adresse e-mail.');
      return;
    }
    context.read<AuthCubit>().resetPassword(_emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthCubit>().state.busy;
    return Scaffold(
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
                    busy: busy,
                    onTogglePassword: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    onForgotPassword: _resetPassword,
                    onSignIn: _submit,
                    onToggleMode: () => setState(() {
                      _createAccount = !_createAccount;
                      _formKey.currentState?.reset();
                    }),
                  );
                  if (wide) {
                    return Container(
                      decoration: BoxDecoration(
                        color: context.surface,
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
    required this.busy,
    required this.onTogglePassword,
    required this.onForgotPassword,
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
  final bool busy;
  final VoidCallback onTogglePassword;
  final VoidCallback onForgotPassword;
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
          createAccount ? 'Créer un compte' : 'Bon retour !',
          style: TextStyle(
            color: context.ink,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Connectez-vous à votre espace membre.',
          style: TextStyle(color: context.muted, fontSize: 14),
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
              context,
              hint: 'Votre nom',
              icon: Icons.person_outline_rounded,
            ),
            validator: Validators.obligatoire,
          ),
          const SizedBox(height: 14),
          const _FormLabel('Numéro de téléphone'),
          const SizedBox(height: 8),
          TextFormField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.next,
            maxLength: 8,
            decoration: _inputDecoration(
              context,
              hint: '8 chiffres',
              icon: Icons.phone_outlined,
            ).copyWith(counterText: ''),
            validator: Validators.telephone,
          ),
          const SizedBox(height: 14),
        ],
        Text(
          'Adresse e-mail',
          style: TextStyle(
            color: context.ink,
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
            context,
            hint: 'vous@exemple.com',
            icon: Icons.mail_outline_rounded,
          ),
          validator: Validators.email,
        ),
        const SizedBox(height: 17),
        Text(
          'Mot de passe',
          style: TextStyle(
            color: context.ink,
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
                context,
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
          validator: Validators.motDePasse,
        ),
        if (createAccount) ...[
          const SizedBox(height: 14),
          const _FormLabel('Confirmer le mot de passe'),
          const SizedBox(height: 8),
          TextFormField(
            controller: confirmPasswordController,
            obscureText: obscurePassword,
            decoration: _inputDecoration(
              context,
              hint: 'Retapez le mot de passe',
              icon: Icons.lock_reset_outlined,
            ),
            validator: (value) => value != passwordController.text
                ? 'Les mots de passe ne correspondent pas'
                : null,
          ),
        ],
        const SizedBox(height: 9),
        if (!createAccount)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: busy ? null : onForgotPassword,
              child: const Text('Mot de passe oublié ?'),
            ),
          ),
        const SizedBox(height: 10),
        SizedBox(
          height: 50,
          child: FilledButton.icon(
            onPressed: busy ? null : onSignIn,
            icon: busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login_rounded, size: 18),
            label: Text(createAccount ? 'Créer mon compte' : 'Se connecter'),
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
              ? 'Vous avez déjà un compte ?'
              : 'Nouveau dans le club ?',
          textAlign: TextAlign.center,
          style: TextStyle(color: context.muted, fontSize: 12),
        ),
        TextButton(
          onPressed: busy ? null : onToggleMode,
          child: Text(
            createAccount ? 'Se connecter' : 'Créer un compte membre',
          ),
        ),
        TextButton(
          onPressed: busy
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const VisiteurPage()),
                ),
          child: const Text('Continuer en visiteur'),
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
    style: TextStyle(
      color: context.ink,
      fontSize: 12,
      fontWeight: FontWeight.w700,
    ),
  );
}

InputDecoration _inputDecoration(
  BuildContext context, {
  required String hint,
  required IconData icon,
}) => InputDecoration(
  hintText: hint,
  prefixIcon: Icon(icon, size: 19),
  filled: true,
  fillColor: context.champ,
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: BorderSide(color: context.bordure),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: BorderSide(color: context.bordure),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: BorderSide(color: context.accent, width: 1.5),
  ),
);
