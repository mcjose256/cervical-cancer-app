import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../services/patient_service.dart';
import '../constants/colors.dart';
import '../constants/dropdown_values.dart';

class EditPatientScreen extends StatefulWidget {
  final Patient patient;

  const EditPatientScreen({Key? key, required this.patient}) : super(key: key);

  @override
  State<EditPatientScreen> createState() => _EditPatientScreenState();
}

class _EditPatientScreenState extends State<EditPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final PatientService _patientService = PatientService();
  bool _isLoading = false;

  // Text Controllers
  late TextEditingController _ipNumberController;
  late TextEditingController _opNumberController;
  late TextEditingController _firstNameController;
  late TextEditingController _surnameController;
  late TextEditingController _contactNumberController;
  late TextEditingController _nextOfKinNameController;
  late TextEditingController _nextOfKinContactController;
  late TextEditingController _nextOfKinRelationshipController;
  late TextEditingController _hospitalController;
  late TextEditingController _wardController;
  late TextEditingController _villageController;
  late TextEditingController _subCountyController;
  late TextEditingController _countyController;

  // Date and dropdown fields
  late DateTime _dateOfBirth;
  late String _selectedSex;
  String? _selectedRace;
  String? _selectedTribe;
  String? _selectedUnit;
  late String _selectedDistrict;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _ipNumberController = TextEditingController(text: widget.patient.ipNumber);
    _opNumberController = TextEditingController(text: widget.patient.opNumber);
    _firstNameController = TextEditingController(text: widget.patient.firstName);
    _surnameController = TextEditingController(text: widget.patient.surname);
    _contactNumberController = TextEditingController(text: widget.patient.contactNumber);
    _nextOfKinNameController = TextEditingController(text: widget.patient.nextOfKinName);
    _nextOfKinContactController = TextEditingController(text: widget.patient.nextOfKinContactNumber);
    _nextOfKinRelationshipController = TextEditingController(text: widget.patient.nextOfKinRelationship);
    _hospitalController = TextEditingController(text: widget.patient.hospital);
    _wardController = TextEditingController(text: widget.patient.ward);
    _villageController = TextEditingController(text: widget.patient.village);
    _subCountyController = TextEditingController(text: widget.patient.subCounty);
    _countyController = TextEditingController(text: widget.patient.county);

    _dateOfBirth = widget.patient.dateOfBirth;
    _selectedSex = widget.patient.sex;
    _selectedRace = widget.patient.race.isEmpty ? null : widget.patient.race;
    _selectedTribe = widget.patient.tribe.isEmpty ? null : widget.patient.tribe;
    _selectedUnit = widget.patient.unit.isEmpty ? null : widget.patient.unit;
    _selectedDistrict = widget.patient.district;
  }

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

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month || 
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _dateOfBirth) {
      setState(() {
        _dateOfBirth = picked;
      });
    }
  }

  Future<void> _updatePatient() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields correctly'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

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
      final updatedPatient = widget.patient.copyWith(
        firstName: _firstNameController.text.trim(),
        surname: _surnameController.text.trim(),
        age: _calculateAge(_dateOfBirth),
        dateOfBirth: _dateOfBirth,
        sex: _selectedSex,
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
        ipNumber: _ipNumberController.text.trim().isEmpty ? null : _ipNumberController.text.trim(),
        opNumber: _opNumberController.text.trim().isEmpty ? null : _opNumberController.text.trim(),
        subCounty: _subCountyController.text.trim(),
        county: _countyController.text.trim(),
        district: _selectedDistrict,
        updatedAt: DateTime.now(),
      );

      // Update in Firestore
      //await _patientService._collection.doc(widget.patient.id).update(updatedPatient.toMap());
      await _patientService.collection.doc(widget.patient.id).update(updatedPatient.toMap());
      if (mounted) {
        Navigator.pop(context, updatedPatient);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Patient ${updatedPatient.fullName} updated successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating patient: $e'),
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
        title: const Text('Edit Patient'),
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
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            controller: _opNumberController,
                            label: 'OP Number',
                          ),
                        ),
                      ],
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
                      onChanged: (value) => setState(() => _selectedSex = value!),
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
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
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
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _nextOfKinContactController,
                      label: 'Next of Kin Contact *',
                      keyboardType: TextInputType.phone,
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 24),
                    
                    _buildSectionHeader('Location Information'),
                    _buildDropdown(
                      label: 'District *',
                      value: _selectedDistrict,
                      items: DropdownValues.ugandanDistricts,
                      onChanged: (value) => setState(() => _selectedDistrict = value!),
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
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _wardController,
                      label: 'Ward *',
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 32),
                    
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _updatePatient,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Update Patient'),
                          ),
                        ),
                      ],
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
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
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
          '${_dateOfBirth.day}/${_dateOfBirth.month}/${_dateOfBirth.year} (Age: ${_calculateAge(_dateOfBirth)})',
        ),
      ),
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
      isExpanded: true,
      menuMaxHeight: 300,
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item, overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}