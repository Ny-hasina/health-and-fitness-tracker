import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../controllers/workout_controller.dart';
import '../../models/user_model.dart';
import '../../models/workout_model.dart';
import '../../models/weight_entry_model.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../utils/validators.dart';

class ProgressView extends StatefulWidget {
  final User?         user;
  final List<Workout> workouts;
  final VoidCallback  onRefresh;

  const ProgressView({
    super.key,
    this.user,
    required this.workouts,
    required this.onRefresh,
  });

  @override
  State<ProgressView> createState() => _ProgressViewState();
}

class _ProgressViewState extends State<ProgressView> {
  final WorkoutController _ctrl        = WorkoutController();
  final TextEditingController _weightCtrl = TextEditingController();

  List<WeightEntry> _weightEntries = [];
  bool              _isLoading     = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (widget.user == null) return;
    setState(() => _isLoading = true);
    final entries = await _ctrl.getWeightEntries(widget.user!.id!);
    setState(() {
      _weightEntries = entries;
      _isLoading     = false;
    });
  }

  Future<void> _addWeight() async {
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet(
      context:            context,
      backgroundColor:    AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppDimensions.paddingPage,
          AppDimensions.paddingPage,
          AppDimensions.paddingPage,
          MediaQuery.of(context).viewInsets.bottom + AppDimensions.paddingPage,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color:        AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Ajouter un poids',
                style: GoogleFonts.inter(
                  fontSize:   18,
                  fontWeight: FontWeight.w700,
                  color:      AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              CustomTextField(
                label:        'Poids (kg)',
                hint:         'Ex: 72.5',
                controller:   _weightCtrl,
                prefixIcon:   Icons.monitor_weight_outlined,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator:    (v) => Validators.positiveNumber(v, 'Le poids'),
              ),
              const SizedBox(height: 16),
              CustomButton(
                label:     'Enregistrer',
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final weight = double.tryParse(_weightCtrl.text.trim());
                  if (weight == null) return;

                  final date = DateTime.now().toIso8601String().split('T').first;
                  final result = await _ctrl.addWeightEntry(
                    userId: widget.user!.id!,
                    weight: weight,
                    date:   date,
                  );

                  if (!mounted) return;
                  Navigator.pop(context);
                  _weightCtrl.clear();

                  if (result['success']) {
                    _load();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(result['message'],
                            style: GoogleFonts.inter(color: Colors.white)),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteWeight(int id) async {
    await _ctrl.deleteWeightEntry(id);
    _load();
  }

  // Données pour le graphique barres (séances par semaine)
  List<BarChartGroupData> _buildBarData() {
    final now   = DateTime.now();
    final weeks = List.generate(6, (i) {
      final weekStart = now.subtract(Duration(days: now.weekday - 1 + (5 - i) * 7));
      return weekStart;
    });

    return weeks.asMap().entries.map((entry) {
      final i         = entry.key;
      final weekStart = entry.value;
      final weekEnd   = weekStart.add(const Duration(days: 6));

      final count = widget.workouts.where((w) {
        final d = DateTime.parse(w.date);
        return d.isAfter(weekStart.subtract(const Duration(days: 1))) &&
               d.isBefore(weekEnd.add(const Duration(days: 1)));
      }).length;

      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY:   count.toDouble(),
            color: AppColors.primary,
            width: 18,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();
  }

  // Données pour le graphique ligne (évolution du poids)
  List<FlSpot> _buildWeightSpots() {
    if (_weightEntries.isEmpty) return [];
    return _weightEntries.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.weight);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final totalWorkouts = _ctrl.getTotalWorkoutsThisMonth(widget.workouts);
    final totalCalories = _ctrl.getTotalCaloriesThisMonth(widget.workouts);
    final totalMinutes  = _ctrl.getTotalMinutesThisMonth(widget.workouts);

    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.paddingPage),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header ─────────────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progrès',
                          style: GoogleFonts.inter(
                            fontSize:      24,
                            fontWeight:    FontWeight.w700,
                            color:         AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        GestureDetector(
                          onTap: _addWeight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color:        AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusSmall),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.add,
                                    color: AppColors.textPrimary, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  'Poids',
                                  style: GoogleFonts.inter(
                                    fontSize:   13,
                                    fontWeight: FontWeight.w500,
                                    color:      AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ── Stats du mois ──────────────────────────────────────
                    _SectionLabel(label: 'CE MOIS-CI'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _StatCard(
                          label: 'Séances',
                          value: '$totalWorkouts',
                          icon:  Icons.fitness_center,
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _StatCard(
                          label: 'Calories',
                          value: '$totalCalories',
                          icon:  Icons.local_fire_department_outlined,
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _StatCard(
                          label: 'Minutes',
                          value: '$totalMinutes',
                          icon:  Icons.timer_outlined,
                        )),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // ── Graphique séances par semaine ──────────────────────
                    _SectionLabel(label: 'SÉANCES / SEMAINE'),
                    const SizedBox(height: 12),
                    Container(
                      height:  200,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:        AppColors.surface,
                        borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMedium),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: widget.workouts.isEmpty
                          ? _ChartEmpty()
                          : BarChart(
                              BarChartData(
                                barGroups:    _buildBarData(),
                                borderData:   FlBorderData(show: false),
                                gridData:     FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (_) => FlLine(
                                    color:       AppColors.border,
                                    strokeWidth: 1,
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles:    true,
                                      reservedSize:  28,
                                      getTitlesWidget: (v, _) => Text(
                                        v.toInt().toString(),
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          color:    AppColors.textHint,
                                        ),
                                      ),
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (v, _) {
                                        const labels = [
                                          'S1','S2','S3','S4','S5','S6'
                                        ];
                                        return Text(
                                          labels[v.toInt()],
                                          style: GoogleFonts.inter(
                                            fontSize: 10,
                                            color:    AppColors.textHint,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                ),
                              ),
                            ),
                    ),

                    const SizedBox(height: 28),

                    // ── Graphique évolution du poids ───────────────────────
                    _SectionLabel(label: 'ÉVOLUTION DU POIDS'),
                    const SizedBox(height: 12),
                    Container(
                      height:  200,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:        AppColors.surface,
                        borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMedium),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: _weightEntries.length < 2
                          ? _ChartEmpty(
                              message: 'Ajoute au moins 2 entrées\npour voir le graphique.',
                            )
                          : LineChart(
                              LineChartData(
                                lineBarsData: [
                                  LineChartBarData(
                                    spots:          _buildWeightSpots(),
                                    isCurved:       true,
                                    color:          AppColors.primary,
                                    barWidth:       2,
                                    dotData:        FlDotData(
                                      getDotPainter: (_, __, ___, ____) =>
                                          FlDotCirclePainter(
                                            radius:    3,
                                            color:     AppColors.primary,
                                            strokeWidth: 0,
                                          ),
                                    ),
                                    belowBarData: BarAreaData(
                                      show:  true,
                                      color: AppColors.primary.withOpacity(0.08),
                                    ),
                                  ),
                                ],
                                borderData: FlBorderData(show: false),
                                gridData:   FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (_) => FlLine(
                                    color:       AppColors.border,
                                    strokeWidth: 1,
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles:   true,
                                      reservedSize: 36,
                                      getTitlesWidget: (v, _) => Text(
                                        '${v.toStringAsFixed(1)}',
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          color:    AppColors.textHint,
                                        ),
                                      ),
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (v, _) {
                                        final i = v.toInt();
                                        if (i >= _weightEntries.length) {
                                          return const SizedBox();
                                        }
                                        final date = _weightEntries[i].date;
                                        final parts = date.split('-');
                                        return Text(
                                          '${parts[2]}/${parts[1]}',
                                          style: GoogleFonts.inter(
                                            fontSize: 9,
                                            color:    AppColors.textHint,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                ),
                              ),
                            ),
                    ),

                    const SizedBox(height: 28),

                    // ── Historique poids ───────────────────────────────────
                    _SectionLabel(label: 'HISTORIQUE POIDS'),
                    const SizedBox(height: 12),

                    if (_weightEntries.isEmpty)
                      Container(
                        width:   double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color:        AppColors.surface,
                          borderRadius: BorderRadius.circular(
                              AppDimensions.radiusMedium),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          'Aucune entrée de poids.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color:    AppColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      ...List.generate(
                        _weightEntries.reversed.take(5).length,
                        (i) {
                          final entry =
                              _weightEntries.reversed.toList()[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color:        AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusMedium),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    entry.date,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color:    AppColors.textSecondary,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        '${entry.weight} kg',
                                        style: GoogleFonts.inter(
                                          fontSize:   15,
                                          fontWeight: FontWeight.w600,
                                          color:      AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      GestureDetector(
                                        onTap: () =>
                                            _deleteWeight(entry.id!),
                                        child: const Icon(
                                          Icons.delete_outline,
                                          color: AppColors.error,
                                          size:  18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// WIDGETS LOCAUX
// ════════════════════════════════════════════════════════════════════════════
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

class _StatCard extends StatelessWidget {
  final String   label;
  final String   value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});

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
          Icon(icon, color: AppColors.textPrimary, size: 18),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize:      20,
              fontWeight:    FontWeight.w700,
              color:         AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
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

class _ChartEmpty extends StatelessWidget {
  final String message;
  const _ChartEmpty({
    this.message = 'Pas encore de données.',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontSize: 13,
          color:    AppColors.textSecondary,
          height:   1.5,
        ),
      ),
    );
  }
}