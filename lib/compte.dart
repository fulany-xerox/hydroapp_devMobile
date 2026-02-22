import 'package:flutter/material.dart';
import 'package:hydroapp/services/authservices.dart';
import 'login_page.dart';

class Compte extends StatelessWidget {
  const Compte({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TextEditingController prenom = TextEditingController();
    final TextEditingController nom = TextEditingController();
    final TextEditingController email = TextEditingController();
    final TextEditingController motdepasse = TextEditingController();
    final ValueNotifier<bool> _isSubmitting = ValueNotifier(false);

    Future<void> _submitCompte() async {
      if (prenom.text.trim().isEmpty ||
          nom.text.trim().isEmpty ||
          email.text.trim().isEmpty ||
          motdepasse.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Veuillez remplir tous les champs"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      _isSubmitting.value = true;

      try {
        Autservice auth = Autservice();
        await auth.crerUtilisateur(
          prenom: prenom.text.trim(),
          nom: nom.text.trim(),
          email: email.text.trim(),
          motdepasse: motdepasse.text.trim(),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Inscription réussie !"),
            backgroundColor: Colors.green,
          ),
        );

        Future.delayed(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => LoginPage()),
          );
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors de l'inscription: $e"),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        _isSubmitting.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text("CRÉER UN COMPTE")),
      body: Container(
        width: double.infinity,
        color: Colors.grey[100],
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_add, size: 100, color: Colors.deepPurple),
              const Text("Inscription", style: TextStyle(fontSize: 30)),
              const SizedBox(height: 20),

              _buildTextField(prenom, "Prénom", Icons.person_outline),

              _buildTextField(nom, "Nom", Icons.person_outline),

              _buildTextField(email, "Email", Icons.email_outlined),

              _buildTextField(
                motdepasse,
                "Mot de passe",
                Icons.lock_outline,
                obscureText: true,
              ),
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                height: 50,
                width: double.infinity,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _isSubmitting,
                  builder: (context, isSubmitting, child) {
                    return ElevatedButton(
                      onPressed: isSubmitting ? null : _submitCompte,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        elevation: 10,
                      ),
                      child: isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "S'INSCRIRE",
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                              ),
                            ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool obscureText = false,
  }) {
    return Container(
      padding: const EdgeInsets.only(left: 25),
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.deepPurple[50],
        border: Border.all(color: Colors.white),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          border: InputBorder.none,
          labelText: label,
          icon: Icon(icon),
        ),
      ),
    );
  }
}
