import 'package:flutter/material.dart';
import 'package:hydroapp/models/signalement_model.dart';
import 'package:hydroapp/services/signalement_service.dart';
import 'package:hydroapp/lieu_signalements_page.dart';

class StatistiquesPage extends StatefulWidget {
  const StatistiquesPage({Key? key}) : super(key: key);

  @override
  _StatistiquesPageState createState() => _StatistiquesPageState();
}

class _StatistiquesPageState extends State<StatistiquesPage> {
  final SignalementService _signalementService = SignalementService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques par Lieu', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
      ),
      body: StreamBuilder<List<SignalementModel>>(
        stream: _signalementService.getAllSignalements(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aucun signalement à afficher.'));
          }

          // Group signalements by lieu
          final signalements = snapshot.data!;
          final stats = <String, Map<String, int>>{};

          for (var signalement in signalements) {
            final lieu = signalement.lieu.trim().toLowerCase();
            if (lieu.isEmpty) continue;

            stats.putIfAbsent(
              lieu,
              () => {
                'total': 0,
                'en_attente': 0,
                'pris_en_charge': 0,
                'resolu': 0,
              },
            );
            stats[lieu]!['total'] = (stats[lieu]!['total'] ?? 0) + 1;

            final status = signalement.status;
            stats[lieu]![status] = (stats[lieu]![status] ?? 0) + 1;
          }

          final sortedLieux = stats.keys.toList()..sort();

          return ListView.builder(
            itemCount: sortedLieux.length,
            itemBuilder: (context, index) {
              final lieu = sortedLieux[index];
              final lieuStats = stats[lieu]!;
              final total = lieuStats['total'];
              final enAttente = lieuStats['en_attente'];
              final prisEnCharge = lieuStats['pris_en_charge'];
              final resolu = lieuStats['resolu'];

              final lieuSignalements = signalements
                  .where((s) => s.lieu.trim().toLowerCase() == lieu)
                  .toList();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LieuSignalementsPage(
                          lieu: lieu,
                          signalements: lieuSignalements,
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lieu.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Total des signalements: $total'),
                        const SizedBox(height: 4),
                        Text(
                          'En attente: $enAttente',
                          style: const TextStyle(color: Colors.red),
                        ),
                        Text(
                          'Pris en charge: $prisEnCharge',
                          style: const TextStyle(color: Colors.blue),
                        ),
                        Text(
                          'Résolu: $resolu',
                          style: const TextStyle(color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
