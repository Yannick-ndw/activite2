import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/endroits_provider.dart';
import '../widgets/image_prise.dart';
import '../widgets/localisation_prise.dart';

// ConsumerStatefulWidget = StatefulWidget (état local : champs du
// formulaire) + accès à Riverpod via l'objet `ref`.
class AjoutEndroit extends ConsumerStatefulWidget {
  const AjoutEndroit({super.key});

  @override
  ConsumerState<AjoutEndroit> createState() => _AjoutEndroitState();
}

class _AjoutEndroitState extends ConsumerState<AjoutEndroit> {
  // Contrôle le champ texte (lecture de ce que l'utilisateur a saisi).
  final _nomController = TextEditingController();

  // Données reçues des widgets enfants via leurs callbacks.
  File? _imageSelectionnee;
  double? _latitude;
  double? _longitude;
  String? _adresse;

  @override
  void dispose() {
    // Libère le contrôleur quand la page est fermée (évite les fuites).
    _nomController.dispose();
    super.dispose();
  }

  // Callback passé à ImagePrise : mémorise la photo.
  void _surPhotoSelectionnee(File image) {
    setState(() => _imageSelectionnee = image);
  }

  // Callback passé à LocalisationPrise : mémorise position + adresse.
  void _surLocalisationSelectionnee(double lat, double lng, String adresse) {
    setState(() {
      _latitude = lat;
      _longitude = lng;
      _adresse = adresse;
    });
  }

  // Valide le formulaire puis enregistre.
  void _enregistrerEndroit() {
    final nom = _nomController.text.trim(); // trim : retire les espaces

    // Validation 1 : le nom est obligatoire.
    if (nom.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez saisir un nom.')),
      );
      return;
    }

    // Validation 2 : la photo est obligatoire.
    if (_imageSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez prendre une photo.')),
      );
      return;
    }

    // ref.read (et non watch) : on exécute une action ponctuelle.
    // .notifier donne accès aux MÉTHODES du notifier.
    ref.read(endroitsProvider.notifier).ajouterEndroit(
          nom: nom,
          image: _imageSelectionnee!,
          latitude: _latitude,   // peuvent être null (localisation facultative)
          longitude: _longitude,
          adresse: _adresse,
        );

    // Revient à l'écran précédent (la liste se met à jour toute seule).
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ajout d'un nouvel endroit")),
      // SingleChildScrollView : évite le débordement quand le clavier
      // est ouvert ou sur petits écrans.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Champ nom
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(
                labelText: "Nom de l'endroit",
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),

            // Section photo
            const Text('Photo', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ImagePrise(onPhotoSelectionnee: _surPhotoSelectionnee),
            const SizedBox(height: 16),

            // Section localisation
            const Text('Localisation',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            LocalisationPrise(
              onLocalisationSelectionnee: _surLocalisationSelectionnee,
            ),
            const SizedBox(height: 24),

            // Bouton d'enregistrement
            ElevatedButton.icon(
              onPressed: _enregistrerEndroit,
              icon: const Icon(Icons.save),
              label: const Text("Enregistrer l'endroit"),
            ),
          ],
        ),
      ),
    );
  }
}