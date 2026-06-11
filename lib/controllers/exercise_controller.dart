import '../models/exercise_model.dart';
import '../services/api_service.dart';

class ExerciseController {
  final ApiService _api = ApiService();

  // CHARGER TOUS LES EXERCICES 
  Future<Map<String, dynamic>> getExercises({int limit = 20}) async {
    try {
      final exercises = await _api.getExercises(limit: limit);
      return {'success': true, 'exercises': exercises};
    } catch (e) {
      return {'success': false, 'message': 'Impossible de charger les exercices : $e'};
    }
  }

  // FILTRER PAR PARTIE DU CORPS 
  Future<Map<String, dynamic>> getExercisesByBodyPart(String bodyPart) async {
    try {
      final exercises = await _api.getExercisesByBodyPart(bodyPart);
      return {'success': true, 'exercises': exercises};
    } catch (e) {
      return {'success': false, 'message': 'Erreur filtre : $e'};
    }
  }

  //LISTE DES PARTIES DU CORPS 
  Future<Map<String, dynamic>> getBodyPartList() async {
    try {
      final parts = await _api.getBodyPartList();
      return {'success': true, 'parts': parts};
    } catch (e) {
      return {'success': false, 'message': 'Erreur chargement filtres : $e'};
    }
  }

  //RECHERCHE LOCALE (filtre sur liste déjà chargée)
  List<Exercise> searchExercises(List<Exercise> exercises, String query) {
    if (query.trim().isEmpty) return exercises;
    final q = query.toLowerCase();
    return exercises.where((e) {
      return e.name.toLowerCase().contains(q) ||
             e.bodyPart.toLowerCase().contains(q) ||
             e.target.toLowerCase().contains(q);
    }).toList();
  }
}