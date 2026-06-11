import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/exercise_controller.dart';
import '../../models/exercise_model.dart';
import '../../utils/constants.dart';

class ExerciseListView extends StatefulWidget {
  const ExerciseListView({super.key});

  @override
  State<ExerciseListView> createState() => _ExerciseListViewState();
}

class _ExerciseListViewState extends State<ExerciseListView> {
  final ExerciseController _ctrl        = ExerciseController();
  final TextEditingController _searchCtrl = TextEditingController();

  List<Exercise> _exercises     = [];
  List<Exercise> _filtered      = [];
  List<String>   _bodyParts     = ['Tous'];
  String         _selectedPart  = 'Tous';
  bool           _isLoading     = true;
  String?        _error;

  @override
  void initState() {
    super.initState();
    _loadAll();
    _searchCtrl.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() { _isLoading = true; _error = null; });

    // Charger body parts + exercices en parallèle
    final results = await Future.wait([
      _ctrl.getBodyPartList(),
      _ctrl.getExercises(limit: 30),
    ]);

    if (!mounted) return;

    final partsResult     = results[0];
    final exercisesResult = results[1];

    if (partsResult['success'] && exercisesResult['success']) {
      final parts = List<String>.from(partsResult['parts']);
      setState(() {
        _bodyParts  = ['Tous', ...parts];
        _exercises  = exercisesResult['exercises'];
        _filtered   = _exercises;
        _isLoading  = false;
      });
    } else {
      setState(() {
        _error     = exercisesResult['message'] ?? 'Erreur de chargement.';
        _isLoading = false;
      });
    }
  }

  Future<void> _filterByBodyPart(String part) async {
    setState(() {
      _selectedPart = part;
      _isLoading    = true;
      _error        = null;
    });

    if (part == 'Tous') {
      final result = await _ctrl.getExercises(limit: 30);
      if (!mounted) return;
      if (result['success']) {
        setState(() {
          _exercises = result['exercises'];
          _filtered  = _ctrl.searchExercises(_exercises, _searchCtrl.text);
          _isLoading = false;
        });
      } else {
        setState(() { _error = result['message']; _isLoading = false; });
      }
    } else {
      final result = await _ctrl.getExercisesByBodyPart(part);
      if (!mounted) return;
      if (result['success']) {
        setState(() {
          _exercises = result['exercises'];
          _filtered  = _ctrl.searchExercises(_exercises, _searchCtrl.text);
          _isLoading = false;
        });
      } else {
        setState(() { _error = result['message']; _isLoading = false; });
      }
    }
  }

  void _onSearch() {
    setState(() {
      _filtered = _ctrl.searchExercises(_exercises, _searchCtrl.text);
    });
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
              child: Text(
                'Exercices',
                style: GoogleFonts.inter(
                  fontSize:      24,
                  fontWeight:    FontWeight.w700,
                  color:         AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
            ),

            const SizedBox(height: 16),

            //  Barre de recherche 
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingPage),
              child: TextField(
                controller: _searchCtrl,
                style: GoogleFonts.inter(
                    color: AppColors.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText:  'Rechercher un exercice...',
                  prefixIcon: const Icon(Icons.search,
                      color: AppColors.textSecondary, size: 20),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close,
                              color: AppColors.textSecondary, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            _onSearch();
                          },
                        )
                      : null,
                ),
              ),
            ),

            const SizedBox(height: 12),

            //  Filtres body part 
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingPage),
                itemCount: _bodyParts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final part     = _bodyParts[i];
                  final selected = part == _selectedPart;
                  return GestureDetector(
                    onTap: () => _filterByBodyPart(part),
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
                          _capitalize(part),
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

            //  Contenu 
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primary),
                    )
                  : _error != null
                      ? _ErrorState(
                          message:   _error!,
                          onRetry:   _loadAll,
                        )
                      : _filtered.isEmpty
                          ? _EmptyState()
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                AppDimensions.paddingPage, 0,
                                AppDimensions.paddingPage, 24,
                              ),
                              itemCount: _filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, i) =>
                                  _ExerciseTile(exercise: _filtered[i]),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}


// EXERCISE TILE

class _ExerciseTile extends StatelessWidget {
  final Exercise exercise;
  const _ExerciseTile({required this.exercise});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:        AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border:       Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // GIF miniature
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
              child: Image.network(
                exercise.gifUrl,
                width:  56,
                height: 56,
                fit:    BoxFit.cover,
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : Container(
                        width: 56, height: 56,
                        color: AppColors.surfaceVariant,
                        child: const Center(
                          child: SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.textHint,
                            ),
                          ),
                        ),
                      ),
                errorBuilder: (_, __, ___) => Container(
                  width: 56, height: 56,
                  color: AppColors.surfaceVariant,
                  child: const Icon(Icons.fitness_center,
                      color: AppColors.textHint, size: 24),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _capitalize(exercise.name),
                    style: GoogleFonts.inter(
                      fontSize:   14,
                      fontWeight: FontWeight.w600,
                      color:      AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _Tag(label: _capitalize(exercise.bodyPart)),
                      const SizedBox(width: 6),
                      _Tag(label: _capitalize(exercise.target)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _capitalize(exercise.equipment),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color:    AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(Icons.chevron_right,
                color: AppColors.textHint, size: 20),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context:       context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      isScrollControlled: true,
      builder: (_) => _ExerciseDetail(exercise: exercise),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}


// EXERCISE DETAIL (bottom sheet)

class _ExerciseDetail extends StatelessWidget {
  final Exercise exercise;
  const _ExerciseDetail({required this.exercise});

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize:     0.92,
      minChildSize:     0.4,
      expand: false,
      builder: (_, scrollCtrl) => SingleChildScrollView(
        controller: scrollCtrl,
        padding: const EdgeInsets.all(AppDimensions.paddingPage),
        child: Column(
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

            // GIF grand format
            Center(
              child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMedium),
                child: Image.network(
                  exercise.gifUrl,
                  height: 200,
                  fit:    BoxFit.contain,
                  errorBuilder: (_, __, ___) => Container(
                    height: 200,
                    color:  AppColors.surfaceVariant,
                    child: const Icon(Icons.fitness_center,
                        color: AppColors.textHint, size: 48),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Nom
            Text(
              _capitalize(exercise.name),
              style: GoogleFonts.inter(
                fontSize:      22,
                fontWeight:    FontWeight.w700,
                color:         AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),

            // Détails
            _DetailRow(label: 'Partie du corps', value: _capitalize(exercise.bodyPart)),
            _DetailRow(label: 'Muscle ciblé',    value: _capitalize(exercise.target)),
            _DetailRow(label: 'Équipement',       value: _capitalize(exercise.equipment)),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.inter(
                  fontSize: 14, color: AppColors.textSecondary)),
          Text(value,
              style: GoogleFonts.inter(
                fontSize:   14,
                fontWeight: FontWeight.w600,
                color:      AppColors.textPrimary,
              )),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// WIDGETS UTILITAIRES
// ════════════════════════════════════════════════════════════════════════════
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
      child: Text(label,
          style: GoogleFonts.inter(
              fontSize: 11, color: AppColors.textSecondary)),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String       message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, color: AppColors.textHint, size: 48),
            const SizedBox(height: 16),
            Text('Impossible de charger',
                style: GoogleFonts.inter(
                  fontSize:   18,
                  fontWeight: FontWeight.w600,
                  color:      AppColors.textPrimary,
                )),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color:        AppColors.primary,
                  borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium),
                ),
                child: Text('Réessayer',
                    style: GoogleFonts.inter(
                      fontSize:   14,
                      fontWeight: FontWeight.w600,
                      color:      AppColors.background,
                    )),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off, color: AppColors.textHint, size: 48),
          const SizedBox(height: 16),
          Text('Aucun résultat',
              style: GoogleFonts.inter(
                fontSize:   18,
                fontWeight: FontWeight.w600,
                color:      AppColors.textPrimary,
              )),
          const SizedBox(height: 8),
          Text('Essaie un autre terme\nou une autre catégorie.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 13,
                  color:    AppColors.textSecondary,
                  height:   1.5)),
        ],
      ),
    );
  }
}