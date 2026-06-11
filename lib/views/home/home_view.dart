import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/workout_controller.dart';
import '../../models/user_model.dart';
import '../../models/workout_model.dart';
import '../../utils/constants.dart';
import '../workout/workout_list_view.dart';
import '../exercises/exercise_list_view.dart';
import '../progress/progress_view.dart';
import '../profile/profile_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final AuthController    _authCtrl    = AuthController();
  final WorkoutController _workoutCtrl = WorkoutController();

  int      _currentIndex = 0;
  User?    _user;
  List<Workout> _workouts = [];
  bool     _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = await _authCtrl.getCurrentUser();
    if (user != null) {
      final workouts = await _workoutCtrl.getWorkouts(user.id!);
      setState(() {
        _user     = user;
        _workouts = workouts;
      });
    }
    setState(() => _isLoading = false);
  }

  // Pages de la bottom nav
  List<Widget> get _pages => [
    _DashboardTab(
      user:        _user,
      workouts:    _workouts,
      workoutCtrl: _workoutCtrl,
      onRefresh:   _loadData,
    ),
    WorkoutListView(
      user:      _user,
      onRefresh: _loadData,
    ),
    const ExerciseListView(),
    ProgressView(
      user:      _user,
      workouts:  _workouts,
      onRefresh: _loadData,
    ),
    ProfileView(
      user:      _user,
      onRefresh: _loadData,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// DASHBOARD TAB
// ════════════════════════════════════════════════════════════════════════════
class _DashboardTab extends StatelessWidget {
  final User?           user;
  final List<Workout>   workouts;
  final WorkoutController workoutCtrl;
  final VoidCallback    onRefresh;

  const _DashboardTab({
    required this.user,
    required this.workouts,
    required this.workoutCtrl,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final totalWorkouts = workoutCtrl.getTotalWorkoutsThisMonth(workouts);
    final totalCalories = workoutCtrl.getTotalCaloriesThisMonth(workouts);
    final totalMinutes  = workoutCtrl.getTotalMinutesThisMonth(workouts);
    final recentWorkouts = workouts.take(3).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingPage),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bonjour,',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color:    AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      user?.name ?? 'Athlete',
                      style: GoogleFonts.inter(
                        fontSize:   24,
                        fontWeight: FontWeight.w700,
                        color:      AppColors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                // Avatar
                Container(
                  width:  44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                    color: AppColors.surface,
                  ),
                  child: Center(
                    child: Text(
                      user?.name.isNotEmpty == true
                          ? user!.name[0].toUpperCase()
                          : 'A',
                      style: GoogleFonts.inter(
                        fontSize:   18,
                        fontWeight: FontWeight.w700,
                        color:      AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ── Stats ce mois ────────────────────────────────────────────────
            Text(
              'Ce mois-ci',
              style: GoogleFonts.inter(
                fontSize:   13,
                fontWeight: FontWeight.w600,
                color:      AppColors.textSecondary,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Séances',
                    value: '$totalWorkouts',
                    icon:  Icons.fitness_center,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Calories',
                    value: '$totalCalories',
                    icon:  Icons.local_fire_department_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Minutes',
                    value: '$totalMinutes',
                    icon:  Icons.timer_outlined,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ── Séances récentes ─────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Récentes',
                  style: GoogleFonts.inter(
                    fontSize:   13,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.textSecondary,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (recentWorkouts.isEmpty)
              _EmptyState(
                icon:    Icons.fitness_center,
                message: 'Aucune séance enregistrée.\nCommence dès aujourd\'hui !',
              )
            else
              ...recentWorkouts.map((w) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _WorkoutCard(workout: w),
              )),

            const SizedBox(height: 28),

            // ── Objectif ─────────────────────────────────────────────────────
            if (user?.goal != null && user!.goal!.isNotEmpty) ...[
              Text(
                'Objectif',
                style: GoogleFonts.inter(
                  fontSize:   13,
                  fontWeight: FontWeight.w600,
                  color:      AppColors.textSecondary,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width:   double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:        AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                  border:       Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.flag_outlined,
                        color: AppColors.textPrimary, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      user!.goal!,
                      style: GoogleFonts.inter(
                        fontSize:   14,
                        fontWeight: FontWeight.w500,
                        color:      AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// WIDGETS LOCAUX
// ════════════════════════════════════════════════════════════════════════════

class _StatCard extends StatelessWidget {
  final String  label;
  final String  value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.textPrimary, size: 20),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize:   22,
              fontWeight: FontWeight.w700,
              color:      AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color:    AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final Workout workout;
  const _WorkoutCard({required this.workout});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border:       Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color:        AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            ),
            child: const Icon(Icons.fitness_center,
                color: AppColors.textPrimary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workout.title,
                  style: GoogleFonts.inter(
                    fontSize:   14,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${workout.type} • ${workout.durationMinutes} min',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color:    AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            workout.date,
            style: GoogleFonts.inter(
              fontSize: 11,
              color:    AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String   message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width:   double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textHint, size: 36),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              color:    AppColors.textSecondary,
              height:   1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// BOTTOM NAVIGATION BAR
// ════════════════════════════════════════════════════════════════════════════
class _BottomNav extends StatelessWidget {
  final int        currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap:        onTap,
        items: const [
          BottomNavigationBarItem(
            icon:  Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon:  Icon(Icons.fitness_center_outlined),
            activeIcon: Icon(Icons.fitness_center),
            label: 'Séances',
          ),
          BottomNavigationBarItem(
            icon:  Icon(Icons.grid_view_outlined),
            activeIcon: Icon(Icons.grid_view),
            label: 'Exercices',
          ),
          BottomNavigationBarItem(
            icon:  Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'Progrès',
          ),
          BottomNavigationBarItem(
            icon:  Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}