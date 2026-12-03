import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'eris_design.dart';

class AjouterVetementPage extends StatefulWidget {
  const AjouterVetementPage({super.key});

  @override
  State<AjouterVetementPage> createState() => _AjouterVetementPageState();
}

class _AjouterVetementPageState extends State<AjouterVetementPage> {
  final titreController = TextEditingController();
  final tailleController = TextEditingController();
  final marqueController = TextEditingController();
  final prixController = TextEditingController();

  Uint8List? image;
  String categorie = 'En attente de reconnaissance';

  // Cet ordre est le même que celui utilisé pour entraîner le modèle.
  final List<String> categories = [
    'Haut',
    'Pantalon',
    'Short',
    'Chaussures',
  ];

  int numeroSelection = 0;
  bool enregistrementEnCours = false;

  @override
  void dispose() {
    titreController.dispose();
    tailleController.dispose();
    marqueController.dispose();
    prixController.dispose();
    super.dispose();
  }

  Future<void> choisirImage() async {
    try {
      final fichier = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );

      if (fichier == null) return;

      final nom = fichier.name.toLowerCase();
      final estPng = nom.endsWith('.png');
      final estJpg = nom.endsWith('.jpg') || nom.endsWith('.jpeg');

      if (!estPng && !estJpg) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Choisis une image PNG ou JPG.'),
          ),
        );
        return;
      }

      final selectionActuelle = ++numeroSelection;
      final donnees = await fichier.readAsBytes();

      if (!mounted || selectionActuelle != numeroSelection) return;

      setState(() {
        image = donnees;
        categorie = 'Analyse en cours...';
      });

      try {
        final resultat = await reconnaitreCategorie(donnees);

        if (!mounted || selectionActuelle != numeroSelection) return;

        setState(() {
          categorie = resultat;
        });
      } catch (erreur) {
        debugPrint("Erreur pendant l'analyse : $erreur");

        if (!mounted || selectionActuelle != numeroSelection) return;

        setState(() {
          categorie = 'Reconnaissance impossible';
        });
      }
    } catch (erreur) {
      debugPrint('Erreur lors de la sélection de l’image : $erreur');
    }
  }

  Future<String> reconnaitreCategorie(Uint8List donnees) async {
    final imageDecodee = img.decodeImage(donnees);

    if (imageDecodee == null) {
      throw Exception("Impossible de lire l'image.");
    }

    // Le modèle attend une image de 224 × 224 pixels.
    final imageRedimensionnee = img.copyResize(
      imageDecodee,
      width: 224,
      height: 224,
    );

    // Créer une entrée de forme [1, 224, 224, 3].
    final entree = [
      List.generate(
        224,
        (y) => List.generate(
          224,
          (x) {
            final pixel = imageRedimensionnee.getPixel(x, y);

            return [
              pixel.r.toDouble(),
              pixel.g.toDouble(),
              pixel.b.toDouble(),
            ];
          },
        ),
      ),
    ];

    // Le modèle renvoie un score pour chacune des catégories.
    final sortie = [
      List<double>.filled(categories.length, 0.0),
    ];

    // Prépare le moteur pour le Web ; ne fait rien sur Android.
    await initializeWeb();

    final interpreteur = await Interpreter.fromAsset(
      'assets/modele_eris.tflite',
    );

    try {
      interpreteur.run(entree, sortie);

      final scores = sortie[0];
      var meilleurIndex = 0;

      for (var i = 1; i < scores.length; i++) {
        if (scores[i] > scores[meilleurIndex]) {
          meilleurIndex = i;
        }
      }

      debugPrint('Scores du modèle : $scores');

      return categories[meilleurIndex];
    } finally {
      interpreteur.close();
    }
  }

Future<void> enregistrerVetement() async {
  final imageSelectionnee = image;
  final titre = titreController.text.trim();
  final taille = tailleController.text.trim();
  final marque = marqueController.text.trim();
  final prix = int.tryParse(prixController.text);
  final categorieChoisie = categorie;

  if (imageSelectionnee == null ||
      titre.isEmpty ||
      taille.isEmpty ||
      marque.isEmpty ||
      prix == null ||
      !categories.contains(categorieChoisie)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Remplis tous les champs et attends la reconnaissance de l’image.',
        ),
      ),
    );
    return;
  }

  if (enregistrementEnCours) return;

  setState(() {
    enregistrementEnCours = true;
  });

  try {
    final imageDecodee = img.decodeImage(imageSelectionnee);

    if (imageDecodee == null) {
      throw Exception("Impossible de lire l'image.");
    }

    // Réduire les grandes images.
    final img.Image imageReduite;

    if (imageDecodee.width > 800 || imageDecodee.height > 800) {
      imageReduite = imageDecodee.width >= imageDecodee.height
          ? img.copyResize(imageDecodee, width: 800)
          : img.copyResize(imageDecodee, height: 800);
    } else {
      imageReduite = imageDecodee;
    }

    // Convertir l'image en JPEG pour réduire sa taille.
    final imageJpeg = Uint8List.fromList(
      img.encodeJpg(imageReduite, quality: 75),
    );

    // Garder de la place pour les autres champs du document.
    if (imageJpeg.lengthInBytes > 800000) {
      throw Exception("L'image reste trop volumineuse.");
    }

    await FirebaseFirestore.instance.collection('clothes').add({
      'title': titre,
      'category': categorieChoisie,
      'size': taille,
      'brand': marque,
      'price': prix,
      'image': Blob(imageJpeg),
      'imageType': 'image/jpeg',
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Vêtement enregistré.'),
      ),
    );

    Navigator.pop(context);
  } catch (erreur) {
    debugPrint("Erreur d'enregistrement : $erreur");

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Enregistrement impossible : $erreur"),
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        enregistrementEnCours = false;
      });
    }
  }
}

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFFD5FF3F);

    return ErisBackground(variant: 4, child: Scaffold(
      appBar: AppBar(
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ErisHeading(eyebrow: 'ERIS / COLLECTION', title: 'NOUVEAU VÊTEMENT', subtitle: 'Ajoutez une pièce à la collection.'),
                  const SizedBox(height: 28),
                  OutlinedButton(
                    onPressed: choisirImage,
                    child: const Text('Choisir une image'),
                  ),
                  const SizedBox(height: 16),

                  if (image != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ColoredBox(
                        color: const Color(0xFF222126),
                        child: Image.memory(image!, height: 220, fit: BoxFit.contain),
                      ),
                    ),

                  const SizedBox(height: 24),

                  TextField(
                    controller: titreController,
                    decoration: const InputDecoration(
                      labelText: 'Titre',
                    ),
                  ),
                  const SizedBox(height: 20),

                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Catégorie',
                    ),
                    child: Text(categorie),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: tailleController,
                    decoration: const InputDecoration(
                      labelText: 'Taille',
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: marqueController,
                    decoration: const InputDecoration(
                      labelText: 'Marque',
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: prixController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Prix',
                    ),
                  ),
                  const SizedBox(height: 32),

                  ElevatedButton(
                    onPressed: enregistrementEnCours ? null : enregistrerVetement,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    child: const Text('Valider'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ));
  }
}