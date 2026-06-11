import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/workout_controller.dart';
import '../../models/user_model.dart';
import '../../models/workout_model.dart';
import '../../utils/constants.dart';
import 'add_workout_view.dart';

class WorkoutListView extends StatefulWidget {
  final User?        user;
  final VoidCallback onRefresh;

  const WorkoutListView({
    super.key,
    this.user,
    required this.onRefresh,
  });

  @override
  State<WorkoutListView> createState() => _WorkoutListViewState();
}

class _WorkoutListViewState extends State<WorkoutListView> {
  final WorkoutController _ctrl = WorkoutController();

  List<Workout> _workouts    = [];
  bool          _isLoading   = true;
  String        _filterType  = 'Tous';

  static const List<String> _types = [
    'Tous', 'Musculation', 'Cardio', 'Yoga', 'HIIT', 'Autre',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.user == null) return;
    setState(() => _isLoading = true);
    final data = await _ctrl.getWorkouts(widget.user!.id!);
    setState(() {
      _workouts  = data;
      _isLoading = false;
    });
  }

  List<Workout> get _filtered {
    if (_filterType == 'Tous') return _workouts;
    return _workouts.where((w) => w.type == _filterType).toList();
  }

  Future<void> _delete(Workout workout) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        title: Text(
          'Supprimer',
          style: GoogleFonts.inter(
            color: AppColors.textPrimary, fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Supprimer "${workout.title}" ?',
          style: GoogleFonts.inter(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler',
                style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Supprimer',
                style: GoogleFonts.inter(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result = await _ctrl.deleteWorkout(workout.id!);
    if (!mounted) return;

    if (result['success']) {
      _load();
      widget.onRefresh();
    } else {
      _showSnack(result['message'], isError: true);
    }
  }

  Future<void> _openAdd({Workout? existing}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddWorkoutView(
          user:    widget.user,
          workout: existing,
        ),
      ),
    );
    if (result == true) {
      _load();
      widget.onRefresh();
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: isError ? AppColors.error : AppColors.surfaceVariant,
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //  Header 
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.paddingPage, 20,
                AppDimensions.paddingPage, 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Mes Séances',
                    style: GoogleFonts.inter(
                      fontSize:   24,
                      fontWeight: FontWeight.w700,
                      color:      AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _openAdd(),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color:        AppColors.primary,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                      ),
                      child: const Icon(Icons.add,
                          color: AppColors.background, size: 22),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Filtres 
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingPage),
                itemCount: _types.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final t        = _types[i];
                  final selected = t == _filterType;
                  return GestureDetector(
                    onTap: () => setState(() => _filterType = t),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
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
                      child: Center(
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
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // ── Liste 
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primary),
                    )
                  : _filtered.isEmpty
                      ? _EmptyWorkouts(onAdd: () => _openAdd())
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppDimensions.paddingPage, 0,
                            AppDimensions.paddingPage, 24,
                          ),
                          itemCount: _filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) => _WorkoutTile(
                            workout:  _filtered[i],
                            onEdit:   () => _openAdd(existing: _filtered[i]),
                            onDelete: () => _delete(_filtered[i]),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}


// WORKOUT TILE

class _WorkoutTile extends StatelessWidget {
  final Workout      workout;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _WorkoutTile({
    required this.workout,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border:       Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Icône type
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color:        AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            ),
            child: Icon(
              _iconForType(workout.type),
              color: AppColors.textPrimary,
              size:  20,
            ),
          ),
          const SizedBox(width: 12),

          // Infos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workout.title,
                  style: GoogleFonts.inter(
                    fontSize:   15,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _Tag(label: workout.type),
                    const SizedBox(width: 6),
                    _Tag(label: '${workout.durationMinutes} min'),
                    if (workout.caloriesBurned != null) ...[
                      const SizedBox(width: 6),
                      _Tag(label: '${workout.caloriesBurned} kcal'),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  workout.date,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color:    AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),

          // Actions
          Column(
            children: [
              GestureDetector(
                onTap: onEdit,
                child: const Icon(Icons.edit_outlined,
                    color: AppColors.textSecondary, size: 18),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: onDelete,
                child: const Icon(Icons.delete_outline,
                    color: AppColors.error, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'Musculation': return Icons.fitness_center;
      case 'Cardio':      return Icons.directions_run;
      case 'Yoga':        return Icons.self_improvement;
      case 'HIIT':        return Icons.bolt;
      default:            return Icons.sports;
    }
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color:        AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          color:    AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _EmptyWorkouts extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyWorkouts({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fitness_center,
                color: AppColors.textHint, size: 48),
            const SizedBox(height: 16),
            Text(
              'Aucune séance',
              style: GoogleFonts.inter(
                fontSize:   18,
                fontWeight: FontWeight.w600,
                color:      AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ajoute ta première séance\npour commencer le suivi.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color:    AppColors.textSecondary,
                height:   1.5,
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color:        AppColors.primary,
                  borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium),
                ),
                child: Text(
                  'Ajouter une séance',
                  style: GoogleFonts.inter(
                    fontSize:   14,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.background,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}