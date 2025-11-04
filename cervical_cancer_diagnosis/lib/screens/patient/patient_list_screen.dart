import 'package:flutter/material.dart';
import 'package:cervical_cancer_diagnosis/services/patient_service.dart';
import 'package:cervical_cancer_diagnosis/models/patient.dart';
import 'package:cervical_cancer_diagnosis/constants/colors.dart';
import 'add_patient_screen.dart';
import 'patient_detail_screen.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({Key? key}) : super(key: key);

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  final PatientService _patientService = PatientService();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patients'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(),
          ),
        ],
      ),
      body: StreamBuilder<List<Patient>>(
        stream: _patientService.getPatientsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading patients...'),
                ],
              ),
            );
          }

          final patients = snapshot.data ?? [];
          
          // Filter patients based on search query
          final filteredPatients = _searchQuery.isEmpty
              ? patients
              : patients.where((patient) {
                  final fullName = '${patient.firstName} ${patient.surname}'.toLowerCase();
                  return fullName.contains(_searchQuery.toLowerCase());
                }).toList();

          if (filteredPatients.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 64, color: AppColors.textSecondary),
                  const SizedBox(height: 16),
                  Text(
                    _searchQuery.isEmpty ? 'No patients found' : 'No matching patients',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _searchQuery.isEmpty 
                        ? 'Add your first patient to get started'
                        : 'Try a different search term',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Stats card
              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.surfaceVariant,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('Total', filteredPatients.length.toString()),
                    _buildStatItem('Female', 
                      filteredPatients.where((p) => p.sex.toLowerCase() == 'female').length.toString()),
                    _buildStatItem('Male', 
                      filteredPatients.where((p) => p.sex.toLowerCase() == 'male').length.toString()),
                  ],
                ),
              ),
              // Patient list
              Expanded(
                child: ListView.builder(
                  itemCount: filteredPatients.length,
                  itemBuilder: (context, index) {
                    final patient = filteredPatients[index];
                    return _buildPatientCard(patient);
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddPatient(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Add Patient', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildPatientCard(Patient patient) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: patient.sex.toLowerCase() == 'female' 
              ? AppColors.primary.withOpacity(0.2)
              : AppColors.secondary.withOpacity(0.2),
          child: Icon(
            patient.sex.toLowerCase() == 'female' ? Icons.female : Icons.male,
            color: patient.sex.toLowerCase() == 'female' 
                ? AppColors.primary 
                : AppColors.secondary,
          ),
        ),
        title: Text(
          patient.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Age: ${patient.age} years'),
            Text('Location: ${patient.village}, ${patient.district}'),
            Text('Contact: ${patient.contactNumber}'),
          ],
        ),
        trailing: Icon(Icons.chevron_right, color: AppColors.primary),
        onTap: () => _navigateToPatientDetail(patient),
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Patients'),
        content: TextField(
          decoration: const InputDecoration(
            hintText: 'Enter patient name...',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (value) {
            setState(() => _searchQuery = value);
            Navigator.pop(context);
          },
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _searchQuery = '');
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _navigateToAddPatient() async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const AddPatientScreen()),
  );
  
  // Refresh the list if a patient was added
  if (result == true) {
    setState(() {});
  }
}

 void _navigateToPatientDetail(Patient patient) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => PatientDetailScreen(patient: patient),
    ),
  );
}}