import 'package:flutter/material.dart';
import 'package:hydroapp/model/utilisateur.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Autservice {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  Future<Utilisateur?> connexion(String email, String motdepasse) async {
    try {
      // Nettoyer les espaces
      email = email.trim();
      motdepasse = motdepasse.trim();

      UserCredential temp = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: motdepasse);

      String id = FirebaseAuth.instance.currentUser!.uid;
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('utilisateurs')
          .doc(id)
          .get();

      Utilisateur utilisateur = Utilisateur.FirebaseFirestore(doc);
      return utilisateur;
    } catch (e) {
      print("Erreur de connexion : $e");
      return null;
    }
  }

  // Méthode de création d'utilisateur
  Future<Utilisateur?> crerUtilisateur({
    required String prenom,
    required String nom,
    required String email,
    required String motdepasse,
  }) async {
    try {

      prenom = prenom.trim();
      nom = nom.trim();
      email = email.trim();
      motdepasse = motdepasse.trim();

      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: motdepasse);

      String uid = userCredential.user!.uid;

      Utilisateur utilisateur = Utilisateur(
        id: uid,
        prenom: prenom,
        nom: nom,
        email: email,
      );

      await _firestore
          .collection('utilisateurs')
          .doc(uid)
          .set(utilisateur.toMap());

      return utilisateur;
    } catch (e) {
      print("Erreur Auth : $e");
      return null;
    }
  }


  Future<void> deconnexion() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<Utilisateur?> getCurrentUtilisateur() async {
    try {
      String? id = FirebaseAuth.instance.currentUser?.uid;
      if (id == null) {
        return null;
      }
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('utilisateurs')
          .doc(id)
          .get();

      Utilisateur utilisateur = Utilisateur.FirebaseFirestore(doc);
      return utilisateur;
    } catch (e) {
      print("Erreur de récupération de l'utilisateur : $e");
      return null;
    }
  }
}
