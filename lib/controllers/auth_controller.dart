import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class AuthController {
  final DatabaseService _db = DatabaseService();

  // REGISTER
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Vérifier si l'email existe déjà
      final exists = await _db.emailExists(email);
      if (exists) {
        return {'success': false, 'message': 'Cet email est déjà utilisé.'};
      }

      // Créer l'utilisateur
      final user = User(name: name, email: email, password: password);
      final created = await _db.createUser(user);

      // Sauvegarder la session
      await _saveSession(created);

      return {'success': true, 'user': created};
    } catch (e) {
      return {'success': false, 'message': 'Erreur : $e'};
    }
  }

  // LOGIN 
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _db.getUserByEmailAndPassword(email, password);

      if (user == null) {
        return {'success': false, 'message': 'Email ou mot de passe incorrect.'};
      }

      // Sauvegarder la session
      await _saveSession(user);

      return {'success': true, 'user': user};
    } catch (e) {
      return {'success': false, 'message': 'Erreur : $e'};
    }
  }

  //LOGOUT
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  //SESSION 
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id') != null;
  }

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('user_id');
    if (id == null) return null;
    return await _db.getUserById(id);
  }

  //PROFIL
  Future<Map<String, dynamic>> updateProfile(User user) async {
    try {
      await _db.updateUser(user);
      await _saveSession(user);
      return {'success': true};
    } catch (e) {
      return {'success': false, 'message': 'Erreur : $e'};
    }
  }

  // PRIVÉ : sauvegarder la session 
  Future<void> _saveSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', user.id!);
    await prefs.setString('user_name', user.name);
    await prefs.setString('user_email', user.email);
  }
}