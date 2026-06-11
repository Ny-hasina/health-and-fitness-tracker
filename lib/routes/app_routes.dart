import 'package:go_router/go_router.dart';
import '../views/auth/login_view.dart';
import '../views/auth/register_view.dart';
import '../views/home/home_view.dart';
import '../controllers/auth_controller.dart';

class AppRoutes {
  static const login    = '/login';
  static const register = '/register';
  static const home     = '/home';

  static final router = GoRouter(
    initialLocation: login,
    redirect: (context, state) async {
      final isLoggedIn = await AuthController().isLoggedIn();
      final onAuth = state.matchedLocation == login ||
                     state.matchedLocation == register;

      if (isLoggedIn && onAuth) return home;
      if (!isLoggedIn && !onAuth) return login;
      return null;
    },
    routes: [
      GoRoute(path: login,    builder: (_, __) => const LoginView()),
      GoRoute(path: register, builder: (_, __) => const RegisterView()),
      GoRoute(path: home,     builder: (_, __) => const HomeView()),
    ],
  );
}