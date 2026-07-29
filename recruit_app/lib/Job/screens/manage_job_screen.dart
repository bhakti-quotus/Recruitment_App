// lib/Jobs/view/manage_jobs_screen.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/Job/controller/job_controller.dart';
import 'package:recruit_app/Job/model/job_model.dart';
import 'package:recruit_app/Job/screens/post_job_screen.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';

class ManageJobsScreen extends StatefulWidget {
  const ManageJobsScreen({super.key});

  @override
  State<ManageJobsScreen> createState() => _ManageJobsScreenState();
}

class _ManageJobsScreenState extends State<ManageJobsScreen> {
  bool _loading = true;
  String? _error;
  List<Job> _jobs = [];

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final result = await JobController.fetchMyJobs();

    if (!mounted) return;
    setState(() {
      _loading = false;
      if (result.success && result.data != null) {
        try {
          // ✅ Parse using JobModel
          final jobModel = JobModel.fromJson(result.data!);
          _jobs = jobModel.data?.jobs ?? [];
          print('✅ [ManageJobs] Loaded ${_jobs.length} jobs');
        } catch (e) {
          _error = 'Failed to parse job data';
          _jobs = [];
        }
      } else {
        _error = result.error ?? result.message;
        _jobs = [];
      }
    });
  }

  Future<void> _goToPostJobForm() async {
    final posted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const PostJobScreen()),
    );
    // Refresh the list if a job was successfully posted.
    if (posted == true) {
      _loadJobs();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F2EE),
      appBar: AppBar(
        title: const Text('Post a job'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: isMobile
            ? _MobileLayout(
                loading: _loading,
                error: _error,
                jobs: _jobs,
                onRetry: _loadJobs,
                onPostJob: _goToPostJobForm,
              )
            : _DesktopLayout(
                loading: _loading,
                error: _error,
                jobs: _jobs,
                onRetry: _loadJobs,
                onPostJob: _goToPostJobForm,
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Desktop: sidebar | posted jobs panel | CTA panel
// ---------------------------------------------------------------------------
class _DesktopLayout extends StatelessWidget {
  final bool loading;
  final String? error;
  final List<dynamic> jobs;
  final VoidCallback onRetry;
  final VoidCallback onPostJob;

  const _DesktopLayout({
    required this.loading,
    required this.error,
    required this.jobs,
    required this.onRetry,
    required this.onPostJob,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 220, child: _SidebarCard()),
          const SizedBox(width: 20),
          Expanded(
            child: _PostedJobsPanel(
              loading: loading,
              error: error,
              jobs: jobs,
              onRetry: onRetry,
            ),
          ),
          const SizedBox(width: 20),
          SizedBox(width: 280, child: _PostJobCta(onPostJob: onPostJob)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mobile: stacked, CTA first so it's not buried under a scroll
// ---------------------------------------------------------------------------
class _MobileLayout extends StatelessWidget {
  final bool loading;
  final String? error;
  final List<dynamic> jobs;
  final VoidCallback onRetry;
  final VoidCallback onPostJob;

  const _MobileLayout({
    required this.loading,
    required this.error,
    required this.jobs,
    required this.onRetry,
    required this.onPostJob,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _PostJobCta(onPostJob: onPostJob),
        const SizedBox(height: 16),
        _PostedJobsPanel(
          loading: loading,
          error: error,
          jobs: jobs,
          onRetry: onRetry,
        ),
        const SizedBox(height: 16),
        const _SidebarCard(),
      ],
    );
  }
}

class _SidebarCard extends StatelessWidget {
  const _SidebarCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.bookmark_border, size: 18),
                SizedBox(width: 8),
                Text('My items', style: TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE0E0E0)),
          ListTile(
            dense: true,
            title: const Text('Job tracker'),
            onTap: () {
              // TODO: wire up to your job-tracker view once it exists.
            },
          ),
        ],
      ),
    );
  }
}

class _PostJobCta extends StatelessWidget {
  final VoidCallback onPostJob;
  const _PostJobCta({required this.onPostJob});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: onPostJob,
            icon: const Icon(Icons.add),
            label: const Text(
              'Post a free job',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _PostedJobsPanel extends StatelessWidget {
  final bool loading;
  final String? error;
  final List<dynamic> jobs;
  final VoidCallback onRetry;

  const _PostedJobsPanel({
    required this.loading,
    required this.error,
    required this.jobs,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Posted Jobs',
            style: AppFontStyles.heading1.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 16),
          if (loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (error != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
                TextButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            )
          else if (jobs.isEmpty)
            const _EmptyPostedJobs()
          else
            Column(
              children: jobs.map((job) => _PostedJobTile(job: job)).toList(),
            ),
        ],
      ),
    );
  }
}

class _EmptyPostedJobs extends StatelessWidget {
  const _EmptyPostedJobs();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Icon(Icons.work_outline, size: 72, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'No posted jobs under this category yet',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Jobs that you post will show up here.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostedJobTile extends StatelessWidget {
  final Job job; // ✅ Change from Map to Job
  const _PostedJobTile({required this.job});

  @override
  Widget build(BuildContext context) {
    final title = job.title ?? '';
    final company = job.company ?? '';
    final location = job.location ?? '';
    final status = job.status ?? 'open';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '$company · $location',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: status == 'open'
                  ? const Color(0xFFE7F0FB)
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status[0].toUpperCase() + status.substring(1),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
