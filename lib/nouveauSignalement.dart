import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'location_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'models/signalement_model.dart';
import 'services/signalement_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'signalement.dart';

class nouveauSignalement extends StatefulWidget {
  const nouveauSignalement({Key? key}) : super(key: key);
  @override
  _nouveauSignalementState createState() => _nouveauSignalementState();
}

class _nouveauSignalementState extends State<nouveauSignalement> {
  TextEditingController Description = TextEditingController();
  TextEditingController Lieu = TextEditingController();
  TextEditingController Atitude = TextEditingController();
  TextEditingController Longitude = TextEditingController();
  String? _selectedLatitude;
  String? _selectedLongitude;
  final ImagePicker _imagePicker = ImagePicker();
  List<XFile> _selectedImages = [];
  final SignalementService _signalementService = SignalementService();
  bool _isSubmitting = false;

  Future<void> _openLocationPicker() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LocationPicker()),
    );

    if (result != null) {
      setState(() {
        _selectedLatitude = result['latitude'];
        _selectedLongitude = result['longitude'];
      });
    }
  }

  // Fonction pour sélectionner une photo depuis l'appareil photo
  Future<void> _pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _selectedImages.add(image);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors de la prise de photo: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Fonction pour sélectionner une photo depuis la galerie
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _selectedImages.add(image);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors de la sélection: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Fonction pour afficher le dialogue de choix (Appareil photo ou Galerie)
  Future<void> _showImageSourceDialog() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Ajouter une photo"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.blue),
                title: const Text("Appareil photo"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.green),
                title: const Text("Galerie"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Fonction pour supprimer une photo
  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  // Fonction pour soumettre le signalement
  Future<void> _submitSignalement() async {
    // Validation des champs
    if (Lieu.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez remplir le nom du lieu"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedLatitude == null || _selectedLongitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez sélectionner une localisation"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (Description.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez remplir la description"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Afficher l'indicateur de chargement
    setState(() {
      _isSubmitting = true;
    });

    try {
      // Création du signalement
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('Aucun utilisateur connecté');
      }

      final signalement = SignalementModel(
        id: '', // L'ID sera généré par Firestore, donc on peut laisser vide.
        description: Description.text.trim(),
        latitude: _selectedLatitude!,
        longitude: _selectedLongitude!,
        images: _selectedImages.map((image) => image.path).toList(),
        date: DateTime.now(),
        lieu: Lieu.text.trim(),
        userId: currentUser.uid, // Ajouter l'ID de l'utilisateur
        status: 'en_attente',
      );

      // Sauvegarder dans Firebase
      await _signalementService.saveSignalement(signalement);

      // Afficher un message de succès
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Signalement soumis avec succès!"),
          backgroundColor: Colors.green,
        ),
      );

      // Revenir à la page précédente après 1 seconde
      Future.delayed(Duration(seconds: 1), () {
        Navigator.pop(context);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors de la soumission: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Vérifier si un utilisateur est connecté
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blueAccent,
          title: Text("NOUVEAU SIGNALEMENTS"),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Vous devez être connecté pour créer un signalement",
                style: TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text("Retour"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: Text(
          "NOUVEAU SIGNALEMENTS",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.white70,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
              Container(
                //Container principal pour localisation
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                child: Column(
                  children: [
                    Container(
                      //Container pour le text localisation
                      height: 30,
                      margin: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.black, width: 2),
                        ),
                      ),
                      child: Text(
                        "Localisation",
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    Container(
                      //Container pour le nom du lieu
                      width: double.infinity,
                      height: 50,
                      margin: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey, width: 1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextField(
                        controller: Lieu,
                        decoration: InputDecoration(
                          hintText: "Nom du lieu à signaler",
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey, width: 1),
                          ),
                          contentPadding: EdgeInsets.all(10),
                        ),
                      ),
                    ),
                    Container(
                      //CONTAINER POUR LE GPS
                      width: double.infinity,
                      height: 35,
                      margin: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(
                          colors: [Colors.blue, Colors.greenAccent],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: ElevatedButton(
                        onPressed: _openLocationPicker,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                        ),
                        child: Text(
                          "Localiser ma position",
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      ),
                    ),
                    if (_selectedLatitude != null && _selectedLongitude != null)
                      Container(
                        width: double.infinity,
                        margin: EdgeInsets.all(2),
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          border: Border.all(color: Colors.green, width: 2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Lieu sélectionné:",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade900,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              "Latitude: $_selectedLatitude",
                              style: TextStyle(fontSize: 12),
                            ),
                            Text(
                              "Longitude: $_selectedLongitude",
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                //Container principal pour la partie description
                width: double.infinity,

                margin: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                child: Column(
                  children: [
                    Container(
                      //Container pour le titre
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.black, width: 2),
                        ),
                      ),
                      margin: EdgeInsets.all(2),
                      child: Text(
                        "Description",
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    Container(
                      // pour la DESCRIPTION
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      margin: EdgeInsets.all(2),
                      child: TextField(
                        controller: Description,
                        decoration: InputDecoration(
                          hintText: "Décrivez le problème",
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                //Container pour les images
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey, width: 1),
                  borderRadius: BorderRadius.circular(5),
                ),
                margin: EdgeInsets.all(2),
                child: Column(
                  children: [
                    Container(
                      //pour le titre
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(width: 2, color: Colors.black),
                        ),
                      ),
                      margin: EdgeInsets.all(2),
                      child: Text("Photos", style: TextStyle(fontSize: 18)),
                    ),
                    Container(
                      //pour les images
                      width: double.infinity,
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(5),
                        gradient: LinearGradient(
                          colors: [Colors.blue, Colors.greenAccent],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      margin: EdgeInsets.all(2),
                      child: ElevatedButton(
                        onPressed: _showImageSourceDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                        ),
                        child: Text(
                          "Ajouter des photos",
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      ),
                    ),
                    // Grille d'images sélectionnées
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(8),
                      child: _selectedImages.isEmpty
                          ? Center(
                              child: Container()
                            )
                          : GridView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 8,
                                    mainAxisSpacing: 8,
                                  ),
                              itemCount: _selectedImages.length,
                              itemBuilder: (context, index) {
                                return Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(
                                        File(_selectedImages[index].path),
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      top: 0,
                                      right: 0,
                                      child: GestureDetector(
                                        onTap: () => _removeImage(index),
                                        child: Container(
                                          padding: EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.close,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
                ),
              ),
            ),
            // Bouton de soumission en bas
            Container(
              //Container pour le boutton soumettre
              width: double.infinity,
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 2),
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  colors: [Colors.blue, Colors.greenAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              margin: EdgeInsets.all(2),
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitSignalement,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                ),
                child: _isSubmitting
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            "Soumission en cours...",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        "Soumettre le Signement",
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
