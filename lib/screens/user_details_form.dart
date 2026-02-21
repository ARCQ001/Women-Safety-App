import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'emergency_home_screen.dart';
import '../services/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserDetailsForm extends StatefulWidget {
  const UserDetailsForm({super.key});

  @override
  State<UserDetailsForm> createState() => _UserDetailsFormState();
}

class _UserDetailsFormState extends State<UserDetailsForm> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  int _currentPage = 0;

  // Controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _dobController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _aadharController = TextEditingController();
  final _mobileController = TextEditingController();
  final _parentMobileController = TextEditingController();
  final _addressController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _emergencyContact1Controller = TextEditingController();
  final _emergencyContact2Controller = TextEditingController();
  final _medicalInfoController = TextEditingController();
  final _bloodGroupController = TextEditingController();

  String _selectedGender = '';
  String _selectedBloodGroup = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE53E3E), Color(0xFFFF6B6B)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    ),
                    const Spacer(),
                    Text(
                      'Emergency Details',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Progress Indicator
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: LinearProgressIndicator(
                  value: (_currentPage + 1) / 3,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),

              // Form Container
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (page) => setState(() => _currentPage = page),
                      children: [
                        _buildPersonalInfoPage(),
                        _buildContactInfoPage(),
                        _buildEmergencyInfoPage(),
                      ],
                    ),
                  ),
                ),
              ),

              // Navigation Buttons
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    if (_currentPage > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _previousPage,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFE53E3E)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            'Previous',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFFE53E3E),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    if (_currentPage > 0) const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _currentPage == 2 ? _submitForm : _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE53E3E),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          _currentPage == 2 ? 'Complete Setup' : 'Next',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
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
      ),
    );
  }

  Widget _buildPersonalInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'Personal Information',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please provide your basic details',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: const Color(0xFF718096),
            ),
          ),
          const SizedBox(height: 30),

          _buildTextField(
            controller: _nameController,
            label: 'Full Name',
            icon: Icons.person_outline,
            validator: (value) => value?.isEmpty ?? true ? 'Please enter your name' : null,
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _ageController,
                  label: 'Age',
                  icon: Icons.cake_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) => value?.isEmpty ?? true ? 'Enter age' : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildGenderDropdown(),
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildDateField(
            controller: _dobController,
            label: 'Date of Birth',
            icon: Icons.calendar_today_outlined,
            validator: (value) => value?.isEmpty ?? true ? 'Select date of birth' : null,
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _heightController,
                  label: 'Height (cm)',
                  icon: Icons.height,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) => value?.isEmpty ?? true ? 'Enter height' : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  controller: _weightController,
                  label: 'Weight (kg)',
                  icon: Icons.monitor_weight_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) => value?.isEmpty ?? true ? 'Enter weight' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildTextField(
            controller: _aadharController,
            label: 'Aadhar Number',
            icon: Icons.credit_card,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(12),
            ],
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Enter Aadhar number';
              if (value!.length != 12) return 'Aadhar must be 12 digits';
              return null;
            },
          ),
          const SizedBox(height: 20),

          _buildBloodGroupDropdown(),
        ],
      ),
    );
  }

  Widget _buildContactInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'Contact Information',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your contact details and address',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: const Color(0xFF718096),
            ),
          ),
          const SizedBox(height: 30),

          _buildTextField(
            controller: _mobileController,
            label: 'Mobile Number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Enter mobile number';
              if (value!.length != 10) return 'Mobile must be 10 digits';
              return null;
            },
          ),
          const SizedBox(height: 20),

          _buildTextField(
            controller: _parentMobileController,
            label: 'Parent/Guardian Mobile',
            icon: Icons.family_restroom,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Enter parent mobile';
              if (value!.length != 10) return 'Mobile must be 10 digits';
              return null;
            },
          ),
          const SizedBox(height: 20),

          _buildTextField(
            controller: _addressController,
            label: 'Complete Address',
            icon: Icons.location_on_outlined,
            maxLines: 3,
            validator: (value) => value?.isEmpty ?? true ? 'Enter your address' : null,
          ),
          const SizedBox(height: 20),

          _buildTextField(
            controller: _pincodeController,
            label: 'Pincode',
            icon: Icons.pin_drop_outlined,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Enter pincode';
              if (value!.length != 6) return 'Pincode must be 6 digits';
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'Emergency Contacts',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'People to contact in case of emergency',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: const Color(0xFF718096),
            ),
          ),
          const SizedBox(height: 30),

          _buildTextField(
            controller: _emergencyContact1Controller,
            label: 'Emergency Contact 1',
            icon: Icons.emergency,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Enter emergency contact';
              if (value!.length != 10) return 'Mobile must be 10 digits';
              return null;
            },
          ),
          const SizedBox(height: 20),

          _buildTextField(
            controller: _emergencyContact2Controller,
            label: 'Emergency Contact 2',
            icon: Icons.emergency_outlined,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Enter emergency contact 2';
              if (value!.length != 10) return 'Mobile must be 10 digits';
              return null;
            },
          ),
          const SizedBox(height: 20),

          _buildTextField(
            controller: _medicalInfoController,
            label: 'Medical Information',
            icon: Icons.medical_information_outlined,
            maxLines: 3,
            hintText: 'Any allergies, medications, or medical conditions...',
            validator: (value) => value?.isEmpty ?? true ? 'Enter medical information' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    int maxLines = 1,
    String? hintText,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      maxLines: maxLines,
      style: GoogleFonts.poppins(
        fontSize: 16,
        color: const Color(0xFF2D3748),
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        labelStyle: GoogleFonts.poppins(color: const Color(0xFF718096)),
        hintStyle: GoogleFonts.poppins(color: const Color(0xFF718096)),
        prefixIcon: Icon(icon, color: const Color(0xFF718096)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53E3E), width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFFF7FAFC),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedGender.isEmpty ? null : _selectedGender,
      decoration: InputDecoration(
        labelText: 'Gender',
        labelStyle: GoogleFonts.poppins(color: const Color(0xFF718096)),
        prefixIcon: const Icon(Icons.person, color: Color(0xFF718096)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53E3E), width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFFF7FAFC),
      ),
      items: ['Male', 'Female', 'Other'].map((gender) {
        return DropdownMenuItem(
          value: gender,
          child: Text(gender, style: GoogleFonts.poppins()),
        );
      }).toList(),
      onChanged: (value) => setState(() => _selectedGender = value ?? ''),
      validator: (value) => value == null ? 'Select gender' : null,
    );
  }

  Widget _buildBloodGroupDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedBloodGroup.isEmpty ? null : _selectedBloodGroup,
      decoration: InputDecoration(
        labelText: 'Blood Group',
        labelStyle: GoogleFonts.poppins(color: const Color(0xFF718096)),
        prefixIcon: const Icon(Icons.bloodtype, color: Color(0xFF718096)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53E3E), width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFFF7FAFC),
      ),
      items: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'].map((blood) {
        return DropdownMenuItem(
          value: blood,
          child: Text(blood, style: GoogleFonts.poppins()),
        );
      }).toList(),
      onChanged: (value) => setState(() => _selectedBloodGroup = value ?? ''),
      validator: (value) => value == null ? 'Select blood group' : null,
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      validator: validator,
      style: GoogleFonts.poppins(
        fontSize: 16,
        color: const Color(0xFF2D3748),
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: const Color(0xFF718096)),
        prefixIcon: Icon(icon, color: const Color(0xFF718096)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53E3E), width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFFF7FAFC),
      ),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now().subtract(const Duration(days: 6570)), // 18 years ago
          firstDate: DateTime(1950),
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: Color(0xFFE53E3E),
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          controller.text = '${picked.day}/${picked.month}/${picked.year}';
        }
      },
    );
  }

  void _nextPage() {
    if (_validateCurrentPage()) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  bool _validateCurrentPage() {
    if (_currentPage == 0) {
      return _nameController.text.isNotEmpty &&
          _ageController.text.isNotEmpty &&
          _dobController.text.isNotEmpty &&
          _heightController.text.isNotEmpty &&
          _weightController.text.isNotEmpty &&
          _aadharController.text.length == 12 &&
          _selectedGender.isNotEmpty &&
          _selectedBloodGroup.isNotEmpty;
    } else if (_currentPage == 1) {
      return _mobileController.text.length == 10 &&
          _parentMobileController.text.length == 10 &&
          _addressController.text.isNotEmpty &&
          _pincodeController.text.length == 6;
    } else if (_currentPage == 2) {
      return _emergencyContact1Controller.text.length == 10 &&
          _emergencyContact2Controller.text.length == 10 &&
          _medicalInfoController.text.isNotEmpty;
    }
    return true;
  }

  void _submitForm() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Color(0xFFE53E3E)),
        ),
      );

      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          final success = await FirebaseService.saveCompleteUserProfile(
            uid: user.uid,
            name: _nameController.text.trim(),
            age: _ageController.text.trim(),
            gender: _selectedGender,
            dob: _dobController.text.trim(),
            height: _heightController.text.trim(),
            weight: _weightController.text.trim(),
            aadhar: _aadharController.text.trim(),
            bloodGroup: _selectedBloodGroup,
            mobile: _mobileController.text.trim(),
            parentMobile: _parentMobileController.text.trim(),
            address: _addressController.text.trim(),
            pincode: _pincodeController.text.trim(),
            emergencyContact1: _emergencyContact1Controller.text.trim(),
            emergencyContact2: _emergencyContact2Controller.text.trim(),
            medicalInfo: _medicalInfoController.text.trim(),
          );

          // Hide loading dialog
          if (mounted) Navigator.pop(context);

          if (success) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Profile setup completed successfully!',
                    style: GoogleFonts.poppins(),
                  ),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => EmergencyHomeScreen(toggleTheme: () {})),
              );
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Failed to save profile. Please try again.',
                    style: GoogleFonts.poppins(),
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        } else {
          // Hide loading dialog
          if (mounted) Navigator.pop(context);
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'User not found. Please login again.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        // Hide loading dialog
        if (mounted) Navigator.pop(context);
        
        print('Error saving profile: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to save profile. Please try again.',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _dobController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _aadharController.dispose();
    _mobileController.dispose();
    _parentMobileController.dispose();
    _addressController.dispose();
    _pincodeController.dispose();
    _emergencyContact1Controller.dispose();
    _emergencyContact2Controller.dispose();
    _medicalInfoController.dispose();
    _bloodGroupController.dispose();
    super.dispose();
  }
}