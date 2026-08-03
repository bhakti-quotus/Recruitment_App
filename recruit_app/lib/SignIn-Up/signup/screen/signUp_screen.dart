// lib/SignIn-Up/signup/screen/signUp_screen.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/Home/screens/home_screen.dart';
import 'package:recruit_app/Home/widgets/logo_widget.dart';
import 'package:recruit_app/SignIn-Up/controller/authController.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';
import 'signup_name_step.dart';
import 'signup_location_step.dart';
import 'signup_professional_step.dart';
import 'signup_profile_step.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // Controllers for all steps
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _industryController = TextEditingController();
  final TextEditingController _nicknameController = TextEditingController();
  final TextEditingController _pronounsController = TextEditingController();
  final TextEditingController _headlineController = TextEditingController();
  final TextEditingController _companyTagController = TextEditingController();
  final TextEditingController _githubUrlController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  int _currentStep = 0;
  final int _totalSteps = 5; // Changed to 5 steps
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _locationController.dispose();
    _cityController.dispose();
    _titleController.dispose();
    _companyController.dispose();
    _industryController.dispose();
    _nicknameController.dispose();
    _pronounsController.dispose();
    _headlineController.dispose();
    _companyTagController.dispose();
    _githubUrlController.dispose();
    super.dispose();
  }

  Future<void> _handleNextStep() async {
    setState(() {
      _errorMessage = null;
    });

    // Validate current step
    switch (_currentStep) {
      case 0: // Email & Password
        if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
          setState(() => _errorMessage = 'Please fill in all fields');
          return;
        }
        if (_passwordController.text.length < 8) {
          setState(
            () => _errorMessage = 'Password must be at least 8 characters',
          );
          return;
        }
        if (!_emailController.text.contains('@')) {
          setState(() => _errorMessage = 'Please enter a valid email address');
          return;
        }

        // Attempt registration with email and password
        setState(() => _isLoading = true);

        final response = await AuthController.register(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          name:
              _firstNameController.text.trim() +
              ' ' +
              _lastNameController.text.trim(),
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
        );

        setState(() => _isLoading = false);

        if (response.success) {
          // Registration successful - move to next step
          if (_currentStep < _totalSteps - 1) {
            setState(() {
              _currentStep++;
            });
          }
        } else {
          setState(
            () => _errorMessage = response.error ?? 'Registration failed',
          );
        }
        return;

      case 1: // Name
        if (_firstNameController.text.isEmpty ||
            _lastNameController.text.isEmpty) {
          setState(() => _errorMessage = 'Please enter your full name');
          return;
        }
        break;

      case 2: // Location
        if (_locationController.text.isEmpty || _cityController.text.isEmpty) {
          setState(() => _errorMessage = 'Please enter your location details');
          return;
        }
        break;

      case 3: // Professional
        if (_titleController.text.isEmpty ||
            _companyController.text.isEmpty ||
            _industryController.text.isEmpty) {
          setState(
            () => _errorMessage = 'Please fill in all professional details',
          );
          return;
        }
        break;
    }

    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _currentStep++;
        _errorMessage = null;
      });
    } else {
      await _completeProfileSetup();
    }
  }

  Future<void> _completeProfileSetup() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Update profile with ALL details
      final response = await AuthController.updateCompleteProfile(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        nickname: _nicknameController.text.trim().isNotEmpty
            ? _nicknameController.text.trim()
            : null,
        pronouns: _pronounsController.text.trim().isNotEmpty
            ? _pronounsController.text.trim()
            : null,
        headline: _headlineController.text.trim().isNotEmpty
            ? _headlineController.text.trim()
            : null,
        company: _companyController.text.trim().isNotEmpty
            ? _companyController.text.trim()
            : null,
        companyTag: _companyTagController.text.trim().isNotEmpty
            ? _companyTagController.text.trim()
            : null,
        location: _locationController.text.trim().isNotEmpty
            ? _locationController.text.trim()
            : null,
        city: _cityController.text.trim().isNotEmpty
            ? _cityController.text.trim()
            : null,
        title: _titleController.text.trim().isNotEmpty
            ? _titleController.text.trim()
            : null,
        industry: _industryController.text.trim().isNotEmpty
            ? _industryController.text.trim()
            : null,
        githubUrl: _githubUrlController.text.trim().isNotEmpty
            ? _githubUrlController.text.trim()
            : null,
      );

      if (mounted) {
        setState(() => _isLoading = false);

        if (response.success) {
          _navigateToHome();
        } else {
          // Even if update fails, navigate to home if user is authenticated
          if (AuthController.getToken() != null) {
            _navigateToHome();
          } else {
            setState(
              () =>
                  _errorMessage = response.error ?? 'Failed to update profile',
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to complete profile setup';
        });
        // Navigate to home anyway if user is authenticated
        if (AuthController.getToken() != null) {
          _navigateToHome();
        }
      }
    }
  }

  void _handleSkip() async {
    setState(() => _isLoading = true);

    try {
      // Even on skip, save the basic profile data we have
      final response = await AuthController.updateCompleteProfile(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        location: _locationController.text.trim().isNotEmpty
            ? _locationController.text.trim()
            : null,
        city: _cityController.text.trim().isNotEmpty
            ? _cityController.text.trim()
            : null,
        title: _titleController.text.trim().isNotEmpty
            ? _titleController.text.trim()
            : null,
        company: _companyController.text.trim().isNotEmpty
            ? _companyController.text.trim()
            : null,
        industry: _industryController.text.trim().isNotEmpty
            ? _industryController.text.trim()
            : null,
      );

      if (mounted) {
        setState(() => _isLoading = false);
        if (response.success) {
          _navigateToHome();
        } else {
          // Even if update fails, navigate to home if user is authenticated
          if (AuthController.getToken() != null) {
            _navigateToHome();
          } else {
            setState(() => _errorMessage = 'Failed to save profile data');
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        // Navigate to home anyway if user is authenticated
        if (AuthController.getToken() != null) {
          _navigateToHome();
        }
      }
    }
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  void _handleBack() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _errorMessage = null;
      });
    } else {
      Navigator.pop(context);
    }
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildEmailPasswordStep();
      case 1:
        return SignupNameStep(
          firstNameController: _firstNameController,
          lastNameController: _lastNameController,
          onContinue: _handleNextStep,
          onBack: _handleBack,
        );
      case 2:
        return SignupLocationStep(
          locationController: _locationController,
          cityController: _cityController,
          onContinue: _handleNextStep,
          onBack: _handleBack,
        );
      case 3:
        return SignupProfessionalStep(
          titleController: _titleController,
          companyController: _companyController,
          industryController: _industryController,
          onComplete: _handleNextStep,
          onBack: _handleBack,
        );
      case 4:
        return SignupProfileStep(
          nicknameController: _nicknameController,
          pronounsController: _pronounsController,
          headlineController: _headlineController,
          companyController: _companyController,
          companyTagController: _companyTagController,
          locationController: _locationController,
          cityController: _cityController,
          titleController: _titleController,
          industryController: _industryController,
          githubUrlController: _githubUrlController,
          onSkip: _handleSkip,
          onComplete: _completeProfileSetup,
        );
      default:
        return const SizedBox();
    }
  }

  Widget _buildEmailPasswordStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create Account',
          style: AppFontStyles.heading1.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Fill in your details to create an account',
          style: AppFontStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            fontSize: 16,
          ),
        ),

        // Error message if any
        if (_errorMessage != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 32),

        // Email Field
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Email Address',
              style: AppFontStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: AppFontStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Enter your email',
                hintStyle: AppFontStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                prefixIcon: Icon(
                  Icons.email_outlined,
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

        // Password Field
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Password',
              style: AppFontStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: AppFontStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Enter your password',
                hintStyle: AppFontStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                prefixIcon: Icon(
                  Icons.lock_outline,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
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
        const SizedBox(height: 8),

        // Password hint
        Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.textSecondary, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Password must be at least 8 characters',
                style: AppFontStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Continue Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleNextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.button,
              foregroundColor: AppColors.buttonText,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              minimumSize: const Size(double.infinity, 52),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'Agree & Join',
                    style: AppFontStyles.button.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 20),

        // Divider
        Row(
          children: [
            Expanded(child: Divider(color: AppColors.border, thickness: 1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'OR',
                style: AppFontStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
            Expanded(child: Divider(color: AppColors.border, thickness: 1)),
          ],
        ),
        const SizedBox(height: 20),

        // Google Sign up
        _buildSocialSignupButton(
          icon: 'assets/icons/google.png',
          label: 'Sign up with Google',
          onPressed: () {},
        ),
        const SizedBox(height: 12),

        // Microsoft Sign up
        _buildSocialSignupButton(
          icon: 'assets/icons/microsoft.png',
          label: 'Sign up with Microsoft',
          onPressed: () {},
        ),
        const SizedBox(height: 24),

        // Sign in link
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Already have an account? ',
              style: AppFontStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            TextButton(
              onPressed: _handleBack,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 0),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Sign in',
                style: AppFontStyles.bodyMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Terms
        Center(
          child: Text.rich(
            TextSpan(
              style: AppFontStyles.caption.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
              children: [
                const TextSpan(text: 'By continuing, you agree to our '),
                TextSpan(
                  text: 'Terms of Service',
                  style: AppFontStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const TextSpan(text: ' and '),
                TextSpan(
                  text: 'Privacy Policy',
                  style: AppFontStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialSignupButton({
    required String icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.border, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Image.asset(
                icon,
                width: 18,
                height: 18,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                style: AppFontStyles.button.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(
            top: 10,
            bottom: 12,
            left: 40,
            right: 0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LogoWidget(),
              const SizedBox(height: 32),

              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: _isLoading && _currentStep == 0
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(),
                                  SizedBox(height: 16),
                                  Text('Creating your account...'),
                                ],
                              ),
                            )
                          : _buildCurrentStep(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
