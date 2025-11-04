import 'package:flutter/material.dart';
import '/models/specimen.dart';
import '/services/specimen_service.dart';
import '/constants/colors.dart';
import '/constants/dropdown_values.dart';

class AddSpecimenScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const AddSpecimenScreen({
    Key? key,
    required this.patientId,
    required this.patientName,
  }) : super(key: key);

  @override
  State<AddSpecimenScreen> createState() => _AddSpecimenScreenState();
}

class _AddSpecimenScreenState extends State<AddSpecimenScreen> {
  final _formKey = GlobalKey<FormState>();
  final SpecimenService _specimenService = SpecimenService();
  bool _isLoading = false;

  // Controllers
  final _specimenNumberController = TextEditingController();
  final _collectedByController = TextEditingController();
  final _referringPhysicianController = TextEditingController();
  final _clinicalHistoryController = TextEditingController();
  final _macroscopicDescriptionController = TextEditingController();
  final _processingNotesController = TextEditingController();

  // Dropdowns
  String? _selectedSpecimenType;
  String? _selectedCollectionSite;
  String? _selectedPriority;
  String? _selectedStatus;

  // Date
  DateTime _collectionDate = DateTime.now();

  @override
  void dispose() {
    _specimenNumberController.dispose();
    _collectedByController.dispose();
    _referringPhysicianController.dispose();
    _clinicalHistoryController.dispose();
    _macroscopicDescriptionController.dispose();
    _processingNotesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _collectionDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _collectionDate) {
      setState(() {
        _collectionDate = picked;
      });
    }
  }

  Future<void> _saveSpecimen() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final specimen = Specimen(
        patientId: widget.patientId,
        specimenNumber: _specimenNumberController.text.trim(),
        specimenType: _selectedSpecimenType!,
        collectionDate: _collectionDate,
        collectionSite: _selectedCollectionSite!,
        collectedBy: _collectedByController.text.trim(),
        referringPhysician: _referringPhysicianController.text.trim(),
        clinicalHistory: _clinicalHistoryController.text.trim(),
        macroscopicDescription: _macroscopicDescriptionController.text.trim().isEmpty 
            ? null 
            : _macroscopicDescriptionController.text.trim(),
        processingNotes: _processingNotesController.text.trim().isEmpty 
            ? null 
            : _processingNotesController.text.trim(),
        priority: _selectedPriority ?? 'routine',
        status: _selectedStatus ?? 'received',
        createdAt: DateTime.now(),
      );

      await _specimenService.createSpecimen(specimen);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Specimen ${specimen.specimenNumber} added successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding specimen: $e'),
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
        title: const Text('Add Specimen'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Patient Info Card
                    Card(
                      color: AppColors.primary.withOpacity(0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(Icons.person, color: AppColors.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Patient',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    widget.patientName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    _buildSectionHeader('Specimen Information'),
                    _buildTextField(
                      controller: _specimenNumberController,
                      label: 'Specimen Number *',
                      hint: 'e.g., SPEC-2024-001',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      label: 'Specimen Type *',
                      value: _selectedSpecimenType,
                      items: DropdownValues.specimenTypes,
                      onChanged: (value) => setState(() => _selectedSpecimenType = value),
                      validator: (value) => value == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      label: 'Collection Site *',
                      value: _selectedCollectionSite,
                      items: DropdownValues.collectionSites,
                      onChanged: (value) => setState(() => _selectedCollectionSite = value),
                      validator: (value) => value == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildDateField(),
                    const SizedBox(height: 24),

                    _buildSectionHeader('Personnel Information'),
                    _buildTextField(
                      controller: _collectedByController,
                      label: 'Collected By *',
                      hint: 'Name of collector',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _referringPhysicianController,
                      label: 'Referring Physician *',
                      hint: 'Name of referring doctor',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 24),

                    _buildSectionHeader('Processing Information'),
                    _buildDropdown(
                      label: 'Priority *',
                      value: _selectedPriority,
                      items: DropdownValues.priorityLevels,
                      onChanged: (value) => setState(() => _selectedPriority = value),
                      validator: (value) => value == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      label: 'Initial Status *',
                      value: _selectedStatus,
                      items: DropdownValues.specimenStatuses,
                      onChanged: (value) => setState(() => _selectedStatus = value),
                      validator: (value) => value == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 24),

                    _buildSectionHeader('Clinical Information'),
                    _buildTextField(
                      controller: _clinicalHistoryController,
                      label: 'Clinical History *',
                      hint: 'Patient symptoms, medical history (min 10 characters)',
                      maxLines: 3,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Required';
                        if (value!.length < 10) return 'Minimum 10 characters required';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _macroscopicDescriptionController,
                      label: 'Macroscopic Description',
                      hint: 'Gross visual description of specimen...',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _processingNotesController,
                      label: 'Processing Notes',
                      hint: 'Additional processing information...',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveSpecimen,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text(
                          'Save Specimen',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: AppColors.surface,
      ),
      validator: validator,
      maxLines: maxLines,
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: () => _selectDate(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Collection Date *',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          filled: true,
          fillColor: AppColors.surface,
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(
          '${_collectionDate.day}/${_collectionDate.month}/${_collectionDate.year}',
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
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
      isExpanded: true,
      menuMaxHeight: 300,
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item.replaceAll('_', ' ').toUpperCase(),
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13),
          ),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }
}