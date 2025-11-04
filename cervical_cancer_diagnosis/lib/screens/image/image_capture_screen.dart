import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data'; 
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '/models/image_model.dart';
import '/models/specimen.dart';
import '/services/image_service.dart';
import '/constants/colors.dart';
import '/constants/dropdown_values.dart';

class ImageCaptureScreen extends StatefulWidget {
  final Specimen specimen;
  final String patientName;

  const ImageCaptureScreen({
    Key? key,
    required this.specimen,
    required this.patientName,
  }) : super(key: key);

  @override
  State<ImageCaptureScreen> createState() => _ImageCaptureScreenState();
}

class _ImageCaptureScreenState extends State<ImageCaptureScreen> {
  final ImageService _imageService = ImageService();
  final ImagePicker _picker = ImagePicker();
  
  File? _capturedImage;
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  // Metadata controllers
  String? _selectedMagnification;
  String? _selectedStaining;
  String? _selectedCaptureDevice;
  int _qualityScore = 7;

  Future<void> _captureFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 100,
        preferredCameraDevice: CameraDevice.rear,
      );
      
      if (image != null) {
        setState(() {
          _capturedImage = File(image.path);
        });
      }
    } catch (e) {
      _showError('Error capturing image: $e');
    }
  }

  Future<void> _selectFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
      );
      
      if (image != null) {
        setState(() {
          _capturedImage = File(image.path);
        });
      }
    } catch (e) {
      _showError('Error selecting image: $e');
    }
  }

  void _retakeImage() {
    setState(() {
      _capturedImage = null;
    });
  }

  Future<void> _uploadImage() async {
  if (_capturedImage == null) {
    _showError('No image to upload');
    return;
  }

  if (_selectedMagnification == null || 
      _selectedStaining == null || 
      _selectedCaptureDevice == null) {
    _showError('Please fill in all metadata fields');
    return;
  }

  setState(() {
    _isUploading = true;
    _uploadProgress = 0.0;
  });

  try {
    // Get file info
    final fileSize = await _capturedImage!.length();
    final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
    
    // Validate file size before upload
    if (fileSize > 50 * 1024 * 1024) { // 50MB limit
      throw Exception('Image too large. Maximum size is 50MB');
    }
    
    // Get image dimensions
    final decodedImage = await _decodeImage(_capturedImage!);
    
    // Create ImageModel
    final imageModel = ImageModel(
      specimenId: widget.specimen.id!,
      patientId: widget.specimen.patientId,
      fileName: fileName,
      originalFileName: _capturedImage!.path.split('/').last,
      fileSize: fileSize,
      fileType: 'image/jpeg',
      resolution: {
        'width': decodedImage.width,
        'height': decodedImage.height,
      },
      magnification: _selectedMagnification,
      staining: _selectedStaining,
      storageUrl: '', // Will be filled by service
      uploadedBy: 'current_user',
      captureDevice: _selectedCaptureDevice!,
      captureDate: DateTime.now(),
      qualityScore: _qualityScore,
      createdAt: DateTime.now(),
    );

    // REMOVE THIS VALIDATION - Let the service handle it
    // final errors = imageModel.validate();
    // if (errors.isNotEmpty) {
    //   throw Exception('Validation failed: ${errors.values.first}');
    // }

    // Upload via service (handles both Storage and Firestore)
    await _imageService.uploadImage(
      imageFile: _capturedImage!,
      imageMetadata: imageModel,
    );

    if (mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Image uploaded successfully'),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 3),
        ),
      );
    }
  } catch (e) {
    _showError('Upload failed: $e');
  } finally {
    if (mounted) {
      setState(() {
        _isUploading = false;
        _uploadProgress = 0.0;
      });
    }
  }
}
  Future<ui.Image> _decodeImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
          action: SnackBarAction(
            label: 'Dismiss',
            textColor: Colors.white,
            onPressed: () {},
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture Image'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
      ),
      body: _isUploading
          ? _buildUploadingView()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSpecimenInfo(),
                  const SizedBox(height: 24),
                  
                  if (_capturedImage == null) ...[
                    _buildCaptureButtons(),
                  ] else ...[
                    _buildImagePreview(),
                    const SizedBox(height: 24),
                    _buildMetadataForm(),
                    const SizedBox(height: 24),
                    _buildActionButtons(),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildUploadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 24),
          Text(
            'Uploading image...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: LinearProgressIndicator(
              value: _uploadProgress,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(_uploadProgress * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecimenInfo() {
    return Card(
      color: AppColors.primary.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.science, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text(
                  'Specimen Information',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            _buildInfoRow('Patient', widget.patientName),
            _buildInfoRow('Specimen', widget.specimen.specimenNumber),
            _buildInfoRow('Type', widget.specimen.specimenType),
            _buildInfoRow('Status', widget.specimen.status),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptureButtons() {
    return Column(
      children: [
        const SizedBox(height: 40),
        Icon(
          Icons.camera_alt_outlined,
          size: 100,
          color: AppColors.primary.withOpacity(0.3),
        ),
        const SizedBox(height: 24),
        Text(
          'Capture Histopathology Image',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: _captureFromCamera,
            icon: const Icon(Icons.camera_alt, size: 28),
            label: const Text(
              'Open Camera',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: _selectFromGallery,
            icon: const Icon(Icons.photo_library, size: 28),
            label: const Text(
              'Select from Gallery',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Captured Image',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            _capturedImage!,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }

  Widget _buildMetadataForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Image Metadata',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        _buildDropdown(
          label: 'Magnification *',
          value: _selectedMagnification,
          items: DropdownValues.magnificationLevels,
          onChanged: (value) => setState(() => _selectedMagnification = value),
        ),
        const SizedBox(height: 16),
        _buildDropdown(
          label: 'Staining Type *',
          value: _selectedStaining,
          items: DropdownValues.stainingTypes,
          onChanged: (value) => setState(() => _selectedStaining = value),
        ),
        const SizedBox(height: 16),
        _buildDropdown(
          label: 'Capture Device *',
          value: _selectedCaptureDevice,
          items: ['Mobile Camera', 'Digital Microscope', 'Whole Slide Scanner', 'DSLR Camera'],
          onChanged: (value) => setState(() => _selectedCaptureDevice = value),
        ),
        const SizedBox(height: 16),
        Text(
          'Quality Score: $_qualityScore/10',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Slider(
          value: _qualityScore.toDouble(),
          min: 1,
          max: 10,
          divisions: 9,
          label: _qualityScore.toString(),
          activeColor: AppColors.primary,
          onChanged: (value) => setState(() => _qualityScore = value.toInt()),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: AppColors.surface,
      ),
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _retakeImage,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Retake'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _uploadImage,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Upload Image'),
          ),
        ),
      ],
    );
  }
}