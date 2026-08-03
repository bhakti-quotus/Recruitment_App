// lib/SignIn-Up/signup/screen/signup_profile_step.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';
import 'signup_progress.dart';

class SignupProfileStep extends StatefulWidget {
  final TextEditingController nicknameController;
  final TextEditingController pronounsController;
  final TextEditingController headlineController;
  final TextEditingController companyController;
  final TextEditingController companyTagController;
  final TextEditingController locationController;
  final TextEditingController cityController;
  final TextEditingController titleController;
  final TextEditingController industryController;
  final TextEditingController githubUrlController;
  final VoidCallback onSkip;
  final VoidCallback onComplete;

  const SignupProfileStep({
    super.key,
    required this.nicknameController,
    required this.pronounsController,
    required this.headlineController,
    required this.companyController,
    required this.companyTagController,
    required this.locationController,
    required this.cityController,
    required this.titleController,
    required this.industryController,
    required this.githubUrlController,
    required this.onSkip,
    required this.onComplete,
  });

  @override
  State<SignupProfileStep> createState() => _SignupProfileStepState();
}

class _SignupProfileStepState extends State<SignupProfileStep> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Back button
        IconButton(
          onPressed: () {
            // Go back to previous step
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
          padding: EdgeInsets.zero,
          alignment: Alignment.centerLeft,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(height: 8),

        // Progress Indicator
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SignupProgress(currentStep: 4, totalSteps: 5),
        ),
        const SizedBox(height: 24),

        Text(
          'Complete Your Profile',
          style: AppFontStyles.heading1.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Add more details to help recruiters find you',
          style: AppFontStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 32),

        // Basic Profile Fields
        _buildTextField(
          controller: widget.nicknameController,
          label: 'Nickname',
          hint: 'e.g., Bhakti',
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 16),

        _buildTextField(
          controller: widget.pronounsController,
          label: 'Pronouns',
          hint: 'e.g., She/Her',
          icon: Icons.person_pin_outlined,
        ),
        const SizedBox(height: 16),

        _buildTextField(
          controller: widget.headlineController,
          label: 'Headline / Job Title',
          hint: 'e.g., Software Developer',
          icon: Icons.work_outline,
        ),
        const SizedBox(height: 16),

        // Expandable section for more details
        InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  _isExpanded
                      ? 'Hide additional details'
                      : 'Add more details (optional)',
                  style: AppFontStyles.bodyMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        if (_isExpanded) ...[
          const SizedBox(height: 16),
          _buildTextField(
            controller: widget.companyController,
            label: 'Company',
            hint: 'e.g., Quotus',
            icon: Icons.business_outlined,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: widget.companyTagController,
            label: 'Company Tag',
            hint: 'e.g., QUOTUS',
            icon: Icons.business_center_outlined,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: widget.locationController,
            label: 'Location',
            hint: 'e.g., Bhubaneswar, Odisha, India',
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: widget.cityController,
            label: 'City',
            hint: 'e.g., Bhubaneswar',
            icon: Icons.location_city_outlined,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: widget.titleController,
            label: 'Professional Title',
            hint: 'e.g., Software Engineer',
            icon: Icons.work_history_outlined,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: widget.industryController,
            label: 'Industry',
            hint: 'e.g., Technology',
            icon: Icons.category_outlined,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: widget.githubUrlController,
            label: 'GitHub URL',
            hint: 'https://github.com/yourusername',
            icon: Icons.code_outlined,
          ),
        ],

        const SizedBox(height: 32),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: widget.onSkip,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary, // Text color
                  side: const BorderSide(
                    color: AppColors.primary, // Border color
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: Text(
                  'Skip for now',
                  style: AppFontStyles.button.copyWith(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: widget.onComplete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.button,
                  foregroundColor: AppColors.buttonText,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: Text(
                  'Complete Profile',
                  style: AppFontStyles.button.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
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
        TextField(
          controller: controller,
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
            filled: true,
            fillColor: AppColors.inputBackground,
          ),
        ),
      ],
    );
  }
}
