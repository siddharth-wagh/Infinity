import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

// Filter state model
class FilterState {
  final String searchQuery;
  final String selectedRiskProfile;
  final RangeValues ageRange;
  final RangeValues sipRange;
  final RangeValues aumRange;
  final String selectedArea;
  final String selectedSource;
  final String selectedSourcedBy;
  final bool showOnlyClientsWithoutGoals;
  final String selectedTouchpointFilter;
  final List<String> selectedSegmentations;
  final String selectedOccupation; // legacy single-select for backward compatibility
  final List<String> selectedOccupations; // new multi-select occupation filter
  final bool showProspectClients; // toggle to show/hide system prospect clients
  final String sipRatioFilter; // 'All', 'Top20', 'Rest80'
  final String aumRatioFilter; // 'All', 'Top20', 'Rest80'
  // Client flag filters
  final bool showZeroSipClients;
  final bool showZeroAumClients;
  final bool showNoGoalsClients;

  const FilterState({
    this.searchQuery = '',
    this.selectedRiskProfile = 'All',
    this.ageRange = const RangeValues(0, 100),
    this.sipRange = const RangeValues(0, 1000),
    this.aumRange = const RangeValues(0, 10000),
    this.selectedArea = 'All',
    this.selectedSource = 'All',
    this.selectedSourcedBy = 'All',
    this.showOnlyClientsWithoutGoals = false,
    this.selectedTouchpointFilter = 'All',
    this.selectedSegmentations = const [],
    this.selectedOccupation = 'All',
    this.selectedOccupations = const [],
    this.showProspectClients = true,
    this.sipRatioFilter = 'All',
    this.aumRatioFilter = 'All',
    this.showZeroSipClients = false,
    this.showZeroAumClients = false,
    this.showNoGoalsClients = false,
  });

  FilterState copyWith({
    String? searchQuery,
    String? selectedRiskProfile,
    RangeValues? ageRange,
    RangeValues? sipRange,
    RangeValues? aumRange,
    String? selectedArea,
    String? selectedSource,
    String? selectedSourcedBy,
    bool? showOnlyClientsWithoutGoals,
    String? selectedTouchpointFilter,
    List<String>? selectedSegmentations,
    String? selectedOccupation,
    List<String>? selectedOccupations,
    bool? showProspectClients,
    String? sipRatioFilter,
    String? aumRatioFilter,
    bool? showZeroSipClients,
    bool? showZeroAumClients,
    bool? showNoGoalsClients,
  }) {
    return FilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedRiskProfile: selectedRiskProfile ?? this.selectedRiskProfile,
      ageRange: ageRange ?? this.ageRange,
      sipRange: sipRange ?? this.sipRange,
      aumRange: aumRange ?? this.aumRange,
      selectedArea: selectedArea ?? this.selectedArea,
      selectedSource: selectedSource ?? this.selectedSource,
      selectedSourcedBy: selectedSourcedBy ?? this.selectedSourcedBy,
      showOnlyClientsWithoutGoals: showOnlyClientsWithoutGoals ?? this.showOnlyClientsWithoutGoals,
      selectedTouchpointFilter: selectedTouchpointFilter ?? this.selectedTouchpointFilter,
      selectedSegmentations: selectedSegmentations ?? this.selectedSegmentations,
      selectedOccupation: selectedOccupation ?? this.selectedOccupation,
      selectedOccupations: selectedOccupations ?? this.selectedOccupations,
      showProspectClients: showProspectClients ?? this.showProspectClients,
      sipRatioFilter: sipRatioFilter ?? this.sipRatioFilter,
      aumRatioFilter: aumRatioFilter ?? this.aumRatioFilter,
      showZeroSipClients: showZeroSipClients ?? this.showZeroSipClients,
      showZeroAumClients: showZeroAumClients ?? this.showZeroAumClients,
      showNoGoalsClients: showNoGoalsClients ?? this.showNoGoalsClients,
    );
  }

  // Check if any filters are active (not default values)
  bool get hasActiveFilters {
    return searchQuery.isNotEmpty ||
        selectedRiskProfile != 'All' ||
        ageRange.start != 0 || ageRange.end != 100 ||
        sipRange.start != 0 || sipRange.end != 1000 ||
        aumRange.start != 0 || aumRange.end != 10000 ||
        selectedArea != 'All' ||
        selectedSource != 'All' ||
        selectedSourcedBy != 'All' ||
        showOnlyClientsWithoutGoals ||
        selectedTouchpointFilter != 'All' ||
        selectedSegmentations.isNotEmpty ||
        selectedOccupation != 'All' ||
        selectedOccupations.isNotEmpty ||
        !showProspectClients ||
        sipRatioFilter != 'All' ||
        aumRatioFilter != 'All' ||
        showZeroSipClients ||
        showZeroAumClients ||
        showNoGoalsClients;
  }

  // Reset all filters to default values
  FilterState reset() {
    return const FilterState();
  }
}

// Filter state notifier
class FilterStateNotifier extends StateNotifier<FilterState> {
  FilterStateNotifier() : super(const FilterState());

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void updateRiskProfile(String profile) {
    print('🔍 RISK PROFILE UPDATE: $profile');
    state = state.copyWith(selectedRiskProfile: profile);
    print('🔍 RISK PROFILE STATE: ${state.selectedRiskProfile}');
  }

  void updateAgeRange(RangeValues range) {
    state = state.copyWith(ageRange: range);
  }

  void updateSipRange(RangeValues range) {
    state = state.copyWith(sipRange: range);
  }

  void updateAumRange(RangeValues range) {
    state = state.copyWith(aumRange: range);
  }

  void updateArea(String area) {
    print('🔍 AREA UPDATE: $area');
    state = state.copyWith(selectedArea: area);
    print('🔍 AREA STATE: ${state.selectedArea}');
  }

  void updateSource(String source) {
    print('🔍 SOURCE UPDATE: $source');
    state = state.copyWith(selectedSource: source);
    print('🔍 SOURCE STATE: ${state.selectedSource}');
  }

  void updateSourcedBy(String sourcedBy) {
    print('🔍 SOURCED BY UPDATE: $sourcedBy');
    state = state.copyWith(selectedSourcedBy: sourcedBy);
    print('🔍 SOURCED BY STATE: ${state.selectedSourcedBy}');
  }

  void updateGoalsFilter(bool showWithoutGoals) {
    state = state.copyWith(showOnlyClientsWithoutGoals: showWithoutGoals);
  }

  void updateTouchpointFilter(String filter) {
    state = state.copyWith(selectedTouchpointFilter: filter);
  }

  void updateSegmentations(List<String> segmentations) {
    state = state.copyWith(selectedSegmentations: segmentations);
  }

  void updateOccupation(String occupation) {
    state = state.copyWith(selectedOccupation: occupation);
  }

  void updateOccupations(List<String> occupations) {
    // Also keep legacy selectedOccupation in sync for chips that still read it
    final String legacy = occupations.isEmpty ? 'All' : (occupations.length == 1 ? occupations.first : '${occupations.length} selected');
    state = state.copyWith(selectedOccupations: occupations, selectedOccupation: legacy);
  }

  void toggleProspectClients() {
    state = state.copyWith(showProspectClients: !state.showProspectClients);
  }

  void updateSipRatioFilter(String filter) {
    state = state.copyWith(sipRatioFilter: filter);
  }

  void updateAumRatioFilter(String filter) {
    state = state.copyWith(aumRatioFilter: filter);
  }

  // Client flag filter methods
  void toggleZeroSipClients() {
    state = state.copyWith(showZeroSipClients: !state.showZeroSipClients);
  }

  void toggleZeroAumClients() {
    state = state.copyWith(showZeroAumClients: !state.showZeroAumClients);
  }

  void toggleNoGoalsClients() {
    state = state.copyWith(showNoGoalsClients: !state.showNoGoalsClients);
  }

  void resetFilters() {
    state = state.reset();
  }

  // Load filters from a FilterState object (useful for persistence)
  void loadFilters(FilterState filters) {
    state = filters;
  }
}

// Provider for filter state
final filterProvider = StateNotifierProvider<FilterStateNotifier, FilterState>((ref) {
  return FilterStateNotifier();
});

// Provider for checking if filters are active
final hasActiveFiltersProvider = Provider<bool>((ref) {
  final filters = ref.watch(filterProvider);
  return filters.hasActiveFilters;
});





