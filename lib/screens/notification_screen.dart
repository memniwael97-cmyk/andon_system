import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'accepted_screen.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:async';
import 'package:flutter_svg/flutter_svg.dart';

StreamSubscription<QuerySnapshot>? _alertSubscription;

final FlutterLocalNotificationsPlugin localNotifications =
    FlutterLocalNotificationsPlugin();

class NotficationScreen extends StatefulWidget {
  const NotficationScreen({super.key});

  @override
  State<NotficationScreen> createState() => _NotficationScreenState();
}

class _NotficationScreenState extends State<NotficationScreen> {
  String Departement = '';

  @override
  void initState() {
    super.initState();

    _chargerDepartement();
  }

  void dispose() {
    _alertSubscription?.cancel();
    super.dispose();
  }

  Future<void> showAlertNotification({
    required String machine,
    required String error,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'alert_channel',
          'Alertes',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,

      title: '🚨 Nouvelle Alerte',
      body: 'Machine $machine - $error',
      notificationDetails: details,
    );
  }

  void _Alertes() {
    _alertSubscription?.cancel();
    _alertSubscription = FirebaseFirestore.instance
        .collection('Alertes')
        .where('Departement', isEqualTo: Departement)
        .where('Status', isEqualTo: 'envoye')
        .snapshots()
        .listen((snapshot) async {
          for (var doc in snapshot.docs) {
            final data = doc.data();
            final AlertesId = doc.id;
            if (data['Departement'] != Departement) continue;

            showAlertNotification(
              machine: data['Machine'],
              error: data['TypeErreur'],
            );

            await FirebaseFirestore.instance
                .collection('Alertes')
                .doc(AlertesId)
                .update({'Status': 'notifié'});
          }
        });
  }

  // =======================
  //  Filtrer alertes par département
  // =======================
  Future<void> _chargerDepartement() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('utilisateurs')
        .doc(user.uid)
        .get();

    if (!doc.exists) {
      debugPrint("❌ Document user inexistant");
      return;
    }

    final data = doc.data();
    if (data == null || !data.containsKey('Departement')) {
      debugPrint("❌ Champ department manquant");
      return;
    }
    final dep = data['Departement'];

    setState(() {
      Departement = dep;
    });
    _Alertes();

    debugPrint("✅ Département chargé : $Departement");
  }

  // =======================
  // ✅ ACCEPTER ALERTE
  // =======================
  Future<void> _acceptAlert(String AlertesId, Map<String, dynamic> data) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final alertDoc = await FirebaseFirestore.instance
        .collection('Alertes')
        .doc(AlertesId)
        .get();

    final MissionID = alertDoc.data()?['MissionID'];

    // 1️⃣ Lire le user dans Firestore
    final userDoc = await FirebaseFirestore.instance
        .collection('utilisateurs')
        .doc(user.uid)
        .get();

    final username = userDoc.data()?['NomUtilisateur'];
    final userid = userDoc.data()?['IDUtilisateur'];

    final acceptedData = Map<String, dynamic>.from(data);
    acceptedData.remove('Status');
    await FirebaseFirestore.instance.collection('Accepté').doc(AlertesId).set({
      ...acceptedData,
      'AcceptePar': username,
      'IDUtilisateur': userid,
      'DateAcceptation': Timestamp.now(),
      'MissionID': MissionID,
    });

    await FirebaseFirestore.instance
        .collection('Alertes')
        .doc(AlertesId)
        .update({'Status': 'Accepté'});

    // 4️⃣ Navigation
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AcceptedScreen(
          alertId: AlertesId,
          fromNotification: true,
          departement: Departement,
        ),
      ),
    );
  }

  // =======================
  // UI
  // =======================
  @override
  Widget build(BuildContext context) {
    if (Departement.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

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
        ), //signout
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

      /*FILTRE+crée un flux temps réel
            si une alerte est ajoutée → UI se met à jour
            
        */
      // =======================
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Alertes')
            .where('Departement', isEqualTo: Departement) //
            .where('Status', isEqualTo: 'notifié')
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Aucune Alerte', style: TextStyle(fontSize: 18)),
            );
          }

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;

              // 🔔 Notification locale à l’arrivée

              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  title: Text(
                    'Machine ${data['Machine']}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(data['TypeErreur']),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () => _acceptAlert(doc.id, data),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
      backgroundColor: const Color.fromARGB(255, 86, 125, 191),

      // 🔹 BOUTONS EN BAS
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
              onPressed: () {},
              icon: const Icon(Icons.notifications),
              label: const Text('Notification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AcceptedScreen(
                      fromNotification: false,
                      departement: '',
                    ),
                  ),
                );
                // action notification
              },
              icon: const Icon(Icons.history),
              label: const Text('Accepté '),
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
}
