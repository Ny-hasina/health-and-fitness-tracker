import 'package:go_router/go_router.dart';
import '../views/auth/login_view.dart';
import '../views/auth/register_view.dart';
import '../views/home/home_view.dart';

class AppRoutes {
  static const login      = '/login';
  static const register   = '/register';
  static const home       = '/home';
  static const workout    = '/workout';
  static const addWorkout = '/workout/add';
  static const exercises  = '/exercises';
  static const progress   = '/progress';
  static const profile    = '/profile';

  static final router = GoRouter(
    initialLocation: login,
    routes: [
      GoRoute(path: login,    builder: (_, __) => const LoginView()),
      GoRoute(path: register, builder: (_, __) => const RegisterView()),
      GoRoute(path: home,     builder: (_, __) => const HomeView()),
    ],
  );
}