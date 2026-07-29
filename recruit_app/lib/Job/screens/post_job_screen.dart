// lib/Jobs/view/post_job_screen.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/Job/controller/job_controller.dart';
import 'package:recruit_app/Job/model/job_post_model.dart';
import 'package:recruit_app/SignIn-Up/controller/authController.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';

/// LinkedIn-style "Post a job" flow. Single scrolling form (LinkedIn splits
/// this across a few steps — collapsed to one screen with clear sections
/// here since Astra's job volume doesn't need the wizard treatment yet).
class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _skillInputController = TextEditingController();
  final _openingsController = TextEditingController(text: '1');
  final _salaryMinController = TextEditingController();
  final _salaryMaxController = TextEditingController();
  final _externalUrlController = TextEditingController();

  String _workplaceType = 'On-site';
  String _employmentType = 'Full-time';
  DateTime? _deadline;
  final List<String> _skills = [];

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final user = AuthController.getStoredUser();
    // user may be a typed model not known here; use dynamic access to avoid
    // static getter error if 'company' isn't defined on the static type.
    if (user != null) {
      try {
        final company = (user as dynamic).company;
        if (company != null) _companyController.text = company;
      } catch (_) {
        // ignore: no company field; leave controller empty
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _skillInputController.dispose();
    _openingsController.dispose();
    _salaryMinController.dispose();
    _salaryMaxController.dispose();
    _externalUrlController.dispose();
    super.dispose();
  }

  void _addSkill(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return;
    if (!_skills.contains(value)) {
      setState(() => _skills.add(value));
    }
    _skillInputController.clear();
  }

  void _removeSkill(String value) {
    setState(() => _skills.remove(value));
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _deadline = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_skills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one required skill')),
      );
      return;
    }

    setState(() => _submitting = true);

    final job = JobPostModel(
      title: _titleController.text.trim(),
      company: _companyController.text.trim(),
      workplaceType: _workplaceType,
      location: _locationController.text.trim(),
      employmentType: _employmentType,
      description: _descriptionController.text.trim(),
      skills: _skills,
      openings: int.tryParse(_openingsController.text.trim()) ?? 1,
      salaryMin: double.tryParse(_salaryMinController.text.trim()),
      salaryMax: double.tryParse(_salaryMaxController.text.trim()),
      applicationDeadline: _deadline,
      externalApplyUrl: _externalUrlController.text.trim(),
    );

    // ✅ Use createJob instead of postJob
    final result = await JobController.createJob(job);

    if (!mounted) return;
    setState(() => _submitting = false);

    if (result.success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.message)));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.error ?? result.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Post a job'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Job details', style: AppFontStyles.heading1),
            const SizedBox(height: 16),

            _RequiredLabel('Job title'),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'e.g. Senior Flutter Developer',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Job title is required'
                  : null,
            ),
            const SizedBox(height: 16),

            _RequiredLabel('Company'),
            TextFormField(
              controller: _companyController,
              decoration: const InputDecoration(
                hintText: 'Company name',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Company is required'
                  : null,
            ),
            const SizedBox(height: 16),

            _RequiredLabel('Workplace type'),
            DropdownButtonFormField<String>(
              value: _workplaceType,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const [
                'On-site',
                'Remote',
                'Hybrid',
              ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) => setState(() => _workplaceType = v!),
            ),
            const SizedBox(height: 16),

            _RequiredLabel('Job location'),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                hintText: 'City, State/Country',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Location is required'
                  : null,
            ),
            const SizedBox(height: 16),

            _RequiredLabel('Employment type'),
            DropdownButtonFormField<String>(
              value: _employmentType,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const [
                'Full-time',
                'Part-time',
                'Contract',
                'Temporary',
                'Internship',
                'Volunteer',
              ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) => setState(() => _employmentType = v!),
            ),
            const SizedBox(height: 16),

            _RequiredLabel('Number of openings'),
            TextFormField(
              controller: _openingsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                if (n == null || n < 1)
                  return 'Enter a valid number of openings';
                return null;
              },
            ),
            const SizedBox(height: 16),

            _RequiredLabel('Description'),
            TextFormField(
              controller: _descriptionController,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText:
                    'Responsibilities, requirements, and what makes this role great',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().length < 30)
                  ? 'Description should be at least 30 characters'
                  : null,
            ),
            const SizedBox(height: 20),

            Text(
              'Skills',
              style: AppFontStyles.heading1.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Add skills candidates should have. Press enter to add each one.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _skillInputController,
              decoration: InputDecoration(
                hintText: 'e.g. Flutter, Firebase, REST APIs',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _addSkill(_skillInputController.text),
                ),
              ),
              onFieldSubmitted: _addSkill,
            ),
            if (_skills.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _skills
                    .map(
                      (s) => Chip(
                        label: Text(s),
                        onDeleted: () => _removeSkill(s),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 24),

            Text(
              'Compensation (optional)',
              style: AppFontStyles.heading1.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _salaryMinController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Min salary',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _salaryMaxController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Max salary',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            Text(
              'Application settings',
              style: AppFontStyles.heading1.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _deadline == null
                    ? 'Set an application deadline (optional)'
                    : 'Deadline: ${_deadline!.day}/${_deadline!.month}/${_deadline!.year}',
              ),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickDeadline,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: const BorderSide(color: Colors.black26),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _externalUrlController,
              decoration: const InputDecoration(
                labelText: 'External apply URL (optional)',
                hintText: 'Leave blank to use Astra\'s built-in Apply flow',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Post job',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _RequiredLabel extends StatelessWidget {
  final String label;
  const _RequiredLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          children: [
            TextSpan(text: label),
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}
