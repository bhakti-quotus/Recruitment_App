// lib/Profile/widgets/edit_profile_dialog.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/SignIn-Up/controller/authController.dart';
import 'package:recruit_app/SignIn-Up/model/user_model.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';
import 'package:recruit_app/profile/widget/editContact_dialog.dart';

class EditProfileDialog extends StatefulWidget {
  final User user;
  final Function(User) onUpdate;

  const EditProfileDialog({
    super.key,
    required this.user,
    required this.onUpdate,
  });

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _additionalNameController;
  late TextEditingController _pronounsController;
  late TextEditingController _headlineController;
  late TextEditingController _currentPositionController;
  late TextEditingController _industryController;
  late TextEditingController _schoolController;
  late TextEditingController _educationController;
  late TextEditingController _countryController;
  late TextEditingController _cityController;
  late TextEditingController _locationController;

  bool _showSchoolInIntro = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(
      text: widget.user.firstName ?? '',
    );
    _lastNameController = TextEditingController(
      text: widget.user.lastName ?? '',
    );
    _additionalNameController = TextEditingController(
      text: widget.user.nickname ?? '',
    );
    _pronounsController = TextEditingController(
      text: widget.user.pronouns ?? '',
    );
    _headlineController = TextEditingController(
      text: widget.user.headline ?? '',
    );
    _currentPositionController = TextEditingController(
      text: widget.user.title ?? '',
    );
    _industryController = TextEditingController(
      text: widget.user.industry ?? '',
    );
    _schoolController = TextEditingController(
      text: widget.user.education?.isNotEmpty == true
          ? widget.user.education!.first.school ?? ''
          : '',
    );
    _educationController = TextEditingController(
      text: widget.user.education?.isNotEmpty == true
          ? widget.user.education!.first.degree ?? ''
          : '',
    );
    _countryController = TextEditingController(
      text: widget.user.location ?? '',
    );
    _cityController = TextEditingController(text: widget.user.city ?? '');
    _locationController = TextEditingController(
      text: widget.user.location ?? '',
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _additionalNameController.dispose();
    _pronounsController.dispose();
    _headlineController.dispose();
    _currentPositionController.dispose();
    _industryController.dispose();
    _schoolController.dispose();
    _educationController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 700, maxHeight: 700),
        child: Column(
          children: [
            // Header
            _buildHeader(),
            // Body with scrolling
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Basic Info Section
                      _buildSectionTitle('Basic info'),
                      const SizedBox(height: 16),

                      // First Name
                      _buildTextField(
                        controller: _firstNameController,
                        label: 'First name *',
                        hint: 'Enter your first name',
                        maxLength: 50,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter first name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Last Name
                      _buildTextField(
                        controller: _lastNameController,
                        label: 'Last name *',
                        hint: 'Enter your last name',
                        maxLength: 50,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter last name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Additional Name
                      _buildTextField(
                        controller: _additionalNameController,
                        label: 'Additional name',
                        hint: 'e.g., Nickname, Middle name',
                        maxLength: 50,
                      ),
                      const SizedBox(height: 16),

                      // Name Pronunciation (Disabled)
                      _buildDisabledField(
                        label: 'Name pronunciation',
                        value: 'This can only be added using our mobile app',
                        icon: Icons.record_voice_over_outlined,
                      ),
                      const SizedBox(height: 16),

                      // Pronouns
                      _buildTextField(
                        controller: _pronounsController,
                        label: 'Pronouns',
                        hint: 'e.g., She/Her, He/Him, They/Them',
                        icon: Icons.person_pin_outlined,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Let others know how to refer to you.',
                        style: AppFontStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: () {},
                        child: Text(
                          'Learn more about gender pronouns.',
                          style: AppFontStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Headline
                      _buildTextField(
                        controller: _headlineController,
                        label: 'Headline *',
                        hint: 'e.g., Student at University, Software Developer',
                        maxLength: 200,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter headline';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Current Position
                      _buildSectionTitle('Current position'),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _currentPositionController,
                        label: 'Add new position',
                        hint: 'e.g., Software Developer at Google',
                        icon: Icons.work_outline,
                      ),
                      const SizedBox(height: 24),

                      // Industry
                      _buildSectionTitle('Industry'),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _industryController,
                        label: 'Industry *',
                        hint: 'e.g., Technology, Healthcare',
                        icon: Icons.category_outlined,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter industry';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () {},
                        child: Text(
                          'Learn more about industry options.',
                          style: AppFontStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Education
                      _buildSectionTitle('Education'),
                      const SizedBox(height: 12),

                      // School
                      _buildTextField(
                        controller: _schoolController,
                        label: 'School *',
                        hint: 'e.g., Stanford University',
                        icon: Icons.school_outlined,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter school name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Education Degree (hidden field - just for display)
                      _buildTextField(
                        controller: _educationController,
                        label: 'Degree (optional)',
                        hint: 'e.g., Bachelor of Science',
                        icon: Icons.emoji_events_outlined,
                      ),
                      const SizedBox(height: 12),

                      // Show school in intro
                      Row(
                        children: [
                          Checkbox(
                            value: _showSchoolInIntro,
                            onChanged: (value) {
                              setState(() {
                                _showSchoolInIntro = value ?? true;
                              });
                            },
                            activeColor: AppColors.primary,
                          ),
                          Expanded(
                            child: Text(
                              'Show school in my intro',
                              style: AppFontStyles.bodyMedium.copyWith(
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Location
                      _buildSectionTitle('Location'),
                      const SizedBox(height: 12),

                      // Country/Region
                      _buildTextField(
                        controller: _countryController,
                        label: 'Country/Region *',
                        hint: 'e.g., India, USA',
                        icon: Icons.public_outlined,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter country/region';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // City
                      _buildTextField(
                        controller: _cityController,
                        label: 'City',
                        hint: 'e.g., Bhubaneswar',
                        icon: Icons.location_city_outlined,
                      ),
                      const SizedBox(height: 24),

                      // Contact Info
                      _buildSectionTitle('Contact info'),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          _showEditContactInfoDialog();
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit contact info'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add or edit your profile URL, email, and more',
                        style: AppFontStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            // Footer Buttons
            _buildFooterButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit intro',
                  style: AppFontStyles.heading2.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '* Indicates required',
                  style: AppFontStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppFontStyles.heading2.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    IconData? icon,
    int? maxLength,
    String? Function(String?)? validator,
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
          maxLength: maxLength,
          style: AppFontStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppFontStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
            prefixIcon: icon != null
                ? Icon(icon, color: AppColors.textSecondary, size: 20)
                : null,
            counterText: maxLength != null
                ? '${controller.text.length}/$maxLength'
                : null,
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

  Widget _buildDisabledField({
    required String label,
    required String value,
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border, width: 1.4),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textSecondary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  style: AppFontStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooterButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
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
              onPressed: _isLoading ? null : _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.button,
                foregroundColor: AppColors.buttonText,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save'),
            ),
          ),
        ],
      ),
    );
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final response = await AuthController.updateCompleteProfile(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        nickname: _additionalNameController.text.trim().isNotEmpty
            ? _additionalNameController.text.trim()
            : null,
        pronouns: _pronounsController.text.trim().isNotEmpty
            ? _pronounsController.text.trim()
            : null,
        headline: _headlineController.text.trim(),
        title: _currentPositionController.text.trim().isNotEmpty
            ? _currentPositionController.text.trim()
            : null,
        industry: _industryController.text.trim(),
        location: _countryController.text.trim(),
        city: _cityController.text.trim().isNotEmpty
            ? _cityController.text.trim()
            : null,
      );

      setState(() => _isLoading = false);

      if (response.success && response.data != null) {
        widget.onUpdate(response.data!.user);
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.error ?? 'Failed to update profile'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _showEditContactInfoDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          EditContactInfoDialog(user: widget.user, onUpdate: widget.onUpdate),
    );
  }
}
