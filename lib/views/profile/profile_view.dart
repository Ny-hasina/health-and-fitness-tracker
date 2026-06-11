import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/auth_controller.dart';
import '../../models/user_model.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../routes/app_routes.dart';

class ProfileView extends StatefulWidget {
  final User?        user;
  final VoidCallback onRefresh;

  const ProfileView({super.key, this.user, required this.onRefresh});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey     = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _ageCtrl     = TextEditingController();
  final _weightCtrl  = TextEditingController();
  final _heightCtrl  = TextEditingController();
  final _authCtrl    = AuthController();

  String? _selectedGoal;
  bool    _isLoading = false;
  bool    _isEditing = false;

  static const List<String> _goals = [
    'Perte de poids',
    'Prise de masse',
    'Maintien',
    'Endurance',
    'Flexibilité',
  ];

  @override
  void initState() {
    super.initState();
    _fillFields();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  void _fillFields() {
    if (widget.user == null) return;
    final u = widget.user!;
    _nameCtrl.text   = u.name;
    _ageCtrl.text    = u.age?.toString()    ?? '';
    _weightCtrl.text = u.weight?.toString() ?? '';
    _heightCtrl.text = u.height?.toString() ?? '';
    _selectedGoal    = u.goal;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.user == null) return;

    setState(() => _isLoading = true);

    final updated = widget.user!.copyWith(
      name:   _nameCtrl.text.trim(),
      age:    _ageCtrl.text.isNotEmpty
          ? int.tryParse(_ageCtrl.text.trim())
          : null,
      weight: _weightCtrl.text.isNotEmpty
          ? double.tryParse(_weightCtrl.text.trim())
          : null,
      height: _heightCtrl.text.isNotEmpty
          ? double.tryParse(_heightCtrl.text.trim())
          : null,
      goal: _selectedGoal,
    );

    final result = await _authCtrl.updateProfile(updated);

    if (!mounted) return;
    setState(() { _isLoading = false; _isEditing = false; });

    if (result['success']) {
      widget.onRefresh();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profil mis à jour',
              style: GoogleFonts.inter(color: Colors.white)),
          backgroundColor: AppColors.surfaceVariant,
          behavior:        SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'],
              style: GoogleFonts.inter(color: Colors.white)),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        title: Text('Déconnexion',
            style: GoogleFonts.inter(
              color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        content: Text('Confirmer la déconnexion ?',
            style: GoogleFonts.inter(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler',
                style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Déconnexion',
                style: GoogleFonts.inter(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    await _authCtrl.logout();
    if (!mounted) return;
    context.go(AppRoutes.login);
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
                // ── Header ───────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Profil',
                      style: GoogleFonts.inter(
                        fontSize:      24,
                        fontWeight:    FontWeight.w700,
                        color:         AppColors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() {
                        _isEditing = !_isEditing;
                        if (!_isEditing) _fillFields();
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color:        AppColors.surface,
                          borderRadius: BorderRadius.circular(
                              AppDimensions.radiusSmall),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          _isEditing ? 'Annuler' : 'Modifier',
                          style: GoogleFonts.inter(
                            fontSize:   13,
                            fontWeight: FontWeight.w500,
                            color:      AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // ── Avatar ────────────────────────────────────────────────
                Center(
                  child: Container(
                    width:  80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape:  BoxShape.circle,
                      color:  AppColors.surface,
                      border: Border.all(
                          color: AppColors.border, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        widget.user?.name.isNotEmpty == true
                            ? widget.user!.name[0].toUpperCase()
                            : 'A',
                        style: GoogleFonts.inter(
                          fontSize:   32,
                          fontWeight: FontWeight.w700,
                          color:      AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    widget.user?.email ?? '',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color:    AppColors.textSecondary,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ── Champs ────────────────────────────────────────────────
                _SectionLabel(label: 'INFORMATIONS'),
                const SizedBox(height: 12),

                CustomTextField(
                  label:      'Nom',
                  controller: _nameCtrl,
                  prefixIcon: Icons.person_outline,
                  validator:  Validators.name,
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label:        'Âge',
                        controller:   _ageCtrl,
                        prefixIcon:   Icons.cake_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label:        'Poids (kg)',
                        controller:   _weightCtrl,
                        prefixIcon:   Icons.monitor_weight_outlined,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label:        'Taille (cm)',
                        controller:   _heightCtrl,
                        prefixIcon:   Icons.height,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // ── Objectif ──────────────────────────────────────────────
                _SectionLabel(label: 'OBJECTIF'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _goals.map((g) {
                    final selected = g == _selectedGoal;
                    return GestureDetector(
                      onTap: _isEditing
                          ? () => setState(() => _selectedGoal = g)
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          g,
                          style: GoogleFonts.inter(
                            fontSize:   13,
                            fontWeight: FontWeight.w500,
                            color: selected
                                ? AppColors.background
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 32),

                // ── Bouton Save ───────────────────────────────────────────
                if (_isEditing)
                  CustomButton(
                    label:     'Enregistrer',
                    onPressed: _save,
                    isLoading: _isLoading,
                    icon:      Icons.check,
                  ),

                const SizedBox(height: 12),

                // ── Bouton Logout ─────────────────────────────────────────
                CustomButton(
                  label:      'Se déconnecter',
                  onPressed:  _logout,
                  isOutlined: true,
                  icon:       Icons.logout,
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

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.inter(
        fontSize:      12,
        fontWeight:    FontWeight.w600,
        color:         AppColors.textSecondary,
        letterSpacing: 1.2,
      ),
    );
  }
}