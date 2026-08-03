// lib/Profile/widgets/add_experience_dialog.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/SignIn-Up/controller/authController.dart';
import 'package:recruit_app/SignIn-Up/model/user_model.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';

class AddExperienceDialog extends StatefulWidget {
  final Function(Experience) onSave;

  const AddExperienceDialog({super.key, required this.onSave});

  @override
  State<AddExperienceDialog> createState() => _AddExperienceDialogState();
}

class _AddExperienceDialogState extends State<AddExperienceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _companyTagController = TextEditingController();
  final _employmentTypeController = TextEditingController();
  final _dateRangeController = TextEditingController();
  final _locationController = TextEditingController();
  final _summaryController = TextEditingController();
  final _skillsNoteController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _companyTagController.dispose();
    _employmentTypeController.dispose();
    _dateRangeController.dispose();
    _locationController.dispose();
    _summaryController.dispose();
    _skillsNoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add Experience',
                      style: AppFontStyles.heading2.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Add your work experience details',
                  style: AppFontStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),

                // Job Title
                _buildTextField(
                  controller: _titleController,
                  label: 'Job Title *',
                  hint: 'e.g., Software Developer',
                  icon: Icons.work_outline,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter job title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Company
                _buildTextField(
                  controller: _companyController,
                  label: 'Company *',
                  hint: 'e.g., Google',
                  icon: Icons.business_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter company name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Company Tag
                _buildTextField(
                  controller: _companyTagController,
                  label: 'Company Tag',
                  hint: 'e.g., GOOG',
                  icon: Icons.business_center_outlined,
                ),
                const SizedBox(height: 16),

                // Employment Type
                _buildTextField(
                  controller: _employmentTypeController,
                  label: 'Employment Type',
                  hint: 'e.g., Full-time, Part-time, Contract',
                  icon: Icons.assignment_outlined,
                ),
                const SizedBox(height: 16),

                // Date Range
                _buildTextField(
                  controller: _dateRangeController,
                  label: 'Date Range',
                  hint: 'e.g., Jan 2022 - Present',
                  icon: Icons.calendar_today_outlined,
                ),
                const SizedBox(height: 16),

                // Location
                _buildTextField(
                  controller: _locationController,
                  label: 'Location',
                  hint: 'e.g., San Francisco, CA',
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 16),

                // Summary
                _buildTextField(
                  controller: _summaryController,
                  label: 'Summary',
                  hint: 'Brief description of your role',
                  icon: Icons.description_outlined,
                  maxLines: 3,
                ),
                const SizedBox(height: 16),

                // Skills Note
                _buildTextField(
                  controller: _skillsNoteController,
                  label: 'Skills Note',
                  hint: 'e.g., Flutter, Dart, Firebase',
                  icon: Icons.sell_outlined,
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveExperience,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.button,
                          foregroundColor: AppColors.buttonText,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFontStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          style: AppFontStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppFontStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
            prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border, width: 1.4),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border, width: 1.4),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.4),
            ),
            filled: true,
            fillColor: AppColors.inputBackground,
          ),
        ),
      ],
    );
  }

  void _saveExperience() {
    if (_formKey.currentState!.validate()) {
      final experience = Experience(
        title: _titleController.text.trim(),
        company: _companyController.text.trim(),
        companyTag: _companyTagController.text.trim().isNotEmpty
            ? _companyTagController.text.trim()
            : null,
        employmentType: _employmentTypeController.text.trim().isNotEmpty
            ? _employmentTypeController.text.trim()
            : null,
        dateRange: _dateRangeController.text.trim().isNotEmpty
            ? _dateRangeController.text.trim()
            : null,
        location: _locationController.text.trim().isNotEmpty
            ? _locationController.text.trim()
            : null,
        summary: _summaryController.text.trim().isNotEmpty
            ? _summaryController.text.trim()
            : null,
        skillsNote: _skillsNoteController.text.trim().isNotEmpty
            ? _skillsNoteController.text.trim()
            : null,
      );

      // Call the AuthController method
      AuthController.addExperience(experience).then((response) {
        if (response.success) {
          widget.onSave(experience);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Experience added successfully!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.error ?? 'Failed to add experience'),
            ),
          );
        }
      });
    }
  }
}
