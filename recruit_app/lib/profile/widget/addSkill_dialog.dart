// lib/Profile/widgets/add_skill_dialog.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/SignIn-Up/controller/authController.dart';
import 'package:recruit_app/SignIn-Up/model/user_model.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';

class AddSkillDialog extends StatefulWidget {
  final Function(Skill) onSave;

  const AddSkillDialog({super.key, required this.onSave});

  @override
  State<AddSkillDialog> createState() => _AddSkillDialogState();
}

class _AddSkillDialogState extends State<AddSkillDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contextController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _contextController.dispose();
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
                      'Add Skill',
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
                  'Add your professional skills',
                  style: AppFontStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),

                // Skill Name
                _buildTextField(
                  controller: _nameController,
                  label: 'Skill Name *',
                  hint: 'e.g., Flutter, React, Python',
                  icon: Icons.code_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter skill name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Context
                _buildTextField(
                  controller: _contextController,
                  label: 'Context',
                  hint: 'Where you used this skill',
                  icon: Icons.info_outline,
                  helperText: 'e.g., Software Developer at Google',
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
                        onPressed: _saveSkill,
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
    String? helperText,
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
            helperText: helperText,
            helperStyle: AppFontStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  void _saveSkill() {
    if (_formKey.currentState!.validate()) {
      final skill = Skill(
        name: _nameController.text.trim(),
        context: _contextController.text.trim().isNotEmpty
            ? _contextController.text.trim()
            : null,
      );

      // Call the AuthController method
      AuthController.addSkill(skill).then((response) {
        if (response.success) {
          widget.onSave(skill);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Skill added successfully!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response.error ?? 'Failed to add skill')),
          );
        }
      });
    }
  }
}
