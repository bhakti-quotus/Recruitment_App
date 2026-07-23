// lib/Widgets/app_bar_widget.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';

class AppBarWidget extends StatelessWidget {
  final VoidCallback? onHomeTap;
  final VoidCallback? onJobsTap;
  final VoidCallback? onCompaniesTap;
  final VoidCallback? onAboutTap;

  const AppBarWidget({
    super.key,
    this.onHomeTap,
    this.onJobsTap,
    this.onCompaniesTap,
    this.onAboutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 25), // Match the left padding
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          _buildLogo(),

          // Tabs with some right spacing
          _buildTabs(),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'lk',
            style: AppFontStyles.title.copyWith(
              color: AppColors.textLight,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'RecruitApp',
          style: AppFontStyles.title.copyWith(color: AppColors.primary),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Row(
      children: [
        _buildTab(label: 'Home', onTap: onHomeTap),
        const SizedBox(width: 20), // Increased spacing between tabs
        _buildTab(label: 'Jobs', onTap: onJobsTap),
        const SizedBox(width: 20),
        _buildTab(label: 'Companies', onTap: onCompaniesTap),
        const SizedBox(width: 20),
        _buildTab(label: 'About', onTap: onAboutTap),
      ],
    );
  }

  Widget _buildTab({required String label, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: AppFontStyles.bodyMedium.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
