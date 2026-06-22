import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final TextEditingController machineController = TextEditingController();
final TextEditingController VibrationController = TextEditingController();

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color.fromARGB(255, 17, 84, 200),
        title: Row(
          children: [
            SvgPicture.asset("images/image1.svg", height: 40),

            SvgPicture.asset("images/volkswagen.svg", height: 40),

            Text(
              'LEONI',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
        ],
      ),
      backgroundColor: const Color.fromARGB(255, 215, 226, 246),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 60),
              Text(
                "Paramètres ", // ta variable
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: machineController,
                decoration: InputDecoration(
                  labelText: "Numéro de  Machine",
                  hintText: "Veuillez saisir le code machine",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: VibrationController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Seuil de Vibration",
                  hintText: "Changer le seuil de Vibration",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    // Vérification simple
                    double? Vibration = double.tryParse(
                      VibrationController.text,
                    );

                    if (machineController.text.isEmpty ||
                        VibrationController.text.isEmpty ||
                        Vibration == null) {
                      showDialog(
                        context: context,
                        barrierDismissible:
                            false, // empêche de fermer en cliquant dehors
                        builder: (context) {
                          Future.delayed(const Duration(seconds: 1), () {
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            }
                          });

                          return const AlertDialog(
                            backgroundColor: Colors.red,
                            content: Row(
                              children: [
                                Icon(Icons.error, color: Colors.white),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    "Veuillez remplir correctement les champs",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );

                      return;
                    }

                    try {
                      await FirebaseFirestore.instance
                          .collection('Seuille')
                          .doc(machineController.text)
                          .set({
                            'codeMachine': machineController.text,
                            'seuilVibration': Vibration,

                            'date': FieldValue.serverTimestamp(),
                          });

                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) {
                          Future.delayed(const Duration(seconds: 1), () {
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            }
                          });

                          return const AlertDialog(
                            backgroundColor: Colors.green,
                            content: Text(
                              "Données envoyées avec succès",
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        },
                      );

                      machineController.clear();
                      VibrationController.clear();
                    } catch (e) {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) {
                          Future.delayed(const Duration(seconds: 1), () {
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            }
                          });

                          return AlertDialog(
                            backgroundColor: Colors.red,
                            content: Text(
                              "Erreur: $e",
                              style: const TextStyle(color: Colors.white),
                            ),
                          );
                        },
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Envoyer vers Firebase",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
