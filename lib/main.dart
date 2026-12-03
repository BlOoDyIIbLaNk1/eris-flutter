import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ajouter_vetement_page.dart';
import 'detail_vetement_page.dart';
import 'firebase_options.dart';
import 'eris_design.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ErisApp());
}

class ErisApp extends StatelessWidget {
  const ErisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eris',
      debugShowCheckedModeBanner: false,
      builder: (context, child) => ErisBackground(child: child!),
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: const ColorScheme.dark(primary: erisLime, surface: erisPanel),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleTextStyle: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 1),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xE61A191D),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
          labelStyle: const TextStyle(color: Color(0xFFB5B1B7)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF424046))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF424046))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: erisLime)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: erisLime, foregroundColor: const Color(0xFF10110B),
            disabledBackgroundColor: const Color(0xFF30302E),
            disabledForegroundColor: const Color(0xFF858580),
            minimumSize: const Size(0, 54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white, minimumSize: const Size(0, 52),
            side: const BorderSide(color: Color(0xFF77747A)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController loginController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    loginController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> seConnecter() async {
    final login = loginController.text.trim();
    final password = passwordController.text;

    if (login.isEmpty || password.isEmpty) {
      debugPrint('Veuillez remplir le login et le mot de passe.');
      return;
    }

    try {
      final resultat = await FirebaseFirestore.instance
          .collection('users')
          .where('login', isEqualTo: login)
          .where('password', isEqualTo: password)
          .limit(1)
          .get();

      if (!mounted) return;

      if (resultat.docs.isEmpty) {
        debugPrint('Login ou mot de passe incorrect.');
        return;
      }

      debugPrint('Connexion réussie.');

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => NavigationPrincipale(
            userId: resultat.docs.first.id,
          ),
        ),
      );
    } catch (erreur) {
      debugPrint('Erreur lors de la connexion : $erreur');
    }
  }

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFFD5FF3F);

    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: const Color(0xFF1C1C1C),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFF414141)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFF414141)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: accentColor),
      ),
    );

    return ErisBackground(variant: 0, child: Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 36,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xC5100D16),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x55E98BC4)),
                  boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 36, offset: Offset(0, 12))],
                ),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ERIS  /  VICE CITY', style: TextStyle(color: erisLime, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  const SizedBox(height: 16),
                  const Text(
                    'THE SLOW\nDIE FAST.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: 52,
                    height: 4,
                    color: accentColor,
                  ),
                  const SizedBox(height: 48),
                  const Text(
                    'CONNEXION',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Connecte-toi pour accéder à Eris.',
                    style: TextStyle(
                      color: Color(0xFFAAAAAA),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'LOGIN',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: loginController,
                    decoration: inputDecoration.copyWith(
                      hintText: 'Ton login',
                      hintStyle: const TextStyle(
                        color: Color(0xFF777777),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'PASSWORD',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: inputDecoration.copyWith(
                      hintText: 'Ton mot de passe',
                      hintStyle: const TextStyle(
                        color: Color(0xFF777777),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: seConnecter,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Text(
                        'Se connecter',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
                ),
              ),
            ),
          ),
        ),
      ),
    ));
  }
}

class PageAcheter extends StatelessWidget {
  final String userId;

  const PageAcheter({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFD5FF3F);

    return ErisBackground(variant: 1, child: Scaffold(
      backgroundColor: Colors.transparent,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('clothes').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Impossible de charger les vêtements.'),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final vetements = snapshot.data?.docs ?? [];
          if (vetements.isEmpty) {
            return const Center(child: Text('Aucun vêtement disponible.'));
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final largeur = constraints.maxWidth;
                  final colonnes = largeur < 350 ? 1 : largeur < 720 ? 2 : 3;

                  return CustomScrollView(
                    slivers: [
                      const SliverToBoxAdapter(child: ErisCollectionHero()),
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20, 0, 20, 18),
                          child: Row(
                            children: [
                              Expanded(child: Text('LA COLLECTION', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, letterSpacing: 0.4))),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        sliver: SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: colonnes,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final donnees = vetements[index].data()
                                  as Map<String, dynamic>;
                              final titre = donnees['title'] ?? 'Sans titre';
                              final taille = donnees['size'] ?? '-';
                              final prix = donnees['price'];
                              final image = donnees['image'];

                              return Material(
                                color: const Color(0xFF1A1A1A),
                                borderRadius: BorderRadius.circular(12),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => DetailVetementPage(
                                          vetement: donnees,
                                          userId: userId,
                                          clothingId: vetements[index].id,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Container(
                                          width: double.infinity,
                                          color: const Color(0xFF242424),
                                          child: image is Blob
                                              ? Image.memory(
                                                  image.bytes,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) =>
                                                      const Icon(Icons.broken_image_outlined, size: 40),
                                                )
                                              : const Icon(
                                                  Icons.checkroom,
                                                  color: Color(0xFF888888),
                                                  size: 48,
                                                ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '$titre',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              'Taille : $taille',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Color(0xFFAAAAAA),
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              prix == null ? 'Prix indisponible' : '$prix',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: accent,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            childCount: vetements.length,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    ));
  }
}

class NavigationPrincipale extends StatefulWidget {
  final String userId;

  const NavigationPrincipale({
    super.key,
    required this.userId,
  });

  @override
  State<NavigationPrincipale> createState() =>
      _NavigationPrincipaleState();
}

class _NavigationPrincipaleState extends State<NavigationPrincipale> {
  int indexSelectionne = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: [
        PageAcheter(userId: widget.userId),
        PagePanier(userId: widget.userId),
        PageProfil(userId: widget.userId),
      ][indexSelectionne],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: indexSelectionne,
        onTap: (index) {
          setState(() {
            indexSelectionne = index;
          });
        },
        backgroundColor: const Color(0xF21A191D),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        selectedItemColor: const Color(0xFFD5FF3F),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            label: 'Acheter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Panier',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class PagePanier extends StatelessWidget {
  final String userId;

  const PagePanier({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final panier = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('cart');

    return ErisBackground(variant: 2, child: Scaffold(
            body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: panier.snapshots(),
        builder: (context, snapshotPanier) {
          if (snapshotPanier.hasError) {
            return const Center(
              child: Text('Impossible de charger le panier.'),
            );
          }

          if (!snapshotPanier.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final articles = snapshotPanier.data!.docs;

          if (articles.isEmpty) {
            return Center(child: Padding(padding: const EdgeInsets.all(24), child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: const Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                ErisHeading(eyebrow: 'ERIS / PANIER', title: 'VOTRE SÉLECTION', subtitle: 'Ton panier est vide.'),
              ]),
            )));
          }

          // Récupérer le vêtement correspondant à chaque article.
          final chargementVetements = Future.wait(
            articles.map((article) {
              final clothingId = article.data()['clothingId'] as String;

              return FirebaseFirestore.instance
                  .collection('clothes')
                  .doc(clothingId)
                  .get();
            }),
          );

          return FutureBuilder<List<DocumentSnapshot<Map<String, dynamic>>>>(
            future: chargementVetements,
            builder: (context, snapshotVetements) {
              if (snapshotVetements.hasError) {
                return const Center(
                  child: Text('Impossible de charger les vêtements.'),
                );
              }

              if (!snapshotVetements.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final vetements = snapshotVetements.data!;

              num total = 0;

              for (final vetement in vetements) {
                final donnees = vetement.data();
                final prix = donnees?['price'];

                if (prix is num) {
                  total += prix;
                }
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1100), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ErisHeading(eyebrow: 'ERIS / PANIER', title: 'VOTRE SÉLECTION', subtitle: 'Retrouvez vos articles.'),
                    ]))),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: articles.length,
                      itemBuilder: (context, index) {
                        final donnees = vetements[index].data();

                        final titre = donnees?['title'] ?? 'Vêtement indisponible';
                        final taille = donnees?['size'] ?? '-';
                        final prix = donnees?['price'];
                        final image = donnees?['image'];

                        return Center(child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 850),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: const Color(0xF217171A), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF393B2C))),
                            child: Row(children: [
                              ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 90, height: 100, child: ColoredBox(color: const Color(0xFF242427), child: image is Blob ? Image.memory(image.bytes, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image_outlined)) : const Icon(Icons.checkroom, color: erisLime)))),
                              const SizedBox(width: 16),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                const Text('ERIS / COLLECTION', style: TextStyle(color: erisLime, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                                const SizedBox(height: 8),
                                Text('$titre', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                                const SizedBox(height: 5),
                                Text('Taille : $taille', style: const TextStyle(color: Color(0xFFAEACB0), fontSize: 12)),
                                const SizedBox(height: 8),
                                Text(prix == null ? 'Prix indisponible' : '$prix', style: const TextStyle(color: erisLime, fontWeight: FontWeight.w900, fontSize: 16)),
                              ])),
                              IconButton(icon: const Icon(Icons.close, size: 19), tooltip: 'Retirer du panier',
                              onPressed: () async {
                                try {
                                  await articles[index].reference.delete();
                                } catch (erreur) {
                                  debugPrint(
                                    'Erreur de suppression : $erreur',
                                  );

                                  if (!context.mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Impossible de retirer le vêtement.',
                                      ),
                                    ),
                                  );
                                }
                              },
                              ),
                            ]),
                          ),
                        ));
                      },
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                    decoration: const BoxDecoration(color: Color(0xF51A1A1C), border: Border(top: BorderSide(color: Color(0xFF454B2B)))),
                    child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 850), child: Row(children: [
                      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('TOTAL', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 11)),
                        SizedBox(height: 4),
                        Text('Votre sélection ERIS', style: TextStyle(color: Color(0xFFA5A5A5), fontSize: 11)),
                      ])),
                      Text('$total', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: erisLime)),
                    ]))),
                  ),
                ],
              );
            },
          );
        },
      ),
    ));
  }
}
class PageProfil extends StatefulWidget {
  final String userId;

  const PageProfil({
    super.key,
    required this.userId,
  });

  @override
  State<PageProfil> createState() => _PageProfilState();
}

class _PageProfilState extends State<PageProfil> {
  final loginController = TextEditingController();
  final passwordController = TextEditingController();
  final addressController = TextEditingController();
  final postalCodeController = TextEditingController();
  final cityController = TextEditingController();

  DateTime? birthday;
  bool chargement = true;
  bool sauvegardeEnCours = false;
  String? erreurChargement;

  @override
  void initState() {
    super.initState();
    chargerProfil();
  }

  @override
  void dispose() {
    loginController.dispose();
    passwordController.dispose();
    addressController.dispose();
    postalCodeController.dispose();
    cityController.dispose();
    super.dispose();
  }

  Future<void> chargerProfil() async {
    try {
      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .get();

      if (!mounted) return;

      final donnees = document.data();

      if (donnees == null) {
        setState(() {
          erreurChargement = 'Utilisateur introuvable.';
          chargement = false;
        });
        return;
      }

      loginController.text = donnees['login']?.toString() ?? '';
      passwordController.text = donnees['password']?.toString() ?? '';
      addressController.text = donnees['address']?.toString() ?? '';
      postalCodeController.text = donnees['postalCode']?.toString() ?? '';
      cityController.text = donnees['city']?.toString() ?? '';

      final dateEnBase = donnees['birthday'];

      setState(() {
        if (dateEnBase is Timestamp) {
          birthday = dateEnBase.toDate();
        }

        chargement = false;
      });
    } catch (erreur) {
      debugPrint('Erreur de chargement du profil : $erreur');

      if (!mounted) return;

      setState(() {
        erreurChargement = 'Impossible de charger le profil.';
        chargement = false;
      });
    }
  }

  Future<void> choisirAnniversaire() async {
    final maintenant = DateTime.now();

    final dateChoisie = await showDatePicker(
      context: context,
      initialDate: birthday != null && !birthday!.isAfter(maintenant)
          ? birthday!
          : maintenant,
      firstDate: DateTime(1900),
      lastDate: maintenant,
    );

    if (dateChoisie == null || !mounted) return;

    setState(() {
      birthday = dateChoisie;
    });
  }

  Future<void> sauvegarderProfil() async {
    final password = passwordController.text;
    final address = addressController.text.trim();
    final postalCode = postalCodeController.text.trim();
    final city = cityController.text.trim();

    if (password.isEmpty ||
        address.isEmpty ||
        postalCode.isEmpty ||
        city.isEmpty ||
        birthday == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Remplis tous les champs du profil.'),
        ),
      );
      return;
    }

    if (sauvegardeEnCours) return;

    setState(() {
      sauvegardeEnCours = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .update({
        'password': password,
        'birthday': Timestamp.fromDate(birthday!),
        'address': address,
        'postalCode': postalCode,
        'city': city,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil enregistré.'),
        ),
      );
    } catch (erreur) {
      debugPrint('Erreur de sauvegarde du profil : $erreur');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’enregistrer le profil.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sauvegardeEnCours = false;
        });
      }
    }
  }

  void seDeconnecter() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (chargement) {
      return ErisBackground(variant: 3, child: Scaffold(
                body: const Center(
          child: CircularProgressIndicator(),
        ),
      ));
    }

    if (erreurChargement != null) {
      return ErisBackground(variant: 3, child: Scaffold(
                body: Center(
          child: Text(erreurChargement!),
        ),
      ));
    }

    final dateAffichee = birthday == null
        ? 'Choisir une date'
        : '${birthday!.day.toString().padLeft(2, '0')}/'
            '${birthday!.month.toString().padLeft(2, '0')}/'
            '${birthday!.year}';

    return ErisBackground(variant: 3, child: Scaffold(
            body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ErisHeading(eyebrow: 'ERIS / PROFIL', title: 'MON PROFIL', subtitle: 'Vos informations personnelles.'),
                  const SizedBox(height: 28),
                  TextField(
                    controller: loginController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Login',
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                    ),
                  ),
                  const SizedBox(height: 20),

                  OutlinedButton(
                    onPressed: choisirAnniversaire,
                    child: Text('Anniversaire : $dateAffichee'),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: addressController,
                    decoration: const InputDecoration(
                      labelText: 'Adresse',
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: postalCodeController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Code postal',
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: cityController,
                    decoration: const InputDecoration(
                      labelText: 'Ville',
                    ),
                  ),
                  const SizedBox(height: 32),

                  ElevatedButton(
                    onPressed: sauvegardeEnCours
                        ? null
                        : sauvegarderProfil,
                    child: const Text('Valider'),
                  ),
                  const SizedBox(height: 12),

                  OutlinedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AjouterVetementPage(),
      ),
    );
  },
  child: const Text('Ajouter un vêtement'),
),
const SizedBox(height: 12),

                  OutlinedButton(
                    onPressed: seDeconnecter,
                    child: const Text('Se déconnecter'),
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