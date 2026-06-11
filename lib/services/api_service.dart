import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/exercise_model.dart';

class ApiService {
  static const String _baseUrl = 'https://exercisedb.p.rapidapi.com';
  static const String _apiKey  = 'b5caee3669mshccb1ebb71ff4fccp13c05bjsndf42f503db71'; // ← on remplace après

  static const Map<String, String> _headers = {
    'X-RapidAPI-Key':  _apiKey,
    'X-RapidAPI-Host': 'exercisedb.p.rapidapi.com',
  };

  // ─── GET : liste d'exercices (avec limite) ──────────────────────────────────
  Future<List<Exercise>> getExercises({int limit = 20}) async {
    try {
      final uri = Uri.parse('$_baseUrl/exercises?limit=$limit&offset=0');
      final response = await http.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Exercise.fromJson(json)).toList();
      } else {
        throw Exception('Erreur API : ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau : $e');
    }
  }

  // ─── GET : exercices par partie du corps ────────────────────────────────────
  Future<List<Exercise>> getExercisesByBodyPart(String bodyPart, {int limit = 20}) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/exercises/bodyPart/$bodyPart?limit=$limit&offset=0',
      );
      final response = await http.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Exercise.fromJson(json)).toList();
      } else {
        throw Exception('Erreur API : ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau : $e');
    }
  }

  // ─── GET : liste des parties du corps disponibles ───────────────────────────
  Future<List<String>> getBodyPartList() async {
    try {
      final uri = Uri.parse('$_baseUrl/exercises/bodyPartList');
      final response = await http.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => e.toString()).toList();
      } else {
        throw Exception('Erreur API : ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau : $e');
    }
  }

  // ─── GET : exercice par id ───────────────────────────────────────────────────
  Future<Exercise> getExerciseById(String id) async {
    try {
      final uri = Uri.parse('$_baseUrl/exercises/exercise/$id');
      final response = await http.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        return Exercise.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Erreur API : ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau : $e');
    }
  }
}