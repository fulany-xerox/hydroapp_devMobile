import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';

class DetailsSignalement extends StatefulWidget {
  final String latitude;
  final String longitude;
  final String? signalementId;

  const DetailsSignalement({
    Key? key,
    required this.latitude,
    required this.longitude,
    this.signalementId,
  }) : super(key: key);

  @override
  _DetailsSignalementState createState() => _DetailsSignalementState();
}

class _DetailsSignalementState extends State<DetailsSignalement> {
  final TextEditingController _lieuController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _gpsController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  List<XFile> _selectedImages = [];
  List<String> _imageUrls = []; // Pour stocker les URLs des images de Firebase
  bool _isLoading = true; // Pour gérer l'état de chargement
  final Set<Marker> _markers = {};
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _loadSignalementData();
    _initializeMap();
  }

  void _initializeMap() {
    double lat = double.tryParse(widget.latitude) ?? 14.6928;
    double lng = double.tryParse(widget.longitude) ?? -17.4467;

    setState(() {
      _markers.add(
        Marker(
          markerId: MarkerId('signalement_location'),
          position: LatLng(lat, lng),
          infoWindow: InfoWindow(
            title: 'Localisation du signalement',
            snippet: 'Lat: $lat, Lng: $lng',
          ),
        ),
      );
    });
  }

  Future<void> _loadSignalementData() async {
    if (widget.signalementId != null) {
      try {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('signalements')
            .doc(widget.signalementId)
            .get();

        if (doc.exists) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          setState(() {
            _lieuController.text = data['lieu'] ?? '';
            _descriptionController.text = data['description'] ?? '';
            
            // Charger les coordonnées GPS
            String latitude = data['latitude'] ?? 'Non spécifiée';
            String longitude = data['longitude'] ?? 'Non spécifiée';
            _gpsController.text = "Latitude: $latitude, Longitude: $longitude";
            
            if (data['images'] != null && data['images'] is List) {
              _imageUrls = List<String>.from(data['images']);
            }
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
          });
        }
      } catch (e) {
        print('Erreur lors du chargement: $e');
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _isLoading = false;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: const Text(
          "DÉTAILS DU SIGNALEMENT",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.white70,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Carte de localisation
                    Container(
                      width: double.infinity,
                      height: 300,
                      margin: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(
                            double.tryParse(widget.latitude) ?? 14.6928,
                            double.tryParse(widget.longitude) ?? -17.4467,
                          ),
                          zoom: 15,
                        ),
                        markers: _markers,
                        onMapCreated: (GoogleMapController controller) {
                          _mapController = controller;
                        },
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                      ),
                    ),

                    // Informations du lieu
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.all(10),
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Informations du lieu",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _lieuController,
                            enabled: false, // Lecture seule
                            style: TextStyle(color: Colors.black),
                            decoration: const InputDecoration(
                              labelText: "Nom du lieu",
                              labelStyle: TextStyle(color: Colors.black),
                              border: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey, width: 1),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _gpsController,
                            enabled: false,
                            style: TextStyle(color: Colors.black),
                            decoration: InputDecoration(
                              labelText: "Coordonnées GPS",
                              labelStyle: TextStyle(color: Colors.blue),
                              border: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey, width: 1),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Description
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.all(10),
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Description",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _descriptionController,
                            enabled: false, // Lecture seule
                            maxLines: 5,
                            style: TextStyle(color: Colors.black),
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.all(10),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Photos
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.all(10),
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Photos",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _imageUrls.isEmpty
                              ? Container()
                              : GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 3,
                                        crossAxisSpacing: 8,
                                        mainAxisSpacing: 8,
                                      ),
                                  itemCount: _imageUrls.length,
                                  itemBuilder: (context, index) {
                                    String imagePath = _imageUrls[index];
                                    
                                    // Vérifier si c'est une URL ou un chemin local
                                    bool isNetworkImage = imagePath.startsWith('http');
                                    
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: isNetworkImage
                                          ? Image.network(
                                              imagePath,
                                              width: double.infinity,
                                              height: double.infinity,
                                              fit: BoxFit.cover,
                                              loadingBuilder: (
                                                BuildContext context,
                                                Widget child,
                                                ImageChunkEvent? loadingProgress,
                                              ) {
                                                if (loadingProgress == null)
                                                  return child;
                                                return Center(
                                                  child: CircularProgressIndicator(
                                                    value: loadingProgress
                                                                .expectedTotalBytes !=
                                                            null
                                                        ? loadingProgress
                                                                .cumulativeBytesLoaded /
                                                            loadingProgress
                                                                .expectedTotalBytes!
                                                        : null,
                                                  ),
                                                );
                                              },
                                              errorBuilder: (context, error, stackTrace) =>
                                                  const Icon(
                                                    Icons.error,
                                                    color: Colors.red,
                                                  ),
                                            )
                                          : Image.file(
                                              File(imagePath),
                                              width: double.infinity,
                                              height: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) =>
                                                  const Icon(
                                                    Icons.broken_image,
                                                    color: Colors.grey,
                                                  ),
                                            ),
                                    );
                                  },
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
