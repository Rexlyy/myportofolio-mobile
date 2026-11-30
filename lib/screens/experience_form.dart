
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _companyController =
      TextEditingController();

  final TextEditingController _positionController =
      TextEditingController();

  final TextEditingController _descriptionController =
      TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;

  bool _isLoading = false;

  String _experienceType = 'internship';

  final Map<String, String> _experienceTypes = {
    'Internship': 'internship',
    'Research': 'research',
    'Volunteer': 'volunteer',
    'Part-time': 'part-time',
    'Full-time': 'full-time',
    'Freelance': 'freelance',
  };

  @override
  void dispose() {
    _companyController.dispose();
    _positionController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;

        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = null;
        }
      });
    }
  }

  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime(1950),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  // POST: Menyimpan Experience ke Django.
  Future<void> _saveExperience() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authState = Provider.of<AuthState>(
      context,
      listen: false,
    );

    final token = authState.token;

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final experience = Experience(
        id: '',
        title: '${_positionController.text.trim()} - '
            '${_companyController.text.trim()}',
        description: _descriptionController.text.trim(),
        category: _experienceType,
        thumbnail: null,
        startedAt: _startDate!,
        endedAt: _endDate,
      );

      final apiClient = ApiClient();

      await apiClient.createExperience(
        experience,
        token: token,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Experience berhasil disimpan ke Django!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan Experience: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const LeftDrawer(),
      appBar: AppBar(
        title: const Text('Add Experience'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nama perusahaan atau organisasi
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _companyController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Perusahaan/Organisasi',
                    hintText: 'Masukkan nama perusahaan',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama perusahaan tidak boleh kosong!';
                    }
                    return null;
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _positionController,
                  decoration: const InputDecoration(
                    labelText: 'Posisi/Jabatan',
                    hintText: 'Contoh: Software Engineer',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Posisi tidak boleh kosong!';
                    }
                    return null;
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  initialValue: _experienceType,
                  decoration: const InputDecoration(
                    labelText: 'Jenis Pengalaman',
                    border: OutlineInputBorder(),
                  ),
                  items: _experienceTypes.entries.map((entry) {
                    return DropdownMenuItem<String>(
                      value: entry.value,
                      child: Text(entry.key),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _experienceType = value;
                      });
                    }
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: FormField<DateTime>(
                  validator: (value) {
                    if (_startDate == null) {
                      return 'Tanggal mulai harus dipilih!';
                    }
                    return null;
                  },
                  builder: (field) {
                    return InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Tanggal Mulai',
                        border: const OutlineInputBorder(),
                        errorText: field.errorText,
                      ),
                      child: InkWell(
                        onTap: () async {
                          await _selectStartDate();
                          field.didChange(_startDate);
                        },
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _startDate == null
                                  ? 'Pilih tanggal mulai'
                                  : _formatDate(_startDate),
                            ),
                            const Icon(Icons.calendar_today),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: FormField<DateTime>(
                  validator: (value) {
                    if (_endDate == null) {
                      return 'Tanggal selesai harus dipilih!';
                    }

                    if (_startDate != null &&
                        _endDate!.isBefore(_startDate!)) {
                      return 'Tanggal selesai tidak boleh sebelum tanggal mulai!';
                    }

                    return null;
                  },
                  builder: (field) {
                    return InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Tanggal Selesai',
                        border: const OutlineInputBorder(),
                        errorText: field.errorText,
                      ),
                      child: InkWell(
                        onTap: () async {
                          await _selectEndDate();
                          field.didChange(_endDate);
                        },
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _endDate == null
                                  ? 'Pilih tanggal selesai'
                                  : _formatDate(_endDate),
                            ),
                            const Icon(Icons.calendar_today),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Pengalaman',
                    hintText: 'Jelaskan pengalaman dan tanggung jawab',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Deskripsi tidak boleh kosong!';
                    }
                    return null;
                  },
                ),
              ),

              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveExperience,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Simpan Pengalaman'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
