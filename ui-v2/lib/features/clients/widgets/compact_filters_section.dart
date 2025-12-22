import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../providers/filter_provider.dart';
import '../../../data/providers.dart';
import '../../../data/models.dart';
import '../../../services/segmentation_service.dart';
import '../../../shared/indian_currency_utils.dart';
import '../../../widgets/premium_dropdown.dart';

/// Comprehensive compact filters section with ALL original filters
/// Maintains functionality while optimizing vertical space usage
class CompactFiltersSection extends ConsumerStatefulWidget {
  const CompactFiltersSection({super.key});

  @override
  ConsumerState<CompactFiltersSection> createState() => _CompactFiltersSectionState();
}

class _CompactFiltersSectionState extends ConsumerState<CompactFiltersSection> {
  bool _isFilterExpanded = false;

  // Premium color palette
  static const Color primaryGold = Color(0xFFD8B04E);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFF8FAFC);
  static const Color subtleGrey = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Filter Header with Toggle and Reset Button
          Container(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isFilterExpanded = !_isFilterExpanded;
                      });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      children: [
                        Icon(Icons.filter_list, color: primaryGold, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Advanced Filters',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: deepBlue,
                          ),
                        ),
                        const Spacer(),
                        AnimatedRotation(
                          turns: _isFilterExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            color: deepBlue,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Reset Filters Button
                Consumer(
                  builder: (context, ref, _) {
                    final hasActiveFilters = ref.watch(hasActiveFiltersProvider);
                    return AnimatedOpacity(
                      opacity: hasActiveFilters ? 1.0 : 0.5,
                      duration: const Duration(milliseconds: 200),
                      child: InkWell(
                        onTap: hasActiveFilters ? () {
                          ref.read(filterProvider.notifier).resetFilters();
                        } : null,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: hasActiveFilters ? Colors.red.shade50 : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: hasActiveFilters ? Colors.red.shade200 : Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.refresh,
                                color: hasActiveFilters ? Colors.red.shade600 : Colors.grey.shade500,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Reset',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: hasActiveFilters ? Colors.red.shade600 : Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          // Collapsible Filter Content
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: _isFilterExpanded ? null : 0,
            child: _isFilterExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Risk Profile Chips
                        _buildRiskProfileChips(),
                        
                        const SizedBox(height: 12),
                        
                        // Filter Row 1: Age and SIP Range
                        Row(
                          children: [
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip('Age: ${filters.ageRange.start.round()}-${filters.ageRange.end.round()}', () => _showAgeRangeDialog());
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip('SIP: ₹${_formatIndianNumber((filters.sipRange.start * 1000).round().toString())}-₹${_formatIndianNumber((filters.sipRange.end * 1000).round().toString())}', () => _showSipRangeDialog());
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        
                        // Filter Row 2: AUM Range and Area
                        Row(
                          children: [
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip('AUM: ₹${_formatIndianNumber((filters.aumRange.start * 100000).round().toString())}L-₹${_formatIndianNumber((filters.aumRange.end * 100000).round().toString())}L', () => _showAumRangeDialog());
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                final filters = ref.watch(filterProvider);
                                return _buildFilterChip('Area: ${filters.selectedArea}', () => _showAreaDialog());
                              },
                            ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        
                        // Filter Row 3: Source and Sourced By
                        Row(
                          children: [
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip('Source: ${filters.selectedSource}', () => _showSourceDialog());
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip('Sourced By: ${filters.selectedSourcedBy}', () => _showSourcedByDialog());
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        
                               // Filter Row 4: Occupation and Segmentation
                               Row(
                                 children: [
                                   Expanded(
                                     child: Consumer(
                                       builder: (context, ref, _) {
                                         final filters = ref.watch(filterProvider);
                                         return _buildFilterChip(
                                           'Occupation: ${filters.selectedOccupations.isEmpty ? 'All' : filters.selectedOccupations.length == 1 ? filters.selectedOccupations.first : '${filters.selectedOccupations.length} selected'}',
                                           () => _showOccupationDialog()
                                         );
                                       },
                                     ),
                                   ),
                                   const SizedBox(width: 8),
                                   Expanded(
                                     child: Consumer(
                                       builder: (context, ref, _) {
                                       final filters = ref.watch(filterProvider);
                                       return _buildFilterChip(
                                         'Segmentation: ${filters.selectedSegmentations.isEmpty ? 'All' : filters.selectedSegmentations.join(', ')}',
                                         () => _showSegmentationDialog()
                                       );
                                     },
                                   ),
                                   ),
                                 ],
                               ),
                               const SizedBox(height: 8),

                               // Touchpoint Filter
                               _buildTouchpointDropdown(),
                               const SizedBox(height: 8),

                               // Prospect Clients Toggle
                               _buildProspectClientsToggle(),
                               const SizedBox(height: 8),

                               // Client Flag Filters
                               _buildClientFlagFilters(),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskProfileChips() {
    const riskProfiles = ['Conservative', 'Moderately Conservative', 'Moderate', 'Moderately Aggressive', 'Aggressive'];

    return Consumer(
      builder: (context, ref, _) {
        final filters = ref.watch(filterProvider);

        return Wrap(
          spacing: 6,
          runSpacing: 4,
          children: riskProfiles.map((profile) {
            final databaseValue = _getDatabaseRiskProfile(profile);
            final isSelected = filters.selectedRiskProfile == databaseValue;

            return FilterChip(
              label: Text(
                profile,
                style: TextStyle(
                  color: isSelected ? Colors.white : deepBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                ref.read(filterProvider.notifier).updateRiskProfile(
                  selected ? databaseValue : 'All'
                );
              },
              backgroundColor: Colors.white,
              selectedColor: primaryGold,
              checkmarkColor: Colors.white,
              side: BorderSide(
                color: isSelected ? primaryGold : subtleGrey.withOpacity(0.3),
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildFilterChip(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: primaryGold.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: primaryGold.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: deepBlue,
                  fontWeight: FontWeight.w500,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, color: deepBlue, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildTouchpointDropdown() {
    const touchpointOptions = [
      'All',
      'This Month',
      '3 Months',
      '6 Months',
    ];
    
    return Consumer(
      builder: (context, ref, _) {
        final filters = ref.watch(filterProvider);
        
        return PremiumDropdown<String>(
          value: filters.selectedTouchpointFilter,
          labelText: 'Last Touchpoint',
          items: touchpointOptions.map((String option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            );
          }).toList(),
          onChanged: (String? newValue) {
            ref.read(filterProvider.notifier).updateTouchpointFilter(newValue ?? 'All');
          },
        );
      },
    );
  }

  Widget _buildProspectClientsToggle() {
    return Consumer(
      builder: (context, ref, _) {
        final filters = ref.watch(filterProvider);
        
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: filters.showProspectClients ? Colors.blue.withOpacity(0.1) : Colors.grey.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: filters.showProspectClients ? Colors.blue.withOpacity(0.3) : Colors.grey.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.person_add,
                color: filters.showProspectClients ? Colors.blue.shade700 : Colors.grey.shade600,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Show System Prospect Clients',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: filters.showProspectClients ? Colors.blue.shade700 : Colors.grey.shade600,
                  ),
                ),
              ),
              Switch(
                value: filters.showProspectClients,
                onChanged: (value) {
                  ref.read(filterProvider.notifier).toggleProspectClients();
                },
                activeColor: Colors.blue,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeadcountCounter() {
    return Consumer(
      builder: (context, ref, _) {
        final clientsAsync = ref.watch(clientsProvider);
        final filters = ref.watch(filterProvider);
        
        return clientsAsync.when(
          data: (clients) {
            // Use the centralized filtered clients provider
            final filteredClients = ref.watch(filteredClientsProvider);
            
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF64748B).withOpacity(0.2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.people,
                    color: Color(0xFFD8B04E),
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${filteredClients.length}',
                    style: const TextStyle(
                      color: Color(0xFF1E3A8A),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF64748B).withOpacity(0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.people,
                  color: Color(0xFFD8B04E),
                  size: 14,
                ),
                const SizedBox(width: 4),
                const Text(
                  '...',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          error: (_, __) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF64748B).withOpacity(0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.people,
                  color: Color(0xFFD8B04E),
                  size: 14,
                ),
                const SizedBox(width: 4),
                const Text(
                  '0',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Dialog methods - fully functional implementations with proper visual feedback
  void _showAgeRangeDialog() {
    final notifier = ref.read(filterProvider.notifier);
    final currentFilters = ref.read(filterProvider);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        RangeValues currentRange = currentFilters.ageRange;
        bool useManualInput = true; // Move outside StatefulBuilder to persist
        
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            print('🔍 DIALOG BUILDER CALLED: useManualInput = $useManualInput');
            final minController = TextEditingController(text: currentRange.start.round().toString());
            final maxController = TextEditingController(text: currentRange.end.round().toString());
            
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.cake, color: primaryGold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Age Range Filter',
                    style: TextStyle(
                      color: deepBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Input Method Toggle
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            print('🔍 MANUAL INPUT BUTTON TAPPED: useManualInput = $useManualInput');
                            setState(() {
                              useManualInput = true;
                            });
                            print('🔍 AFTER SETSTATE: useManualInput = $useManualInput');
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: useManualInput ? primaryGold : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: useManualInput ? primaryGold : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              'Manual Input',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: useManualInput ? Colors.white : deepBlue,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            print('🔍 SLIDER BUTTON TAPPED: useManualInput = $useManualInput');
                            setState(() {
                              useManualInput = false;
                            });
                            print('🔍 AFTER SETSTATE: useManualInput = $useManualInput');
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: !useManualInput ? primaryGold : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: !useManualInput ? primaryGold : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              'Slider',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: !useManualInput ? Colors.white : deepBlue,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Manual Input Fields
                  if (useManualInput) ...[
                    // Debug print
                    Builder(
                      builder: (context) {
                        print('🔍 RENDERING MANUAL INPUT: useManualInput = $useManualInput');
                        return const SizedBox.shrink();
                      },
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: minController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Min Age',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            onChanged: (value) {
                              final minAge = int.tryParse(value) ?? 18;
                              if (minAge >= 18 && minAge <= 90) {
                                setState(() {
                                  currentRange = RangeValues(minAge.toDouble(), currentRange.end);
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: maxController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Max Age',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            onChanged: (value) {
                              final maxAge = int.tryParse(value) ?? 90;
                              if (maxAge >= 18 && maxAge <= 90) {
                                setState(() {
                                  currentRange = RangeValues(currentRange.start, maxAge.toDouble());
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  // Slider
                  if (!useManualInput) ...[
                    // Debug print
                    Builder(
                      builder: (context) {
                        print('🔍 RENDERING SLIDER: useManualInput = $useManualInput');
                        return const SizedBox.shrink();
                      },
                    ),
                    Text(
                      'Age Range: ${currentRange.start.round()} - ${currentRange.end.round()} years',
                      style: TextStyle(
                        color: deepBlue,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    RangeSlider(
                      values: currentRange,
                      min: 18,
                      max: 90,
                      divisions: 72,
                      activeColor: primaryGold,
                      inactiveColor: primaryGold.withOpacity(0.3),
                      onChanged: (RangeValues values) {
                        setState(() {
                          currentRange = values;
                          minController.text = values.start.round().toString();
                          maxController.text = values.end.round().toString();
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '18 years',
                          style: TextStyle(
                            color: subtleGrey,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '90 years',
                          style: TextStyle(
                            color: subtleGrey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: subtleGrey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    notifier.updateAgeRange(currentRange);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSipRangeDialog() {
    final notifier = ref.read(filterProvider.notifier);
    final currentFilters = ref.read(filterProvider);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        RangeValues currentRange = currentFilters.sipRange;
        bool useManualInput = true; // Move outside StatefulBuilder to persist
        
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            print('🔍 SIP DIALOG BUILDER CALLED: useManualInput = $useManualInput');
            final minController = TextEditingController(text: (currentRange.start * 1000).round().toString());
            final maxController = TextEditingController(text: (currentRange.end * 1000).round().toString());
            
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.trending_up, color: primaryGold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'SIP Range Filter',
                    style: TextStyle(
                      color: deepBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Input Method Toggle
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            print('🔍 MANUAL INPUT BUTTON TAPPED: useManualInput = $useManualInput');
                            setState(() {
                              useManualInput = true;
                            });
                            print('🔍 AFTER SETSTATE: useManualInput = $useManualInput');
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: useManualInput ? primaryGold : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: useManualInput ? primaryGold : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              'Manual Input',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: useManualInput ? Colors.white : deepBlue,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            print('🔍 SLIDER BUTTON TAPPED: useManualInput = $useManualInput');
                            setState(() {
                              useManualInput = false;
                            });
                            print('🔍 AFTER SETSTATE: useManualInput = $useManualInput');
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: !useManualInput ? primaryGold : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: !useManualInput ? primaryGold : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              'Slider',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: !useManualInput ? Colors.white : deepBlue,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Manual Input Fields
                  if (useManualInput) ...[
                    // Debug print
                    Builder(
                      builder: (context) {
                        print('🔍 RENDERING MANUAL INPUT: useManualInput = $useManualInput');
                        return const SizedBox.shrink();
                      },
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: minController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Min SIP (₹)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            onChanged: (value) {
                              final minSip = int.tryParse(value) ?? 0;
                              if (minSip >= 0 && minSip <= 100000) {
                                setState(() {
                                  currentRange = RangeValues((minSip / 1000).toDouble(), currentRange.end);
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: maxController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Max SIP (₹)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            onChanged: (value) {
                              final maxSip = int.tryParse(value) ?? 100000;
                              if (maxSip >= 0 && maxSip <= 100000) {
                                setState(() {
                                  currentRange = RangeValues(currentRange.start, (maxSip / 1000).toDouble());
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  // Slider
                  if (!useManualInput) ...[
                    // Debug print
                    Builder(
                      builder: (context) {
                        print('🔍 RENDERING SLIDER: useManualInput = $useManualInput');
                        return const SizedBox.shrink();
                      },
                    ),
                    Text(
                      'SIP Range: ₹${_formatIndianNumber((currentRange.start * 1000).round().toString())} - ₹${_formatIndianNumber((currentRange.end * 1000).round().toString())}',
                      style: TextStyle(
                        color: deepBlue,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    RangeSlider(
                      values: currentRange,
                      min: 0,
                      max: 100,
                      divisions: 100,
                      activeColor: primaryGold,
                      inactiveColor: primaryGold.withOpacity(0.3),
                      onChanged: (RangeValues values) {
                        setState(() {
                          currentRange = values;
                          minController.text = (values.start * 1000).round().toString();
                          maxController.text = (values.end * 1000).round().toString();
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₹0',
                          style: TextStyle(
                            color: subtleGrey,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '₹100,000',
                          style: TextStyle(
                            color: subtleGrey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: subtleGrey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    notifier.updateSipRange(currentRange);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAumRangeDialog() {
    final notifier = ref.read(filterProvider.notifier);
    final currentFilters = ref.read(filterProvider);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        RangeValues currentRange = currentFilters.aumRange;
        bool useManualInput = true; // Move outside StatefulBuilder to persist
        
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            print('🔍 AUM DIALOG BUILDER CALLED: useManualInput = $useManualInput');
            final minController = TextEditingController(text: (currentRange.start * 100000).round().toString());
            final maxController = TextEditingController(text: (currentRange.end * 100000).round().toString());
            
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.account_balance_wallet, color: primaryGold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'AUM Range Filter',
                    style: TextStyle(
                      color: deepBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Input Method Toggle
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            print('🔍 MANUAL INPUT BUTTON TAPPED: useManualInput = $useManualInput');
                            setState(() {
                              useManualInput = true;
                            });
                            print('🔍 AFTER SETSTATE: useManualInput = $useManualInput');
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: useManualInput ? primaryGold : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: useManualInput ? primaryGold : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              'Manual Input',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: useManualInput ? Colors.white : deepBlue,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            print('🔍 SLIDER BUTTON TAPPED: useManualInput = $useManualInput');
                            setState(() {
                              useManualInput = false;
                            });
                            print('🔍 AFTER SETSTATE: useManualInput = $useManualInput');
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            decoration: BoxDecoration(
                              color: !useManualInput ? primaryGold : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: !useManualInput ? primaryGold : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              'Slider',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: !useManualInput ? Colors.white : deepBlue,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Manual Input Fields
                  if (useManualInput) ...[
                    // Debug print
                    Builder(
                      builder: (context) {
                        print('🔍 RENDERING MANUAL INPUT: useManualInput = $useManualInput');
                        return const SizedBox.shrink();
                      },
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: minController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Min AUM (₹L)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            onChanged: (value) {
                              final minAum = int.tryParse(value) ?? 0;
                              if (minAum >= 0 && minAum <= 100000) {
                                setState(() {
                                  currentRange = RangeValues((minAum / 100000).toDouble(), currentRange.end);
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: maxController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Max AUM (₹L)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            onChanged: (value) {
                              final maxAum = int.tryParse(value) ?? 100000;
                              if (maxAum >= 0 && maxAum <= 100000) {
                                setState(() {
                                  currentRange = RangeValues(currentRange.start, (maxAum / 100000).toDouble());
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  // Slider
                  if (!useManualInput) ...[
                    // Debug print
                    Builder(
                      builder: (context) {
                        print('🔍 RENDERING SLIDER: useManualInput = $useManualInput');
                        return const SizedBox.shrink();
                      },
                    ),
                    Text(
                      'AUM Range: ₹${_formatIndianNumber((currentRange.start * 100000).round().toString())}L - ₹${_formatIndianNumber((currentRange.end * 100000).round().toString())}L',
                      style: TextStyle(
                        color: deepBlue,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    RangeSlider(
                      values: currentRange,
                      min: 0,
                      max: 1000,
                      divisions: 100,
                      activeColor: primaryGold,
                      inactiveColor: primaryGold.withOpacity(0.3),
                      onChanged: (RangeValues values) {
                        setState(() {
                          currentRange = values;
                          minController.text = (values.start * 100000).round().toString();
                          maxController.text = (values.end * 100000).round().toString();
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₹0L',
                          style: TextStyle(
                            color: subtleGrey,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '₹1000L',
                          style: TextStyle(
                            color: subtleGrey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: subtleGrey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    notifier.updateAumRange(currentRange);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAreaDialog() {
    final notifier = ref.read(filterProvider.notifier);
    final currentFilters = ref.read(filterProvider);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String selectedState = 'Maharashtra';
        String selectedCity = 'Mumbai';
        String selectedArea = currentFilters.selectedArea;
        
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            
            // Define comprehensive hierarchical area structure
            final areaStructure = {
              'Maharashtra': {
                'Mumbai': ['Andheri', 'Bandra', 'Borivali', 'Chembur', 'Dadar', 'Goregaon', 'Juhu', 'Kandivali', 'Malad', 'Powai', 'Thane', 'Vashi', 'Navi Mumbai', 'Kalyan', 'Dombivli'],
                'Pune': ['Baner', 'Hinjewadi', 'Koregaon Park', 'Magarpatta', 'Pimpri', 'Viman Nagar', 'Wakad', 'Hadapsar', 'Kothrud', 'Aundh'],
                'Nashik': ['CIDCO', 'Gangapur', 'Satpur', 'Upnagar', 'College Road', 'Canada Corner'],
                'Nagpur': ['Civil Lines', 'Dharampeth', 'Ramdaspeth', 'Sadar', 'Wardha Road', 'Amravati Road'],
                'Aurangabad': ['Cidco', 'Jalna Road', 'Paithan Gate', 'Station Road'],
                'Solapur': ['City Center', 'Railway Station', 'Airport Road'],
              },
              'Delhi': {
                'New Delhi': ['Connaught Place', 'Karol Bagh', 'Lajpat Nagar', 'Rajouri Garden', 'Saket', 'Greater Kailash', 'Defence Colony'],
                'Gurgaon': ['Cyber City', 'DLF Phase 1', 'DLF Phase 2', 'Sector 14', 'Sector 29', 'MG Road', 'Sohna Road'],
                'Noida': ['Sector 18', 'Sector 62', 'Sector 137', 'Greater Noida', 'Sector 15', 'Sector 63'],
                'Faridabad': ['Sector 15', 'Sector 16', 'Ballabhgarh', 'Nehru Ground'],
                'Ghaziabad': ['Raj Nagar', 'Vaishali', 'Indirapuram', 'Crossings Republik'],
              },
              'Karnataka': {
                'Bangalore': ['Electronic City', 'Indiranagar', 'Koramangala', 'MG Road', 'Whitefield', 'Marathahalli', 'HSR Layout', 'JP Nagar', 'BTM Layout'],
                'Mysore': ['Vijayanagar', 'Saraswathipuram', 'Kuvempunagar', 'Chamundi Hills', 'Nazarbad'],
                'Mangalore': ['Kadri', 'Bejai', 'Kankanady', 'Hampankatta'],
                'Hubli': ['Vidyanagar', 'Gandhi Nagar', 'Deshpande Nagar'],
              },
              'Tamil Nadu': {
                'Chennai': ['Anna Nagar', 'T. Nagar', 'Velachery', 'OMR', 'Porur', 'Adyar', 'Mylapore', 'Nungambakkam'],
                'Coimbatore': ['RS Puram', 'Saibaba Colony', 'Peelamedu', 'Gandhipuram', 'Race Course'],
                'Madurai': ['Anna Nagar', 'K.K. Nagar', 'Villapuram', 'Tallakulam'],
                'Salem': ['Hasthampatti', 'Suramangalam', 'Fairlands'],
              },
              'Gujarat': {
                'Ahmedabad': ['Bodakdev', 'Gota', 'Maninagar', 'Satellite', 'Vastrapur', 'Prahladnagar', 'Bopal'],
                'Surat': ['Adajan', 'Athwa', 'Katargam', 'Piplod', 'Vesu', 'Pal'],
                'Vadodara': ['Alkapuri', 'Akota', 'Gotri', 'Manjalpur'],
                'Rajkot': ['Kalavad Road', 'University Road', 'Gondal Road'],
              },
              'West Bengal': {
                'Kolkata': ['Salt Lake', 'New Town', 'Park Street', 'Ballygunge', 'Jadavpur', 'Garia', 'Behala'],
                'Howrah': ['Howrah Station', 'Liluah', 'Bally', 'Uluberia'],
                'Durgapur': ['City Center', 'Benachity', 'A-Zone'],
              },
              'Rajasthan': {
                'Jaipur': ['C-Scheme', 'Vaishali Nagar', 'Malviya Nagar', 'Bani Park', 'Civil Lines'],
                'Jodhpur': ['Sardarpura', 'Basni', 'Shastri Nagar'],
                'Udaipur': ['Fateh Sagar', 'Hiran Magri', 'Dudh Talai'],
              },
              'Uttar Pradesh': {
                'Lucknow': ['Gomti Nagar', 'Hazratganj', 'Aliganj', 'Indira Nagar'],
                'Kanpur': ['Civil Lines', 'Kakadeo', 'Swaroop Nagar'],
                'Agra': ['Tajganj', 'Civil Lines', 'Kamla Nagar'],
              },
              'Punjab': {
                'Chandigarh': ['Sector 17', 'Sector 35', 'Sector 22', 'Sector 34'],
                'Ludhiana': ['Model Town', 'Civil Lines', 'Sarabha Nagar'],
                'Amritsar': ['Lawrence Road', 'Basant Avenue', 'Rajinder Nagar'],
              },
              'Haryana': {
                'Chandigarh': ['Sector 17', 'Sector 35', 'Sector 22', 'Sector 34'],
                'Faridabad': ['Sector 15', 'Sector 16', 'Ballabhgarh'],
                'Gurgaon': ['Cyber City', 'DLF Phase 1', 'Sector 14', 'MG Road'],
              },
            };
            
            // Initialize with current selection or defaults
            if (selectedArea != 'All' && selectedArea.isNotEmpty) {
              // Try to find the state and city for the current area
              bool found = false;
              for (final state in areaStructure.keys) {
                for (final city in areaStructure[state]!.keys) {
                  if (areaStructure[state]![city]!.contains(selectedArea)) {
                    selectedState = state;
                    selectedCity = city;
                    found = true;
                    break;
                  }
                }
                if (found) break;
              }
            }
            
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.location_on, color: primaryGold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Area Filter',
                    style: TextStyle(
                      color: deepBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 500,
                child: Column(
                  children: [
                    // State Selection
                    PremiumDropdown<String>(
                      value: selectedState,
                      labelText: 'Select State',
                      items: areaStructure.keys.map((state) {
                        return DropdownMenuItem(
                          value: state,
                          child: Text(state),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        setState(() {
                          selectedState = value!;
                          selectedCity = areaStructure[selectedState]!.keys.first;
                          selectedArea = 'All';
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // City Selection
                    PremiumDropdown<String>(
                      value: selectedCity,
                      labelText: 'Select City',
                      items: areaStructure[selectedState]!.keys.map((city) {
                        return DropdownMenuItem(
                          value: city,
                          child: Text(city),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        setState(() {
                          selectedCity = value!;
                          selectedArea = 'All';
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Area Selection
                    Text(
                      'Select Area:',
                      style: TextStyle(
                        color: deepBlue,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: areaStructure[selectedState]![selectedCity]!.length + 1, // +1 for "All" option
                        itemBuilder: (context, index) {
                          String area;
                          if (index == 0) {
                            area = 'All';
                          } else {
                            area = areaStructure[selectedState]![selectedCity]![index - 1];
                          }
                          final isSelected = selectedArea == area;
                          
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedArea = area;
                              });
                            },
                            child: Container(
                              key: ValueKey(area),
                              margin: const EdgeInsets.symmetric(vertical: 2),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primaryGold.withOpacity(0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListTile(
                                dense: true,
                                leading: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? primaryGold
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? primaryGold
                                          : Colors.grey.shade400,
                                      width: 2,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : null,
                                ),
                                title: Text(
                                  area,
                                  style: TextStyle(
                                    color: isSelected ? primaryGold : deepBlue,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: subtleGrey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    notifier.updateArea(selectedArea);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSourceDialog() {
    final notifier = ref.read(filterProvider.notifier);
    final currentFilters = ref.read(filterProvider);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String selectedSource = currentFilters.selectedSource;
        
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            
            // Predefined lead sources
            final sources = [
              'All',
              'Website',
              'Social Media',
              'Referral',
              'Advertisement',
              'Cold Call',
              'Walk-in',
              'Event/Exhibition',
              'Email Campaign',
              'Direct Marketing',
              'Telemarketing',
              'Online Platform',
              'Bank Referral',
              'Insurance Company',
              'CA Referral',
              'Other Professional',
              'Google Ads',
              'Facebook Ads',
              'LinkedIn',
              'YouTube',
              'Instagram',
              'WhatsApp',
              'Newspaper',
              'Magazine',
              'Radio',
              'TV',
              'Other',
            ];
            
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.source, color: primaryGold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Source Filter',
                    style: TextStyle(
                      color: deepBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: ListView.builder(
                  itemCount: sources.length,
                  itemBuilder: (context, index) {
                    final source = sources[index];
                    final isSelected = selectedSource == source;
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedSource = source;
                        });
                      },
                      child: Container(
                        key: ValueKey(source),
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primaryGold.withOpacity(0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListTile(
                          dense: true,
                          leading: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? primaryGold
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? primaryGold
                                    : Colors.grey.shade400,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                : null,
                          ),
                          title: Text(
                            source,
                            style: TextStyle(
                              color: isSelected ? primaryGold : deepBlue,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: subtleGrey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    notifier.updateSource(selectedSource);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSourcedByDialog() {
    final notifier = ref.read(filterProvider.notifier);
    final currentFilters = ref.read(filterProvider);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String selectedSourcedBy = currentFilters.selectedSourcedBy;
        
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            
            // Predefined referral sources
            final sourcedByList = [
              'All',
              'Client Referral',
              'Family Referral',
              'Friend Referral',
              'Colleague Referral',
              'Social Media',
              'Website',
              'Advertisement',
              'Cold Call',
              'Walk-in',
              'Event/Exhibition',
              'Bank Referral',
              'Insurance Company',
              'CA Referral',
              'Other Professional',
              'Online Platform',
              'Direct Marketing',
              'Telemarketing',
              'Email Campaign',
              'Other',
            ];
            
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.person_pin, color: primaryGold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Sourced By Filter',
                    style: TextStyle(
                      color: deepBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: ListView.builder(
                  itemCount: sourcedByList.length,
                  itemBuilder: (context, index) {
                    final sourcedBy = sourcedByList[index];
                    final isSelected = selectedSourcedBy == sourcedBy;
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedSourcedBy = sourcedBy;
                        });
                      },
                      child: Container(
                        key: ValueKey(sourcedBy),
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primaryGold.withOpacity(0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListTile(
                          dense: true,
                          leading: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? primaryGold
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? primaryGold
                                    : Colors.grey.shade400,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                : null,
                          ),
                          title: Text(
                            sourcedBy,
                            style: TextStyle(
                              color: isSelected ? primaryGold : deepBlue,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: subtleGrey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    notifier.updateSourcedBy(selectedSourcedBy);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showOccupationDialog() {
    final notifier = ref.read(filterProvider.notifier);
    final currentFilters = ref.read(filterProvider);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        List<String> selectedOccupations = List.from(currentFilters.selectedOccupations);

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            final occupations = [
              'Business Owner',
              'Salaried Employee',
              'Government Employee',
              'Private Sector Employee',
              'Doctor',
              'Engineer',
              'Teacher/Professor',
              'Lawyer',
              'CA/Chartered Accountant',
              'Banker',
              'Insurance Agent',
              'Real Estate Agent',
              'Consultant',
              'Freelancer',
              'Retired',
              'Student',
              'Housewife',
              'Farmer',
              'Artist/Creative',
              'Sports Person',
              'Politician',
              'Media Professional',
              'IT Professional',
              'Healthcare Worker',
              'Other',
            ];

            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.work, color: primaryGold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Occupation Filter',
                    style: TextStyle(
                      color: deepBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select occupations:',
                          style: TextStyle(
                            color: deepBlue,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() => selectedOccupations.clear());
                          },
                          child: Text(
                            'Clear All',
                            style: TextStyle(color: Colors.red.shade600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: occupations.length,
                        itemBuilder: (context, index) {
                          final occupation = occupations[index];
                          final isSelected =
                              selectedOccupations.contains(occupation);

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  selectedOccupations.remove(occupation);
                                } else {
                                  selectedOccupations.add(occupation);
                                }
                              });
                            },
                            child: Container(
                              key: ValueKey(occupation),
                              margin: const EdgeInsets.symmetric(vertical: 2),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primaryGold.withOpacity(0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListTile(
                                dense: true,
                                leading: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? primaryGold
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? primaryGold
                                          : Colors.grey.shade400,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: isSelected
                                      ? const Icon(Icons.check,
                                          color: Colors.white, size: 16)
                                      : null,
                                ),
                                title: Text(
                                  occupation,
                                  style: TextStyle(
                                    color: isSelected ? primaryGold : deepBlue,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel', style: TextStyle(color: subtleGrey)),
                ),
                ElevatedButton(
                  onPressed: () {
                    notifier.updateOccupations(selectedOccupations);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSegmentationDialog() {
    final notifier = ref.read(filterProvider.notifier);
    final currentFilters = ref.read(filterProvider);
    final availableSegments = SegmentationService.getAvailableSegments();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        List<String> selectedSegmentations =
            List.from(currentFilters.selectedSegmentations);

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.category, color: primaryGold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Segmentation Filter',
                    style: TextStyle(
                      color: deepBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select client segments:',
                          style: TextStyle(
                            color: deepBlue,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() => selectedSegmentations.clear());
                          },
                          child: Text(
                            'Clear All',
                            style: TextStyle(color: Colors.red.shade600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: availableSegments.length,
                        itemBuilder: (context, index) {
                          final segmentation = availableSegments[index];
                          final isSelected =
                              selectedSegmentations.contains(segmentation);

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  selectedSegmentations.remove(segmentation);
                                } else {
                                  selectedSegmentations.add(segmentation);
                                }
                              });
                            },
                            child: Container(
                              key: ValueKey(segmentation),
                              margin: const EdgeInsets.symmetric(vertical: 2),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primaryGold.withOpacity(0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListTile(
                                dense: true,
                                leading: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? primaryGold
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? primaryGold
                                          : Colors.grey.shade400,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: isSelected
                                      ? const Icon(Icons.check,
                                          color: Colors.white, size: 16)
                                      : null,
                                ),
                                title: Text(
                                  segmentation,
                                  style: TextStyle(
                                    color: isSelected ? primaryGold : deepBlue,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),
                                subtitle: Text(
                                  _getSegmentDescription(segmentation),
                                  style: TextStyle(
                                    color: subtleGrey,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel', style: TextStyle(color: subtleGrey)),
                ),
                ElevatedButton(
                  onPressed: () {
                    notifier.updateSegmentations(selectedSegmentations);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _getDatabaseRiskProfile(String displayName) {
    // Always convert to lowercase since database enum only accepts lowercase
    final normalized = displayName.toLowerCase().trim();
    
    switch (normalized) {
      case 'conservative':
        return 'conservative';
      case 'moderately conservative':
        return 'moderately conservative';
      case 'moderate':
        return 'moderate';
      case 'moderately aggressive':
        return 'moderately aggressive';
      case 'aggressive':
        return 'aggressive';
      default:
        return normalized; // Return lowercase version
    }
  }

  /// Format number with Indian comma system
  /// Indian numbering system: first comma after 3 digits from right, then every 2 digits
  /// Examples: 1,23,456 or 1,23,45,678
  String _formatIndianNumber(String number) {
    if (number.length <= 3) return number;
    
    // Reverse the string to work from right to left
    String reversed = number.split('').reversed.join('');
    List<String> parts = [];
    
    // Take first 3 digits
    parts.add(reversed.substring(0, 3));
    
    // Take remaining digits in groups of 2
    for (int i = 3; i < reversed.length; i += 2) {
      int end = (i + 2 <= reversed.length) ? i + 2 : reversed.length;
      parts.add(reversed.substring(i, end));
    }
    
    // Join with commas and reverse back
    String result = parts.join(',');
    return result.split('').reversed.join('');
  }

  /// Get segment description for UI display
  String _getSegmentDescription(String segment) {
    switch (segment) {
      case 'No Goals':
        return 'Clients without any financial goals';
      case 'No Touchpoints':
        return 'Clients with no recorded interactions';
      case 'Referral':
        return 'Clients acquired through referrals';
      case 'High Value':
        return 'Clients with high AUM (10L+) or SIP (10K+)';
      case 'New Client':
        return 'Recently added clients (within 30 days)';
      case 'At Risk':
        return 'Clients with no touchpoints in 90+ days';
      case 'Engaged':
        return 'Clients with recent activity (within 30 days)';
      default:
        return 'Client segment';
    }
  }

  // SIP Ratio Filter Dialog
  void _showSipRatioDialog() {
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final notifier = ref.read(filterProvider.notifier);
          final currentFilters = ref.watch(filterProvider);
          
          return AlertDialog(
            title: const Text('SIP Ratio Filter'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Select SIP ratio filter:'),
                const SizedBox(height: 16),
                _buildRatioOption(
                  'All',
                  currentFilters.sipRatioFilter == 'All',
                  () {
                    notifier.updateSipRatioFilter('All');
                    Navigator.of(context).pop();
                  },
                ),
                _buildRatioOption(
                  'Top 20%',
                  currentFilters.sipRatioFilter == 'Top20',
                  () {
                    notifier.updateSipRatioFilter('Top20');
                    Navigator.of(context).pop();
                  },
                ),
                _buildRatioOption(
                  'Rest 80%',
                  currentFilters.sipRatioFilter == 'Rest80',
                  () {
                    notifier.updateSipRatioFilter('Rest80');
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // AUM Ratio Filter Dialog
  void _showAumRatioDialog() {
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final notifier = ref.read(filterProvider.notifier);
          final currentFilters = ref.watch(filterProvider);
          
          return AlertDialog(
            title: const Text('AUM Ratio Filter'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Select AUM ratio filter:'),
                const SizedBox(height: 16),
                _buildRatioOption(
                  'All',
                  currentFilters.aumRatioFilter == 'All',
                  () {
                    notifier.updateAumRatioFilter('All');
                    Navigator.of(context).pop();
                  },
                ),
                _buildRatioOption(
                  'Top 20%',
                  currentFilters.aumRatioFilter == 'Top20',
                  () {
                    notifier.updateAumRatioFilter('Top20');
                    Navigator.of(context).pop();
                  },
                ),
                _buildRatioOption(
                  'Rest 80%',
                  currentFilters.aumRatioFilter == 'Rest80',
                  () {
                    notifier.updateAumRatioFilter('Rest80');
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Helper widget for ratio filter options
  Widget _buildRatioOption(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD4AF37).withOpacity(0.1) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFFD4AF37) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? const Color(0xFFD4AF37) : Colors.transparent,
                border: Border.all(
                  color: isSelected ? const Color(0xFFD4AF37) : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? const Color(0xFF1E3A8A) : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SIP Analysis Dialog
  void _showSipAnalysisDialog() {
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final clientsAsync = ref.watch(clientsProvider);
          
          return clientsAsync.when(
            data: (clients) => _buildRatioAnalysisDialog(
              context: context,
              title: '80-20 Ratio Analysis',
              subtitle: 'SIP Analysis',
              clients: clients,
              valueExtractor: (client) => client.sipAmount ?? 0,
              valueFormatter: (value) => _formatCurrency(value),
              valueLabel: 'SIP',
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Center(child: Text('Error loading clients')),
          );
        },
      ),
    );
  }

  // AUM Analysis Dialog
  void _showAumAnalysisDialog() {
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final clientsAsync = ref.watch(clientsProvider);
          
          return clientsAsync.when(
            data: (clients) => _buildRatioAnalysisDialog(
              context: context,
              title: '80-20 Ratio Analysis',
              subtitle: 'AUM Analysis',
              clients: clients,
              valueExtractor: (client) => client.aum ?? 0,
              valueFormatter: (value) => _formatCurrency(value),
              valueLabel: 'AUM',
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Center(child: Text('Error loading clients')),
          );
        },
      ),
    );
  }

  // Generic Ratio Analysis Dialog Builder
  Widget _buildRatioAnalysisDialog({
    required BuildContext context,
    required String title,
    required String subtitle,
    required List<Client> clients,
    required double Function(Client) valueExtractor,
    required String Function(double) valueFormatter,
    required String valueLabel,
  }) {
    // Get clients with valid values
    final clientsWithValue = clients.where((c) => valueExtractor(c) > 0).toList();
    if (clientsWithValue.isEmpty) {
      return AlertDialog(
        title: Text(title),
        content: Text('No clients with valid $valueLabel data found.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    }

    // Sort by value (descending)
    clientsWithValue.sort((a, b) => valueExtractor(b).compareTo(valueExtractor(a)));

    // Calculate top 20%
    final top20Count = (clientsWithValue.length * 0.2).ceil();
    final top20Clients = clientsWithValue.take(top20Count).toList();

    // Calculate totals
    final totalValue = clientsWithValue.fold<double>(0, (sum, client) => sum + valueExtractor(client));
    final top20Value = top20Clients.fold<double>(0, (sum, client) => sum + valueExtractor(client));
    final top20Percentage = totalValue > 0 ? (top20Value / totalValue) * 100 : 0;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF1E3A8A),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.trending_up,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Top $top20Count clients (${top20Percentage.toStringAsFixed(1)}% of $valueLabel)',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // Summary Section
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      '${valueFormatter(top20Value)}',
                      '$valueLabel from Top 20%',
                      const Color(0xFF1E3A8A),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildSummaryCard(
                      '${top20Percentage.toStringAsFixed(1)}%',
                      'of Total $valueLabel',
                      const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ),
            
            // Client List Section
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Top 20% Clients',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                        itemCount: top20Clients.length,
                        itemBuilder: (context, index) {
                          final client = top20Clients[index];
                          final value = valueExtractor(client);
                          final percentage = totalValue > 0 ? (value / totalValue) * 100 : 0;
                          
                          return _buildClientListItem(
                            index + 1,
                            client,
                            valueFormatter(value),
                            percentage.toDouble(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Summary Card Widget
  Widget _buildSummaryCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // Client List Item Widget
  Widget _buildClientListItem(int rank, Client client, String value, double percentage) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Rank Circle
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFD4AF37),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // Client Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  client.name.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  client.panNumber?.isNotEmpty == true ? client.panNumber! : 'No PAN',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          
          // Value Info
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF1E3A8A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Client Flag Filters
  Widget _buildClientFlagFilters() {
    return Consumer(
      builder: (context, ref, _) {
        final filters = ref.watch(filterProvider);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Client Flags',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _buildClientFlagChip(
                  'Zero SIP',
                  filters.showZeroSipClients,
                  () {
                    ref.read(filterProvider.notifier).toggleZeroSipClients();
                  },
                ),
                _buildClientFlagChip(
                  'Zero AUM',
                  filters.showZeroAumClients,
                  () {
                    ref.read(filterProvider.notifier).toggleZeroAumClients();
                  },
                ),
                _buildClientFlagChip(
                  'No Goals',
                  filters.showNoGoalsClients,
                  () {
                    ref.read(filterProvider.notifier).toggleNoGoalsClients();
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // Client Flag Chip
  Widget _buildClientFlagChip(String label, bool isSelected, VoidCallback onTap) {
    Color backgroundColor;
    Color textColor;
    Color borderColor;

    if (label == 'Zero SIP') {
      backgroundColor = isSelected ? const Color(0xFFEF4444).withOpacity(0.1) : const Color(0xFFEF4444).withOpacity(0.05);
      textColor = isSelected ? const Color(0xFFEF4444) : const Color(0xFFEF4444).withOpacity(0.7);
      borderColor = const Color(0xFFEF4444).withOpacity(0.3);
    } else if (label == 'Zero AUM') {
      backgroundColor = isSelected ? const Color(0xFFF59E0B).withOpacity(0.1) : const Color(0xFFF59E0B).withOpacity(0.05);
      textColor = isSelected ? const Color(0xFFF59E0B) : const Color(0xFFF59E0B).withOpacity(0.7);
      borderColor = const Color(0xFFF59E0B).withOpacity(0.3);
    } else { // No Goals
      backgroundColor = isSelected ? const Color(0xFF8B5CF6).withOpacity(0.1) : const Color(0xFF8B5CF6).withOpacity(0.05);
      textColor = isSelected ? const Color(0xFF8B5CF6) : const Color(0xFF8B5CF6).withOpacity(0.7);
      borderColor = const Color(0xFF8B5CF6).withOpacity(0.3);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // Currency Formatter
  String _formatCurrency(double value) {
    if (value >= 10000000) {
      return '₹${(value / 10000000).toStringAsFixed(1)}Cr';
    } else if (value >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(1)}L';
    } else {
      // Use Indian comma system (no K suffix)
      return IndianCurrencyUtils.formatCurrencyFull(value);
    }
  }

}