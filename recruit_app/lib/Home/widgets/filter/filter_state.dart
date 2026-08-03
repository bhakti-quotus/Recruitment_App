// lib/Home/widgets/filter/filter_state.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/Job/model/job_model.dart';

class FilterState extends ChangeNotifier {
  String? selectedJobType;
  String? selectedExperienceLevel;
  String? selectedSalary;
  String? selectedLocation;
  String? selectedWorkplaceType;
  String searchQuery = '';

  // Job type options from your data
  final List<String> jobTypes = [
    'Full-time',
    'Part-time',
    'Contract',
    'Temporary',
    'Volunteer',
  ];

  // Experience level options from your data
  final List<String> experienceLevels = [
    'Internship',
    'Entry level',
    'Associate',
    'Mid-Senior level',
    'Director',
  ];

  // Salary options
  final List<String> salaryRanges = [
    'Any salary',
    '\$0 - \$50,000',
    '\$50,000 - \$100,000',
    '\$100,000 - \$150,000',
    '\$150,000+',
  ];

  // Workplace type options (static)
  final List<String> workplaceTypes = ['All', 'On-site', 'Remote', 'Hybrid'];

  // Dynamic locations list
  List<String> _locations = ['Any location'];
  List<String> get locations => _locations;

  bool _isLoadingLocations = false;
  bool get isLoadingLocations => _isLoadingLocations;

  // Silent update - doesn't trigger listeners
  void updateLocationsSilently(List<Job> jobs) {
    final uniqueLocations =
        jobs
            .map((job) => job.location)
            .where((location) => location != null && location.isNotEmpty)
            .cast<String>()
            .toSet()
            .toList()
          ..sort();

    _locations = ['Any location', ...uniqueLocations];
    // Don't call notifyListeners()
  }

  // Regular update - triggers listeners
  void updateLocations(List<Job> jobs) {
    final uniqueLocations =
        jobs
            .map((job) => job.location)
            .where((location) => location != null && location.isNotEmpty)
            .cast<String>()
            .toSet()
            .toList()
          ..sort();

    _locations = ['Any location', ...uniqueLocations];
    notifyListeners();
  }

  // Update locations asynchronously with loading state
  Future<void> updateLocationsAsync(List<Job> jobs) async {
    _isLoadingLocations = true;
    notifyListeners();

    // Small delay to show loading state if needed
    await Future.delayed(const Duration(milliseconds: 100));

    final uniqueLocations =
        jobs
            .map((job) => job.location)
            .where((location) => location != null && location.isNotEmpty)
            .cast<String>()
            .toSet()
            .toList()
          ..sort();

    _locations = ['Any location', ...uniqueLocations];
    _isLoadingLocations = false;
    notifyListeners();
  }

  void setJobType(String? value) {
    selectedJobType = value;
    notifyListeners();
  }

  void setExperienceLevel(String? value) {
    selectedExperienceLevel = value;
    notifyListeners();
  }

  void setSalary(String? value) {
    selectedSalary = value;
    notifyListeners();
  }

  void setLocation(String? value) {
    selectedLocation = value;
    notifyListeners();
  }

  void setLocationSilently(String? value) {
    selectedLocation = value;
  }

  void setWorkplaceType(String? value) {
    selectedWorkplaceType = value;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    selectedJobType = null;
    selectedExperienceLevel = null;
    selectedSalary = null;
    selectedLocation = null;
    selectedWorkplaceType = null;
    searchQuery = '';
    notifyListeners();
  }

  // Get active filter count for badge
  int get activeFilterCount {
    int count = 0;
    if (selectedJobType != null) count++;
    if (selectedExperienceLevel != null) count++;
    if (selectedSalary != null && selectedSalary != 'Any salary') count++;
    if (selectedLocation != null && selectedLocation != 'Any location') count++;
    if (selectedWorkplaceType != null && selectedWorkplaceType != 'All')
      count++;
    if (searchQuery.isNotEmpty) count++;
    return count;
  }
}
