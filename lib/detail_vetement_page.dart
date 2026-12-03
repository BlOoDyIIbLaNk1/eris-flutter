import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'eris_design.dart';

class DetailVetementPage extends StatefulWidget {
  final Map<String, dynamic> vetement;
  final String userId;
  final String clothingId;

  const DetailVetementPage({
    super.key,
    required this.vetement,
    required this.userId,
    required this.clothingId,
  });

  @override
  State<DetailVetementPage> createState() => _DetailVetementPageState();
}

class _DetailVetementPageState extends State<DetailVetementPage> {
  bool ajoutEnCours = false;

  Future<void> ajouterAuPanier() async {
    if (ajoutEnCours) return;

    setState(() {
      ajoutEnCours = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection('cart')
          .add({
        'clothingId': widget.clothingId,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vêtement ajouté au panier.'),
        ),
      );
    } catch (erreur) {
      debugPrint("Erreur d'ajout au panier : $erreur");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Ajout au panier impossible : $erreur"),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          ajoutEnCours = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.vetement['image'];
    final titre = widget.vetement['title'] ?? 'Sans titre';
    final categorie = widget.vetement['category'] ?? '-';
    final taille = widget.vetement['size'] ?? '-';
    final marque = widget.vetement['brand'] ?? '-';
    final prix = widget.vetement['price'];

    return ErisBackground(variant: 5, child: Scaffold(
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
                  const ErisHeading(eyebrow: 'ERIS / COLLECTION', title: 'DÉTAIL DU PRODUIT'),
                  const SizedBox(height: 24),
                  Container(
                    height: 280,
                    decoration: BoxDecoration(
                      color: const Color(0xFF242328),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: image is Blob
                        ? Image.memory(
                            image.bytes,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.broken_image_outlined,
                                size: 80,
                              );
                            },
                          )
                        : const Icon(
                            Icons.checkroom,
                            size: 80,
                          ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    '$titre',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text('Catégorie : $categorie'),
                  const SizedBox(height: 12),

                  Text('Taille : $taille'),
                  const SizedBox(height: 12),

                  Text('Marque : $marque'),
                  const SizedBox(height: 12),

                  Text(
                    prix == null ? 'Prix indisponible' : 'Prix : $prix',
                    style: const TextStyle(
                      color: Color(0xFFD5FF3F),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),

                  ElevatedButton(
                    onPressed: ajoutEnCours ? null : ajouterAuPanier,
                    child: const Text('Ajouter au panier'),
                  ),
                  const SizedBox(height: 12),

                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Retour'),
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