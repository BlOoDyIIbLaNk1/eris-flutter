# ERIS — Application Flutter de vêtements

ERIS est une application de démonstration de type boutique de vêtements. Elle permet de se connecter, consulter une collection, ajouter un article au panier et modifier son profil. Elle utilise **Cloud Firestore** pour les données et un modèle **TensorFlow Lite** pour proposer automatiquement la catégorie d’un vêtement à partir de sa photo.

- Application web : [ouvrir ERIS](https://bloodyiiblank1.github.io/eris-flutter/)
- Code source : [dépôt GitHub](https://github.com/BlOoDyIIbLaNk1/eris-flutter)
- Modèle inclus : [`assets/modele_eris.tflite`](assets/modele_eris.tflite)
- Images de test : [`images_test/`](images_test/)

## 1. Prérequis

- Flutter **3.50.1** avec Dart **3.14.0** (versions utilisées pour la compilation du projet).
- Une connexion Internet pour récupérer les dépendances et accéder à Firebase.
- Un navigateur compatible WebGL, par exemple Chrome ou Firefox. Le projet a été utilisé sur le Web ; les autres plateformes n’ont pas été validées dans ce guide.
- Un des comptes de test ci-dessous. Il n’y a pas de page de création de compte dans l’application.

Le projet contient la configuration du projet Firebase utilisé pour le TP. L’accès et le bon fonctionnement dépendent de la disponibilité de ce projet et de ses règles Firestore. Pour utiliser un autre projet Firebase, il faut le configurer et adapter les données et les règles correspondantes.

## Comptes de test

| Login | Mot de passe |
| --- | --- |
| `jason` | `jason123` |
| `lucia` | `lucia123` |

## 2. Lancer le projet en local

Ouvrir un terminal dans le dossier qui contient `pubspec.yaml` :

```bash
flutter --version
flutter pub get
flutter run -d web-server --web-port 8080
```

Ouvrir ensuite **http://localhost:8080** dans le navigateur. Pour arrêter le serveur : **Ctrl + C** dans le terminal.

Il est aussi possible, si Chrome est reconnu par Flutter, de lancer :

```bash
flutter run -d chrome
```

Pour construire la version web :

```bash
flutter build web --release
```

Le résultat est placé dans `build/web`. Le dépôt contient également une configuration GitHub Actions qui construit l’application avec le préfixe `/eris-flutter/` et la publie sur GitHub Pages après un push sur `main`.

## 3. Images de test

| Image | Catégorie attendue |
| --- | --- |
| [T-shirt ERIS](images_test/t-shirt-eris.png) | Haut |
| [Hoodie ERIS](images_test/hoodie-eris.png) | Haut |
| [Pantalon ERIS](images_test/pantalon-eris.png) | Pantalon |
| [Sneaker ERIS](images_test/sneaker-eris.png) | Chaussures |
| [T-shirt noir](images_test/haut-tee-noir.png) | Haut |
| [Hoodie gris](images_test/haut-hoodie-gris.png) | Haut |
| [T-shirt blanc](images_test/haut-tee-blanc.png) | Haut |
| [Cargo noir](images_test/pantalon-cargo-noir.png) | Pantalon |
| [Jogging gris](images_test/pantalon-jogging-gris.png) | Pantalon |
| [Jean gris](images_test/pantalon-jean.png) | Pantalon |
| [Short de sport](images_test/short-sport-noir.png) | Short |
| [Short cargo](images_test/short-cargo-gris.png) | Short |
| [Sneaker running](images_test/chaussures-runner.png) | Chaussures |
| [Sneaker blanche](images_test/chaussures-blanche.png) | Chaussures |

La catégorie est une **prédiction** : elle peut être incorrecte. Les images ci-dessus ont été créées pour le projet ; elles ne constituent pas un jeu d’évaluation complet.

## 4. Fonctionnement du modèle

Le modèle a été entraîné dans Google Colab par transfert d’apprentissage, puis exporté au format TensorFlow Lite. Les essais effectués pendant le projet ont notamment associé une sneaker à la classe **Chaussures** et un t-shirt à la classe **Haut**.

Dans [`lib/ajouter_vetement_page.dart`](lib/ajouter_vetement_page.dart), l’application :

1. lit l’image PNG ou JPEG choisie ;
2. la redimensionne en **224 × 224 pixels** et prépare les trois canaux RVB ;
3. charge `assets/modele_eris.tflite` avec `flutter_litert` et exécute l’inférence ;
4. choisit le score le plus élevé parmi les quatre catégories, dans cet ordre : `Haut`, `Pantalon`, `Short`, `Chaussures` ;
5. affiche la catégorie avant l’enregistrement du vêtement.

L’image enregistrée est réduite si nécessaire, convertie en JPEG puis stockée dans le document Firestore sous forme de `Blob`. Elle est distincte de l’image redimensionnée utilisée pour la prédiction.

## 5. Organisation du code

| Fichier | Rôle |
| --- | --- |
| [`lib/main.dart`](lib/main.dart) | Initialisation Firebase, connexion, navigation, collection, panier et profil. |
| [`lib/ajouter_vetement_page.dart`](lib/ajouter_vetement_page.dart) | Choix et traitement d’image, prédiction et ajout d’un vêtement. |
| [`lib/detail_vetement_page.dart`](lib/detail_vetement_page.dart) | Détail d’un vêtement et ajout au panier. |
| [`lib/eris_design.dart`](lib/eris_design.dart) | Éléments visuels partagés et fonds des pages. |
| [`lib/firebase_options.dart`](lib/firebase_options.dart) | Configuration Firebase générée pour les différentes plateformes. |
| [`assets/modele_eris.tflite`](assets/modele_eris.tflite) | Modèle de classification utilisé par l’application. |
| [`pubspec.yaml`](pubspec.yaml) | Dépendances Flutter et déclaration des ressources. |

### Structure Firestore

- `users/{userId}` : compte et profil (`login`, `password`, `birthday`, `address`, `postalCode`, `city`).
- `users/{userId}/cart/{cartId}` : une référence à un vêtement, enregistrée dans le champ `clothingId`.
- `clothes/{clothingId}` : informations du vêtement (`title`, `category`, `size`, `brand`, `price`, `image`, `imageType`).

La connexion actuelle recherche dans `users` un document correspondant au login et au mot de passe. Les messages d’échec de connexion sont envoyés dans la **console du navigateur** ; dans le navigateur, utiliser F12 → Console pour les consulter.

## 6. Crédits

Les images de fond GTA VI utilisées dans l’interface proviennent de la galerie officielle Rockstar Games ; elles sont distinctes des images ERIS fournies pour tester le modèle.
