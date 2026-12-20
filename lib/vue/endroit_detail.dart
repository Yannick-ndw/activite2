import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../modele/endroit.dart';

// StatelessWidget : affiche simplement l'endroit reçu en paramètre.
class EndroitDetail extends StatelessWidget {
  const EndroitDetail({super.key, required this.endroit});

  final Endroit endroit; // endroit à afficher

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(endroit.nom)), // titre = nom de l'endroit
      body: Column(
        children: [
          // Photo pleine largeur, hauteur 250 px.
          Image.file(
            endroit.image,
            width: double.infinity,
            height: 250,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 16),

          // Nom
          Text(
            endroit.nom,
            style: Theme.of(context).textTheme.headlineSmall,
          ),

          // Adresse : seulement si elle n'est pas nulle.
          // (`if` + `...[ ]` ajoute plusieurs widgets conditionnellement)
          if (endroit.adresse != null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                endroit.adresse!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],

          // Carte : seulement si l'endroit a une localisation.
          // Expanded : la carte occupe tout l'espace restant de l'écran.
          if (endroit.aLocalisation) ...[
            const SizedBox(height: 16),
            Expanded(
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(endroit.latitude!, endroit.longitude!),
                  zoom: 14,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('endroit'),
                    position: LatLng(endroit.latitude!, endroit.longitude!),
                    infoWindow: InfoWindow(title: endroit.nom),
                  ),
                },
                zoomControlsEnabled: true,
                myLocationButtonEnabled: false,
              ),
            ),
          ],
        ],
      ),
    );
  }
}