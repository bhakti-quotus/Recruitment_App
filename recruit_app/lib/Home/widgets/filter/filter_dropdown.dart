// lib/Home/widgets/filter/filter_dropdown.dart
import 'package:flutter/material.dart';
import 'package:recruit_app/Home/widgets/filter/filter_state.dart';
import 'package:recruit_app/Utils/Color/app_color.dart';

class FilterDropdown extends StatelessWidget {
  final FilterState filterState;

  const FilterDropdown({Key? key, required this.filterState}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: filterState,
      builder: (context, _) {
        return Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildDropdown(
                  label: 'Job type',
                  selectedValue: filterState.selectedJobType,
                  items: filterState.jobTypes,
                  onChanged: filterState.setJobType,
                ),
                const SizedBox(width: 10),
                _buildDropdown(
                  label: 'Experience level',
                  selectedValue: filterState.selectedExperienceLevel,
                  items: filterState.experienceLevels,
                  onChanged: filterState.setExperienceLevel,
                ),
                const SizedBox(width: 10),
                _buildDropdown(
                  label: filterState.isLoadingLocations
                      ? 'Loading...'
                      : 'Location',
                  selectedValue: filterState.selectedLocation,
                  items: filterState.locations,
                  onChanged: filterState.setLocation,
                ),
                const SizedBox(width: 10),
                _buildDropdown(
                  label: 'Workplace',
                  selectedValue: filterState.selectedWorkplaceType,
                  items: filterState.workplaceTypes,
                  onChanged: filterState.setWorkplaceType,
                ),
                const SizedBox(width: 10),
                _buildDropdown(
                  label: 'Salary',
                  selectedValue: filterState.selectedSalary,
                  items: filterState.salaryRanges,
                  onChanged: filterState.setSalary,
                ),
                const SizedBox(width: 10),
                if (filterState.activeFilterCount > 0)
                  _buildClearButton(filterState),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? selectedValue,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    final isActive =
        selectedValue != null &&
        selectedValue != 'Any location' &&
        selectedValue != 'Any salary' &&
        selectedValue != 'All';

    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFE7F0FB) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? AppColors.primary : const Color(0xFFD8DCE1),
          width: isActive ? 1.6 : 1.1,
        ),
      ),
      child: Theme(
        data: ThemeData(canvasColor: Colors.white),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedValue,
            hint: Text(
              label,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: isActive ? AppColors.primary : Colors.black54,
            ),
            style: TextStyle(
              color: isActive ? AppColors.primary : Colors.black87,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
            onChanged: onChanged,
            items: [
              DropdownMenuItem<String>(
                value: null,
                child: Text(
                  label, // Changed from 'Filters' to the actual label
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),

              ...items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                );
              }),
            ],
            borderRadius: BorderRadius.circular(10),
            elevation: 4,
          ),
        ),
      ),
    );
  }

  Widget _buildClearButton(FilterState filterState) {
    return Material(
      color: const Color(0xFFFFEBEE),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: filterState.clearFilters,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFCDD2), width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.close_rounded, size: 16, color: Colors.red),
              SizedBox(width: 4),
              Text(
                'Clear all',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
