import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/workout_controller.dart';
import '../../models/user_model.dart';
import '../../models/workout_model.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AddWorkoutView extends StatefulWidget {
  final User?    user;
  final Workout? workout; // non-null = mode édition

  const AddWorkoutView({super.key, this.user, this.workout});

  @override
  State<AddWorkoutView> createState() => _AddWorkoutViewState();
}

class _AddWorkoutViewState extends State<AddWorkoutView> {
  final _formKey      = GlobalKey<FormState>();
  final _titleCtrl    = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _caloriesCtrl = TextEditingController();
  final _notesCtrl    = TextEditingController();
  final _ctrl         = WorkoutController();

  String   _selectedType = 'Musculation';
  DateTime _selectedDate = DateTime.now();
  bool     _isLoading    = false;

  static const List<String> _types = [
    'Musculation', 'Cardio', 'Yoga', 'HIIT', 'Autre',
  ];

  bool get _isEditing => widget.workout != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final w = widget.workout!;
      _titleCtrl.text    = w.title;
      _durationCtrl.text = w.durationMinutes.toString();
      _caloriesCtrl.text = w.caloriesBurned?.toString() ?? '';
      _notesCtrl.text    = w.notes ?? '';
      _selectedType      = w.type;
      _selectedDate      = DateTime.parse(w.date);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _durationCtrl.dispose();
    _caloriesCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context:      context,
      initialDate:  _selectedDate,
      firstDate:    DateTime(2020),
      lastDate:     DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary:   AppColors.primary,
            onPrimary: AppColors.background,
            surface:   AppColors.surface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.user == null) return;

    setState(() => _isLoading = true);

    final dateStr = _selectedDate.toIso8601String().split('T').first;

    Map<String, dynamic> result;

    if (_isEditing) {
      final updated = widget.workout!.copyWith(
        title:           _titleCtrl.text.trim(),
        type:            _selectedType,
        durationMinutes: int.parse(_durationCtrl.text.trim()),
        caloriesBurned:  _caloriesCtrl.text.isNotEmpty
            ? int.tryParse(_caloriesCtrl.text.trim())
            : null,
        date:  dateStr,
        notes: _notesCtrl.text.isNotEmpty ? _notesCtrl.text.trim() : null,
      );
      result = await _ctrl.updateWorkout(updated);
    } else {
      result = await _ctrl.addWorkout(
        userId:          widget.user!.id!,
        title:           _titleCtrl.text.trim(),
        type:            _selectedType,
        durationMinutes: int.parse(_durationCtrl.text.trim()),
        caloriesBurned:  _caloriesCtrl.text.isNotEmpty
            ? int.tryParse(_caloriesCtrl.text.trim())
            : null,
        date:  dateStr,
        notes: _notesCtrl.text.isNotEmpty ? _notesCtrl.text.trim() : null,
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success']) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'],
              style: GoogleFonts.inter(color: Colors.white)),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier la séance' : 'Nouvelle séance'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingPage),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre 
                CustomTextField(
                  label:      'Titre de la séance',
                  hint:       'Ex: Séance jambes',
                  controller: _titleCtrl,
                  prefixIcon: Icons.title,
                  validator:  (v) => Validators.required(v, 'Le titre'),
                ),
                const SizedBox(height: 16),

                // Type 
                _SectionLabel(label: 'Type'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _types.map((t) {
                    final selected = t == _selectedType;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedType = t),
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
                          t,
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
                const SizedBox(height: 16),

                // Durée + Calories 
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label:        'Durée (min)',
                        controller:   _durationCtrl,
                        prefixIcon:   Icons.timer_outlined,
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            Validators.positiveNumber(v, 'La durée'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label:        'Calories (optionnel)',
                        controller:   _caloriesCtrl,
                        prefixIcon:   Icons.local_fire_department_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                //Date
                _SectionLabel(label: 'Date'),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    width:   double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color:        AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            color: AppColors.textSecondary, size: 18),
                        const SizedBox(width: 12),
                        Text(
                          '${_selectedDate.day.toString().padLeft(2, '0')}/'
                          '${_selectedDate.month.toString().padLeft(2, '0')}/'
                          '${_selectedDate.year}',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color:    AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Notes 
                CustomTextField(
                  label:      'Notes (optionnel)',
                  hint:       'Observations, ressenti...',
                  controller: _notesCtrl,
                  prefixIcon: Icons.notes,
                  maxLines:   3,
                ),
                const SizedBox(height: 32),

                // Bouton Save 
                CustomButton(
                  label:     _isEditing ? 'Enregistrer' : 'Ajouter la séance',
                  onPressed: _save,
                  isLoading: _isLoading,
                  icon:      _isEditing ? Icons.check : Icons.add,
                ),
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
        fontSize:   13,
        fontWeight: FontWeight.w600,
        color:      AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}