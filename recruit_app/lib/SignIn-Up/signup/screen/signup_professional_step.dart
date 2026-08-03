// lib/SignIn-Up/signup/screen/signup_professional_step.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';
import 'signup_progress.dart';

class SignupProfessionalStep extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController companyController;
  final TextEditingController industryController;
  final VoidCallback onComplete;
  final VoidCallback onBack;

  const SignupProfessionalStep({
    super.key,
    required this.titleController,
    required this.companyController,
    required this.industryController,
    required this.onComplete,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Back button
        IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
          padding: EdgeInsets.zero,
          alignment: Alignment.centerLeft,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(height: 8),

        // Progress Indicator
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SignupProgress(currentStep: 3, totalSteps: 5),
        ),
        const SizedBox(height: 24),

        Text(
          'Professional Details',
          style: AppFontStyles.heading1.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tell us about your professional background',
          style: AppFontStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 32),

        // Job Title Field
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Job Title',
              style: AppFontStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: titleController,
              style: AppFontStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: 'e.g., Software Engineer',
                hintStyle: AppFontStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                prefixIcon: Icon(
                  Icons.work_outline,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.border,
                    width: 1.4,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.border,
                    width: 1.4,
                  ),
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
        ),
        const SizedBox(height: 20),

        // Company Field
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Company',
              style: AppFontStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: companyController,
              style: AppFontStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Enter your company name',
                hintStyle: AppFontStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                prefixIcon: Icon(
                  Icons.business_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.border,
                    width: 1.4,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.border,
                    width: 1.4,
                  ),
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
        ),
        const SizedBox(height: 20),

        // Industry Field
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Industry',
              style: AppFontStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: industryController,
              style: AppFontStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: 'e.g., Technology, Healthcare',
                hintStyle: AppFontStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                prefixIcon: Icon(
                  Icons.category_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.border,
                    width: 1.4,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.border,
                    width: 1.4,
                  ),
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
        ),
        const SizedBox(height: 32),

        // Complete Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: onComplete,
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
              'Continue',
              style: AppFontStyles.button.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
