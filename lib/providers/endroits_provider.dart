import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modele/endroit.dart';

// Notifier<List<Endroit>> : l'état géré est une liste d'Endroit.
// (Notifier remplace l'ancien StateNotifier, déprécié.)
class EndroitsNotifier extends Notifier<List<Endroit>> {
  // build() est imposée par Riverpod v2 et remplace le constructeur.
  // Elle retourne l'état INITIAL : une liste vide.
  @override
  List<Endroit> build() => [];

  // Ajoute un endroit EN TÊTE de liste.
  // L'état est immuable : on ne fait pas state.add(...), on crée une
  // NOUVELLE liste et on la réaffecte à state. C'est cette réaffectation
  // qui prévient les widgets qui écoutent le provider.
  void ajouterEndroit({
    required String nom,
    required File image,
    double? latitude,
    double? longitude,
    String? adresse,
  }) {
    final nouvelEndroit = Endroit(
      nom: nom,
      image: image,
      latitude: latitude,
      longitude: longitude,
      adresse: adresse,
    );
    state = [nouvelEndroit, ...state]; // nouvel endroit + anciens
  }

  // Supprime l'endroit dont l'id correspond : on garde tous les autres.
  void supprimerEndroit(String id) {
    state = state.where((e) => e.id != id).toList();
  }
}

// Provider global. EndroitsNotifier.new est une référence au constructeur
// (équivalent de () => EndroitsNotifier()). N'importe quel widget peut
// lire ou modifier la liste via endroitsProvider.
final endroitsProvider = NotifierProvider<EndroitsNotifier, List<Endroit>>(
  EndroitsNotifier.new,
);