import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../entities/location_entity.dart';

class RegionSelectionList extends StatefulWidget {
  const RegionSelectionList({
    super.key,
    required this.locations,
    required this.isSelected,
  });
  final ValueNotifier<List<LocationEntity>> locations;
  final ValueNotifier<List<bool>> isSelected;

  @override
  State<RegionSelectionList> createState() => _RegionSelectionListState();
}

class _RegionSelectionListState extends State<RegionSelectionList> {
  ValueNotifier<List<LocationEntity>> filteredLocations = ValueNotifier([]);
  ValueNotifier<List<bool>> filteredSelections = ValueNotifier([]);
  TextEditingController searchedValue = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    filteredLocations.value = widget.locations.value;
    initFilteredSelections();
    filteredLocations.addListener(initFilteredSelections);
  }

  @override
  void dispose() {
    searchedValue.dispose();
    filteredLocations.dispose();
    super.dispose();
  }

  void initFilteredSelections() {
    filteredSelections.value = List<bool>.generate(
      filteredLocations.value.length,
      (index) {
        final location = filteredLocations.value[index];
        final originalIndex = widget.locations.value.indexOf(location);
        return widget.isSelected.value[originalIndex];
      },
      growable: true,
    );
  }

  void filterLocations() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (searchedValue.text.contains('/')) {
        filterBySlashes(searchedValue.text);
        return;
      }
      filteredLocations.value = widget.locations.value.where((location) {
        final value = searchedValue.text.toLowerCase().trim();
        final region = location.regionName?.toLowerCase() ?? '';
        final shelf = location.shelf?.toLowerCase() ?? '';
        final rack = location.rack?.toLowerCase() ?? '';
        return region.contains(value) ||
            shelf.contains(value) ||
            rack.contains(value);
      }).toList();
    });
  }

  void filterBySlashes(String input) {
    final parts = input.split('/');
    if (parts.length < 2) return;
    if (parts.length == 2) {
      final firstPart = parts[0].toLowerCase().trim();
      final secondPart = parts[1].toLowerCase().trim();
      filteredLocations.value = widget.locations.value.where((location) {
        final region = location.regionName?.toLowerCase() ?? '';
        final shelf = location.shelf?.toLowerCase() ?? '';
        final rack = location.rack?.toLowerCase() ?? '';
        final firstMatched =
            region.contains(firstPart) || shelf.contains(secondPart);
        final secondMatched =
            shelf.contains(firstPart) || rack.contains(secondPart);
        final thirdMatched =
            region.contains(firstPart) || rack.contains(secondPart);
        return firstMatched && secondMatched && thirdMatched;
      }).toList();
      return;
    }
    if (parts.length >= 3) {
      final firstPart = parts[0].toLowerCase().trim();
      final secondPart = parts[1].toLowerCase().trim();
      final thirdPart = parts[2].toLowerCase().trim();
      filteredLocations.value = widget.locations.value.where((location) {
        final region = location.regionName?.toLowerCase() ?? '';
        final shelf = location.shelf?.toLowerCase() ?? '';
        final rack = location.rack?.toLowerCase() ?? '';
        return region.contains(firstPart) &&
            shelf.contains(secondPart) &&
            rack.contains(thirdPart);
      }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Column(
        spacing: 8,
        children: [
          // Search fields
          TextField(
            controller: searchedValue,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              labelText: 'Tìm Khu Vực / Quầy / Kệ',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: ValueListenableBuilder(
                valueListenable: searchedValue,
                builder: (context, value, child) {
                  if (value.text.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      searchedValue.clear();
                      filterLocations();
                    },
                  );
                },
              ),
            ),
            onChanged: (value) {
              filterLocations();
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: size.width / 2 - 50),
                child: ValueListenableBuilder(
                  valueListenable: filteredLocations,
                  builder: (context, locations, child) {
                    return ValueListenableBuilder(
                      valueListenable: filteredSelections,
                      builder: (context, value, child) {
                        return DataTable(
                          headingTextStyle: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          checkboxHorizontalMargin: 8,
                          columnSpacing: 12,
                          border: TableBorder.symmetric(
                            outside: BorderSide(
                              color: Theme.of(context).dividerColor,
                            ),
                            inside: BorderSide(
                              color: Theme.of(context).dividerColor,
                            ),
                          ),
                          onSelectAll: (value) {
                            final originalLocations = widget.locations.value;
                            filteredSelections.value = filteredSelections.value
                                .asMap()
                                .entries
                                .map((e) => value ?? false)
                                .toList();
                            for (
                              var i = 0;
                              i < filteredLocations.value.length;
                              i++
                            ) {
                              final location = filteredLocations.value[i];
                              final originalIndex = originalLocations.indexOf(
                                location,
                              );
                              if (originalIndex != -1) {
                                widget.isSelected.value = widget
                                    .isSelected
                                    .value
                                    .asMap()
                                    .entries
                                    .map((e) {
                                      if (e.key == originalIndex) {
                                        return value ?? false;
                                      }
                                      return e.value;
                                    })
                                    .toList();
                              }
                            }
                          },
                          headingRowColor: WidgetStateProperty.resolveWith<Color?>((
                            Set<WidgetState> states,
                          ) {
                            if (states.contains(WidgetState.selected)) {
                              return Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.08);
                            }
                            return null; // Use default value for other states and odd rows.
                          }),
                          horizontalMargin: 4,
                          columns: [
                            DataColumn(
                              columnWidth: FlexColumnWidth(2),
                              label: Text('Khu Vực'),
                            ),
                            DataColumn(
                              columnWidth: FlexColumnWidth(1),
                              label: Expanded(child: Text('Quầy')),
                            ),
                            DataColumn(
                              columnWidth: FlexColumnWidth(1),
                              label: Text('Kệ'),
                            ),
                          ],
                          rows: locations.asMap().entries.map((entry) {
                            final location = entry.value;
                            final index = entry.key;
                            return DataRow(
                              color: WidgetStateColor.resolveWith((states) {
                                if (states.contains(WidgetState.selected)) {
                                  return Theme.of(
                                    context,
                                  ).colorScheme.primary.withValues(alpha: 0.2);
                                }
                                if (states.contains(WidgetState.hovered)) {
                                  return Theme.of(
                                    context,
                                  ).colorScheme.primary.withValues(alpha: 0.08);
                                }
                                if (index.isEven) {
                                  return Colors.grey.withValues(alpha: 0.1);
                                }
                                return Colors.transparent;
                              }),
                              cells: [
                                DataCell(Text(location.regionName ?? '')),
                                DataCell(Text(location.shelf ?? '')),
                                DataCell(Text(location.rack ?? '')),
                              ],
                              selected: value[index],
                              onSelectChanged: (selected) {
                                final originalIndex = widget.locations.value
                                    .indexOf(location);
                                widget.isSelected.value = widget
                                    .isSelected
                                    .value
                                    .asMap()
                                    .entries
                                    .map((e) {
                                      if (e.key == originalIndex) {
                                        return selected ?? false;
                                      }
                                      return e.value;
                                    })
                                    .toList();
                                filteredSelections.value = filteredSelections
                                    .value
                                    .asMap()
                                    .entries
                                    .map((e) {
                                      if (e.key == index) {
                                        return selected ?? false;
                                      }
                                      return e.value;
                                    })
                                    .toList();
                              },
                            );
                          }).toList(),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
