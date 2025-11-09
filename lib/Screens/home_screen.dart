import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatelessWidget {
  final User? user;
  final String? userUid;
  const HomeScreen({super.key, this.user, this.userUid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          "Bienvenido, ${user?.displayName ?? 'usuario'}!",
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
