import '../models/workout_model.dart';
import '../models/weight_entry_model.dart';
import '../services/database_service.dart';

class WorkoutController {
  final DatabaseService _db = DatabaseService();

  // WORKOUTS 

  Future<List<Workout>> getWorkouts(int userId) async {
    try {
      return await _db.getWorkoutsByUser(userId);
    } catch (e) {
      throw Exception('Erreur chargement séances : $e');
    }
  }

  Future<Map<String, dynamic>> addWorkout({
    required int userId,
    required String title,
    required String type,
    required int durationMinutes,
    int? caloriesBurned,
    required String date,
    String? notes,
  }) async {
    try {
      // Validation
      if (title.trim().isEmpty) {
        return {'success': false, 'message': 'Le titre est obligatoire.'};
      }
      if (durationMinutes <= 0) {
        return {'success': false, 'message': 'La durée doit être supérieure à 0.'};
      }

      final workout = Workout(
        userId:          userId,
        title:           title.trim(),
        type:            type,
        durationMinutes: durationMinutes,
        caloriesBurned:  caloriesBurned,
        date:            date,
        notes:           notes,
      );

      final created = await _db.createWorkout(workout);
      return {'success': true, 'workout': created};
    } catch (e) {
      return {'success': false, 'message': 'Erreur : $e'};
    }
  }

  Future<Map<String, dynamic>> updateWorkout(Workout workout) async {
    try {
      if (workout.title.trim().isEmpty) {
        return {'success': false, 'message': 'Le titre est obligatoire.'};
      }
      await _db.updateWorkout(workout);
      return {'success': true};
    } catch (e) {
      return {'success': false, 'message': 'Erreur : $e'};
    }
  }

  Future<Map<String, dynamic>> deleteWorkout(int id) async {
    try {
      await _db.deleteWorkout(id);
      return {'success': true};
    } catch (e) {
      return {'success': false, 'message': 'Erreur : $e'};
    }
  }

  // STATISTIQUES

  // Total séances ce mois
  int getTotalWorkoutsThisMonth(List<Workout> workouts) {
    final now = DateTime.now();
    return workouts.where((w) {
      final date = DateTime.parse(w.date);
      return date.month == now.month && date.year == now.year;
    }).length;
  }

  // Total calories brûlées ce mois
  int getTotalCaloriesThisMonth(List<Workout> workouts) {
    final now = DateTime.now();
    return workouts
        .where((w) {
          final date = DateTime.parse(w.date);
          return date.month == now.month && date.year == now.year;
        })
        .fold(0, (sum, w) => sum + (w.caloriesBurned ?? 0));
  }

  // Total minutes ce mois
  int getTotalMinutesThisMonth(List<Workout> workouts) {
    final now = DateTime.now();
    return workouts
        .where((w) {
          final date = DateTime.parse(w.date);
          return date.month == now.month && date.year == now.year;
        })
        .fold(0, (sum, w) => sum + w.durationMinutes);
  }

  //WEIGHT ENTRIES

  Future<List<WeightEntry>> getWeightEntries(int userId) async {
    try {
      return await _db.getWeightEntriesByUser(userId);
    } catch (e) {
      throw Exception('Erreur chargement poids : $e');
    }
  }

  Future<Map<String, dynamic>> addWeightEntry({
    required int userId,
    required double weight,
    required String date,
  }) async {
    try {
      if (weight <= 0) {
        return {'success': false, 'message': 'Le poids doit être supérieur à 0.'};
      }
      final entry = WeightEntry(userId: userId, weight: weight, date: date);
      final created = await _db.createWeightEntry(entry);
      return {'success': true, 'entry': created};
    } catch (e) {
      return {'success': false, 'message': 'Erreur : $e'};
    }
  }

  Future<Map<String, dynamic>> deleteWeightEntry(int id) async {
    try {
      await _db.deleteWeightEntry(id);
      return {'success': true};
    } catch (e) {
      return {'success': false, 'message': 'Erreur : $e'};
    }
  }
}