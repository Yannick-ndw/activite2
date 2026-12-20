import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/endroits_provider.dart';
import '../widgets/endroits_list.dart';
import 'ajout_endroit.dart';

// ConsumerWidget : pas d'état local, il fait seulement ÉCOUTER le provider.
class EndroitsInterface extends ConsumerWidget {
  const EndroitsInterface({super.key});

  // Le paramètre `ref` donne accès aux providers.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch : build() est ré-exécutée à chaque changement de la liste
    // (ajout ou suppression) -> l'écran se met à jour automatiquement.
    final endroits = ref.watch(endroitsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes endroits préférés'),
        actions: [
          // Bouton (+) : ouvre le formulaire d'ajout.
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AjoutEndroit()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: EndroitsList(endroits: endroits),
      ),
    );
  }
}