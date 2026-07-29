// lib/Home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/Job/controller/job_controller.dart';
import 'package:recruit_app/Job/model/job_model.dart';
import 'package:recruit_app/Job/screens/manage_job_screen.dart';
import 'package:recruit_app/SignIn-Up/controller/authController.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  dynamic _user;
  bool _loading = true;
  bool _jobsLoading = true;
  int _selectedIndex = 0;
  List<Job> _jobs = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadJobs();
  }

  Future<void> _loadUser() async {
    final user = AuthController.getStoredUser();
    if (!mounted) return;
    setState(() {
      _user = user;
      _loading = false;
    });
  }

  Future<void> _loadJobs() async {
    print('🔵 [HomeScreen] Loading jobs...');
    setState(() {
      _jobsLoading = true;
      _error = null;
    });

    final result = await JobController.fetchAllJobs();

    // DEBUG: Print what we got
    print('🟢 [HomeScreen] Result data: ${result.data}');
    print('🟢 [HomeScreen] Result data keys: ${result.data?.keys}');
    print('🟢 [HomeScreen] jobs in data: ${result.data?['jobs']}');

    if (!mounted) return;
    setState(() {
      _jobsLoading = false;
      if (result.success && result.data != null) {
        try {
          // Option 1: Parse with JobModel (works if JobModel handles both cases)
          final jobModel = JobModel.fromJson(result.data!);
          _jobs = jobModel.data?.jobs ?? [];
          print('✅ [HomeScreen] Loaded ${_jobs.length} jobs via JobModel');

          // Option 2: Direct parsing (fallback)
          if (_jobs.isEmpty) {
            final jobsList = result.data!['jobs'] as List<dynamic>?;
            if (jobsList != null && jobsList.isNotEmpty) {
              _jobs = jobsList.map((j) => Job.fromJson(j)).toList();
              print(
                '✅ [HomeScreen] Loaded ${_jobs.length} jobs via direct parsing',
              );
            }
          }
        } catch (e) {
          print('❌ [HomeScreen] Parse error: $e');
          _error = 'Failed to parse job data';
          _jobs = [];
        }
      } else {
        _error = result.error ?? result.message;
        _jobs = [];
      }
    });
  }

  Future<void> _logout() async {
    await AuthController.logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/');
  }

  void _goToSignIn() {
    Navigator.pushNamed(context, '/');
  }

  void _goToPostJob() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ManageJobsScreen()),
    );
  }

  void _selectJob(int index, {required bool isMobile}) {
    if (_jobs.isEmpty) return;

    if (isMobile) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              title: const Text('Job details'),
            ),
            body: _JobDetailPane(
              job: _jobs[index],
              isLoggedIn: _user != null,
              onRequireSignIn: _goToSignIn,
            ),
          ),
        ),
      );
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isLoggedIn = _user != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F2EE),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  _TopBar(
                    user: _user,
                    isLoggedIn: isLoggedIn,
                    isMobile: isMobile,
                    onLogout: _logout,
                    onSignIn: _goToSignIn,
                    onJoinNow: _goToSignIn,
                    onPostJob: _goToPostJob,
                  ),
                  if (!isMobile) const _FilterBar(),
                  const Divider(height: 1, color: Color(0xFFE0E0E0)),
                  Expanded(
                    child: _jobsLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _error != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _error!,
                                  style: const TextStyle(color: Colors.red),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: _loadJobs,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : isMobile
                        ? _JobList(
                            jobs: _jobs,
                            selectedIndex: _selectedIndex,
                            highlightSelection: false,
                            onSelect: (i) => _selectJob(i, isMobile: true),
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 4,
                                child: _JobList(
                                  jobs: _jobs,
                                  selectedIndex: _selectedIndex,
                                  highlightSelection: true,
                                  onSelect: (i) =>
                                      _selectJob(i, isMobile: false),
                                ),
                              ),
                              const VerticalDivider(
                                width: 1,
                                color: Color(0xFFE0E0E0),
                              ),
                              Expanded(
                                flex: 6,
                                child: _jobs.isNotEmpty
                                    ? _JobDetailPane(
                                        job: _jobs[_selectedIndex],
                                        isLoggedIn: isLoggedIn,
                                        onRequireSignIn: _goToSignIn,
                                      )
                                    : const Center(
                                        child: Text('No jobs available'),
                                      ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar: logo, search fields, auth-aware actions
// ---------------------------------------------------------------------------
class _TopBar extends StatelessWidget {
  final dynamic user;
  final bool isLoggedIn;
  final bool isMobile;
  final VoidCallback onLogout;
  final VoidCallback onSignIn;
  final VoidCallback onJoinNow;
  final VoidCallback onPostJob;

  const _TopBar({
    required this.user,
    required this.isLoggedIn,
    required this.isMobile,
    required this.onLogout,
    required this.onSignIn,
    required this.onJoinNow,
    required this.onPostJob,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // Logo
          Row(
            children: [
              Text(
                'Astra',
                style: AppFontStyles.heading1.copyWith(
                  color: AppColors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(width: 24),

          if (!isMobile) ...[
            const _PillDropdown(label: 'Jobs'),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF3F8),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.centerLeft,
                child: const Text(
                  'Search job titles or companies',
                  style: TextStyle(color: Colors.black54, fontSize: 15),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF3F8),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.centerLeft,
                child: const Text(
                  'United States',
                  style: TextStyle(color: Colors.black87, fontSize: 15),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF3F8),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(Icons.search, color: Colors.black54),
            ),
            const SizedBox(width: 24),
          ] else
            const Spacer(),

          // Auth-aware action area
          if (isLoggedIn)
            _UserMenu(user: user, onLogout: onLogout, onPostJob: onPostJob)
          else ...[
            OutlinedButton(
              onPressed: onSignIn,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 10,
                ),
              ),
              child: const Text(
                'Sign in',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: onJoinNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                ),
                child: const Text(
                  'Join now',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _UserMenu extends StatelessWidget {
  final dynamic user;
  final VoidCallback onLogout;
  final VoidCallback onPostJob;

  const _UserMenu({
    required this.user,
    required this.onLogout,
    required this.onPostJob,
  });

  @override
  Widget build(BuildContext context) {
    final name = (user?.name ?? 'User') as String;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    final role = (user?.role ?? '').toString().toLowerCase();
    final canPostJobs = role.isNotEmpty && role != 'candidate';

    return PopupMenuButton<String>(
      tooltip: 'Account',
      onSelected: (value) {
        if (value == 'logout') {
          onLogout();
        } else if (value == 'post_job') {
          onPostJob();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const PopupMenuDivider(),
        if (canPostJobs) ...[
          const PopupMenuItem<String>(
            value: 'post_job',
            child: Row(
              children: [
                Icon(Icons.post_add, size: 18),
                SizedBox(width: 8),
                Text('Post a job'),
              ],
            ),
          ),
          const PopupMenuDivider(),
        ],
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, size: 18),
              SizedBox(width: 8),
              Text('Logout'),
            ],
          ),
        ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Hi, $name',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const Icon(Icons.keyboard_arrow_down, size: 18),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Filter chip bar
// ---------------------------------------------------------------------------
class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: const [
            _PillDropdown(label: 'Any time', filled: true),
            SizedBox(width: 10),
            _PillDropdown(label: 'Company'),
            SizedBox(width: 10),
            _PillDropdown(label: 'Job type'),
            SizedBox(width: 10),
            _PillDropdown(label: 'Experience level'),
            SizedBox(width: 10),
            _PillDropdown(label: 'Location'),
            SizedBox(width: 10),
            _PillDropdown(label: 'Salary'),
            SizedBox(width: 10),
            _PillDropdown(label: 'Remote'),
          ],
        ),
      ),
    );
  }
}

class _PillDropdown extends StatelessWidget {
  final String label;
  final bool filled;

  const _PillDropdown({required this.label, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: filled ? const Color(0xFF057642) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: filled ? const Color(0xFF057642) : Colors.black54,
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: filled ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: filled ? Colors.white : Colors.black87,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Job list with real data from Job model
// ---------------------------------------------------------------------------

class _JobList extends StatelessWidget {
  final List<Job> jobs;
  final int selectedIndex;
  final bool highlightSelection;
  final ValueChanged<int> onSelect;

  const _JobList({
    required this.jobs,
    required this.selectedIndex,
    required this.highlightSelection,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            '${jobs.length} Job${jobs.length > 1 ? 's' : ''} Available',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
        ),
        Expanded(
          child: jobs.isEmpty
              ? const Center(child: Text('No jobs available at the moment'))
              : ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: jobs.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: Color(0xFFE0E0E0)),
                  itemBuilder: (context, index) {
                    final job = jobs[index];
                    final selected =
                        highlightSelection && index == selectedIndex;

                    // Generate a color from company name
                    final logoBg = _getColorFromString(job.company ?? '');
                    final logoText = job.company?.isNotEmpty ?? false
                        ? job.company![0].toUpperCase()
                        : 'J';

                    return InkWell(
                      onTap: () => onSelect(index),
                      child: Container(
                        color: selected
                            ? const Color(0xFFE7F0FB)
                            : Colors.white,
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: logoBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                logoText,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    job.title ?? 'Untitled Position',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: Color(0xFF0A66C2),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    job.company ?? 'Unknown Company',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  Text(
                                    job.location ?? 'Location not specified',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      if (job.employmentType != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE7F0FB),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            job.employmentType!,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF0A66C2),
                                            ),
                                          ),
                                        ),
                                      if (job.workplaceType != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade200,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            job.workplaceType!,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                        ),
                                      if (job.hasSalary)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE8F5E9),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            job.salaryRange,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF2E7D32),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    job.timeAgo,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF057642),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Color _getColorFromString(String str) {
    final colors = [
      const Color(0xFF2C2A24),
      const Color(0xFFCE0058),
      const Color(0xFFE1306C),
      const Color(0xFF0077B5),
      const Color(0xFF00A0DC),
      const Color(0xFFEA4C89),
      const Color(0xFF9146FF),
      const Color(0xFF1DA1F2),
      const Color(0xFF4267B2),
      const Color(0xFFDB4437),
      const Color(0xFF0F9D58),
      const Color(0xFFF4B400),
      const Color(0xFFE67E22),
      const Color(0xFF8E44AD),
      const Color(0xFF2ECC71),
    ];

    final hash = str.hashCode.abs();
    return colors[hash % colors.length];
  }
}

// ---------------------------------------------------------------------------
// Right pane: selected job detail with all Job model fields
// ---------------------------------------------------------------------------

class _JobDetailPane extends StatelessWidget {
  final Job job;
  final bool isLoggedIn;
  final VoidCallback onRequireSignIn;

  const _JobDetailPane({
    required this.job,
    required this.isLoggedIn,
    required this.onRequireSignIn,
  });

  @override
  Widget build(BuildContext context) {
    final logoBg = _getColorFromString(job.company ?? '');
    final logoText = job.company?.isNotEmpty ?? false
        ? job.company![0].toUpperCase()
        : 'J';

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: logoBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    logoText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                    ),
                  ),
                ),
                Icon(Icons.more_horiz, color: Colors.grey.shade700),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              job.title ?? 'Untitled Position',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              '${job.company ?? 'Unknown Company'}  ·  ${job.location ?? 'Location not specified'}',
              style: TextStyle(fontSize: 15, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  job.timeAgo,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF057642),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.circle, size: 4, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                if (job.openings != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F0FB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${job.openings} opening${job.openings! > 1 ? 's' : ''}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0A66C2),
                      ),
                    ),
                  ),
                const SizedBox(width: 4),
                if (job.employmentType != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      job.employmentType!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                const SizedBox(width: 4),
                if (job.workplaceType != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      job.workplaceType!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (job.skills != null && job.skills!.isNotEmpty) ...[
              const Text(
                'Required Skills',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: job.skills!.map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F7FF),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFB3D4FC)),
                    ),
                    child: Text(
                      skill,
                      style: TextStyle(
                        fontSize: 13,
                        color: const Color(0xFF0A66C2),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (isLoggedIn) {
                        if (job.hasExternalApplyUrl) {
                          // TODO: Launch URL
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Opening: ${job.externalApplyUrl}'),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Application started'),
                            ),
                          );
                        }
                      } else {
                        onRequireSignIn();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isLoggedIn ? 'Apply Now' : 'Sign in to apply',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.open_in_new, size: 16),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {
                    if (isLoggedIn) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Job saved to your list')),
                      );
                    } else {
                      onRequireSignIn();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    side: const BorderSide(color: Colors.black54, width: 1.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            if (job.hasSalary) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Salary Range',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job.salaryRange,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (job.description != null && job.description!.isNotEmpty) ...[
              const Text(
                'About the Role',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                job.description!,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade800,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (job.hasApplicationDeadline) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: job.isDeadlinePassed
                      ? const Color(0xFFFFEBEE)
                      : const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: job.isDeadlinePassed
                        ? const Color(0xFFFFCDD2)
                        : const Color(0xFFFFE0B2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      job.isDeadlinePassed
                          ? Icons.warning_rounded
                          : Icons.warning_amber_rounded,
                      color: job.isDeadlinePassed
                          ? Colors.red.shade700
                          : Colors.orange.shade700,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        job.isDeadlinePassed
                            ? 'Application deadline has passed (${_formatDate(job.applicationDeadline!)})'
                            : 'Application deadline: ${_formatDate(job.applicationDeadline!)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: job.isDeadlinePassed
                              ? Colors.red.shade800
                              : Colors.orange.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getColorFromString(String str) {
    final colors = [
      const Color(0xFF2C2A24),
      const Color(0xFFCE0058),
      const Color(0xFFE1306C),
      const Color(0xFF0077B5),
      const Color(0xFF00A0DC),
      const Color(0xFFEA4C89),
      const Color(0xFF9146FF),
      const Color(0xFF1DA1F2),
      const Color(0xFF4267B2),
      const Color(0xFFDB4437),
      const Color(0xFF0F9D58),
      const Color(0xFFF4B400),
      const Color(0xFFE67E22),
      const Color(0xFF8E44AD),
      const Color(0xFF2ECC71),
    ];

    final hash = str.hashCode.abs();
    return colors[hash % colors.length];
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
