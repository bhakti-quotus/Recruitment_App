// lib/Home/widgets/filter/location_search_field.dart
import 'package:flutter/material.dart';

class LocationSearchField extends StatefulWidget {
  final String selectedLocation;
  final ValueChanged<String> onLocationChanged;
  final List<String> locations;
  final bool isLoading;

  const LocationSearchField({
    super.key,
    required this.selectedLocation,
    required this.onLocationChanged,
    required this.locations,
    this.isLoading = false,
  });

  @override
  State<LocationSearchField> createState() => _LocationSearchFieldState();
}

class _LocationSearchFieldState extends State<LocationSearchField> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  String _display(String location) =>
      (location.isEmpty || location == 'Any location') ? '' : location;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: _display(widget.selectedLocation),
    );
  }

  @override
  void didUpdateWidget(covariant LocationSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Don't stomp on the user's typing — same fix as the search fields.
    if (!_focusNode.hasFocus &&
        widget.selectedLocation != oldWidget.selectedLocation) {
      _controller.text = _display(widget.selectedLocation);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _select(String location) {
    _controller.text = _display(location);
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
    widget.onLocationChanged(location);
    _focusNode.unfocus();
  }

  void _clear() {
    _controller.clear();
    widget.onLocationChanged('Any location');
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: _controller,
      focusNode: _focusNode,
      optionsBuilder: (TextEditingValue value) {
        final source = widget.locations.where((l) => l != 'Any location');
        if (value.text.isEmpty) return source;
        return source.where(
          (l) => l.toLowerCase().contains(value.text.toLowerCase()),
        );
      },
      displayStringForOption: (option) => option,
      onSelected: _select,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          textInputAction: TextInputAction.search,
          textAlignVertical: TextAlignVertical.center, // NEW
          decoration: InputDecoration(
            hintText: widget.isLoading ? 'Loading locations...' : 'Location',
            hintStyle: const TextStyle(color: Colors.black45, fontSize: 14.5),
            border: InputBorder.none,
            isDense: true,
            isCollapsed: true, // NEW
            contentPadding: EdgeInsets.zero, // NEW
            prefixIcon: const Icon(
              Icons.location_on_outlined,
              color: Colors.grey,
              size: 20,
            ),
            suffixIcon: widget.isLoading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, _) {
                      if (value.text.isEmpty) return const SizedBox.shrink();
                      return IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Colors.grey,
                        ),
                        onPressed: _clear,
                      );
                    },
                  ),
          ),
          style: const TextStyle(fontSize: 14.5, color: Colors.black87),
          onSubmitted: (text) {
            // Enter still records the pick (same as tapping a suggestion) —
            // it does NOT trigger the search itself; the icon does.
            if (text.isEmpty) {
              widget.onLocationChanged('Any location');
              return;
            }
            final match = widget.locations.firstWhere(
              (l) => l.toLowerCase() == text.toLowerCase(),
              orElse: () => text,
            );
            widget.onLocationChanged(match);
          },
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        if (options.isEmpty) return const SizedBox.shrink();
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260, minWidth: 220),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 6),
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options.elementAt(index);
                  return InkWell(
                    onTap: () => onSelected(option),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              option,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
