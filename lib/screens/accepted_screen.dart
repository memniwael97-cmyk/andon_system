import 'package:flutter/material.dart';
import 'package:andon_system/screens/notification_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AcceptedScreen extends StatefulWidget {
  final bool fromNotification;

  final dynamic alertId;
  final String departement;

  const AcceptedScreen({
    Key? key,
    this.alertId,
    required this.fromNotification,
    required this.departement,
  }) : super(key: key);

  @override
  State<AcceptedScreen> createState() => _AcceptedScreenState();
}

class _AcceptedScreenState extends State<AcceptedScreen> {
  bool _hasActiveMission = false;
  Timer? _timer;
  DateTime? _startTime;

  int _seconds = 0;
  bool _isFinished = false;
  String? _missionDurre;
  final TextEditingController _actionController = TextEditingController();
  bool _canSend = false;
  String? _resultQualite;
  Future<void> _showSuccessDialog(String message) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        Future.delayed(const Duration(seconds: 1), () {
          Navigator.of(context).pop();
        });

        return AlertDialog(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
        );
      },
    );
  }

  Future<void> finishAlert(String AlertesId) async {
    await FirebaseFirestore.instance
        .collection('Alertes')
        .doc(AlertesId)
        .update({'Status': 'Terminé', 'DateFin': Timestamp.now()});
  }

  @override
  void initState() {
    super.initState();

    if (widget.departement == "Production") {
      _handleProductionFlow();
      return;
    }

    if (widget.fromNotification) {
      _hasActiveMission = true;

      if (widget.departement.contains("Maintenance : Outillage") ||
          widget.departement.contains("Maintenance : Mécanique")) {
        _startTimer();
      }
    }
  }

  void _startTimer() {
    _startTime = DateTime.now();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _seconds = DateTime.now().difference(_startTime!).inSeconds;
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  String formatHHmmSS(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;

    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  /// ENREGISTRE DANS FIRESTORE
  Future<void> _saveMissionDuree() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final acceptedDoc = await FirebaseFirestore.instance
        .collection('Accepté')
        .doc(widget.alertId)
        .get();
    final missionId = acceptedDoc.data()?['MissionID'];

    final userDoc = await FirebaseFirestore.instance
        .collection('utilisateurs')
        .doc(user.uid)
        .get();

    final username = userDoc.data()?['NomUtilisateur'];
    final userid = userDoc.data()?['IDUtilisateur'];
    final Departement = userDoc.data()?['Departement'];

    final errortype = acceptedDoc.data()?['TypeErreur'];
    final machine = acceptedDoc.data()?['Machine'];

    await FirebaseFirestore.instance.collection('Missions').doc(missionId).set({
      'IDUtilisateur': userid,
      'NomUtilisateur': username,
      'Departement': Departement,
      'NumeroMachine': machine,
      'TypeErreur': errortype,

      'ValidationQualite': "",

      //  MAINTENANCE
      if ((widget.departement == "Maintenance : Mécanique") ||
          (widget.departement == "Maintenance : Outillage")) ...{
        'Action': _actionController.text,
        'DureeMission': _missionDurre,
      },

      //  QUALITÉ
      if (widget.departement == "Qualité") ...{
        'ResultatQualite': _resultQualite,
      },
    });
  }

  Future<void> _handleProductionFlow() async {
    await Future.delayed(const Duration(milliseconds: 300));

    await _showSuccessDialog("Envoyé avec succès");

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => NotficationScreen()),
    );
  }

  ///  TERMINER
  void _onTerminate() async {
    _stopTimer();

    setState(() {
      _missionDurre = formatHHmmSS(_seconds);
      _isFinished = true;
    });
    final acceptedDoc = await FirebaseFirestore.instance
        .collection('Accepté')
        .doc(widget.alertId)
        .get();
    final missionId = acceptedDoc.data()?['MissionID'];

    await FirebaseFirestore.instance.collection('Missions').doc(missionId).set({
      'DateFin': Timestamp.now(),
    });
  }

  void _deleteLocalMission() {
    setState(() {
      _hasActiveMission = false;
      _missionDurre = null;
      _isFinished = false;
      _seconds = 0;
    });
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  Widget _buildTimerBloc() {
    return Center(
      child: Card(
        elevation: 6,
        margin: const EdgeInsets.all(20),

        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_isFinished) ...[
                const SizedBox(height: 20),
                const Text(
                  'DURÉE MISSION',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 50),

                InputDecorator(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  child: Center(
                    child: Text(
                      formatHHmmSS(_seconds),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 50),
              ],

              /// ▶️ TERMINER
              if (!_isFinished)
                SizedBox(
                  width: 200,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _onTerminate,
                    icon: const Icon(Icons.stop),
                    label: const Text(
                      'Terminer',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),

              /// ✅ MISSION DURÉE
              if (_missionDurre != null) ...[
                const Text(
                  'DURÉE MISSION',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                Text(
                  '$_missionDurre',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),

                const SizedBox(height: 20),

                /// 🔹 CHAMP ACTION
                TextField(
                  controller: _actionController,
                  maxLines: 3,
                  cursorColor: Colors.black,
                  decoration: const InputDecoration(
                    labelText: "Action Réalisée",
                    labelStyle: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),

                    floatingLabelStyle: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),

                    border: OutlineInputBorder(),

                    /// bordure normale
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black, width: 2),
                    ),

                    /// bordure quand on clique
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.blue, width: 2),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _canSend = value.trim().isNotEmpty;
                    });
                  },
                ),

                const SizedBox(height: 15),

                /// 🔹 BOUTON ENVOYER
                SizedBox(
                  width: 200,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _canSend
                        ? () async {
                            FocusScope.of(context).unfocus();

                            await finishAlert(widget.alertId);
                            await _saveMissionDuree();
                            // 🔹 récupérer l'alerte actuelle
                            final alertDoc = await FirebaseFirestore.instance
                                .collection('Alertes')
                                .doc(widget.alertId)
                                .get();

                            final departementActuel = alertDoc
                                .data()?['Departement'];

                            // 🔹 vérifier si c'est OUTILLAGE
                            if (departementActuel ==
                                "Maintenance : Outillage") {
                              final missionId = alertDoc.data()?['MissionID'];
                              final machine = alertDoc.data()?['Machine'];
                              final typeErreur = alertDoc.data()?['TypeErreur'];

                              // 🔹 envoyer vers QUALITÉ
                              await FirebaseFirestore.instance
                                  .collection('Alertes')
                                  .add({
                                    'MissionID': missionId,
                                    'Status': 'envoye',
                                    'Departement': 'Qualité',
                                    'Machine': machine,
                                    'TypeErreur': typeErreur,
                                    'DateSignalement': Timestamp.now(),
                                    'isRead': false,
                                  });
                              await FirebaseFirestore.instance
                                  .collection('Alertes')
                                  .add({
                                    'MissionID': missionId,
                                    'Status': 'envoye',
                                    'Departement': 'Production',
                                    'Machine': machine,
                                    'TypeErreur': typeErreur,
                                    'DateSignalement': Timestamp.now(),
                                    'isRead': false,
                                  });
                            }

                            await _showSuccessDialog("Envoyé avec succès");
                            await Future.delayed(const Duration(seconds: 1));

                            Navigator.of(context).pop();

                            _deleteLocalMission();

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => NotficationScreen(),
                              ),
                            );
                          }
                        : null, //  bouton désactivé
                    icon: const Icon(Icons.send),
                    label: const Text("Envoyer"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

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
      body: _buildContent(),

      backgroundColor: Color.fromARGB(255, 86, 125, 191),

      //  BOUTONS EN BAS
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        decoration: const BoxDecoration(
          color: Color.fromARGB(255, 17, 84, 200),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            //  Notifications
            ElevatedButton.icon(
              onPressed: (_hasActiveMission || _canSend)
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NotficationScreen(),
                        ),
                      );
                    },
              icon: const Icon(Icons.notifications),
              label: const Text('Notification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),

            ElevatedButton.icon(
              onPressed: () {
                // action historique
              },
              icon: const Icon(Icons.history),
              label: const Text('Accepted '),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (!_hasActiveMission) {
      return const Center(
        child: Text('Aucune mission active', style: TextStyle(fontSize: 18)),
      );
    }

    // 🛠 MAINTENANCE
    if (widget.departement.contains("Maintenance : Mécanique") ||
        widget.departement.contains("Maintenance : Outillage")) {
      return _buildTimerBloc();
    }
    //  QUALITÉ
    else if (widget.departement == "Qualité") {
      return Center(
        child: Card(
          elevation: 6,
          margin: const EdgeInsets.all(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🔹 MESSAGE
                const Text(
                  "Est-ce que le produit est conforme ?",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 30),

                // 🔹 BOUTONS
                Row(
                  children: [
                    // ❌ NOT OK (gauche)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          String incrementMissionId(String missionId) {
                            if (missionId.contains('-')) {
                              // déjà avec suffixe
                              final parts = missionId.split('-');

                              String base = parts[0];
                              int suffix = int.tryParse(parts[1]) ?? 1;

                              suffix++;

                              return "$base-$suffix";
                            } else {
                              return "$missionId-1";
                            }
                          }

                          final acceptedDoc = await FirebaseFirestore.instance
                              .collection('Accepté')
                              .doc(widget.alertId)
                              .get();

                          final missionId = acceptedDoc.data()?['MissionID'];
                          final machine = acceptedDoc.data()?['Machine'];
                          final typeErreur = acceptedDoc.data()?['TypeErreur'];

                          // 🔁 incrémenter
                          final newMissionId = incrementMissionId(missionId);

                          //  mission invalide
                          await FirebaseFirestore.instance
                              .collection('Missions')
                              .doc(missionId)
                              .update({'ValidationQualite': 'Invalide'});

                          // renvoyer vers maintenance
                          await FirebaseFirestore.instance
                              .collection('Alertes')
                              .add({
                                'MissionID': newMissionId,
                                'Status': 'envoye',
                                'Departement': 'Maintenance : Outillage',
                                'DateSignalement': Timestamp.now(),
                                'Machine': machine,
                                'TypeErreur': typeErreur,
                                'isRead': false,
                              });

                          await _showSuccessDialog("Envoyé avec succès");
                          await Future.delayed(const Duration(seconds: 1));
                          Navigator.of(context).pop();

                          _deleteLocalMission();

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NotficationScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text("NOT OK"),
                      ),
                    ),

                    const SizedBox(width: 20),

                    //  OK (droite)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final acceptedDoc = await FirebaseFirestore.instance
                              .collection('Accepté')
                              .doc(widget.alertId)
                              .get();

                          final MissionID = acceptedDoc.data()?['MissionID'];

                          await FirebaseFirestore.instance
                              .collection('Missions')
                              .doc(MissionID)
                              .update({'ValidationQualite': 'Valide'});
                          await _showSuccessDialog("Envoyé avec succès");
                          await Future.delayed(const Duration(seconds: 1));
                          Navigator.of(context).pop();

                          _deleteLocalMission();

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NotficationScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text("OK"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    } else if (widget.departement == "Production") {
      return const Center(child: CircularProgressIndicator());
    }

    return const Center(child: Text("Erreur département"));
  }
}
