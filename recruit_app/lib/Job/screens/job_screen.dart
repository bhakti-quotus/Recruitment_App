import 'package:flutter/material.dart';

/// Static UI clone of the LinkedIn "Jobs" search results screen.
/// Everything on this page is hard-coded (no state, no networking) —
/// exactly matching the reference screenshot.
///
/// Drop this file into your Flutter project and push/show `JobScreenPage()`.
class JobScreenPage extends StatelessWidget {
  const JobScreenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F2EE),
      body: SafeArea(
        child: Column(
          children: [
            const _TopBar(),
            const _FilterBar(),
            const Divider(height: 1, color: Color(0xFFE0E0E0)),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Expanded(flex: 4, child: _JobList()),
                  VerticalDivider(width: 1, color: Color(0xFFE0E0E0)),
                  Expanded(flex: 6, child: _JobDetailPane()),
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
// Top bar: logo, search fields, Sign in / Join now
// ---------------------------------------------------------------------------
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // Logo
          Row(
            children: const [
              Text(
                'Linked',
                style: TextStyle(
                  color: Color(0xFF0A66C2),
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              _InIcon(),
            ],
          ),
          const SizedBox(width: 24),

          // "Jobs" dropdown
          _PillDropdown(label: 'Jobs'),
          const SizedBox(width: 12),

          // Search job titles field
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

          // Location field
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

          // Search icon button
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

          // Sign in button
          OutlinedButton(
            onPressed: null,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF0A66C2),
              side: const BorderSide(color: Color(0xFF0A66C2), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            ),
            child: const Text(
              'Sign in',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 10),

          // Join now button
          ElevatedButton(
            onPressed: null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A66C2),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            ),
            child: const Text(
              'Join now',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _InIcon extends StatelessWidget {
  const _InIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 2),
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: const Color(0xFF0A66C2),
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: const Text(
        'in',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Filter chip bar: Any time, Company, Job type, Experience level, ...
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
          children: [
            _PillDropdown(label: 'Any time', filled: true),
            const SizedBox(width: 10),
            _PillDropdown(label: 'Company'),
            const SizedBox(width: 10),
            _PillDropdown(label: 'Job type'),
            const SizedBox(width: 10),
            _PillDropdown(label: 'Experience level'),
            const SizedBox(width: 10),
            _PillDropdown(label: 'Location'),
            const SizedBox(width: 10),
            _PillDropdown(label: 'Salary'),
            const SizedBox(width: 10),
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
// Left column: result count + list of job cards
// ---------------------------------------------------------------------------
class _JobListing {
  final String logoText;
  final Color logoColor;
  final Color logoBg;
  final String title;
  final String company;
  final String location;
  final String postedAgo;
  final bool showEarlyApplicant;

  const _JobListing({
    required this.logoText,
    required this.logoColor,
    required this.logoBg,
    required this.title,
    required this.company,
    required this.location,
    required this.postedAgo,
    this.showEarlyApplicant = false,
  });
}

const List<_JobListing> _jobListings = [
  _JobListing(
    logoText: 'SD',
    logoColor: Color(0xFFFFC72C),
    logoBg: Color(0xFF2C2A24),
    title: 'Executive Assistant to the Chief Executive Officer',
    company: 'San Diego Padres',
    location: 'San Diego, CA',
    postedAgo: '3 hours ago',
    showEarlyApplicant: true,
  ),
  _JobListing(
    logoText: 'M',
    logoColor: Colors.white,
    logoBg: Color(0xFFCE0058),
    title: 'Assistant Merchandiser, Marni',
    company: 'Marni',
    location: 'New York, United States',
    postedAgo: '44 minutes ago',
  ),
  _JobListing(
    logoText: '',
    logoColor: Colors.white,
    logoBg: Color(0xFFE1306C),
    title:
        'Brand Designer, Iconography & Illustration - Instagram Brand Studio',
    company: 'Instagram',
    location: 'San Francisco, CA',
    postedAgo: '1 hour ago',
  ),
];

class _JobList extends StatelessWidget {
  const _JobList();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            '4,129,000+ Jobs in United States',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.zero,
            itemCount: _jobListings.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, color: Color(0xFFE0E0E0)),
            itemBuilder: (context, index) {
              final job = _jobListings[index];
              final selected = index == 0;
              return Container(
                color: selected ? const Color(0xFFE7F0FB) : Colors.white,
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: job.logoBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      alignment: Alignment.center,
                      child: job.logoText.isNotEmpty
                          ? Text(
                              job.logoText,
                              style: TextStyle(
                                color: job.logoColor,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                          : const Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            job.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: Color(0xFF0A66C2),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            job.company,
                            style: const TextStyle(fontSize: 14),
                          ),
                          Text(
                            job.location,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          if (job.showEarlyApplicant) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.assignment_turned_in_outlined,
                                  size: 15,
                                  color: Colors.grey.shade700,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Be an early applicant',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 6),
                          Text(
                            job.postedAgo,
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
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Right pane: selected job detail
// ---------------------------------------------------------------------------
class _JobDetailPane extends StatelessWidget {
  const _JobDetailPane();

  @override
  Widget build(BuildContext context) {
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
                    color: const Color(0xFF2C2A24),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'SD',
                    style: TextStyle(
                      color: Color(0xFFFFC72C),
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                ),
                Icon(Icons.more_horiz, color: Colors.grey.shade700),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Executive Assistant to the Chief Executive Officer',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'San Diego Padres  ·  San Diego, CA',
              style: TextStyle(fontSize: 15, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text(
                  '3 hours ago',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF057642),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.circle, size: 4, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Icon(
                  Icons.watch_later_outlined,
                  size: 16,
                  color: Colors.grey.shade700,
                ),
                const SizedBox(width: 4),
                Text(
                  'Be among the first 25 applicants',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _AvatarStack(),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'See who San Diego Padres has hired for this role',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A66C2),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'Apply',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.open_in_new, size: 16),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: null,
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
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE0E0E0)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        color: const Color(0xFFF5B800),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'PREMIUM',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Use AI to assess how you fit',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Get AI-powered advice on this job and more exclusive features.',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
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

class _AvatarStack extends StatelessWidget {
  const _AvatarStack();

  @override
  Widget build(BuildContext context) {
    const colors = [Color(0xFFEAB676), Color(0xFF9CA3AF), Color(0xFF6B7280)];
    return SizedBox(
      width: 70,
      height: 32,
      child: Stack(
        children: List.generate(3, (i) {
          return Positioned(
            left: i * 20.0,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white,
              child: CircleAvatar(radius: 14, backgroundColor: colors[i]),
            ),
          );
        }),
      ),
    );
  }
}
