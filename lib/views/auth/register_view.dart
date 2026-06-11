import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../routes/app_routes.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey       = GlobalKey<FormState>();
  final _nameCtrl      = TextEditingController();
  final _emailCtrl     = TextEditingController();
  final _passCtrl      = TextEditingController();
  final _confirmCtrl   = TextEditingController();
  final _authCtrl      = AuthController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await _authCtrl.register(
      name:     _nameCtrl.text.trim(),
      email:    _emailCtrl.text.trim(),
      password: _passCtrl.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success']) {
      context.go(AppRoutes.home);
    } else {
      _showError(result['message']);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingPage),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                // ── Titre
                GestureDetector(
                  onTap: () => context.go(AppRoutes.login),
                  child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 24),
                Text(
                  'Créer un compte',
                  style: GoogleFonts.inter(
                    fontSize:      28,
                    fontWeight:    FontWeight.w700,
                    color:         AppColors.textPrimary,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Rejoins FitLife et commence ton parcours.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color:    AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 36),

                // ── Formulaire 
                CustomTextField(
                  label:      'Nom complet',
                  hint:       'Jean Dupont',
                  controller: _nameCtrl,
                  prefixIcon: Icons.person_outline,
                  validator:  Validators.name,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label:        'Email',
                  hint:         'exemple@email.com',
                  controller:   _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon:   Icons.mail_outline,
                  validator:    Validators.email,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label:      'Mot de passe',
                  controller: _passCtrl,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  validator:  Validators.password,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label:      'Confirmer le mot de passe',
                  controller: _confirmCtrl,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  validator:  (v) => Validators.confirmPassword(v, _passCtrl.text),
                ),

                const SizedBox(height: 32),

                // ── Bouton Register
                CustomButton(
                  label:     'Créer mon compte',
                  onPressed: _register,
                  isLoading: _isLoading,
                ),

                const SizedBox(height: 24),

                // ── Lien Login 
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Déjà un compte ? ',
                      style: GoogleFonts.inter(
                        color:    AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.go(AppRoutes.login),
                      child: Text(
                        'Se connecter',
                        style: GoogleFonts.inter(
                          color:           AppColors.textPrimary,
                          fontSize:        14,
                          fontWeight:      FontWeight.w600,
                          decoration:      TextDecoration.underline,
                          decorationColor: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}