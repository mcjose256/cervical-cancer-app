import 'package:flutter/material.dart';
import '/models/patient.dart';
import '/services/patient_service.dart';
import '/constants/colors.dart';
import '/constants/dropdown_values.dart';

class AddPatientScreen extends StatefulWidget {
  const AddPatientScreen({Key? key}) : super(key: key);

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final PatientService _patientService = PatientService();
  bool _isLoading = false;

  // Text Controllers
  final _ipNumberController = TextEditingController();
  final _opNumberController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _nextOfKinNameController = TextEditingController();
  final _nextOfKinContactController = TextEditingController();
  final _nextOfKinRelationshipController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _wardController = TextEditingController();
  final _villageController = TextEditingController();
  final _subCountyController = TextEditingController();
  final _countyController = TextEditingController();

  // Date field
  DateTime? _dateOfBirth;
  
  // Dropdown values
  String? _selectedSex;
  String? _selectedRace;
  String? _selectedTribe;
  String? _selectedUnit;
  String? _selectedDistrict;

  @override
  void dispose() {
    _ipNumberController.dispose();
    _opNumberController.dispose();
    _firstNameController.dispose();
    _surnameController.dispose();
    _contactNumberController.dispose();
    _nextOfKinNameController.dispose();
    _nextOfKinContactController.dispose();
    _nextOfKinRelationshipController.dispose();
    _hospitalController.dispose();
    _wardController.dispose();
    _villageController.dispose();
    _subCountyController.dispose();
    _countyController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 30)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _dateOfBirth) {
      setState(() {
        _dateOfBirth = picked;
      });
    }
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month || 
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  Future<void> _savePatient() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields correctly'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select date of birth'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    // Validate at least one patient number exists
    if (_ipNumberController.text.trim().isEmpty && 
        _opNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide either IP Number or OP Number'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final patient = Patient(
        firstName: _firstNameController.text.trim(),
        surname: _surnameController.text.trim(),
        age: _calculateAge(_dateOfBirth!),
        dateOfBirth: _dateOfBirth!,
        sex: _selectedSex!,
        village: _villageController.text.trim(),
        contactNumber: _contactNumberController.text.trim(),
        nextOfKinName: _nextOfKinNameController.text.trim(),
        nextOfKinRelationship: _nextOfKinRelationshipController.text.trim(),
        nextOfKinContactNumber: _nextOfKinContactController.text.trim(),
        tribe: _selectedTribe ?? '',
        race: _selectedRace ?? '',
        hospital: _hospitalController.text.trim(),
        unit: _selectedUnit ?? '',
        ward: _wardController.text.trim(),
        ipNumber: _ipNumberController.text.trim().isEmpty 
            ? null 
            : _ipNumberController.text.trim(),
        opNumber: _opNumberController.text.trim().isEmpty 
            ? null 
            : _opNumberController.text.trim(),
        subCounty: _subCountyController.text.trim(),
        county: _countyController.text.trim(),
        district: _selectedDistrict!,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final patientId = await _patientService.createPatient(patient);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Patient added successfully: ${patient.fullName}'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding patient: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Patient'),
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
                    _buildSectionHeader('Patient Numbers'),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _ipNumberController,
                            label: 'IP Number',
                            hint: 'Inpatient number',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            controller: _opNumberController,
                            label: 'OP Number',
                            hint: 'Outpatient number',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '* Provide at least one patient number',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    _buildSectionHeader('Personal Information'),
                    _buildTextField(
                      controller: _firstNameController,
                      label: 'First Name *',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _surnameController,
                      label: 'Surname *',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildDateField(),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      label: 'Sex *',
                      value: _selectedSex,
                      items: const ['male', 'female'],
                      onChanged: (value) => setState(() => _selectedSex = value),
                      validator: (value) => value == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      label: 'Race',
                      value: _selectedRace,
                      items: const ['African', 'Asian', 'Caucasian', 'Mixed', 'Other'],
                      onChanged: (value) => setState(() => _selectedRace = value),
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      label: 'Tribe',
                      value: _selectedTribe,
                      items: DropdownValues.ugandanTribes,
                      onChanged: (value) => setState(() => _selectedTribe = value),
                    ),
                    const SizedBox(height: 24),
                    
                    _buildSectionHeader('Contact Information'),
                    _buildTextField(
                      controller: _contactNumberController,
                      label: 'Contact Number *',
                      keyboardType: TextInputType.phone,
                      hint: '+256XXXXXXXXX',
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Required';
                        if (!value!.startsWith('+256') && !value.startsWith('0')) {
                          return 'Use +256 or 0 format';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _nextOfKinNameController,
                      label: 'Next of Kin Name *',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _nextOfKinRelationshipController,
                      label: 'Relationship *',
                      hint: 'e.g., Spouse, Parent, Sibling',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _nextOfKinContactController,
                      label: 'Next of Kin Contact *',
                      keyboardType: TextInputType.phone,
                      hint: '+256XXXXXXXXX',
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Required';
                        if (!value!.startsWith('+256') && !value.startsWith('0')) {
                          return 'Use +256 or 0 format';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    
                    _buildSectionHeader('Location Information'),
                    _buildDropdown(
                      label: 'District *',
                      value: _selectedDistrict,
                      items: DropdownValues.ugandanDistricts,
                      onChanged: (value) => setState(() => _selectedDistrict = value),
                      validator: (value) => value == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _countyController,
                      label: 'County *',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _subCountyController,
                      label: 'Sub-county *',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _villageController,
                      label: 'Village *',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 24),
                    
                    _buildSectionHeader('Hospital Information'),
                    _buildTextField(
                      controller: _hospitalController,
                      label: 'Hospital *',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      label: 'Unit *',
                      value: _selectedUnit,
                      items: DropdownValues.hospitalUnits,
                      onChanged: (value) => setState(() => _selectedUnit = value),
                      validator: (value) => value == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _wardController,
                      label: 'Ward *',
                      hint: 'e.g., Ward 3A',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 32),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _savePatient,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text(
                          'Save Patient',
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
    TextInputType? keyboardType,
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
      keyboardType: keyboardType,
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: () => _selectDate(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Date of Birth *',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          filled: true,
          fillColor: AppColors.surface,
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(
          _dateOfBirth == null
              ? 'Tap to select date'
              : '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year} (Age: ${_calculateAge(_dateOfBirth!)})',
          style: TextStyle(
            color: _dateOfBirth == null ? AppColors.textSecondary : AppColors.textPrimary,
          ),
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
            item,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }
}