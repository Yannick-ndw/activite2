# Activité 2 — Gestion d'endroits favoris

Application Flutter qui permet d'ajouter des endroits favoris avec un nom,
une photo prise à la caméra et la localisation GPS affichée sur une carte
Google Maps. Les endroits sont listés sur l'écran principal, avec une page
de détails pour chacun.

**Notions mises en pratique :** gestion d'état avec Riverpod v2
(`Notifier` / `NotifierProvider`), caméra (`image_picker`), géolocalisation
(`geolocator`, `geocoding`), Google Maps (`google_maps_flutter`),
identifiants uniques (`uuid`), widgets `Stateful` et `Stateless`.

## Fonctionnalités

- Liste des endroits favoris (message si la liste est vide)
- Ajout d'un endroit : nom, photo (caméra), localisation (GPS + mini-carte)
- Validation : le nom et la photo sont obligatoires, la localisation est facultative
- Page de détails : photo, nom, adresse et carte avec marqueur

## Prérequis

- Flutter 3.29 ou plus récent (`flutter --version`)
- VS Code avec l'extension Flutter, ou Android Studio
- Le SDK Android avec les Command-line Tools
- Un émulateur Android ou un téléphone Android avec le débogage USB activé
- Une clé API Google Maps (voir ci-dessous)

Vérifiez l'installation avec `flutter doctor`.

## Installation

```bash
git clone https://github.com/Yannick-ndw/activite2.git
cd activite2
flutter pub get
```

Packages utilisés : `uuid`, `flutter_riverpod`, `image_picker`,
`google_maps_flutter`, `geolocator`, `geocoding` (version 5.x : la fonction
`placemarkFromCoordinates` est une méthode de la classe `Geocoding`).

## Configuration de la clé API Google Maps

La clé n'est volontairement **pas** dans le dépôt.

1. Sur [console.cloud.google.com](https://console.cloud.google.com), créez un projet.
2. Dans **API et services → Bibliothèque**, activez **Maps SDK for Android**.
3. Dans **API et services → Identifiants**, créez une **Clé API** et
   restreignez-la à *Maps SDK for Android*.
4. Ouvrez `android/app/src/main/AndroidManifest.xml` et remplacez
   `VOTRE_CLE_API_ICI` par votre clé :

   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="VOTRE_CLE_API_ICI"/>
   ```

Ne validez jamais votre vraie clé dans un commit.

Les permissions de localisation (`ACCESS_FINE_LOCATION` et
`ACCESS_COARSE_LOCATION`) sont déjà déclarées dans le manifeste.

## Lancer l'application

```bash
flutter clean
flutter run
```

Dans VS Code : choisissez l'appareil en bas à droite, puis `F5`.

### Sur émulateur : simuler une position

Le GPS d'un émulateur n'est pas réel. Ouvrez les **Extended Controls**
(icône `...` de la barre d'outils de l'émulateur) → **Location**, cherchez
une ville, puis cliquez sur **Set Location**. Sur un vrai téléphone, la
position réelle est utilisée automatiquement.

## Scénario de test

| # | Action | Résultat attendu |
|---|--------|------------------|
| 1 | Lancer l'application | « Mes endroits préférés » avec le message « Aucun endroit favori pour le moment. » |
| 2 | Appuyer sur **+** | Formulaire « Ajout d'un nouvel endroit » |
| 3 | Appuyer sur **Enregistrer l'endroit** sans rien remplir | Message « Veuillez saisir un nom. » |
| 4 | Saisir un nom, puis enregistrer | Message « Veuillez prendre une photo. » |
| 5 | Appuyer sur **Prendre une photo** | La caméra s'ouvre ; après la photo, un aperçu s'affiche |
| 6 | Appuyer sur l'aperçu | La caméra se rouvre pour reprendre la photo |
| 7 | Appuyer sur **Obtenir ma localisation** | Permission demandée, indicateur de chargement, puis mini-carte avec marqueur et adresse |
| 8 | Refuser la permission de localisation | Message « Permission de localisation refusée. » |
| 9 | Enregistrer l'endroit | Retour à la liste avec le nouvel endroit en tête |
| 10 | Ajouter un deuxième endroit | Il apparaît **au-dessus** du premier |
| 11 | Appuyer sur un endroit de la liste | Page de détails : photo, nom, adresse, carte |
| 12 | Ajouter un endroit **sans** localisation, puis ouvrir ses détails | La page s'affiche sans carte |

## Structure du projet

```
lib/
├── main.dart                        Point d'entrée (ProviderScope + MaterialApp)
├── modele/
│   └── endroit.dart                 Modèle de données (id généré par uuid)
├── providers/
│   └── endroits_provider.dart       EndroitsNotifier + endroitsProvider (Riverpod)
├── vue/
│   ├── endroits_interface.dart      Écran principal (ConsumerWidget)
│   ├── ajout_endroit.dart           Formulaire d'ajout (ConsumerStatefulWidget)
│   └── endroit_detail.dart          Page de détails (StatelessWidget)
└── widgets/
    ├── endroits_list.dart           Liste des endroits (StatelessWidget)
    ├── image_prise.dart             Prise de photo (StatefulWidget)
    └── localisation_prise.dart      GPS + mini-carte (StatefulWidget)
```

## Fonctionnement

- **Modèle** : `Endroit` est immuable ; son `id` est généré par `uuid.v4()`.
- **État** : `EndroitsNotifier` (étend `Notifier<List<Endroit>>`) détient la
  liste. Chaque modification crée une nouvelle liste réaffectée à `state`.
- **Écoute** : `EndroitsInterface` utilise `ref.watch(endroitsProvider)` et se
  reconstruit à chaque changement de la liste.
- **Écriture** : `AjoutEndroit` appelle
  `ref.read(endroitsProvider.notifier).ajouterEndroit(...)`.
- **Communication enfant → parent** : `ImagePrise` et `LocalisationPrise`
  transmettent leur résultat au formulaire par des callbacks.

## Dépannage

| Problème | Solution |
|----------|----------|
| Carte grise ou vide | Clé API absente ou invalide, ou *Maps SDK for Android* non activé |
| `avdmanager is missing from the Android SDK` | Installer *Android SDK Command-line Tools* via le SDK Manager d'Android Studio |
| Position introuvable sur émulateur | Définir une position dans Extended Controls → Location |
| `placemarkFromCoordinates isn't defined` | Utiliser `Geocoding().placemarkFromCoordinates(...)` (geocoding 5.x) |
| `No devices found` | Démarrer un émulateur ou brancher un téléphone avec le débogage USB |
| Erreur après modification du manifeste | `flutter clean` puis `flutter run` |

## Limites et améliorations possibles

- Les endroits ne sont conservés qu'en mémoire : ils disparaissent à la
  fermeture de l'application. Une amélioration consiste à les enregistrer dans
  SQLite avec le package `sqflite`.
- Suppression d'un endroit : `supprimerEndroit(id)` existe dans le provider
  mais n'a pas encore de bouton dans l'interface.
- Les permissions iOS (`NSCameraUsageDescription`,
  `NSLocationWhenInUseUsageDescription`) ne sont pas configurées : l'application
  cible Android.