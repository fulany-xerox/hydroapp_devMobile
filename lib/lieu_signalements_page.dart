import 'package:flutter/material.dart';
import 'package:hydroapp/models/signalement_model.dart';
import 'package:hydroapp/detailssignalement.dart';

class LieuSignalementsPage extends StatelessWidget {
  final String lieu;
  final List<SignalementModel> signalements;

  const LieuSignalementsPage({
    Key? key,
    required this.lieu,
    required this.signalements,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Signalements pour ${lieu.toUpperCase()}'),
        backgroundColor: Colors.blueAccent,
      ),
      body: ListView.builder(
        itemCount: signalements.length,
        itemBuilder: (context, index) {
          final signalement = signalements[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(
                signalement.description.isNotEmpty
                    ? signalement.description
                    : "Pas de description",
              ),
              subtitle: Text(
                'Le ${signalement.date.day}/${signalement.date.month}/${signalement.date.year} - Statut: ${signalement.status}',
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailsSignalement(
                      latitude: signalement.latitude,
                      longitude: signalement.longitude,
                      signalementId: signalement.id,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
