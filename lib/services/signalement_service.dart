import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import '../models/signalement_model.dart';

class SignalementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference _signalementsCollection = FirebaseFirestore.instance
      .collection('signalements');

  // Récupérer l'ID de l'utilisateur connecté
  String? get currentUserId {
    return _auth.currentUser?.uid;
  }

  // Sauvegarder un signalement dans Firestore
  Future<String> saveSignalement(SignalementModel signalement) async {
    // Vérifier si un utilisateur est connecté
    if (currentUserId == null) {
      throw Exception('Aucun utilisateur connecté');
    }

    try {
      // Créer un nouveau document avec un ID généré automatiquement
      DocumentReference docRef = await _signalementsCollection.add({
        'description': signalement.description,
        'latitude': signalement.latitude,
        'longitude': signalement.longitude,
        'lieu': signalement.lieu,
        'date': Timestamp.fromDate(signalement.date),
        'userId': currentUserId, // Associer le signalement à l'utilisateur
        'images': [],
        'createdAt': Timestamp.now(),
        'status': 'en_attente', // Statut par défaut
      });


      await docRef.update({'id': docRef.id});

      // Upload des images si présentes
      List<String> imageUrls = [];
      if (signalement.images.isNotEmpty) {
        imageUrls = await _uploadImages(signalement.images, docRef.id);
      }


      await docRef.update({'images': imageUrls});

      return docRef.id;
    } catch (e) {
      throw Exception('Erreur lors de la sauvegarde du signalement: $e');
    }
  }

  // Upload des images dans Firebase Storage
  Future<List<String>> _uploadImages(
    List<String> imagePaths,
    String signalementId,
  ) async {
    List<String> imageUrls = [];

    for (int i = 0; i < imagePaths.length; i++) {
      try {
        File imageFile = File(imagePaths[i]);
        if (!await imageFile.exists()) {
          continue;
        }
        

        imageUrls.add(imagePaths[i]);
        
      } catch (e) {
        print('Erreur lors du traitement de l\'image $i: $e');
      }
    }

    return imageUrls;
  }

  // Récupérer tous les signalements de l'utilisateur connecté
  Stream<List<SignalementModel>> getUserSignalements() {
    if (currentUserId == null) {
      return Stream.value([]);
    }


    return _signalementsCollection
        .where('userId', isEqualTo: currentUserId)
        .snapshots()
        .map(
          (snapshot) {
            List<SignalementModel> signalements = snapshot.docs
                .map((doc) => _documentToSignalement(doc))
                .toList();
            
            // Trier manuellement par date de création (plus récent d'abord)
            signalements.sort((a, b) => b.date.compareTo(a.date));
            return signalements;
          },
        );
  }

  // Récupérer tous les signalements (pour les administrateurs)
  Stream<List<SignalementModel>> getAllSignalements() {
    return _signalementsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => _documentToSignalement(doc)).toList(),
        );
  }

  // Récupérer un signalement par son ID
  Future<SignalementModel?> getSignalementById(String id) async {
    try {
      DocumentSnapshot doc = await _signalementsCollection.doc(id).get();
      if (doc.exists) {
        return _documentToSignalement(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Erreur lors de la récupération du signalement: $e');
    }
  }

  // Mettre à jour le statut d'un signalement
  Future<void> updateSignalementStatus(String id, String status) async {
    try {
      await _signalementsCollection.doc(id).update({'status': status});
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du statut: $e');
    }
  }

  // Supprimer un signalement
  Future<void> deleteSignalement(String id) async {
    try {

      DocumentSnapshot doc = await _signalementsCollection.doc(id).get();
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        List<dynamic> images = data['images'] ?? [];

        for (String imageUrl in images.cast<String>()) {
          try {
            Reference ref = _storage.refFromURL(imageUrl);
            await ref.delete();
          } catch (e) {
            print('Erreur lors de la suppression de l\'image: $e');
          }
        }
      }

      // Supprimer le document Firestore
      await _signalementsCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Erreur lors de la suppression du signalement: $e');
    }
  }


  SignalementModel _documentToSignalement(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return SignalementModel(
      id: doc.id,
      description: data['description'] ?? '',
      latitude: data['latitude'] ?? '',
      longitude: data['longitude'] ?? '',
      lieu: data['lieu'] ?? '',
      images: data.containsKey('images') && data['images'] is List
          ? (data['images'] as List).cast<String>()
          : [],
      date: (data['date'] as Timestamp).toDate(),
      userId: data['userId'] ?? '',
      status: data['status'] ?? 'en_attente',
    );
  }
}
