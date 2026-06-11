import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/workout_model.dart';

class ProgressView extends StatelessWidget {
  final User? user;
  final List<Workout> workouts;
  final VoidCallback onRefresh;
  const ProgressView({super.key, this.user, required this.workouts, required this.onRefresh});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Progrès — bientôt')));
}