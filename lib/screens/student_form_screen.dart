import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/student.dart';
import '../services/auth_service.dart';
import '../services/student_service.dart';

class StudentFormScreen extends StatefulWidget {
  const StudentFormScreen({
    super.key,
    required this.authService,
    required this.studentService,
    required this.user,
    this.existingStudent,
  });

  final AuthService authService;
  final StudentService studentService;
  final User user;
  final Student? existingStudent;

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _fullNameController;
  late final TextEditingController _rollNumberController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _courseController;
  late final TextEditingController _departmentController;
  late final TextEditingController _dobController;
  late final TextEditingController _addressController;

  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditing => widget.existingStudent != null;

  @override
  void initState() {
    super.initState();
    final student = widget.existingStudent;
    final user = widget.user;

    _fullNameController = TextEditingController(
      text: student?.fullName ?? user.displayName ?? '',
    );
    _rollNumberController = TextEditingController(text: student?.rollNumber ?? '');
    _emailController = TextEditingController(
      text: student?.email ?? user.email ?? '',
    );
    _phoneController = TextEditingController(
      text: student?.phone ?? user.phoneNumber ?? '',
    );
    _courseController = TextEditingController(text: student?.course ?? '');
    _departmentController = TextEditingController(text: student?.department ?? '');
    _dobController = TextEditingController(text: student?.dateOfBirth ?? '');
    _addressController = TextEditingController(text: student?.address ?? '');
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _rollNumberController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _courseController.dispose();
    _departmentController.dispose();
    _dobController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final student = Student(
      uid: widget.user.uid,
      fullName: _fullNameController.text.trim(),
      rollNumber: _rollNumberController.text.trim(),
      course: _courseController.text.trim(),
      department: _departmentController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      dateOfBirth: _dobController.text.trim().isEmpty
          ? null
          : _dobController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      createdAt: widget.existingStudent?.createdAt,
      updatedAt: widget.existingStudent?.updatedAt,
    );

    try {
      await widget.studentService.saveStudent(student);
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit student details' : 'Student details'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              _isEditing
                  ? 'Update your profile information.'
                  : 'Complete your student profile to continue.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            _field(
              controller: _fullNameController,
              label: 'Full name',
              icon: Icons.person_outline,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Full name is required' : null,
            ),
            _field(
              controller: _rollNumberController,
              label: 'Roll number',
              icon: Icons.badge_outlined,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Roll number is required' : null,
            ),
            _field(
              controller: _courseController,
              label: 'Course',
              icon: Icons.menu_book_outlined,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Course is required' : null,
            ),
            _field(
              controller: _departmentController,
              label: 'Department',
              icon: Icons.apartment_outlined,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Department is required'
                  : null,
            ),
            _field(
              controller: _emailController,
              label: 'Email (optional)',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            _field(
              controller: _phoneController,
              label: 'Phone (optional)',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            _field(
              controller: _dobController,
              label: 'Date of birth (optional)',
              icon: Icons.cake_outlined,
              hint: 'YYYY-MM-DD',
            ),
            _field(
              controller: _addressController,
              label: 'Address (optional)',
              icon: Icons.home_outlined,
              maxLines: 2,
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: _isSaving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEditing ? 'Save changes' : 'Save & continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
      ),
    );
  }
}
