import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'core/presentation/pages/page_principale.dart';
import 'features/auth/data/auth_service.dart';
import 'features/auth/presentation/pages/page_connexion.dart';

class GameStoreApp extends StatelessWidget {
  const GameStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GameStore',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: Colors.grey.shade100,
      ),
      home: const GardeAuthentification(),
    );
  }
}

class GardeAuthentification extends StatefulWidget {
  const GardeAuthentification({super.key});

  @override
  State<GardeAuthentification> createState() => _GardeAuthentificationState();
}

class _GardeAuthentificationState extends State<GardeAuthentification> {
  late final Stream<User?> _fluxUtilisateur;

  @override
  void initState() {
    super.initState();
    _fluxUtilisateur = AuthService().changementsUtilisateur;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _fluxUtilisateur,
      builder: (BuildContext context, AsyncSnapshot<User?> instantane) {
        if (instantane.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (instantane.data == null) {
          return const PageConnexion();
        }

        return const PagePrincipale();
      },
    );
  }
}
