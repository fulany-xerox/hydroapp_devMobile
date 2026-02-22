import 'package:flutter/material.dart';
import 'package:hydroapp/compte.dart';
import 'package:hydroapp/model/utilisateur.dart';
import 'package:hydroapp/services/authservices.dart';
import 'package:hydroapp/signalement.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final Autservice _authService = Autservice();
  bool _isLoading = true;
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _setupAuthListener();
  }

  void _setupAuthListener() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      setState(() {
        _currentUser = user;
        _isLoading = false;
      });
      
      // Ne plus rediriger automatiquement
      // L'utilisateur doit entrer ses identifiants à chaque fois
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text("HYDRO APP")),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    TextEditingController motdepasse = TextEditingController();
    TextEditingController email = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: Text("HYDRO APP")),
      body: Container(
        width: double.infinity,
        color: Colors.grey[100],
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              //E1
              const Icon(
                Icons.account_box_rounded,
                size: 100,
                color: Colors.deepPurple,
              ),
              //E2
              const Text("Login", style: TextStyle(fontSize: 30)),
              //E3
              const SizedBox(height: 50),
              Container(
                padding: const EdgeInsets.only(left: 25),
                margin: const EdgeInsets.symmetric(horizontal: 40),
                decoration: BoxDecoration(
                  color: Colors.deepPurple[50],
                  border: Border.all(color: Colors.white),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: email,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    labelText: "Email",
                    icon: Icon(Icons.email_outlined),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.only(left: 25),
                margin: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.deepPurple[50],
                  border: Border.all(color: Colors.white),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  obscureText: true,
                  controller: motdepasse,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    labelText: "Password",
                    icon: Icon(Icons.lock_clock_outlined),
                    suffixIcon: Icon(Icons.visibility_off),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 20,
                ),
                height: 50,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Autservice auth = Autservice();
                    Utilisateur? uti = await auth.connexion(
                      email.text.trim(),
                      motdepasse.text.trim(),
                    );

                    if (uti != null) {
                      // Connexion réussie - Navigation vers signalement.dart
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Bienvenue ${uti.prenom} !"),
                          backgroundColor: Colors.green,
                        ),
                      );

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => Signalement()),
                      );
                    } else {
                      // Connexion échouée
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Email ou mot de passe incorrect !"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    elevation: 10,
                    foregroundColor: Colors.deepPurple,
                  ),
                  child: const Text(
                    "Login",
                    style: TextStyle(fontSize: 20, color: Colors.deepPurple),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 10,
                ),
                height: 50,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => Compte()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    elevation: 10,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    "Créer un compte",
                    style: TextStyle(fontSize: 20, color: Colors.white),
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
