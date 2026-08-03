// lib/Job/userJob_screen/applyJob_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:recruit_app/Job/controller/job_application_controller.dart';
import 'package:recruit_app/SignIn-Up/controller/authController.dart';
import 'package:recruit_app/SignIn-Up/model/user_model.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';

class ApplyJobScreen extends StatefulWidget {
  const ApplyJobScreen({super.key, this.jobId});

  final String? jobId;

  @override
  State<ApplyJobScreen> createState() => _ApplyJobScreenState();
}

class _ApplyJobScreenState extends State<ApplyJobScreen> {
  final _formKey = GlobalKey<FormState>();

  int _currentStep = 0;
  bool _isLoading = false;
  bool _isSubmitting = false;

  User? _user;
  bool _profileLoaded = false;

  // Step 1: Profile controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();

  // Step 2: Documents
  final _coverLetterController = TextEditingController();
  File? _selectedResumeFile;
  String? _selectedResumeName;

  // Step 3: Screening questions
  final List<Map<String, dynamic>> _screeningQuestions = [
    {
      'id': 'q1',
      'question': 'What is your expected salary for this position?',
      'type': 'text',
      'answer': '',
    },
    {
      'id': 'q2',
      'question': 'When can you start?',
      'type': 'text',
      'answer': '',
    },
    {
      'id': 'q3',
      'question':
          'Do you have experience with the technologies mentioned in the job description? Please elaborate.',
      'type': 'text',
      'answer': '',
    },
    {
      'id': 'q4',
      'question': 'Why are you interested in this role?',
      'type': 'text',
      'answer': '',
    },
    {
      'id': 'q5',
      'question': 'Are you legally authorized to work in this location?',
      'type': 'dropdown',
      'options': ['Yes', 'No', 'Need sponsorship'],
      'answer': '',
    },
    {
      'id': 'q6',
      'question': 'What is your current notice period?',
      'type': 'dropdown',
      'options': ['Immediate', '2 weeks', '1 month', '2 months', '3+ months'],
      'answer': '',
    },
  ];

  // ---- Palette (kept local so the file stays professional even if
  // AppColors doesn't define every token used here) ----
  static const _border = Color(0xFFE4E7EC);
  static const _muted = Color(0xFF667085);
  static const _ink = Color(0xFF101828);
  static const _cardBg = Colors.white;
  static const _pageBg = Color(0xFFF7F8FA);

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _coverLetterController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    setState(() => _isLoading = true);

    try {
      final storedUser = AuthController.getStoredUser();
      if (storedUser != null) {
        _user = storedUser;
        _populateProfileFields();
        setState(() => _profileLoaded = true);
      } else {
        final response = await AuthController.getProfile();
        if (response.success && response.data != null) {
          _user = response.data!.user;
          _populateProfileFields();
          setState(() => _profileLoaded = true);
        }
      }
    } catch (e) {
      print('Error loading profile: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _populateProfileFields() {
    if (_user == null) return;

    final fullName = _user!.fullName.isNotEmpty ? _user!.fullName : _user!.name;
    _nameController.text = fullName;
    _emailController.text = _user!.email;
    _locationController.text = _user!.location ?? '';
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_formKey.currentState?.validate() ?? false) {
        _formKey.currentState?.save();
        setState(() => _currentStep++);
      }
    } else if (_currentStep == 1) {
      if (_selectedResumeFile != null &&
          _coverLetterController.text.isNotEmpty &&
          _coverLetterController.text.length >= 50) {
        setState(() => _currentStep++);
      } else {
        _showSnack(
          'Please upload a resume and write a cover letter (min 50 characters)',
        );
      }
    } else if (_currentStep == 2) {
      bool allAnswered = _screeningQuestions.every((q) {
        final answer = q['answer']?.toString().trim() ?? '';
        return answer.isNotEmpty;
      });

      if (allAnswered) {
        _submitApplication();
      } else {
        _showSnack('Please answer all screening questions');
      }
    }
  }

  void _showSnack(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFD92D20) : _ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _submitApplication() async {
    setState(() => _isSubmitting = true);

    try {
      final response = await ApplicationController.submitApplication(
        jobId: widget.jobId ?? '',
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        location: _locationController.text,
        coverLetter: _coverLetterController.text,
        screeningAnswers: _screeningQuestions
            .map(
              (q) => {
                'id': q['id'],
                'question': q['question'],
                'answer': q['answer'],
              },
            )
            .toList(),
        resumeFile: _selectedResumeFile,
        resumeFileName: _selectedResumeName,
      );

      if (response.success) {
        _showSuccessDialog();
      } else {
        _showSnack(response.message);
      }
    } catch (e) {
      print('❌ Application submission error: $e');
      _showSnack('Failed to submit application: ${e.toString()}');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFFECFDF3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Color(0xFF12B76A),
                    size: 30,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Application submitted',
                  style: AppFontStyles.heading2.copyWith(
                    fontSize: 18,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'We\u2019ve received your application and will be in touch soon.',
                  style: AppFontStyles.bodyMedium.copyWith(
                    color: _muted,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Back to job',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickResume() async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result != null) {
        final file = File(result.files.single.path!);
        setState(() {
          _selectedResumeFile = file;
          _selectedResumeName = result.files.single.name;
        });
        _showSnack('Selected ${result.files.single.name}', isError: false);
      }
    } catch (e) {
      print('Error picking file: $e');
      _showSnack('Something went wrong while selecting the file');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: Text(
          'Apply for Position',
          style: AppFontStyles.heading2.copyWith(fontSize: 17, color: _ink),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: _ink),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _border),
        ),
      ),
      body: _isLoading || !_profileLoaded
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2.5))
          : _isSubmitting
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(strokeWidth: 2.5),
                  const SizedBox(height: 16),
                  Text(
                    'Submitting your application…',
                    style: AppFontStyles.bodyMedium.copyWith(color: _muted),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                _buildStepper(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_currentStep == 0) _buildProfileStep(),
                          if (_currentStep == 1) _buildDocumentsStep(),
                          if (_currentStep == 2) _buildScreeningQuestionsStep(),
                          const SizedBox(height: 28),
                          _buildNavigationButtons(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // ---------------- Stepper ----------------

  Widget _buildStepper() {
    const labels = ['Profile', 'Documents', 'Questions'];
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      color: Colors.white,
      child: Row(
        children: List.generate(labels.length * 2 - 1, (i) {
          if (i.isOdd) {
            final connectorIndex = i ~/ 2;
            return _buildStepConnector(connectorIndex);
          }
          final index = i ~/ 2;
          return _buildStepIndicator(index, labels[index]);
        }),
      ),
    );
  }

  Widget _buildStepIndicator(int index, String label) {
    final isCurrent = _currentStep == index;
    final isCompleted = _currentStep > index;

    Color circleColor;
    Color labelColor;
    if (isCompleted) {
      circleColor = AppColors.primary;
      labelColor = _ink;
    } else if (isCurrent) {
      circleColor = AppColors.primary;
      labelColor = _ink;
    } else {
      circleColor = const Color(0xFFEAECF0);
      labelColor = _muted;
    }

    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCurrent || isCompleted ? circleColor : Colors.white,
            border: Border.all(
              color: isCurrent || isCompleted ? circleColor : _border,
              width: 1.5,
            ),
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                : Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: isCurrent ? Colors.white : _muted,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
            color: labelColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStepConnector(int index) {
    final isCompleted = _currentStep > index;
    return Expanded(
      child: Container(
        height: 1.5,
        margin: const EdgeInsets.only(bottom: 20),
        color: isCompleted ? AppColors.primary : _border,
      ),
    );
  }

  // ---------------- Shared section chrome ----------------

  Widget _sectionHeader(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppFontStyles.heading2.copyWith(fontSize: 18, color: _ink),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppFontStyles.bodyMedium.copyWith(
              color: _muted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    String? hint,
    String? helper,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      labelStyle: AppFontStyles.bodyMedium.copyWith(
        color: _muted,
        fontSize: 14,
      ),
      hintStyle: AppFontStyles.bodyMedium.copyWith(
        color: Colors.grey.shade400,
        fontSize: 14,
      ),
      helperStyle: TextStyle(color: _muted, fontSize: 12),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: _pageBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFD92D20)),
      ),
    );
  }

  // ---------------- Step 1: Profile ----------------

  Widget _buildProfileStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          'Profile information',
          'Verify and complete your details before continuing.',
        ),
        _card(
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: _fieldDecoration(
                  label: 'Full name',
                  prefixIcon: const Icon(Icons.person_outline, size: 20),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your full name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: _fieldDecoration(
                  label: 'Email address',
                  prefixIcon: const Icon(Icons.mail_outline, size: 20),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: _fieldDecoration(
                  label: 'Phone number',
                  prefixIcon: const Icon(Icons.call_outlined, size: 20),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  if (value.length < 10) {
                    return 'Please enter a valid phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: _fieldDecoration(
                  label: 'Location',
                  prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your location';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- Step 2: Documents ----------------

  Widget _buildDocumentsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          'Documents',
          'Upload your resume and add a short cover letter.',
        ),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Resume / CV',
                style: AppFontStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _ink,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),
              _buildResumePicker(),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _card(
          child: TextFormField(
            controller: _coverLetterController,
            decoration: _fieldDecoration(
              label: 'Cover letter',
              hint:
                  'Briefly introduce yourself and share why you\u2019re a good fit for this role…',
              helper: 'Minimum 50 characters',
            ).copyWith(alignLabelWithHint: true, filled: false, fillColor: null),
            maxLines: 8,
            minLines: 6,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please write a cover letter';
              }
              if (value.length < 50) {
                return 'Cover letter should be at least 50 characters';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResumePicker() {
    final hasFile = _selectedResumeFile != null;
    return InkWell(
      onTap: _pickResume,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: hasFile ? const Color(0xFFECFDF3) : _pageBg,
          border: Border.all(
            color: hasFile ? const Color(0xFF12B76A) : _border,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: hasFile ? const Color(0xFF12B76A) : _border,
                ),
              ),
              child: Icon(
                hasFile ? Icons.description : Icons.upload_file_outlined,
                color: hasFile ? const Color(0xFF12B76A) : AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasFile ? 'Resume uploaded' : 'Tap to upload resume',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: hasFile ? const Color(0xFF027A48) : _ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasFile
                        ? _selectedResumeName ?? ''
                        : 'PDF, DOC or DOCX \u2022 up to 5MB',
                    style: TextStyle(fontSize: 12, color: _muted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (hasFile)
              IconButton(
                onPressed: () {
                  setState(() {
                    _selectedResumeFile = null;
                    _selectedResumeName = null;
                  });
                },
                icon: const Icon(Icons.close, size: 18, color: _muted),
                splashRadius: 18,
              ),
          ],
        ),
      ),
    );
  }

  // ---------------- Step 3: Screening questions ----------------

  Widget _buildScreeningQuestionsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          'Screening questions',
          'Help us evaluate your application by answering the questions below.',
        ),
        ..._screeningQuestions.asMap().entries.map((entry) {
          final index = entry.key;
          final question = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _buildQuestionCard(index, question),
          );
        }),
      ],
    );
  }

  Widget _buildQuestionCard(int index, Map<String, dynamic> question) {
    return _card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(top: 1),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  question['question'],
                  style: AppFontStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _ink,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (question['type'] == 'dropdown')
            DropdownButtonFormField<String>(
              value: question['answer'].toString().isNotEmpty
                  ? question['answer'].toString()
                  : null,
              decoration: _fieldDecoration(label: '').copyWith(
                labelText: null,
                hintText: 'Select an option',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: _muted,
              ),
              items: (question['options'] as List<dynamic>).map((option) {
                return DropdownMenuItem<String>(
                  value: option.toString(),
                  child: Text(
                    option.toString(),
                    style: const TextStyle(fontSize: 14),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  question['answer'] = value ?? '';
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select an option';
                }
                return null;
              },
            )
          else
            TextFormField(
              initialValue: question['answer']?.toString() ?? '',
              style: const TextStyle(fontSize: 14),
              decoration: _fieldDecoration(label: '').copyWith(
                labelText: null,
                hintText: 'Type your answer here…',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              maxLines: 3,
              minLines: 2,
              onChanged: (value) {
                question['answer'] = value;
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please answer this question';
                }
                if (value.length < 10) {
                  return 'Please provide a more detailed answer (min 10 characters)';
                }
                return null;
              },
            ),
        ],
      ),
    );
  }

  // ---------------- Navigation ----------------

  Widget _buildNavigationButtons() {
    return Row(
      children: [
        if (_currentStep > 0)
          Expanded(
            flex: 1,
            child: OutlinedButton(
              onPressed: _previousStep,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                side: const BorderSide(color: _border),
                foregroundColor: _ink,
              ),
              child: const Text(
                'Back',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ),
        if (_currentStep > 0) const SizedBox(width: 12),
        Expanded(
          flex: _currentStep > 0 ? 2 : 3,
          child: ElevatedButton(
            onPressed: _nextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              _currentStep == 2 ? 'Submit application' : 'Continue',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }
}
