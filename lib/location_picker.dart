import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class LocationPicker extends StatefulWidget {
  const LocationPicker({Key? key}) : super(key: key);

  @override
  _LocationPickerState createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  GoogleMapController? _mapController;
  LatLng? _selectedLocation;
  LatLng _currentPosition = const LatLng(14.6928, -17.4467); // Position par défaut on choisit Dakar
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  final String _apiKey = 'AIzaSyCrUiX5TVmU7QztsnrAVfJzCWwhqmfs1cM';
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Les services de localisation sont désactivés')),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permission de localisation refusée')),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permission de localisation refusée définitivement')),
        );
        return;
      }

      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_currentPosition, 15.0),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  Future<void> _searchPlaces(String query) async {
    if (query.isEmpty) {
      if (!mounted) return;
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _isSearching = true;
    });

    try {
      final encodedQuery = Uri.encodeComponent(query);
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$encodedQuery&key=$_apiKey&language=fr&components=country:tn',
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final status = data['status'] as String;
        
        if (status == 'OK' && data['predictions'] != null) {
          if (!mounted) return;
          setState(() {
            _searchResults = List<Map<String, dynamic>>.from(
              data['predictions'].map((prediction) => {
                'description': prediction['description'],
                'place_id': prediction['place_id'],
              }),
            );
          });
        } else if (status == 'ZERO_RESULTS') {
          // Aucun résultat trouvé, essayer une recherche directe
          await _searchPlaceDirectly(query);
        } else {
          // Gérer les autres erreurs
          if (!mounted) return;
          String errorMessage = 'Erreur de recherche';
          if (status == 'REQUEST_DENIED') {
            errorMessage = 'Clé API invalide ou Places API non activée';
          } else if (status == 'OVER_QUERY_LIMIT') {
            errorMessage = 'Quota API dépassé';
          } else if (status == 'INVALID_REQUEST') {
            errorMessage = 'Requête invalide';
          }
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage)),
          );
          
          setState(() {
            _searchResults = [];
          });
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur HTTP: ${response.statusCode}')),
        );
        setState(() {
          _searchResults = [];
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de recherche: $e')),
      );
      setState(() {
        _searchResults = [];
      });
    }

    if (!mounted) return;
    setState(() {
      _isSearching = false;
    });
  }

  // Recherche directe avec Places Text Search API
  Future<void> _searchPlaceDirectly(String query) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/textsearch/json?query=$encodedQuery&key=$_apiKey&language=fr',
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final status = data['status'] as String;
        
        if (status == 'OK' && data['results'] != null && data['results'].isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _searchResults = List<Map<String, dynamic>>.from(
              data['results'].take(5).map((result) => {
                'description': result['formatted_address'] ?? result['name'],
                'place_id': result['place_id'],
              }),
            );
          });
        } else {
          if (!mounted) return;
          setState(() {
            _searchResults = [];
          });
          if (status != 'ZERO_RESULTS') {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Aucun résultat trouvé pour "$query"')),
            );
          }
        }
      }
    } catch (e) {
      // Erreur silencieuse pour la recherche directe
      if (!mounted) return;
      setState(() {
        _searchResults = [];
      });
    }
  }

  Future<void> _getPlaceDetails(String placeId) async {
    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$_apiKey&language=fr',
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final location = data['result']['geometry']['location'];
          final lat = location['lat'] as double;
          final lng = location['lng'] as double;
          
          setState(() {
            _selectedLocation = LatLng(lat, lng);
            _searchController.clear();
            _searchResults = [];
          });

          _mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(LatLng(lat, lng), 15.0),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentPosition,
              zoom: 13.0,
            ),
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
            },
            onTap: (LatLng location) {
              setState(() {
                _selectedLocation = location;
                _searchController.clear();
                _searchResults = [];
              });
            },
            markers: _selectedLocation != null
                ? {
                    Marker(
                      markerId: const MarkerId('selected_location'),
                      position: _selectedLocation!,
                      infoWindow: InfoWindow(
                        title: 'Lieu sélectionné',
                        snippet: '${_selectedLocation!.latitude.toStringAsFixed(6)}, ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                      ),
                    ),
                  }
                : {},
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),
          
          // Barre de recherche en haut
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 10,
            right: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bouton retour
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    elevation: 3,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                      color: Colors.black,
                    ),
                  ),
                ),
                
                // Barre de recherche
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Rechercher un lieu...',
                      prefixIcon: _isSearching 
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: Padding(
                                padding: EdgeInsets.all(12.0),
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _debounceTimer?.cancel();
                                _searchController.clear();
                                setState(() {
                                  _searchResults = [];
                                });
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (value) {
                      // Debouncing : attendre 500ms après la dernière frappe
                      _debounceTimer?.cancel();
                      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
                        if (value.isNotEmpty) {
                      _searchPlaces(value);
                        } else {
                          setState(() {
                            _searchResults = [];
                          });
                        }
                      });
                    },
                    onSubmitted: (value) {
                      // Recherche directe quand l'utilisateur appuie sur Entrée
                      if (value.isNotEmpty) {
                        _debounceTimer?.cancel();
                        _searchPlaceDirectly(value);
                      }
                    },
                  ),
                ),
                
                // Résultats de recherche
                if (_searchResults.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _searchResults.length > 5 ? 5 : _searchResults.length,
                      itemBuilder: (context, index) {
                        final result = _searchResults[index];
                        return ListTile(
                          leading: const Icon(Icons.place),
                          title: Text(result['description']),
                          onTap: () {
                            _getPlaceDetails(result['place_id']);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          
          // Bouton de localisation personnalisé
          Positioned(
            right: 15,
            bottom: 200,
            child: Column(
              children: [
                // Bouton zoom in
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  elevation: 3,
                  child: InkWell(
                    onTap: () {
                      _mapController?.animateCamera(CameraUpdate.zoomIn());
                    },
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      width: 50,
                      height: 50,
                      alignment: Alignment.center,
                      child: const Icon(Icons.add),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                // Bouton zoom out
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  elevation: 3,
                  child: InkWell(
                    onTap: () {
                      _mapController?.animateCamera(CameraUpdate.zoomOut());
                    },
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      width: 50,
                      height: 50,
                      alignment: Alignment.center,
                      child: const Icon(Icons.remove),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Bouton ma position
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  elevation: 3,
                  child: InkWell(
                    onTap: _getCurrentLocation,
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      width: 50,
                      height: 50,
                      alignment: Alignment.center,
                      child: const Icon(Icons.my_location, color: Colors.blue),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Panel de confirmation en bas
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).padding.bottom + 16,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_selectedLocation != null)
                    Text(
                      'Coordonnées: ${_selectedLocation!.latitude.toStringAsFixed(6)}, ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    )
                  else
                    const Text(
                      'Cliquez sur la carte ou recherchez un lieu',
                      style: TextStyle(fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selectedLocation != null
                          ? () {
                              Navigator.pop(context, {
                                'latitude': _selectedLocation!.latitude.toString(),
                                'longitude': _selectedLocation!.longitude.toString(),
                              });
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 2,
                      ),
                      child: const Text(
                        'Confirmer',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
  }
}
