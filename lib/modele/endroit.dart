import 'dart:io'; // Nécessaire pour le type File (la photo)
import 'package:uuid/uuid.dart'; // Génération d'identifiants uniques

// Constante globale : une seule instance de Uuid, réutilisée partout.
const uuid = Uuid();

class Endroit {
  // Constructeur : nom et image sont obligatoires, la localisation est
  // optionnelle. Après le ':' (liste d'initialisation), l'id est généré
  // automatiquement avec uuid.v4() (UUID aléatoire version 4).
  Endroit({
    required this.nom,
    required this.image,
    this.latitude,
    this.longitude,
    this.adresse,
  }) : id = uuid.v4();

  final String id;        // Identifiant unique
  final String nom;       // Nom saisi par l'utilisateur
  final File image;       // Photo prise avec la caméra
  final double? latitude; // Coordonnées GPS : nulles si pas de localisation
  final double? longitude;
  final String? adresse;  // Adresse lisible (ex: "Paris, France")

  // Vrai seulement si latitude ET longitude sont renseignées.
  // Sert à la page de détails pour décider d'afficher la carte.
  bool get aLocalisation => latitude != null && longitude != null;
} 