import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Utilisateur {
  final String id;
  final String prenom;
  final String nom;
  final String email;
  final String role; // 'user' or 'admin'

  Utilisateur({
    required this.id,
    required this.prenom,
    required this.nom,
    required this.email,
    this.role = 'user',
  });

  factory Utilisateur.FirebaseFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Utilisateur(
      id: doc.id,
      prenom: data['prenom'] ?? '',
      nom: data['nom'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'user',
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'prenom': prenom,
      'nom': nom,
      'email': email,
      'role': role,
    };
  }
}
