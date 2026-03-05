import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import '../../config/app_theme.dart';
import '../../config/api_config.dart';
import '../../providers/survey_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/survey_model.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/location_map_widget.dart';
import '../../utils/file_helper.dart';
import '../../services/location_service.dart';
import '../../services/geocoding_service.dart';

class SurveyDetailScreen extends StatefulWidget {
  final int surveyId;

  const SurveyDetailScreen({super.key, required this.surveyId});

  @override
  State<SurveyDetailScreen> createState() => _SurveyDetailScreenState();
}

class _SurveyDetailScreenState extends State<SurveyDetailScreen> {
  SurveyModel? _survey;
  bool _isLoading = true;
  String? _error;
  bool _isEditMode = false;

  // Edit mode controllers
  final _formKey = GlobalKey<FormState>();
  final LocationService _locationService = LocationService();
  final GeocodingService _geocodingService = GeocodingService();
  final ImagePicker _imagePicker = ImagePicker();

  late TextEditingController _longitudeController;
  late TextEditingController _latitudeController;
  late TextEditingController _alamatGoogleController;
  late TextEditingController _alamatKeteranganController;
  late TextEditingController _dokumenKeteranganController;

  File? _selectedPhoto;
  File? _selectedDocument;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _longitudeController = TextEditingController();
    _latitudeController = TextEditingController();
    _alamatGoogleController = TextEditingController();
    _alamatKeteranganController = TextEditingController();
    _dokumenKeteranganController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSurveyDetail();
    });
  }

  @override
  void dispose() {
    _longitudeController.dispose();
    _latitudeController.dispose();
    _alamatGoogleController.dispose();
    _alamatKeteranganController.dispose();
    _dokumenKeteranganController.dispose();
    super.dispose();
  }

  Future<void> _loadSurveyDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final surveyProvider = context.read<SurveyProvider>();
      await surveyProvider.fetchSurveyDetail(widget.surveyId);

      if (mounted) {
        if (surveyProvider.error != null) {
          setState(() {
            _error = surveyProvider.error;
            _survey = null;
            _isLoading = false;
          });
        } else {
          setState(() {
            _survey = surveyProvider.selectedSurvey;
            _error = null;
            _isLoading = false;
          });
          _populateEditControllers();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  void _populateEditControllers() {
    if (_survey != null) {
      _longitudeController.text = _survey!.longitudeX;
      _latitudeController.text = _survey!.latitudeY;
      _alamatGoogleController.text = _survey!.alamatGoogle ?? '';
      _alamatKeteranganController.text = _survey!.alamatKeterangan;
      _dokumenKeteranganController.text = _survey!.dokumenKeterangan ?? '';
    }
  }

  void _toggleEditMode() {
    if (_survey == null || !_survey!.isDraft) return;

    setState(() {
      _isEditMode = !_isEditMode;
      if (_isEditMode) {
        _populateEditControllers();
        _selectedPhoto = null;
        _selectedDocument = null;
      }
    });
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);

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
        setState(() => _isLoadingLocation = false);
        return;
      }

      // Get current position
      final position = await _locationService.getCurrentPosition();

      setState(() {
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
              'Lokasi berhasil diambil${address != null ? ' dan alamat terisi otomatis' : ''}\\nAkurasi: $accuracyStatus (${position.accuracy.toStringAsFixed(1)}m)',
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
      setState(() => _isLoadingLocation = false);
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
        _selectedPhoto = file;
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
            content: Text('Gagal mengambil foto: $e'),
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
            content: Text('Gagal memilih dokumen: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleSaveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final surveyProvider = context.read<SurveyProvider>();

    await surveyProvider.updateSurvey(
      id: widget.surveyId,
      longitudeX: double.parse(_longitudeController.text),
      latitudeY: double.parse(_latitudeController.text),
      alamatGoogle: _alamatGoogleController.text,
      alamatKeterangan: _alamatKeteranganController.text,
      fotoPath: _selectedPhoto?.path,
      dokumenPath: _selectedDocument?.path,
      dokumenKeterangan: _dokumenKeteranganController.text,
    );

    if (mounted) {
      if (surveyProvider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(surveyProvider.error!),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Survey berhasil diperbarui'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() => _isEditMode = false);
        _loadSurveyDetail();
      }
    }
  }

  Future<void> _submitSurvey() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kirim Survey'),
        content: const Text(
          'Setelah dikirim, survey tidak dapat diedit lagi. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final surveyProvider = context.read<SurveyProvider>();
      await surveyProvider.submitSurvey(widget.surveyId);

      if (mounted) {
        if (surveyProvider.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(surveyProvider.error!),
              backgroundColor: Colors.red,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Survey berhasil dikirim'),
              backgroundColor: Colors.green,
            ),
          );
          _loadSurveyDetail();
        }
      }
    }
  }

  Future<void> _verifySurvey() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Verifikasi Survey'),
        content: const Text(
          'Setelah diverifikasi, survey menjadi data final dan tidak dapat dihapus atau diubah. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.green),
            child: const Text('Verifikasi'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final surveyProvider = context.read<SurveyProvider>();
      await surveyProvider.verifySurvey(widget.surveyId);

      if (mounted) {
        if (surveyProvider.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(surveyProvider.error!),
              backgroundColor: Colors.red,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Survey berhasil diverifikasi'),
              backgroundColor: Colors.green,
            ),
          );
          _loadSurveyDetail();
        }
      }
    }
  }

  Future<void> _openDocument(String? dokumen) async {
    if (dokumen == null || dokumen.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada dokumen'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Check if dokumen already contains full path
    String url;
    if (dokumen.startsWith('/uploads/')) {
      url = '${ApiConfig.baseUrl}$dokumen';
    } else {
      url = '${ApiConfig.baseUrl}/uploads/dokumen/$dokumen';
    }

    // Show loading dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memuat dokumen...'),
                ],
              ),
            ),
          ),
        ),
      );
    }

    try {
      // Download file to temp directory
      final response = await http.get(Uri.parse(url));

      if (mounted) {
        Navigator.pop(context); // Close loading dialog
      }

      if (response.statusCode == 200) {
        // Get file extension
        final extension = dokumen.split('.').last.toLowerCase();

        // Create custom filename without server path
        final customFileName =
            'Survey_${_survey?.id ?? 'Dokumen'}_${DateTime.now().millisecondsSinceEpoch}.$extension';

        // Save to cache directory (accessible by FileProvider)
        final cacheDir = await getTemporaryDirectory();
        final file = File('${cacheDir.path}/$customFileName');
        await file.writeAsBytes(response.bodyBytes);

        // Use platform channel to open file with FileProvider (Android)
        if (Platform.isAndroid) {
          try {
            const platform = MethodChannel(
              'com.example.survey_app/file_provider',
            );
            final result = await platform.invokeMethod('openFile', {
              'path': file.path,
              'mimeType': _getMimeType(extension),
            });

            if (result == false && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tidak ada aplikasi untuk membuka file ini'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error membuka file: ${e.toString()}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        } else {
          // For iOS, use URL launcher directly
          final uri = Uri.file(file.path);
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal mengunduh dokumen (${response.statusCode})'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        // Try to close loading dialog if still open
        try {
          Navigator.pop(context);
        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  String _getMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      default:
        return 'application/octet-stream';
    }
  }

  Future<void> _deleteSurvey() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Survey'),
        content: const Text('Apakah Anda yakin ingin menghapus survey ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final surveyProvider = context.read<SurveyProvider>();
      await surveyProvider.deleteSurvey(widget.surveyId);

      if (mounted) {
        if (surveyProvider.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(surveyProvider.error!),
              backgroundColor: Colors.red,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Survey berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isAdmin = authProvider.isAdmin;
    final currentUserId = authProvider.user?.id;
    final isOwner = _survey?.userId == currentUserId;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Survey' : 'Detail Survey'),
        actions: _buildAppBarActions(isAdmin, isOwner),
      ),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomBar(isAdmin, isOwner),
    );
  }

  List<Widget>? _buildAppBarActions(bool isAdmin, bool isOwner) {
    if (_survey == null) return null;
    if (_isEditMode) {
      return [
        IconButton(icon: const Icon(Icons.close), onPressed: _toggleEditMode),
      ];
    }

    final actions = <Widget>[];

    // Edit: Only for TERSIMPAN status
    if (_survey!.canEdit(isAdmin: isAdmin)) {
      actions.add(
        IconButton(icon: const Icon(Icons.edit), onPressed: _toggleEditMode),
      );
    }

    // Delete: Based on permission rules
    if (_survey!.canDelete(isAdmin: isAdmin, isOwner: isOwner)) {
      actions.add(
        IconButton(icon: const Icon(Icons.delete), onPressed: _deleteSurvey),
      );
    }

    return actions.isEmpty ? null : actions;
  }

  Widget? _buildBottomBar(bool isAdmin, bool isOwner) {
    if (_survey == null || _isEditMode) return null;

    // Submit button: For TERSIMPAN status
    if (_survey!.canSubmit(isAdmin: isAdmin, isOwner: isOwner)) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: CustomButton(
          text: 'Kirim Survey',
          onPressed: _submitSurvey,
          icon: Icons.send,
        ),
      );
    }

    // Verify button: For TERKIRIM status (Admin only)
    if (_survey!.canVerify(isAdmin: isAdmin)) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: CustomButton(
          text: 'Verifikasi Survey',
          onPressed: _verifySurvey,
          icon: Icons.verified,
          backgroundColor: Colors.green,
        ),
      );
    }

    return null;
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Memuat detail survey...');
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadSurveyDetail,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (_survey == null) {
      return const Center(child: Text('Survey tidak ditemukan'));
    }

    // Edit Mode
    if (_isEditMode) {
      return Consumer<SurveyProvider>(
        builder: (context, surveyProvider, child) {
          if (surveyProvider.isLoading) {
            return const LoadingWidget(message: 'Menyimpan perubahan...');
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Foto Lokasi + GPS (Combined) - Same as Create Screen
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
                            'Ambil foto baru dari kamera, koordinat GPS akan otomatis diperbarui',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Button Ambil Foto (langsung kamera + GPS)
                          if (_selectedPhoto == null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomButton(
                                  text: 'Ambil Foto & Koordinat Baru',
                                  onPressed: _isLoadingLocation
                                      ? null
                                      : _capturePhotoWithGPS,
                                  isLoading: _isLoadingLocation,
                                  icon: Icons.camera_alt,
                                  isOutlined: false,
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.blue.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.info_outline,
                                        color: Colors.blue,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Foto saat ini akan tetap digunakan jika tidak diganti',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.blue[900],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          else ...[
                            // Preview Foto Baru
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    _selectedPhoto!,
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
                                      setState(() => _selectedPhoto = null);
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

                            // GPS Info (jika ada koordinat)
                            if (_longitudeController.text.isNotEmpty &&
                                _latitudeController.text.isNotEmpty) ...[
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Koordinat GPS tersedia',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: Colors.green,
                                            ),
                                          ),
                                          Text(
                                            '${_longitudeController.text.substring(0, 10)}..., ${_latitudeController.text.substring(0, 10)}...',
                                            style: TextStyle(
                                              fontSize: 11,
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

                              // Map Preview
                              LocationMapWidget(
                                latitude:
                                    double.tryParse(_latitudeController.text) ??
                                    0.0,
                                longitude:
                                    double.tryParse(
                                      _longitudeController.text,
                                    ) ??
                                    0.0,
                                isInteractive: true,
                                height: 250,
                                onLocationChanged: (LatLng newLocation) {
                                  setState(() {
                                    _longitudeController.text = newLocation
                                        .longitude
                                        .toStringAsFixed(10);
                                    _latitudeController.text = newLocation
                                        .latitude
                                        .toStringAsFixed(10);
                                  });
                                },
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
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: CustomTextField(
                                    controller: _latitudeController,
                                    label: 'Latitude',
                                    readOnly: true,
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
                            hint: 'Terisi otomatis saat foto diambil',
                            maxLines: 3,
                            readOnly: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Alamat wajib diisi (otomatis dari GPS)';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            label: 'Keterangan Alamat *',
                            controller: _alamatKeteranganController,
                            maxLines: 3,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Keterangan alamat wajib diisi';
                              }
                              return null;
                            },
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
                                      setState(() => _selectedDocument = null);
                                    },
                                  ),
                                ],
                              ),
                            )
                          else
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomButton(
                                  text: 'Pilih Dokumen (PDF/Image)',
                                  onPressed: _pickDocument,
                                  icon: Icons.attach_file,
                                  isOutlined: true,
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.blue.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.info_outline,
                                        color: Colors.blue,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Dokumen saat ini akan tetap digunakan jika tidak diganti',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.blue[900],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
                          text: 'Batal',
                          onPressed: _toggleEditMode,
                          icon: Icons.close,
                          isOutlined: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomButton(
                          text: 'Simpan',
                          onPressed: _handleSaveChanges,
                          icon: Icons.save,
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
        },
      );
    }

    // View Mode (original detail view)
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Badge
          _buildStatusBadge(),
          const SizedBox(height: 24),

          // GPS Coordinates & Map
          _buildSection(
            'Koordinat GPS',
            Icons.location_on,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Longitude', _survey!.longitudeX),
                const SizedBox(height: 8),
                _buildInfoRow('Latitude', _survey!.latitudeY),
                const SizedBox(height: 16),
                // Map Preview
                LocationMapWidget(
                  latitude: _survey!.latitude,
                  longitude: _survey!.longitude,
                  isInteractive: false,
                  height: 200,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Address
          _buildSection(
            'Alamat',
            Icons.home,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_survey!.alamatGoogle != null &&
                    _survey!.alamatGoogle!.isNotEmpty)
                  _buildInfoRow('Alamat Google', _survey!.alamatGoogle!),
                if (_survey!.alamatGoogle != null &&
                    _survey!.alamatGoogle!.isNotEmpty)
                  const SizedBox(height: 8),
                _buildInfoRow('Keterangan', _survey!.alamatKeterangan),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Photo
          if (_survey!.foto != null && _survey!.foto!.isNotEmpty)
            _buildSection(
              'Foto Lokasi',
              Icons.photo,
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: FileHelper.getFileUrl(_survey!.foto),
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 200,
                    color: Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 200,
                    color: Colors.grey[200],
                    child: const Center(
                      child: Icon(Icons.error, color: Colors.red),
                    ),
                  ),
                ),
              ),
            ),
          if (_survey!.foto != null && _survey!.foto!.isNotEmpty)
            const SizedBox(height: 16),

          // Document
          if (_survey!.dokumen != null && _survey!.dokumen!.isNotEmpty)
            _buildSection(
              'Dokumen Pendukung',
              Icons.description,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_survey!.dokumenKeterangan != null &&
                      _survey!.dokumenKeterangan!.isNotEmpty)
                    _buildInfoRow('Keterangan', _survey!.dokumenKeterangan!),
                  if (_survey!.dokumenKeterangan != null &&
                      _survey!.dokumenKeterangan!.isNotEmpty)
                    const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.attach_file,
                              size: 20,
                              color: Colors.grey[700],
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                FileHelper.getFileName(_survey!.dokumen),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[800],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _openDocument(_survey!.dokumen),
                            icon: const Icon(Icons.download, size: 18),
                            label: const Text('Lihat/Download Dokumen'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (_survey!.dokumen != null && _survey!.dokumen!.isNotEmpty)
            const SizedBox(height: 16),

          // Metadata
          _buildSection(
            'Informasi',
            Icons.info_outline,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                  'Tanggal',
                  DateFormat('dd/MM/yyyy HH:mm').format(_survey!.createdAt),
                ),
                const SizedBox(height: 8),
                _buildInfoRow('Status', _survey!.status),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _survey!.isDraft
            ? AppTheme.statusDraft.withOpacity(0.1)
            : AppTheme.statusSubmitted.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _survey!.isDraft
              ? AppTheme.statusDraft
              : AppTheme.statusSubmitted,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _survey!.isDraft ? Icons.drafts : Icons.check_circle,
            size: 18,
            color: _survey!.isDraft
                ? AppTheme.statusDraft
                : AppTheme.statusSubmitted,
          ),
          const SizedBox(width: 8),
          Text(
            _survey!.status,
            style: TextStyle(
              color: _survey!.isDraft
                  ? AppTheme.statusDraft
                  : AppTheme.statusSubmitted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, Widget content) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          content,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
        ),
        const Text(': '),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
        ),
      ],
    );
  }
}
