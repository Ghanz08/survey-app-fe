import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../providers/survey_provider.dart';
import '../../services/location_service.dart';
import '../../services/geocoding_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/location_map_widget.dart';
import '../../utils/validators.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SurveyCreateScreen extends StatefulWidget {
  const SurveyCreateScreen({super.key});

  @override
  State<SurveyCreateScreen> createState() => _SurveyCreateScreenState();
}

class _SurveyCreateScreenState extends State<SurveyCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationService = LocationService();
  final _geocodingService = GeocodingService();
  final _imagePicker = ImagePicker();

  // Form Controllers
  final _longitudeController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _alamatGoogleController = TextEditingController();
  final _alamatKeteranganController = TextEditingController();
  final _dokumenKeteranganController = TextEditingController();

  // State
  File? _selectedImage;
  File? _selectedDocument;
  Position? _currentPosition;
  bool _isLoadingLocation = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _longitudeController.dispose();
    _latitudeController.dispose();
    _alamatGoogleController.dispose();
    _alamatKeteranganController.dispose();
    _dokumenKeteranganController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      // Check permission
      final hasPermission = await _locationService.checkPermission();
      if (!hasPermission && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Izin lokasi diperlukan untuk menggunakan GPS'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoadingLocation = false;
        });
        return;
      }

      // Get current position
      final position = await _locationService.getCurrentPosition();

      setState(() {
        _currentPosition = position;
        _longitudeController.text = position.longitude.toStringAsFixed(10);
        _latitudeController.text = position.latitude.toStringAsFixed(10);
      });

      // Get address from coordinates using Nominatim reverse geocoding
      final address = await _geocodingService.getAddressWithRetry(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (address != null) {
        setState(() {
          _alamatGoogleController.text = address;
        });
      }

      // Check accuracy
      final isAccurate = _locationService.isAccuracyGood(position);
      final accuracyStatus = _locationService.getAccuracyStatus(position);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Lokasi berhasil diambil${address != null ? ' dan alamat terisi otomatis' : ''}\nAkurasi: $accuracyStatus (${position.accuracy.toStringAsFixed(1)}m)',
            ),
            backgroundColor: isAccurate ? Colors.green : Colors.orange,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil lokasi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  // Ambil foto dari kamera + GPS otomatis
  Future<void> _capturePhotoWithGPS() async {
    try {
      // 1. Ambil foto dari kamera
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (image == null) return;

      final file = File(image.path);
      final fileSize = await file.length();

      // Check file size (2MB max)
      if (fileSize > 2 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ukuran foto maksimal 2MB'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      setState(() {
        _selectedImage = file;
      });

      // 2. Langsung ambil GPS otomatis
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto tersimpan, mengambil koordinat GPS...'),
            duration: Duration(seconds: 2),
          ),
        );
      }

      await _getCurrentLocation();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil foto: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        final file = File(image.path);
        final fileSize = await file.length();

        // Check file size (2MB = 2 * 1024 * 1024 bytes)
        if (fileSize > 2 * 1024 * 1024) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ukuran foto maksimal 2MB'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        setState(() {
          _selectedImage = file;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih foto: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickDocument() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final fileSize = await file.length();

        // Check file size (5MB max for documents)
        if (fileSize > 5 * 1024 * 1024) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ukuran dokumen maksimal 5MB'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        setState(() {
          _selectedDocument = file;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih dokumen: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveSurvey({required bool submit}) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check required photo
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto survey harus diupload'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Check GPS coordinates
    if (_longitudeController.text.isEmpty || _latitudeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Koordinat GPS harus diisi. Gunakan tombol GPS.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final surveyProvider = context.read<SurveyProvider>();

      final result = await surveyProvider.createSurvey(
        longitudeX: double.parse(_longitudeController.text),
        latitudeY: double.parse(_latitudeController.text),
        alamatGoogle: _alamatGoogleController.text,
        alamatKeterangan: _alamatKeteranganController.text,
        dokumenKeterangan: _dokumenKeteranganController.text,
        fotoPath: _selectedImage!.path,
        dokumenPath: _selectedDocument?.path,
      );

      if (mounted) {
        if (result) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                submit
                    ? 'Survey berhasil dibuat dan dikirim'
                    : 'Survey berhasil disimpan sebagai draft',
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(surveyProvider.error ?? 'Gagal menyimpan survey'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Survey Baru'), elevation: 0),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Foto Lokasi + GPS (Combined)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.add_a_photo,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Foto Lokasi + GPS *',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ambil foto dari kamera, koordinat GPS akan otomatis terisi',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 16),

                    // Button Ambil Foto (langsung kamera + GPS)
                    if (_selectedImage == null)
                      CustomButton(
                        text: 'Ambil Foto & Koordinat',
                        onPressed: _isLoadingLocation
                            ? null
                            : _capturePhotoWithGPS,
                        isLoading: _isLoadingLocation,
                        icon: Icons.camera_alt,
                        isOutlined: false,
                      )
                    else ...[
                      // Preview Foto
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _selectedImage!,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                setState(() {
                                  _selectedImage = null;
                                  _currentPosition = null;
                                  _longitudeController.clear();
                                  _latitudeController.clear();
                                });
                              },
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // GPS Info & Map
                      if (_currentPosition != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Koordinat berhasil diambil',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green,
                                      ),
                                    ),
                                    Text(
                                      'Akurasi: ${_locationService.getAccuracyStatus(_currentPosition!)} (±${_currentPosition!.accuracy.toStringAsFixed(1)}m)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Map Preview (Read-only)
                        LocationMapWidget(
                          latitude: _currentPosition!.latitude,
                          longitude: _currentPosition!.longitude,
                          isInteractive: false,
                          height: 250,
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Koordinat Fields
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: _longitudeController,
                              label: 'Longitude',
                              readOnly: true,
                              validator: Validators.required,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomTextField(
                              controller: _latitudeController,
                              label: 'Latitude',
                              readOnly: true,
                              validator: Validators.required,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Address Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.home_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Alamat Survey',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _alamatGoogleController,
                      label: 'Alamat (Auto dari GPS) *',
                      hint: 'Akan terisi otomatis setelah foto diambil',
                      maxLines: 3,
                      readOnly: true,
                      validator: Validators.required,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _alamatKeteranganController,
                      label: 'Keterangan Alamat *',
                      maxLines: 3,
                      validator: Validators.required,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Document Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.description_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Dokumen Pendukung',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _dokumenKeteranganController,
                      label: 'Keterangan Dokumen (Opsional)',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    if (_selectedDocument != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.insert_drive_file,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedDocument!.path.split('/').last,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () {
                                setState(() {
                                  _selectedDocument = null;
                                });
                              },
                            ),
                          ],
                        ),
                      )
                    else
                      CustomButton(
                        text: 'Pilih Dokumen (PDF/Image)',
                        onPressed: _pickDocument,
                        icon: Icons.attach_file,
                        isOutlined: true,
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Simpan Draft',
                    onPressed: _isSaving
                        ? null
                        : () => _saveSurvey(submit: false),
                    isOutlined: true,
                    icon: Icons.save_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomButton(
                    text: 'Kirim Survey',
                    onPressed: _isSaving
                        ? null
                        : () => _saveSurvey(submit: true),
                    isLoading: _isSaving,
                    icon: Icons.send,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Text(
              '* Field wajib diisi',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
