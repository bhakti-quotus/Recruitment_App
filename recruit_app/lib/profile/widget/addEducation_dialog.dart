// lib/Profile/widgets/add_education_dialog.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/SignIn-Up/controller/authController.dart';
import 'package:recruit_app/SignIn-Up/model/user_model.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';

class AddEducationDialog extends StatefulWidget {
  final Function(Education) onSave;

  const AddEducationDialog({super.key, required this.onSave});

  @override
  State<AddEducationDialog> createState() => _AddEducationDialogState();
}

class _AddEducationDialogState extends State<AddEducationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _schoolController = TextEditingController();
  final _degreeController = TextEditingController();
  final _dateRangeController = TextEditingController();
  final _skillsNoteController = TextEditingController();

  @override
  void dispose() {
    _schoolController.dispose();
    _degreeController.dispose();
    _dateRangeController.dispose();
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
                      'Add Education',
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
                  'Add your educational background',
                  style: AppFontStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),

                // School
                _buildTextField(
                  controller: _schoolController,
                  label: 'School / University *',
                  hint: 'e.g., Stanford University',
                  icon: Icons.school_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter school name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Degree
                _buildTextField(
                  controller: _degreeController,
                  label: 'Degree *',
                  hint: 'e.g., B.S. Computer Science',
                  icon: Icons.emoji_events_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter degree';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Date Range
                _buildTextField(
                  controller: _dateRangeController,
                  label: 'Date Range',
                  hint: 'e.g., Sep 2013 – Jun 2017',
                  icon: Icons.calendar_today_outlined,
                ),
                const SizedBox(height: 16),

                // Skills Note
                _buildTextField(
                  controller: _skillsNoteController,
                  label: 'Skills Note',
                  hint: 'e.g., Programming, Algorithms',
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
                        onPressed: _saveEducation,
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

  void _saveEducation() {
    if (_formKey.currentState!.validate()) {
      final education = Education(
        school: _schoolController.text.trim(),
        degree: _degreeController.text.trim(),
        dateRange: _dateRangeController.text.trim().isNotEmpty
            ? _dateRangeController.text.trim()
            : null,
        skillsNote: _skillsNoteController.text.trim().isNotEmpty
            ? _skillsNoteController.text.trim()
            : null,
      );

      // Call the AuthController method
      AuthController.addEducation(education).then((response) {
        if (response.success) {
          widget.onSave(education);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Education added successfully!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.error ?? 'Failed to add education'),
            ),
          );
        }
      });
    }
  }
}
