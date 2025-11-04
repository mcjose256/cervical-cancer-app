import 'package:flutter/material.dart';
import '/models/patient.dart';
import '/models/specimen.dart';
import '/constants/colors.dart';
import '/services/specimen_service.dart';
import 'package:cervical_cancer_diagnosis/screens/edit_patient_screen.dart';
import 'package:cervical_cancer_diagnosis/screens/specimen/add_specimen_screen.dart';
import 'package:cervical_cancer_diagnosis/screens/specimen/specimen_detail_screen.dart';

class PatientDetailScreen extends StatefulWidget {
  final Patient patient;

  const PatientDetailScreen({
    Key? key,
    required this.patient,
  }) : super(key: key);

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  final SpecimenService _specimenService = SpecimenService();
  List<Specimen> _specimens = [];
  bool _isLoadingSpecimens = true;

  @override
  void initState() {
    super.initState();
    _loadSpecimens();
  }

  Future<void> _loadSpecimens() async {
    setState(() => _isLoadingSpecimens = true);
    try {
      final specimens = await _specimenService.getSpecimensByPatient(widget.patient.id!);
      setState(() {
        _specimens = specimens;
        _isLoadingSpecimens = false;
      });
    } catch (e) {
      setState(() => _isLoadingSpecimens = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading specimens: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Details'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editPatient(context),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(context, value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'archive',
                child: Row(
                  children: [
                    Icon(Icons.archive, size: 20),
                    SizedBox(width: 8),
                    Text('Archive Patient'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.share, size: 20),
                    SizedBox(width: 8),
                    Text('Export Details'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadSpecimens,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(),
              _buildQuickStats(),
              const SizedBox(height: 8),
              
              // Specimens Section - NEW
              _buildSpecimensSection(),
              
              _buildInfoSection(context),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addSpecimen(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Specimen', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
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
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: Icon(
              widget.patient.sex.toLowerCase() == 'female' ? Icons.female : Icons.male,
              size: 50,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.patient.fullName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${widget.patient.age} years old • ${widget.patient.sex}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (widget.patient.ipNumber != null || widget.patient.opNumber != null)
            Text(
              widget.patient.patientIdentifier ?? '',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(
            Icons.calendar_today,
            'Registered',
            _formatDate(widget.patient.createdAt),
          ),
          Container(
            height: 40,
            width: 1,
            color: AppColors.surfaceVariant,
          ),
          _buildStatItem(
            Icons.medical_information,
            'Specimens',
            '${_specimens.length}',
          ),
          Container(
            height: 40,
            width: 1,
            color: AppColors.surfaceVariant,
          ),
          _buildStatItem(
            Icons.local_hospital,
            'Status',
            widget.patient.isActive ? 'Active' : 'Inactive',
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // NEW: Specimens Section
  Widget _buildSpecimensSection() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.biotech, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Specimens',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                if (!_isLoadingSpecimens)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_specimens.length}',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            const Divider(height: 24),
            
            if (_isLoadingSpecimens)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_specimens.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.science_outlined,
                        size: 48,
                        color: AppColors.textSecondary.withOpacity(0.5),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No specimens recorded',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap the button below to add a specimen',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _specimens.length,
                separatorBuilder: (context, index) => const Divider(height: 16),
                itemBuilder: (context, index) {
                  final specimen = _specimens[index];
                  return _buildSpecimenCard(specimen);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecimenCard(Specimen specimen) {
    return InkWell(
      onTap: () => _viewSpecimen(specimen),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.surfaceVariant),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getStatusColor(specimen.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.medical_information,
                color: _getStatusColor(specimen.status),
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    specimen.specimenNumber,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    specimen.specimenType,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getStatusColor(specimen.status).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          specimen.status,
                          style: TextStyle(
                            color: _getStatusColor(specimen.status),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDate(specimen.collectionDate),
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'collected':
        return AppColors.info;
      case 'processing':
        return AppColors.warning;
      case 'ready for imaging':
        return AppColors.secondary;
      case 'imaging complete':
        return AppColors.primary;
      case 'under ai analysis':
        return Colors.purple;
      case 'awaiting validation':
        return Colors.orange;
      case 'validated':
        return AppColors.success;
      case 'reported':
        return Colors.teal;
      default:
        return AppColors.textSecondary;
    }
  }

  Widget _buildInfoSection(BuildContext context) {
    return Column(
      children: [
        _buildSectionCard(
          'Personal Information',
          Icons.person,
          [
            _buildInfoRow('Full Name', widget.patient.fullName),
            _buildInfoRow('Date of Birth', _formatDate(widget.patient.dateOfBirth)),
            _buildInfoRow('Age', '${widget.patient.age} years'),
            _buildInfoRow('Sex', widget.patient.sex),
            _buildInfoRow('Race', widget.patient.race),
            _buildInfoRow('Tribe', widget.patient.tribe),
          ],
        ),
        _buildSectionCard(
          'Contact Information',
          Icons.phone,
          [
            _buildInfoRow('Contact Number', widget.patient.contactNumber),
            _buildInfoRow('Next of Kin', widget.patient.nextOfKinName),
            _buildInfoRow('Relationship', widget.patient.nextOfKinRelationship),
            _buildInfoRow('Next of Kin Contact', widget.patient.nextOfKinContactNumber),
          ],
        ),
        _buildSectionCard(
          'Location Details',
          Icons.location_city,
          [
            _buildInfoRow('District', widget.patient.district),
            _buildInfoRow('County', widget.patient.county),
            _buildInfoRow('Sub-county', widget.patient.subCounty),
            _buildInfoRow('Village', widget.patient.village),
          ],
        ),
        _buildSectionCard(
          'Hospital Information',
          Icons.local_hospital,
          [
            _buildInfoRow('Hospital', widget.patient.hospital),
            _buildInfoRow('Unit', widget.patient.unit),
            _buildInfoRow('Ward', widget.patient.ward),
            if (widget.patient.ipNumber != null)
              _buildInfoRow('IP Number', widget.patient.ipNumber!),
            if (widget.patient.opNumber != null)
              _buildInfoRow('OP Number', widget.patient.opNumber!),
            _buildInfoRow('Patient Type', widget.patient.patientType),
          ],
        ),
        _buildSectionCard(
          'System Information',
          Icons.info_outline,
          [
            _buildInfoRow('Patient ID', widget.patient.id ?? 'N/A'),
            _buildInfoRow('Created', _formatDateTime(widget.patient.createdAt)),
            if (widget.patient.updatedAt != null)
              _buildInfoRow('Last Updated', _formatDateTime(widget.patient.updatedAt!)),
            _buildInfoRow('Status', widget.patient.isActive ? 'Active' : 'Inactive'),
          ],
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
              value.isEmpty ? 'Not provided' : value,
              style: TextStyle(
                fontSize: 13,
                color: value.isEmpty ? AppColors.textSecondary : AppColors.textPrimary,
                fontWeight: FontWeight.w400,
              ),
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

  void _editPatient(BuildContext context) async {
    final updatedPatient = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditPatientScreen(patient: widget.patient),
      ),
    );
    
    if (updatedPatient != null && mounted) {
      // Refresh the screen with updated data
      setState(() {});
      _loadSpecimens();
    }
  }

  void _addSpecimen(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddSpecimenScreen(
          patientId: widget.patient.id!,
          patientName: widget.patient.fullName,
        ),
      ),
    );
    
    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Specimen added successfully'),
          backgroundColor: AppColors.success,
        ),
      );
      _loadSpecimens(); // Refresh specimens list
    }
  }

  void _viewSpecimen(Specimen specimen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SpecimenDetailScreen(
          specimen: specimen,
          patientName: widget.patient.fullName,
        ),
      ),
    );
    
    // Refresh specimens when returning
    _loadSpecimens();
  }

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'archive':
        _showArchiveDialog(context);
        break;
      case 'export':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Export feature - Coming soon!'),
            backgroundColor: AppColors.info,
          ),
        );
        break;
    }
  }

  void _showArchiveDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archive Patient'),
        content: Text('Are you sure you want to archive ${widget.patient.fullName}?'),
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
                  content: Text('Archive feature - Coming soon!'),
                  backgroundColor: AppColors.info,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
  }
}