// lib/Profile/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:recruit_app/SignIn-Up/controller/authController.dart';
import 'package:recruit_app/SignIn-Up/model/user_model.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/profile/widget/addEducation_dialog.dart';
import 'package:recruit_app/profile/widget/addExperience_dialog.dart';
import 'package:recruit_app/profile/widget/addSkill_dialog.dart';
import 'package:recruit_app/profile/widget/editContact_dialog.dart';
import 'package:recruit_app/profile/widget/edit_profile_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _showRecruiterCard = true;
  bool _showNonProfitCard = true;
  bool _isLoading = true;
  User? _user;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);

    // Get user from AuthController
    final user = AuthController.getStoredUser();

    if (user != null) {
      setState(() {
        _user = user;
        _isLoading = false;
      });
    } else {
      // Try to fetch from API
      final response = await AuthController.getProfile();
      if (response.success && response.data != null) {
        setState(() {
          _user = response.data!.user;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        // Show error or redirect to login
      }
    }
  }

  void _showEditProfileDialog() {
    if (_user == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => EditProfileDialog(
        user: _user!,
        onUpdate: (updatedUser) {
          setState(() {
            _user = updatedUser;
          });
          AuthController.updateStoredUser(updatedUser);
        },
      ),
    );
  }

  void _showEditContactInfoDialog() {
    if (_user == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => EditContactInfoDialog(
        user: _user!,
        onUpdate: (updatedUser) {
          setState(() {
            _user = updatedUser;
          });
          AuthController.updateStoredUser(updatedUser);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF3F2EF),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF3F2EF),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Unable to load profile'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadUserData,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F2EF),
      appBar: _buildTopNav(context),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final content = SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 24 : 0,
              vertical: 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1128),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 2, child: _buildMainColumn()),
                          const SizedBox(width: 24),
                          Expanded(flex: 1, child: _buildSidebar()),
                        ],
                      )
                    : _buildMainColumn(),
              ),
            ),
          );
          return content;
        },
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Top nav bar
  // ---------------------------------------------------------------------
  PreferredSizeWidget _buildTopNav(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        shadowColor: Colors.black12,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(
                Icons.business_center_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF3F8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, size: 18, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      'Search',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          _navIcon(Icons.home_rounded, 'Home', selected: true),
          // _navIcon(Icons.people_alt_rounded, 'My Network'),
          _navIcon(Icons.work_rounded, 'Jobs'),
          // _navIcon(Icons.chat_bubble_rounded, 'Messaging'),
          // _navIcon(Icons.notifications_rounded, 'Notifications', badge: 3),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: const Color(0xFFDCE6F1),
                  backgroundImage: _user?.profileImageUrl != null
                      ? NetworkImage(_user!.profileImageUrl!)
                      : null,
                  child: _user?.profileImageUrl == null
                      ? const Icon(
                          Icons.person,
                          size: 16,
                          color: Colors.blueGrey,
                        )
                      : null,
                ),
                const SizedBox(width: 4),
                Text(
                  _user?.firstName ?? 'Me',
                  style: const TextStyle(fontSize: 12),
                ),
                const Icon(Icons.arrow_drop_down, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _navIcon(
    IconData icon,
    String label, {
    bool selected = false,
    int? badge,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? Colors.black87 : Colors.grey[600],
              ),
              if (badge != null)
                Positioned(
                  top: -4,
                  right: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$badge',
                      style: const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                ),
            ],
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: selected ? Colors.black87 : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Main column
  // ---------------------------------------------------------------------
  Widget _buildMainColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildProfileCard(),
        if (_showRecruiterCard || _showNonProfitCard) ...[
          const SizedBox(height: 12),
          _buildNudgeCardsRow(),
        ],
        const SizedBox(height: 12),
        _buildExperienceCard(),
        const SizedBox(height: 12),
        _buildEducationCard(),
        const SizedBox(height: 12),
        _buildSkillsCard(),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Experience / Education / Skills section cards
  // ---------------------------------------------------------------------
  Widget _outlinedSectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: child,
    );
  }

  Widget _sectionHeader(
    String title, {
    VoidCallback? onAdd,
    VoidCallback? onEdit,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        Row(
          children: [
            IconButton(
              onPressed: onAdd ?? () {},
              icon: const Icon(Icons.add, size: 22),
              color: Colors.black87,
            ),
            IconButton(
              onPressed: onEdit ?? () {},
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: Colors.black87,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExperienceCard() {
    final experiences = _user?.experience ?? [];
    return _outlinedSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Experience', onAdd: () => _showAddExperienceDialog()),
          const SizedBox(height: 12),
          if (experiences.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No experience added yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            for (int i = 0; i < experiences.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
              ],
              _experienceItem(experiences[i]),
            ],
        ],
      ),
    );
  }

  Widget _experienceItem(Experience exp) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Text(
            exp.companyTag ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exp.title ?? '',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${exp.company ?? ''} · ${exp.employmentType ?? ''}',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
              Text(
                exp.dateRange ?? '',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              Text(
                exp.location ?? '',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              if ((exp.summary ?? '').isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(exp.summary!, style: const TextStyle(fontSize: 13)),
              ],
              if ((exp.skillsNote ?? '').isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.sell_outlined,
                      size: 14,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        exp.skillsNote!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEducationCard() {
    final education = _user?.education ?? [];
    final totalCount = _user?.totalEducationCount ?? 0;
    return _outlinedSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Education', onAdd: () => _showAddEducationDialog()),
          const SizedBox(height: 12),
          if (education.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No education added yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            for (int i = 0; i < education.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
              ],
              _educationItem(education[i]),
            ],
          if (totalCount > education.length) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Center(
              child: InkWell(
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Show all $totalCount educations',
                      style: TextStyle(
                        color: Colors.grey[800],
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward,
                      size: 16,
                      color: Colors.grey[800],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _educationItem(Education edu) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Icon(Icons.school_outlined, color: Colors.grey[500]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                edu.school ?? '',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                edu.degree ?? '',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
              if ((edu.dateRange ?? '').isNotEmpty)
                Text(
                  edu.dateRange!,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              if ((edu.skillsNote ?? '').isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.sell_outlined,
                      size: 14,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        edu.skillsNote!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSkillsCard() {
    final skills = _user?.skills ?? [];
    final totalCount = _user?.totalSkillCount ?? 0;
    return _outlinedSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            totalCount > 0 ? 'Skills ($totalCount)' : 'Skills',
            onAdd: () => _showAddSkillDialog(),
          ),
          const SizedBox(height: 12),
          if (skills.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No skills added yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            for (int i = 0; i < skills.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),
              ],
              _skillItem(skills[i]),
            ],
          if (totalCount > skills.length) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Center(
              child: InkWell(
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Show all $totalCount skills',
                      style: TextStyle(
                        color: Colors.grey[800],
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward,
                      size: 16,
                      color: Colors.grey[800],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _skillItem(Skill skill) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          skill.name ?? '',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Text(
                (_user?.companyTag ?? 'Q').substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                skill.context ?? '',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Profile Card
  // ---------------------------------------------------------------------
  Widget _buildProfileCard() {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---- Cover banner ----
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                child: SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      Container(color: AppColors.primaryLight),
                      Positioned(
                        left: -60,
                        top: -60,
                        child: Container(
                          width: 320,
                          height: 320,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 16,
                top: 16,
                child: _circleIconButton(
                  Icons.camera_alt_rounded,
                  onTap: () => _showImagePickerDialog(),
                ),
              ),
              // Avatar
              Positioned(
                left: 24,
                bottom: -60,
                child: GestureDetector(
                  onTap: () => _showImagePickerDialog(),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 66,
                          backgroundColor: const Color(0xFFE8E6E1),
                          backgroundImage: _user?.profileImageUrl != null
                              ? NetworkImage(_user!.profileImageUrl!)
                                    as ImageProvider
                              : null,
                          child: _user?.profileImageUrl == null
                              ? Icon(
                                  Icons.person,
                                  size: 64,
                                  color: Colors.grey[400],
                                )
                              : null,
                        ),
                      ),
                      Positioned(
                        right: 4,
                        bottom: 4,
                        child: _circleIconButton(
                          Icons.add,
                          size: 32,
                          iconSize: 18,
                          filled: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 72),

          // ---- Name / headline / details ----
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        children: [
                          Text(
                            _user?.displayName ?? _user?.name ?? '',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_user?.verified == true)
                            const Icon(
                              Icons.verified,
                              size: 18,
                              color: Colors.black54,
                            ),
                          if (_user?.pronouns != null)
                            Text(
                              _user!.pronouns!,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        _showEditProfileDialog();
                      },
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      color: Colors.black54,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _user?.headline ?? _user?.title ?? '',
                  style: const TextStyle(fontSize: 15),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      _user?.location ?? '',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                    const SizedBox(width: 4),
                    const Text('·', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () {
                        _showEditContactInfoDialog();
                      },
                      child: const Text(
                        'Contact info',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_user?.githubUrl != null) ...[
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () {},
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _user!.githubUrl!,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.open_in_new,
                          size: 13,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                InkWell(
                  onTap: () {},
                  child: Text(
                    '${_user?.connections ?? 0} connections',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ---- Action buttons ----
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                      ),
                      child: const Text(
                        'Open to',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                      ),
                      child: const Text(
                        'Add section',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black87,
                        side: const BorderSide(color: Colors.black54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                      ),
                      child: const Text(
                        'Enhance profile',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    _circleIconButton(Icons.more_horiz, outline: true),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Dialog Methods
  // ---------------------------------------------------------------------
  void _showAddExperienceDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AddExperienceDialog(
        onSave: (experience) async {
          // Refresh profile after adding
          await _loadUserData();
        },
      ),
    );
  }

  void _showAddEducationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AddEducationDialog(
        onSave: (education) async {
          // Refresh profile after adding
          await _loadUserData();
        },
      ),
    );
  }

  void _showAddSkillDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AddSkillDialog(
        onSave: (skill) async {
          // Refresh profile after adding
          await _loadUserData();
        },
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Nudge Cards
  // ---------------------------------------------------------------------
  Widget _buildNudgeCardsRow() {
    final cards = <Widget>[];
    if (_showRecruiterCard) {
      cards.add(
        Expanded(
          child: _nudgeCard(
            boldPrefix: 'Show recruiters',
            rest: " you're open to work — you control who sees this.",
            onClose: () => setState(() => _showRecruiterCard = false),
          ),
        ),
      );
    }
    if (_showNonProfitCard) {
      if (cards.isNotEmpty) cards.add(const SizedBox(width: 12));
      cards.add(
        Expanded(
          child: _nudgeCard(
            boldPrefix: 'Tell non-profits',
            rest:
                ' you are interested in getting involved with your time and skills',
            onClose: () => setState(() => _showNonProfitCard = false),
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: cards,
          );
        }
        return Column(
          children: [
            if (_showRecruiterCard)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _nudgeCard(
                  boldPrefix: 'Show recruiters',
                  rest: " you're open to work — you control who sees this.",
                  onClose: () => setState(() => _showRecruiterCard = false),
                ),
              ),
            if (_showNonProfitCard)
              _nudgeCard(
                boldPrefix: 'Tell non-profits',
                rest:
                    ' you are interested in getting involved with your time and skills',
                onClose: () => setState(() => _showNonProfitCard = false),
              ),
          ],
        );
      },
    );
  }

  Widget _nudgeCard({
    required String boldPrefix,
    required String rest,
    required VoidCallback onClose,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                    children: [
                      TextSpan(
                        text: boldPrefix,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      TextSpan(text: rest),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: onClose,
                child: const Icon(Icons.close, size: 18, color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () {},
            child: const Text(
              'Get started',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Sidebar
  // ---------------------------------------------------------------------
  Widget _buildSidebar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sidebarCard(child: _labeledRow('Profile language', 'English')),
        const SizedBox(height: 12),
        _sidebarCard(
          child: _labeledRow(
            'Public profile & URL',
            _user?.publicProfileUrl ?? '',
          ),
        ),
        const SizedBox(height: 12),
        _promotedCard(),
        const SizedBox(height: 12),
        _viewersAlsoViewedCard(),
      ],
    );
  }

  Widget _sidebarCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: child,
    );
  }

  Widget _labeledRow(String label, String? value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value ?? '',
                style: TextStyle(color: Colors.grey[700], fontSize: 13),
              ),
            ],
          ),
        ),
        const Icon(Icons.edit_outlined, size: 18, color: Colors.black54),
      ],
    );
  }

  Widget _promotedCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              Container(
                height: 90,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00A99D), Color(0xFF1B75BC)],
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Promoted',
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                bottom: -18,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: const Icon(Icons.business, color: Colors.teal),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 26, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recruiter Insights',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  "${_user?.firstName ?? 'User'}, get the latest on Recruiter Insights, Jobs, and More!",
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  "${_user?.firstName ?? 'User'}, stay informed on Recruiter Insights stories and news",
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 10,
                      backgroundColor: Color(0xFFDCE6F1),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Soumya Ranjan & 1 other connection also follow',
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Text(
                      'Follow',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _viewersAlsoViewedCard() {
    return _sidebarCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Who your viewers also viewed',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          Text(
            'Private to you',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(radius: 24, backgroundColor: Colors.grey[300]),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Human Resources Specialist at Annapurna Finance Pvt. ...',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.black87,
                side: const BorderSide(color: Colors.black45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text('View'),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------
  Widget _circleIconButton(
    IconData icon, {
    VoidCallback? onTap,
    double size = 36,
    double iconSize = 18,
    bool filled = false,
    bool outline = false,
  }) {
    return InkWell(
      onTap: onTap ?? () {},
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: outline ? Colors.black54 : Colors.grey[300]!,
          ),
          boxShadow: filled
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 4,
                  ),
                ],
        ),
        child: Icon(
          icon,
          size: iconSize,
          color: filled ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'Change Profile Picture',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Take a Photo'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.delete_rounded, color: Colors.red),
              title: const Text('Remove Photo'),
              onTap: () {
                Navigator.pop(context);
                // Implement remove photo
              },
            ),
          ],
        ),
      ),
    );
  }
}
