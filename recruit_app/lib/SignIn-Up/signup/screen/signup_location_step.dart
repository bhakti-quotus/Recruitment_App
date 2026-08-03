// lib/SignIn-Up/signup/screen/signup_location_step.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';
import 'signup_progress.dart';

class SignupLocationStep extends StatelessWidget {
  final TextEditingController locationController;
  final TextEditingController cityController;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  const SignupLocationStep({
    super.key,
    required this.locationController,
    required this.cityController,
    required this.onContinue,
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
          child: SignupProgress(currentStep: 2, totalSteps: 5),
        ),
        const SizedBox(height: 24),

        Text(
          'Where are you based?',
          style: AppFontStyles.heading1.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter your location details',
          style: AppFontStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 32),

        // Country/Region Field
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Country/Region',
              style: AppFontStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: locationController,
              style: AppFontStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Enter your country or region',
                hintStyle: AppFontStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                prefixIcon: Icon(
                  Icons.public_outlined,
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

        // City Field
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'City',
              style: AppFontStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: cityController,
              style: AppFontStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Enter your city',
                hintStyle: AppFontStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                prefixIcon: Icon(
                  Icons.location_city_outlined,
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

        // Continue Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: onContinue,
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
