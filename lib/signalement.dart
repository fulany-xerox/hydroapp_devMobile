import 'package:flutter/material.dart';
import 'package:hydroapp/nouveauSignalement.dart';
import 'package:hydroapp/detailssignalement.dart';
import 'package:hydroapp/models/signalement_model.dart';
import 'package:hydroapp/services/signalement_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hydroapp/services/authservices.dart';
import 'package:hydroapp/model/utilisateur.dart';
import 'package:hydroapp/statistiques_page.dart';
import 'package:hydroapp/login_page.dart';
import 'package:hydroapp/profil_page.dart';

class Signalement extends StatefulWidget {
  const Signalement({Key? key}) : super(key: key);
  @override
  _SignalementState createState() => _SignalementState();
}

class _SignalementState extends State<Signalement> {
  final SignalementService _signalementService = SignalementService();
  final Autservice _authService = Autservice();
  List<SignalementModel> _signalements = [];
  Utilisateur? _currentUser;
  bool _isLoading = true;

  // Fonction pour obtenir la couleur selon le statut
  Color _getStatusColor(String status) {
    switch (status) {
      case 'en_attente':
        return Colors.orange;
      case 'valide':
        return Colors.green;
      case 'refuse':
        return Colors.red;
      case 'pris_en_charge':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final user = await _authService.getCurrentUtilisateur();
    setState(() {
      _currentUser = user;
    });

    _signalementService.getUserSignalements().listen((signalements) {
      setState(() {
        _signalements = signalements;
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text("MES SIGNALEMENTS"),
          backgroundColor: Colors.blueAccent,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text("MES SIGNALEMENTS"),
          backgroundColor: Colors.blueAccent,
          actions: [
            IconButton(
              icon: Icon(Icons.person, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                );
              },
            ),
          ],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Vous devez être connecté pour voir vos signalements",
                style: TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                  );
                },
                child: Text("Retour"),
              ),
            ],
          ),
        ),
      );
    }

    return WillPopScope(
      onWillPop: () async {
        // Empêcher la fermeture de l'application avec le bouton retour
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            "MES SIGNALEMENTS",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: Icon(Icons.person, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilPage()),
              );
            },
          ),
        ],
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: double.infinity,
        decoration: BoxDecoration(color: Colors.white),
        margin: EdgeInsets.all(10),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              child: Center(
                child: Text(
                  "BIENVENUE ${_currentUser!.prenom}",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Expanded(
              child: _signalements.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          "Aucun signalement pour le moment",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _signalements.length,
                      itemBuilder: (context, index) {
                        final signalement = _signalements[index];
                        return Container(
                          //Container principal
                          width: double.infinity,
                          height: 90,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          margin: EdgeInsets.all(5),
                          child: Row(
                            children: [
                              Container(
                                //Container pour le lieu et la date
                                width: 210,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                margin: EdgeInsets.all(2),
                                child: Column(
                                  children: [
                                    Container(
                                      //container lieu
                                      child: Center(
                                        child: Text(
                                          signalement.lieu,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      //container date
                                      child: Center(
                                        child: Text(
                                          "${signalement.date.day}/${signalement.date.month}/${signalement.date.year}",
                                          style: TextStyle(fontSize: 18),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      //container statut
                                      child: Center(
                                        child: Text(
                                          "Statut: ${signalement.status}",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: _getStatusColor(signalement.status),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Center(
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            DetailsSignalement(
                                              latitude: signalement.latitude,
                                              longitude: signalement.longitude,
                                              signalementId: signalement.id,
                                            ),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                  ),
                                  child: Text(
                                    "STATUT",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(
                  height: 35,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: LinearGradient(
                      colors: [Colors.blue, Colors.greenAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: ElevatedButton(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => nouveauSignalement(),
                        ),
                      );
                      // Rafraîchir les données après retour de création
                      _loadData();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                    ),
                    child: Text(
                      "Créer un signalement",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ),
                if (_currentUser?.role == 'admin')
                  Container(
                    height: 35,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: LinearGradient(
                        colors: [Colors.blue, Colors.deepPurple],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StatistiquesPage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                      ),
                      child: Text(
                        "Statistiques",
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}
