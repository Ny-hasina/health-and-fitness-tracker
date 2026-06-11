import 'package:flutter/material.dart';
import '../../models/user_model.dart';

class ProfileView extends StatelessWidget {
  final User? user;
  final VoidCallback onRefresh;
  const ProfileView({super.key, this.user, required this.onRefresh});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Profil — bientôt')));
}