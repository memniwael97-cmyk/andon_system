import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:andon_system/screens/notification_screen.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:andon_system/screens/admin_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool _showspinner = false;
  bool _obscurePassword = true;
  late String email;
  late String password;
  late String name;
  late String userid;

  String _selectedService = 'Choisissez un service';

  void openloginscreen() {
    Navigator.pushNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 86, 125, 191),
      body: ModalProgressHUD(
        inAsyncCall: _showspinner,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),

                  // Logo
                  Text(
                    'LEONI',
                    style: GoogleFonts.robotoCondensed(
                      color: const Color.fromARGB(243, 36, 1, 209),
                      fontSize: 100,
                    ),
                  ),

                  const SizedBox(height: 20),
                  Text(
                    'Inscrivez-vous ici',
                    style: GoogleFonts.robotoCondensed(
                      color: Colors.black,
                      fontSize: 26,
                    ),
                  ),
                  SizedBox(height: 30),

                  // username
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextField(
                        onChanged: (value) {
                          name = value;
                        },

                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Saisissez votre nom ',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextField(
                        onChanged: (value) {
                          userid = value;
                        },

                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Saisissez votre Matricule ',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),

                        child: TextField(
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (value) {
                            email = value;
                          },

                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Entrez Votre Email',
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Password
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextField(
                          onChanged: (value) {
                            password = value;
                          },
                          obscureText: _obscurePassword,
                          textAlignVertical: TextAlignVertical.center,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText:
                                'Entrez votre mot de passe (minimum 6 caractères)',
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Service selector
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              title: const Text('Administrateur'),
                              onTap: () {
                                setState(() {
                                  _selectedService = 'Administrateur';
                                });
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: const Text('Maintenance : Outillage'),
                              onTap: () {
                                setState(() {
                                  _selectedService = 'Maintenance : Outillage';
                                });
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: const Text('Maintenance : Mécanique'),
                              onTap: () {
                                setState(() {
                                  _selectedService = 'Maintenance : Mécanique';
                                });
                                Navigator.pop(context);
                              },
                            ),

                            ListTile(
                              title: const Text('Production'),
                              onTap: () {
                                setState(() {
                                  _selectedService = 'Production';
                                });
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: const Text('Qualité'),
                              onTap: () {
                                setState(() {
                                  _selectedService = 'Qualité';
                                });
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_selectedService),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () async {
                          setState(() {
                            _showspinner = true;
                          });

                          try {
                            final credential = await FirebaseAuth.instance
                                .createUserWithEmailAndPassword(
                                  email: email,
                                  password: password,
                                );

                            final user = credential.user;

                            if (user == null) {
                              throw Exception(
                                "Échec de la création de lutilisateur",
                              );
                            }

                            //  Créer document Firestore AVEC UID
                            await FirebaseFirestore.instance
                                .collection('utilisateurs')
                                .doc(user.uid)
                                .set({
                                  'NomUtilisateur': name,
                                  'IDUtilisateur': userid,
                                  'Email': email,
                                  'Departement': _selectedService,
                                  'DateCreation': FieldValue.serverTimestamp(),
                                });

                            // 3️⃣ Navigation
                            if (_selectedService == 'Administrateur') {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AdminScreen(), // page admin
                                ),
                              );
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const NotficationScreen(),
                                ),
                              );
                            }

                            debugPrint("Inscription et Firestore réussis");
                          } catch (e) {
                            debugPrint("Erreur d inscription: $e");

                            if (mounted) {
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (context) {
                                  Future.delayed(
                                    const Duration(seconds: 1),
                                    () {
                                      if (Navigator.of(context).canPop()) {
                                        Navigator.of(context).pop();
                                      }
                                    },
                                  );

                                  return AlertDialog(
                                    backgroundColor: Colors.red,
                                    content: Row(
                                      children: [
                                        const Icon(
                                          Icons.error,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            "Échec de l'inscription: $e",
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            }
                          } finally {
                            if (mounted) {
                              setState(() {
                                _showspinner = false;
                              });
                            }
                          }
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'S inscrire',
                          style: GoogleFonts.robotoCondensed(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Déjà membre ? ',
                        style: GoogleFonts.robotoCondensed(fontWeight: .bold),
                      ),
                      GestureDetector(
                        onTap: openloginscreen,
                        child: Text(
                          'Se connecter maintenant',
                          style: GoogleFonts.robotoCondensed(
                            color: const Color.fromARGB(255, 212, 222, 231),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
