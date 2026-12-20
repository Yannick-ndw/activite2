import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'vue/endroits_interface.dart';

void main() {
  runApp(
    // ProviderScope : obligatoire avec Riverpod. Il stocke tous les
    // providers et les rend accessibles à toute l'application.
    const ProviderScope(
      child: MonApplication(),
    ),
  );
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Endroits Favoris',
      debugShowCheckedModeBanner: false, // masque le bandeau "debug"
      theme: ThemeData(
        colorSchemeSeed: Colors.teal, // couleur de base du thème
        useMaterial3: true,
      ),
      home: const EndroitsInterface(), // page d'accueil
    );
  }
}