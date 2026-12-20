import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// StatefulWidget : il garde en mémoire la photo prise (état local).
// Il affiche soit un bouton, soit l'aperçu de la photo.
class ImagePrise extends StatefulWidget {
  const ImagePrise({super.key, required this.onPhotoSelectionnee});

  // Callback : transmet la photo au widget parent (AjoutEndroit)
  // dès qu'elle est prise.
  final void Function(File image) onPhotoSelectionnee;

  @override
  State<ImagePrise> createState() => _ImagePriseState();
}

class _ImagePriseState extends State<ImagePrise> {
  // Photo capturée. Nulle au départ : aucune photo n'a encore été prise.
  File? _photoSelectionnee;

  // Ouvre la caméra (méthode asynchrone : on attend le résultat).
  Future<void> _prendrePhoto() async {
    final imagePicker = ImagePicker();
    final photoPrise = await imagePicker.pickImage(
      source: ImageSource.camera, // caméra et non galerie
      maxWidth: 600,              // réduit la taille de l'image
    );

    // L'utilisateur a annulé : on ne fait rien.
    if (photoPrise == null) return;

    // Le widget a pu être fermé pendant l'attente de la caméra.
    if (!mounted) return;

    // setState() relance build() pour afficher l'aperçu.
    setState(() {
      _photoSelectionnee = File(photoPrise.path); // XFile -> File
    });

    // On prévient le parent.
    widget.onPhotoSelectionnee(_photoSelectionnee!);
  }

  @override
  Widget build(BuildContext context) {
    // Cas 1 : pas de photo -> bouton avec icône caméra.
    if (_photoSelectionnee == null) {
      return TextButton.icon(
        onPressed: _prendrePhoto,
        icon: const Icon(Icons.camera_alt),
        label: const Text('Prendre une photo'),
      );
    }

    // Cas 2 : photo disponible -> aperçu. GestureDetector permet de
    // toucher l'image pour reprendre une photo.
    return GestureDetector(
      onTap: _prendrePhoto,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8), // coins arrondis
        child: Image.file(
          _photoSelectionnee!,
          width: double.infinity,
          height: 200,
          fit: BoxFit.cover, // remplit la zone en rognant si besoin
        ),
      ),
    );
  }
}