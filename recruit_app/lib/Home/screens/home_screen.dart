// lib/Home/home_screen.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:recruit_app/Home/widgets/filter/filter_dropdown.dart';
import 'package:recruit_app/Home/widgets/filter/filter_state.dart';
import 'package:recruit_app/Home/widgets/filter/location_search_field.dart';
import 'package:recruit_app/Home/widgets/logo_widget.dart';
import 'package:recruit_app/Home/widgets/sign_in_modal.dart';
import 'package:recruit_app/Job/controller/job_controller.dart';
import 'package:recruit_app/Job/model/job_model.dart';
import 'package:recruit_app/Job/screens/manage_job_screen.dart';
import 'package:recruit_app/Job/userJob_screen/applyJob_screen.dart';
import 'package:recruit_app/SignIn-Up/controller/authController.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';
import 'package:recruit_app/profile/screens/profile_screen.dart';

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

  final FilterState _filterState = FilterState();

  Timer? _filterDebounceTimer;
  bool _isApplyingFilters = false;
  bool _reapplyPending = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadJobs();
    _filterState.addListener(_onFilterChanged);
  }

  @override
  void dispose() {
    _filterDebounceTimer?.cancel();
    _filterState.removeListener(_onFilterChanged);
    _filterState.dispose();
    super.dispose();
  }

  void _onFilterChanged() {
    // Debounce filter changes so we don't hammer the API on every keystroke
    // and don't tear down the search UI mid-typing.
    _filterDebounceTimer?.cancel();
    _filterDebounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (!_isApplyingFilters) {
        _applyFilters();
      }
    });
  }

  /// Cancels any pending debounce and applies filters immediately.
  /// Used for the search icon tap / enter key / clear button.
  void _forceApplyFilters() {
    _filterDebounceTimer?.cancel();
    _applyFilters();
  }

  Future<void> _applyFilters() async {
    if (_isApplyingFilters) {
      // A fetch is already running — remember to run again with the
      // latest filter state once it finishes, instead of dropping this call.
      _reapplyPending = true;
      return;
    }
    _isApplyingFilters = true;
    do {
      _reapplyPending = false;
      await _loadJobsWithFilters();
    } while (_reapplyPending);
    _isApplyingFilters = false;
  }

  Future<void> _loadJobsWithFilters() async {
    print('🔵 [HomeScreen] Loading jobs with filters...');
    setState(() {
      _jobsLoading = true;
      _error = null;
    });

    final Map<String, String> filters = {};

    if (_filterState.searchQuery.isNotEmpty) {
      filters['search'] = _filterState.searchQuery;
    }

    if (_filterState.selectedJobType != null) {
      final jobType = _filterState.selectedJobType!.split('(')[0].trim();
      filters['employment_type'] = jobType;
    }

    if (_filterState.selectedExperienceLevel != null) {
      final experience = _filterState.selectedExperienceLevel!
          .split('(')[0]
          .trim();
      filters['experience_level'] = experience;
    }

    if (_filterState.selectedLocation != null &&
        _filterState.selectedLocation != 'Any location' &&
        _filterState.selectedLocation!.isNotEmpty) {
      filters['location'] = _filterState.selectedLocation!;
    }

    if (_filterState.selectedWorkplaceType != null &&
        _filterState.selectedWorkplaceType != 'All') {
      filters['workplace_type'] = _filterState.selectedWorkplaceType!;
    }

    if (_filterState.selectedSalary != null &&
        _filterState.selectedSalary != 'Any salary') {
      filters['salary_range'] = _filterState.selectedSalary!;
    }

    print('📤 Sending filters: $filters');
    final result = await JobController.fetchJobsWithFilters(filters);

    if (!mounted) return;
    setState(() {
      _jobsLoading = false;
      _selectedIndex = 0;
      if (result.success && result.data != null) {
        try {
          final jobModel = JobModel.fromJson(result.data!);
          _jobs = jobModel.data?.jobs ?? [];
          _filterState.updateLocationsSilently(_jobs);
          print('✅ [HomeScreen] Loaded ${_jobs.length} filtered jobs');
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

    if (!mounted) return;
    setState(() {
      _jobsLoading = false;
      if (result.success && result.data != null) {
        try {
          final jobModel = JobModel.fromJson(result.data!);
          _jobs = jobModel.data?.jobs ?? [];
          _filterState.updateLocationsSilently(_jobs);
          print('✅ [HomeScreen] Loaded ${_jobs.length} jobs');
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
            backgroundColor: const Color(0xFFF4F2EE),
            appBar: AppBar(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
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

  Widget _buildMobileFilterButton(BuildContext context) {
    final filterCount = _filterState.activeFilterCount;

    return ElevatedButton.icon(
      onPressed: () => _showMobileFilterSheet(context),
      icon: Badge(
        label: Text('$filterCount'),
        isLabelVisible: filterCount > 0,
        backgroundColor: const Color(0xFFDC3545),
        child: const Icon(Icons.tune_rounded, size: 18),
      ),
      label: const Text('Filters'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  void _showMobileFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => AnimatedBuilder(
        animation: _filterState,
        builder: (context, _) => DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.3,
          maxChildSize: 0.92,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filters',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (_filterState.activeFilterCount > 0)
                        TextButton(
                          onPressed: _filterState.clearFilters,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                          ),
                          child: const Text(
                            'Clear all',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Column(
                        children: [
                          _buildMobileFilterSection(
                            title: 'Job Type',
                            items: _filterState.jobTypes,
                            selectedValue: _filterState.selectedJobType,
                            onChanged: _filterState.setJobType,
                          ),
                          const SizedBox(height: 22),
                          _buildMobileFilterSection(
                            title: 'Experience Level',
                            items: _filterState.experienceLevels,
                            selectedValue: _filterState.selectedExperienceLevel,
                            onChanged: _filterState.setExperienceLevel,
                          ),
                          const SizedBox(height: 22),
                          _buildMobileFilterSection(
                            title: 'Location',
                            items: _filterState.locations,
                            selectedValue: _filterState.selectedLocation,
                            onChanged: _filterState.setLocation,
                          ),
                          const SizedBox(height: 22),
                          _buildMobileFilterSection(
                            title: 'Workplace Type',
                            items: _filterState.workplaceTypes,
                            selectedValue: _filterState.selectedWorkplaceType,
                            onChanged: _filterState.setWorkplaceType,
                          ),
                          const SizedBox(height: 22),
                          _buildMobileFilterSection(
                            title: 'Salary Range',
                            items: _filterState.salaryRanges,
                            selectedValue: _filterState.selectedSalary,
                            onChanged: _filterState.setSalary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            _filterState.clearFilters();
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black87,
                            side: const BorderSide(color: Colors.black26),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Text(
                            'Clear All',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            _forceApplyFilters();
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Text(
                            'Apply Filters',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMobileFilterSection({
    required String title,
    required List<String> items,
    required String? selectedValue,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FilterChip(
              label: 'All',
              selected: selectedValue == null,
              onSelected: () => onChanged(null),
            ),
            ...items.map((item) {
              final isSelected = selectedValue == item;
              return _FilterChip(
                label: item,
                selected: isSelected,
                onSelected: () => onChanged(isSelected ? null : item),
              );
            }),
          ],
        ),
      ],
    );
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
                    searchQuery: _filterState.searchQuery,
                    selectedLocation: _filterState.selectedLocation ?? '',
                    // Just update state; the debounced listener applies filters.
                    onSearchChanged: _filterState.setSearchQuery,
                    onSearchSubmit: _forceApplyFilters,
                    // Just record the pick — the actual search only runs when the user
                    // taps the top bar's search icon (or presses Enter). Top-bar only;
                    // mobile filters still auto-apply as before.
                    onLocationChanged: _filterState.setLocationSilently,
                    locations: _filterState.locations,
                    isLoadingLocations: _filterState.isLoadingLocations,
                  ),
                  if (!isMobile) FilterDropdown(filterState: _filterState),
                  const Divider(height: 1, color: Color(0xFFE0E0E0)),

                  // Mobile search + filter bar stays mounted regardless of
                  // job-loading state so the field never loses focus mid-type.
                  if (isMobile)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: _MobileSearchField(
                              initialQuery: _filterState.searchQuery,
                              onChanged: _filterState.setSearchQuery,
                              onSubmit: _forceApplyFilters,
                            ),
                          ),
                          const SizedBox(width: 10),
                          _buildMobileFilterButton(context),
                        ],
                      ),
                    ),

                  Expanded(
                    child: _jobsLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _error != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.error_outline_rounded,
                                    size: 42,
                                    color: Colors.red.shade300,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _error!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: _loadJobs,
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Retry'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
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
                                        job:
                                            _jobs[_selectedIndex.clamp(
                                              0,
                                              _jobs.length - 1,
                                            )],
                                        isLoggedIn: isLoggedIn,
                                        onRequireSignIn: _goToSignIn,
                                      )
                                    : Center(
                                        child: Text(
                                          'No jobs available',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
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
// Small reusable filter chip used in the mobile filter sheet
// ---------------------------------------------------------------------------
class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelected,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.black26,
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mobile search field — owns its own controller so it never gets rebuilt
// away mid-typing. Debounced upstream via FilterState listener.
// ---------------------------------------------------------------------------
class _MobileSearchField extends StatefulWidget {
  final String initialQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  const _MobileSearchField({
    required this.initialQuery,
    required this.onChanged,
    required this.onSubmit,
  });

  @override
  State<_MobileSearchField> createState() => _MobileSearchFieldState();
}

class _MobileSearchFieldState extends State<_MobileSearchField> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void didUpdateWidget(covariant _MobileSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only sync from outside (e.g. "Clear All") when the field isn't focused,
    // so we never fight the user's cursor while they're typing.
    if (!_focusNode.hasFocus && widget.initialQuery != _controller.text) {
      _controller.text = widget.initialQuery;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search jobs or companies...',
          hintStyle: const TextStyle(color: Colors.black45, fontSize: 14.5),
          border: InputBorder.none,
          isDense: true,
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Colors.grey,
            size: 22,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: Colors.grey,
                ),
                onPressed: () {
                  _controller.clear();
                  widget.onChanged('');
                  widget.onSubmit();
                },
              );
            },
          ),
        ),
        style: const TextStyle(fontSize: 14.5, color: Colors.black87),
        onChanged: widget.onChanged,
        onSubmitted: (_) => widget.onSubmit(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar: logo, search fields, auth-aware actions
// ---------------------------------------------------------------------------
class _TopBar extends StatefulWidget {
  final dynamic user;
  final bool isLoggedIn;
  final bool isMobile;
  final VoidCallback onLogout;
  final VoidCallback onSignIn;
  final VoidCallback onJoinNow;
  final VoidCallback onPostJob;
  final String searchQuery;
  final String selectedLocation;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchSubmit;
  final ValueChanged<String> onLocationChanged;
  final List<String> locations;
  final bool isLoadingLocations;

  const _TopBar({
    required this.user,
    required this.isLoggedIn,
    required this.isMobile,
    required this.onLogout,
    required this.onSignIn,
    required this.onJoinNow,
    required this.onPostJob,
    required this.searchQuery,
    required this.selectedLocation,
    required this.onSearchChanged,
    required this.onSearchSubmit,
    required this.onLocationChanged,
    required this.locations,
    this.isLoadingLocations = false,
  });

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  late final TextEditingController _searchController;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
  }

  @override
  void didUpdateWidget(covariant _TopBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_searchFocusNode.hasFocus &&
        widget.searchQuery != _searchController.text) {
      _searchController.text = widget.searchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  /// Pushes the currently typed text into FilterState and runs the search.
  /// This is the ONLY thing that should trigger a fetch from the top bar —
  /// typing or picking a location on their own must not.
  void _submitSearch() {
    widget.onSearchChanged(_searchController.text);
    widget.onSearchSubmit();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.isMobile ? 16 : 24,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const LogoWidget(),
          const SizedBox(width: 24),

          if (!widget.isMobile) ...[
            Expanded(
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6F9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE3E8EE)),
                ),
                alignment: Alignment.centerLeft,
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  textInputAction: TextInputAction.search,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: InputDecoration(
                    hintText: 'Search job titles or companies',
                    hintStyle: const TextStyle(
                      color: Colors.black45,
                      fontSize: 14.5,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    isCollapsed: true,
                    contentPadding: EdgeInsets.zero,
                    suffixIcon: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, value, _) {
                        if (value.text.isEmpty) return const SizedBox.shrink();
                        return IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            // Clearing is an explicit action, so apply it
                            // right away rather than waiting on the icon.
                            _submitSearch();
                          },
                        );
                      },
                    ),
                  ),
                  style: const TextStyle(fontSize: 14.5, color: Colors.black87),
                  // No onChanged here on purpose — typing must NOT trigger a
                  // search by itself. The clear "X" reacts to the controller
                  // directly via ValueListenableBuilder above, so the field
                  // stays responsive without pushing state to the parent.
                  onSubmitted: (_) => _submitSearch(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 220,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6F9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE3E8EE)),
                ),
                alignment: Alignment.centerLeft,
                child: LocationSearchField(
                  selectedLocation: widget.selectedLocation,
                  // Selecting/typing a location just records it in
                  // FilterState now — see onLocationChanged in HomeScreen.
                  // The fetch only happens when the search icon is tapped.
                  onLocationChanged: widget.onLocationChanged,
                  locations: widget.locations,
                  isLoading: widget.isLoadingLocations,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: _submitSearch,
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.search_rounded, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 24),
          ] else
            const Spacer(),

          // Auth-aware action area
          if (widget.isLoggedIn)
            _UserMenu(
              user: widget.user,
              onLogout: widget.onLogout,
              onPostJob: widget.onPostJob,
              onProfile: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProfileScreen()),
                );
              },
            )
          else ...[
            OutlinedButton(
              onPressed: widget.onSignIn,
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
            if (!widget.isMobile) ...[
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: widget.onJoinNow,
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

// ---------------------------------------------------------------------------
// User Menu
// ---------------------------------------------------------------------------
class _UserMenu extends StatelessWidget {
  final dynamic user;
  final VoidCallback onLogout;
  final VoidCallback onPostJob;
  final VoidCallback onProfile;

  const _UserMenu({
    required this.user,
    required this.onLogout,
    required this.onPostJob,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    final name = (user?.name ?? 'User') as String;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    final role = (user?.role ?? '').toString();
    final canPostJobs = role.isNotEmpty && role.toLowerCase() != 'candidate';

    return PopupMenuButton<String>(
      tooltip: 'Account',
      elevation: 4,
      offset: const Offset(0, 48),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      onSelected: (value) {
        switch (value) {
          case 'profile':
            onProfile();
            break;
          case 'post_job':
            onPostJob();
            break;
          case 'logout':
            onLogout();
            break;
        }
      },
      itemBuilder: (context) => [
        // Header — name + role, not selectable
        PopupMenuItem<String>(
          enabled: false,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    if (role.isNotEmpty)
                      Text(
                        role,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(height: 1),

        _menuItem(
          value: 'profile',
          icon: Icons.person_outline_rounded,
          label: 'Profile',
        ),

        if (canPostJobs)
          _menuItem(
            value: 'post_job',
            icon: Icons.post_add_rounded,
            label: 'Post a job',
          ),

        const PopupMenuDivider(height: 1),

        _menuItem(
          value: 'logout',
          icon: Icons.logout_rounded,
          label: 'Logout',
          color: Colors.red.shade600,
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: AppColors.primary,
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 100),
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem({
    required String value,
    required IconData icon,
    required String label,
    Color? color,
  }) {
    final itemColor = color ?? Colors.grey.shade800;
    return PopupMenuItem<String>(
      value: value,
      height: 42,
      child: Row(
        children: [
          Icon(icon, size: 18, color: itemColor),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: itemColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Job List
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Text(
            '${jobs.length} Job${jobs.length == 1 ? '' : 's'} Available',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade800,
            ),
          ),
        ),
        Expanded(
          child: jobs.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 40,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No jobs available at the moment',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  itemCount: jobs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final job = jobs[index];
                    final selected =
                        highlightSelection && index == selectedIndex;

                    final logoBg = _getColorFromString(job.company ?? '');
                    final logoText = job.company?.isNotEmpty ?? false
                        ? job.company![0].toUpperCase()
                        : 'J';

                    return Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => onSelect(index),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? AppColors.primary
                                  : const Color(0xFFEBEBEB),
                              width: selected ? 1.6 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 46,
                                height: 46,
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
                                    fontSize: 17,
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
                                    const SizedBox(height: 3),
                                    Text(
                                      job.company ?? 'Unknown Company',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      job.location ?? 'Location not specified',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        if (job.employmentType != null)
                                          _Tag(
                                            label: job.employmentType!,
                                            bg: const Color(0xFFE7F0FB),
                                            fg: const Color(0xFF0A66C2),
                                          ),
                                        if (job.workplaceType != null)
                                          _Tag(
                                            label: job.workplaceType!,
                                            bg: Colors.grey.shade200,
                                            fg: Colors.grey.shade700,
                                          ),
                                        if (job.hasSalary)
                                          _Tag(
                                            label: job.salaryRange,
                                            bg: const Color(0xFFE8F5E9),
                                            fg: const Color(0xFF2E7D32),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      job.timeAgo,
                                      style: const TextStyle(
                                        fontSize: 12.5,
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
// Job Detail Pane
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

  // Add this method inside the _JobDetailPane class
  void _showApplyDialog(BuildContext context, String? jobId) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Apply for job',
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, animation, secondaryAnimation) {
        final screenSize = MediaQuery.of(context).size;
        final isMobile = screenSize.width < 600;
        final dialogWidth = isMobile ? screenSize.width - 24 : 520.0;

        return Align(
          alignment: Alignment.topCenter,
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: EdgeInsets.only(
                top: isMobile ? 24 : 48,
                bottom: isMobile ? 24 : 48,
              ),
              width: dialogWidth,
              constraints: BoxConstraints(
                maxHeight: screenSize.height - (isMobile ? 48 : 96),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: ApplyJobScreen(jobId: jobId),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -0.12),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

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
            // ---- Header: logo + overflow menu ----
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: logoBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    logoText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  ),
                ),
                _OverflowMenu(
                  job: job,
                  isLoggedIn: isLoggedIn,
                  onRequireSignIn: onRequireSignIn,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ---- Title & subtitle ----
            Text(
              job.title ?? 'Untitled Position',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
                height: 1.25,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${job.company ?? 'Unknown Company'} · ${job.location ?? 'Location not specified'}',
              style: TextStyle(
                fontSize: 14.5,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),

            // ---- Meta tags ----
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  job.timeAgo,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF057642),
                    fontSize: 13,
                  ),
                ),
                if (job.openings != null)
                  _Tag(
                    label:
                        '${job.openings} opening${job.openings! > 1 ? 's' : ''}',
                    bg: const Color(0xFFEEF4FC),
                    fg: const Color(0xFF0A66C2),
                  ),
                if (job.employmentType != null)
                  _Tag(
                    label: job.employmentType!,
                    bg: const Color(0xFFF3F3F3),
                    fg: const Color(0xFF444444),
                  ),
                if (job.workplaceType != null)
                  _Tag(
                    label: job.workplaceType!,
                    bg: const Color(0xFFF3F3F3),
                    fg: const Color(0xFF444444),
                  ),
              ],
            ),

            // ---- Skills ----
            if (job.skills != null && job.skills!.isNotEmpty) ...[
              const SizedBox(height: 22),
              const _SectionLabel('Required Skills'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: job.skills!.map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD9E6F5)),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF0A66C2),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 24),

            // ---- Actions ----
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (isLoggedIn) {
                        _showApplyDialog(context, job.id?.toString());
                      } else {
                        // Show sign-in modal
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => const SignInModal(),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isLoggedIn ? 'Apply Now' : 'Sign in to apply',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.5,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.open_in_new_rounded, size: 15),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () => _handleSave(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1A1A1A),
                    side: BorderSide(color: Colors.grey.shade400, width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 13,
                    ),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ---- Salary ----
            if (job.hasSalary) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  border: Border.all(color: const Color(0xFFEAEAEA)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Salary Range',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job.salaryRange,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // ---- Description ----
            if (job.description != null && job.description!.isNotEmpty) ...[
              const _SectionLabel('About the Role'),
              const SizedBox(height: 10),
              Text(
                job.description!,
                style: TextStyle(
                  fontSize: 14.5,
                  color: Colors.grey.shade800,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 20),
            ],

            // ---- Deadline ----
            if (job.hasApplicationDeadline) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: job.isDeadlinePassed
                      ? const Color(0xFFFDF0F0)
                      : const Color(0xFFFFF7EC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: job.isDeadlinePassed
                        ? const Color(0xFFF3D3D3)
                        : const Color(0xFFF5E1BF),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      job.isDeadlinePassed
                          ? Icons.warning_rounded
                          : Icons.warning_amber_rounded,
                      size: 20,
                      color: job.isDeadlinePassed
                          ? const Color(0xFFB3261E)
                          : const Color(0xFFB26A00),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        job.isDeadlinePassed
                            ? 'Application deadline has passed (${_formatDate(job.applicationDeadline!)})'
                            : 'Application deadline: ${_formatDate(job.applicationDeadline!)}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: job.isDeadlinePassed
                              ? const Color(0xFFB3261E)
                              : const Color(0xFFB26A00),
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

  void _handleSave(BuildContext context) {
    if (!isLoggedIn) {
      onRequireSignIn();
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Job saved to your list')));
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

/// Small reusable section heading used across the pane.
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 16,
        color: Color(0xFF1A1A1A),
      ),
    );
  }
}

/// The three-dot overflow menu in the top bar.
/// Wire the redirects (Navigator.pushNamed, launchUrl, etc.) up to your
/// app's routing / URL-launching setup where noted below.
class _OverflowMenu extends StatelessWidget {
  final Job job;
  final bool isLoggedIn;
  final VoidCallback onRequireSignIn;

  const _OverflowMenu({
    required this.job,
    required this.isLoggedIn,
    required this.onRequireSignIn,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_horiz_rounded, color: Colors.grey.shade700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      onSelected: (value) => _handleSelection(context, value),
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'share',
          child: _MenuRow(icon: Icons.share_outlined, label: 'Share job'),
        ),
        PopupMenuItem(
          value: 'copy_link',
          child: _MenuRow(icon: Icons.link_rounded, label: 'Copy link'),
        ),
        PopupMenuItem(
          value: 'company',
          child: _MenuRow(
            icon: Icons.apartment_rounded,
            label: 'View company page',
          ),
        ),
        PopupMenuDivider(),
        PopupMenuItem(
          value: 'not_interested',
          child: _MenuRow(
            icon: Icons.visibility_off_outlined,
            label: 'Not interested',
          ),
        ),
        PopupMenuItem(
          value: 'report',
          child: _MenuRow(
            icon: Icons.flag_outlined,
            label: 'Report job',
            color: Color(0xFFB3261E),
          ),
        ),
      ],
    );
  }

  void _handleSelection(BuildContext context, String value) {
    switch (value) {
      case 'share':
        // TODO: hook up Share.share(job.shareUrl) or similar.
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Share sheet opened')));
        break;

      case 'copy_link':
        // TODO: Clipboard.setData(ClipboardData(text: job.shareUrl));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Link copied to clipboard')),
        );
        break;

      case 'company':
        // TODO: redirect to the company profile page/route, e.g.
        // Navigator.of(context).pushNamed('/company', arguments: job.companyId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Opening ${job.company ?? 'company'} page')),
        );
        break;

      case 'not_interested':
        if (!isLoggedIn) {
          onRequireSignIn();
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You won\'t see jobs like this as often'),
          ),
        );
        break;

      case 'report':
        if (!isLoggedIn) {
          onRequireSignIn();
          return;
        }
        // TODO: redirect to a report flow, e.g.
        // Navigator.of(context).pushNamed('/report-job', arguments: job.id);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Report submitted')));
        break;
    }
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _MenuRow({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: color ?? Colors.grey.shade700),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: color ?? const Color(0xFF1A1A1A),
          ),
        ),
      ],
    );
  }
}

/// Small pill-style tag used for meta info (opening count, employment type…).
class _Tag extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _Tag({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
