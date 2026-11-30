
import 'package:flutter/material.dart';

import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

class ExperienceListPage extends StatefulWidget {
  const ExperienceListPage({super.key});

  @override
  State<ExperienceListPage> createState() => _ExperienceListPageState();
}

class _ExperienceListPageState extends State<ExperienceListPage> {
  final ApiClient _apiClient = ApiClient();

  late Future<List<Experience>> _experiencesFuture;

  @override
  void initState() {
    super.initState();
    _loadExperiences();
  }

  void _loadExperiences() {
    _experiencesFuture = _apiClient.getExperiences();
  }

  Future<void> _refreshExperiences() async {
    setState(() {
      _loadExperiences();
    });

    await _experiencesFuture;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Widget _buildExperienceCard(Experience experience) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              experience.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Chip(
              label: Text(experience.category),
            ),

            const SizedBox(height: 8),

            Text(experience.description),

            const SizedBox(height: 12),

            Text(
              'Mulai: ${_formatDate(experience.startedAt)}',
              style: const TextStyle(color: Colors.grey),
            ),

            Text(
              experience.endedAt == null
                  ? 'Masih berlangsung'
                  : 'Selesai: ${_formatDate(experience.endedAt!)}',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Experiences'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Experience>>(
        future: _experiencesFuture,
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 50,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Gagal mengambil data Experience.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _loadExperiences();
                        });
                      },
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final experiences = snapshot.data ?? [];

          // Empty
          if (experiences.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshExperiences,
              child: ListView(
                children: const [
                  SizedBox(height: 180),
                  Icon(
                    Icons.work_off_outlined,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text('Belum ada Experience.'),
                  ),
                ],
              ),
            );
          }

          // Success
          return RefreshIndicator(
            onRefresh: _refreshExperiences,
            child: ListView.builder(
              itemCount: experiences.length,
              itemBuilder: (context, index) {
                return _buildExperienceCard(experiences[index]);
              },
            ),
          );
        },
      ),
    );
  }
}
  