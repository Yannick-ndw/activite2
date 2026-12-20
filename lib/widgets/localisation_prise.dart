import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// geolocator : obtient la position GPS.
// geocoding  : convertit coordonnées -> adresse lisible.
// google_maps_flutter : affiche la mini-carte.
class LocalisationPrise extends StatefulWidget {
  const LocalisationPrise({
    super.key,
    required this.onLocalisationSelectionnee,
  });

  // Callback : transmet latitude, longitude et adresse au parent.
  final void Function(double lat, double lng, String adresse)
      onLocalisationSelectionnee;

  @override
  State<LocalisationPrise> createState() => _LocalisationPriseState();
}

class _LocalisationPriseState extends State<LocalisationPrise> {
  double? _latitude;   // nulles tant qu'on n'a pas de position
  double? _longitude;
  String? _adresse;    // adresse lisible
  bool _chargement = false; // true pendant la récupération GPS

  // Affiche un message en bas de l'écran (erreurs, permissions...).
  void _message(String texte) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _obtenirLocalisation() async {
    setState(() => _chargement = true);

    try {
      // 1. Le GPS de l'appareil est-il activé ?
      if (!await Geolocator.isLocationServiceEnabled()) {
        _message('Le GPS est désactivé. Activez la localisation.');
        return;
      }

      // 2. Vérifier la permission, la demander si besoin.
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _message('Permission de localisation refusée.');
        return;
      }

      // 3. Obtenir la position. timeLimit évite d'attendre indéfiniment
      //    (une exception est levée au bout de 20 secondes).
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 20),
        ),
      );
      final lat = position.latitude;
      final lng = position.longitude;

      // 4. Convertir en adresse lisible. Si ça échoue (pas d'internet...),
      //    on affiche les coordonnées brutes.
      String adresse = '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
      try {
        // geocoding 5.x : la fonction est une méthode de la classe Geocoding.
        final placemarks = await Geocoding().placemarkFromCoordinates(lat, lng);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          // On ne garde que les morceaux non nuls et non vides : évite ", , ".
          final morceaux = [p.street, p.locality, p.country]
              .whereType<String>()
              .where((s) => s.isNotEmpty)
              .toList();
          if (morceaux.isNotEmpty) adresse = morceaux.join(', ');
        }
      } catch (_) {
        // geocoding indisponible : on garde les coordonnées brutes
      }

      // Le widget a pu être fermé pendant les attentes ci-dessus.
      if (!mounted) return;

      // 5. Mettre à jour l'affichage puis prévenir le parent.
      setState(() {
        _latitude = lat;
        _longitude = lng;
        _adresse = adresse;
      });
      widget.onLocalisationSelectionnee(lat, lng, adresse);
    } catch (_) {
      // Délai dépassé ou GPS indisponible.
      _message('Position introuvable. Réessayez (sur émulateur : '
          'définissez une position dans Extended Controls).');
    } finally {
      // Exécuté dans tous les cas (return compris) : arrête le chargement.
      if (mounted) setState(() => _chargement = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Cas 1 : récupération en cours -> indicateur de chargement.
    if (_chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    // Cas 2 : position obtenue -> mini-carte avec marqueur + adresse.
    if (_latitude != null && _longitude != null) {
      return Column(
        children: [
          SizedBox(
            height: 150, // GoogleMap exige une hauteur définie
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(_latitude!, _longitude!),
                zoom: 14,
              ),
              markers: {
                Marker(
                  markerId: const MarkerId('endroit'),
                  position: LatLng(_latitude!, _longitude!),
                ),
              },
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _adresse ?? '',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      );
    }

    // Cas 3 : pas encore de position -> bouton.
    return TextButton.icon(
      onPressed: _obtenirLocalisation,
      icon: const Icon(Icons.location_on),
      label: const Text('Obtenir ma localisation'),
    );
  }
}