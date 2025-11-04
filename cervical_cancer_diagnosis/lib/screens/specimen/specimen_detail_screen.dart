import 'package:flutter/material.dart';
import '/models/specimen.dart';
import '/services/image_service.dart';
import '/services/specimen_service.dart';
import '/constants/colors.dart';
import '/screens/image/image_capture_screen.dart';
import '/screens/image/image_gallery_screen.dart';


class SpecimenDetailScreen extends StatefulWidget {
  final Specimen specimen;
  final String patientName;

  const SpecimenDetailScreen({
    Key? key,
    required this.specimen,
    required this.patientName,
  }) : super(key: key);

  @override
  State<SpecimenDetailScreen> createState() => _SpecimenDetailScreenState();
}

class _SpecimenDetailScreenState extends State<SpecimenDetailScreen> {
  final ImageService _imageService = ImageService();
  final SpecimenService _specimenService = SpecimenService();
  int _imageCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadImageCount();
  }

  Future<void> _loadImageCount() async {
    try {
      final count = await _imageService.getImageCountForSpecimen(widget.specimen.id!);
      if (mounted) {
        setState(() {
          _imageCount = count;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Specimen Details'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editSpecimen,
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'update_status',
                child: Row(
                  children: [
                    Icon(Icons.update, size: 20),
                    SizedBox(width: 8),
                    Text('Update Status'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadImageCount,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(),
              _buildImageSection(),
              const SizedBox(height: 8),
              _buildProgressCard(),
              _buildInfoSections(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.science, size: 48, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            widget.specimen.specimenNumber,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            widget.specimen.specimenTypeDisplayName,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildHeaderChip(Icons.access_time, widget.specimen.age),
              const SizedBox(width: 8),
              _buildHeaderChip(
                Icons.local_fire_department,
                widget.specimen.freshnessStatus,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildImageActionCard(
              icon: Icons.camera_alt,
              title: 'Capture Image',
              subtitle: 'Take new photo',
              color: AppColors.primary,
              onTap: _navigateToImageCapture,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildImageActionCard(
              icon: Icons.photo_library,
              title: 'View Gallery',
              subtitle: '$_imageCount images',
              color: AppColors.secondary,
              onTap: _navigateToImageGallery,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Workflow Progress',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  '${(widget.specimen.progressPercentage * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: widget.specimen.progressPercentage,
                backgroundColor: AppColors.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 20, color: AppColors.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.specimen.getWorkflowStepDescription(),
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSections() {
    return Column(
      children: [
        const SizedBox(height: 16),
        _buildInfoCard(
          'Patient',
          Icons.person,
          [
            _buildInfoRow('Name', widget.patientName),
            _buildInfoRow('Patient ID', widget.specimen.patientId),
          ],
        ),
        _buildInfoCard(
          'Specimen Information',
          Icons.science,
          [
            _buildInfoRow('Number', widget.specimen.specimenNumber),
            _buildInfoRow('Type', widget.specimen.specimenTypeDisplayName),
            _buildInfoRow('Site', widget.specimen.collectionSiteDisplayName),
            _buildInfoRow('Collected', _formatDate(widget.specimen.collectionDate)),
            _buildInfoRow('Priority', widget.specimen.priorityDisplayName),
            _buildInfoRow('Status', widget.specimen.statusDisplayName),
          ],
        ),
        _buildInfoCard(
          'Personnel',
          Icons.people,
          [
            _buildInfoRow('Collected By', widget.specimen.collectedBy),
            _buildInfoRow('Physician', widget.specimen.referringPhysician),
            if (widget.specimen.processedBy != null)
              _buildInfoRow('Processed By', widget.specimen.processedBy!),
          ],
        ),
        _buildInfoCard(
          'Clinical Details',
          Icons.medical_services,
          [
            _buildInfoRow('History', widget.specimen.clinicalHistory, maxLines: 4),
            if (widget.specimen.macroscopicDescription != null)
              _buildInfoRow('Macroscopic', widget.specimen.macroscopicDescription!, maxLines: 3),
            if (widget.specimen.processingNotes != null)
              _buildInfoRow('Notes', widget.specimen.processingNotes!, maxLines: 2),
          ],
        ),
        _buildInfoCard(
          'Timeline',
          Icons.timeline,
          [
            _buildInfoRow('Created', _formatDateTime(widget.specimen.createdAt)),
            if (widget.specimen.updatedAt != null)
              _buildInfoRow('Updated', _formatDateTime(widget.specimen.updatedAt!)),
            if (widget.specimen.processedAt != null)
              _buildInfoRow('Processed', _formatDateTime(widget.specimen.processedAt!)),
            if (widget.specimen.processingDuration != null)
              _buildInfoRow('Duration', widget.specimen.processingDuration!),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard(String title, IconData icon, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      child: ExpansionTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontSize: 13),
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _navigateToImageCapture() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageCaptureScreen(
          specimen: widget.specimen,
          patientName: widget.patientName,
        ),
      ),
    );

    if (result == true) {
      _loadImageCount();
    }
  }

  void _navigateToImageGallery() {
    if (_imageCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No images yet. Capture some first!'),
          backgroundColor: AppColors.info,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageGalleryScreen(
          specimen: widget.specimen,
          patientName: widget.patientName,
        ),
      ),
    );
  }

  void _editSpecimen() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Edit Specimen - Coming soon!'),
        backgroundColor: AppColors.info,
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'update_status':
        _showStatusUpdateDialog();
        break;
      case 'delete':
        _showDeleteDialog();
        break;
    }
  }

  void _showStatusUpdateDialog() {
    final nextStatuses = widget.specimen.getNextPossibleStatuses();
    
    if (nextStatuses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This specimen is at final status'),
          backgroundColor: AppColors.info,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: nextStatuses.map((status) {
            return ListTile(
              title: Text(status.toUpperCase()),
              onTap: () async {
                Navigator.pop(context);
                try {
                  await _specimenService.updateSpecimenStatus(
                    widget.specimen.id!,
                    status,
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Status updated successfully'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                    Navigator.pop(context);
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Specimen'),
        content: Text(
          'Are you sure you want to delete ${widget.specimen.specimenNumber}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Delete feature - Coming soon!'),
                  backgroundColor: AppColors.info,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}