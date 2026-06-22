import 'package:andon_system/screens/notification_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:andon_system/screens/admin_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _showspinner = false;
  bool _obscurePassword = true;
  late String email;
  late String password;
  String message = 'Impossible de se connecter';

  void opensignupscreen() {
    Navigator.pushNamed(context, '/signup');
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
                  SizedBox(height: 130),
                  Text(
                    'LEONI',
                    style: GoogleFonts.robotoCondensed(
                      color: const Color.fromARGB(243, 36, 1, 209),
                      fontSize: 100,
                    ),
                  ),
                  SizedBox(height: 50),
                  //Titel
                  Text(
                    'Bienvenue Dans ANDON App',
                    style: GoogleFonts.robotoCondensed(
                      color: Colors.black,
                      fontSize: 26,
                    ),
                  ),
                  SizedBox(height: 30),

                  //Veuillez saisir votre Email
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
                            email = value;
                          },
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Entrez Votre Email',
                          ),
                        ),
                      ),
                    ),
                  ),
                  //password
                  SizedBox(height: 20),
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

                  SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            await FirebaseAuth.instance
                                .signInWithEmailAndPassword(
                                  email: email.trim(),
                                  password: password.trim(),
                                );

                            final user = FirebaseAuth.instance.currentUser;

                            final doc = await FirebaseFirestore.instance
                                .collection('utilisateurs')
                                .doc(user!.uid)
                                .get();

                            final role = doc['Departement'];

                            if (role == 'Administrateur') {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AdminScreen(),
                                ),
                              );
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const NotficationScreen(),
                                ),
                              );
                            }
                          } on FirebaseAuthException catch (e) {
                            setState(() {
                              _showspinner = false;
                            });

                            if (e.code == 'user-not-found') {
                              message = 'E-mail non trouvé';
                            } else if (e.code == 'wrong-password') {
                              message = 'Mot de passe incorrect';
                            }

                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) {
                                Future.delayed(const Duration(seconds: 1), () {
                                  Navigator.of(context).pop();
                                });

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
                                          message,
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
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromRGBO(
                            33,
                            150,
                            243,
                            1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Se connecter',
                          style: GoogleFonts.robotoCondensed(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Pas encore membre ? ',
                        style: GoogleFonts.robotoCondensed(fontWeight: .bold),
                      ),
                      GestureDetector(
                        onTap: opensignupscreen,
                        child: Text(
                          'S inscrire',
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
