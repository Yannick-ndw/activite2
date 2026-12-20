import 'package:flutter/material.dart';
import '../modele/endroit.dart';
import '../vue/endroit_detail.dart';

// StatelessWidget : aucun état propre. La liste lui est donnée par le
// parent (qui la lit dans le provider Riverpod).
class EndroitsList extends StatelessWidget {
  const EndroitsList({super.key, required this.endroits});

  final List<Endroit> endroits; // liste à afficher

  @override
  Widget build(BuildContext context) {
    // Liste vide : icône + texte centrés.
    if (endroits.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.place_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Aucun endroit favori pour le moment.',
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Appuyez sur + pour en ajouter un.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      );
    }

    // Liste non vide : ListView.builder ne construit que les éléments
    // visibles à l'écran (efficace même avec beaucoup d'éléments).
    return ListView.builder(
      itemCount: endroits.length,
      itemBuilder: (context, index) {
        final endroit = endroits[index];
        return ListTile(
          // Vignette ronde de la photo.
          leading: CircleAvatar(
            backgroundImage: FileImage(endroit.image),
            radius: 26,
          ),
          title: Text(endroit.nom),
          // Adresse affichée seulement si elle existe.
          subtitle: endroit.adresse != null
              ? Text(
                  endroit.adresse!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis, // "..." si trop long
                )
              : null,
          trailing: const Icon(Icons.chevron_right),
          // Appui : ouvre la page de détails.
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => EndroitDetail(endroit: endroit),
              ),
            );
          },
        );
      },
    );
  }
}