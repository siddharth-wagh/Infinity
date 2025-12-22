import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:advisor_360/models/campaign_model.dart';

/// Enum for campaign sorting options
enum CampaignSortType {
  dateNewest,
  dateOldest,
  titleAZ,
  titleZA,
  clientCount,
}

/// Notifier for managing campaign state
class CampaignsNotifier extends StateNotifier<List<Campaign>> {
  CampaignsNotifier() : super([]);

  /// Add a new campaign to the list
  void addCampaign(Campaign campaign) {
    state = [...state, campaign];
  }

  /// Edit campaign details (title, description, category)
  void editCampaign(String id, String title, String description, String? category) {
    state = [
      for (final c in state)
        if (c.id == id)
          c.copyWith(title: title, description: description, category: category)
        else
          c
    ];
  }

  /// Soft delete - move campaign to recycle bin
  void softDelete(String id) {
    state = [
      for (final c in state)
        if (c.id == id) c.copyWith(isDeleted: true) else c
    ];
  }

  /// Restore campaign from recycle bin
  void restore(String id) {
    state = [
      for (final c in state)
        if (c.id == id) c.copyWith(isDeleted: false) else c
    ];
  }

  /// Permanently delete campaign (remove from state completely)
  void deleteForever(String id) {
    state = state.where((c) => c.id != id).toList();
  }

  /// Remove a campaign by ID (alias for deleteForever for backward compatibility)
  void removeCampaign(String id) {
    deleteForever(id);
  }

  /// Update an existing campaign
  void updateCampaign(String id, Campaign updatedCampaign) {
    state = state.map((c) => c.id == id ? updatedCampaign : c).toList();
  }

  /// Clear all campaigns
  void clearCampaigns() {
    state = [];
  }

  /// Get campaign by ID
  Campaign? getCampaignById(String id) {
    try {
      return state.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get total number of campaigns
  int get campaignCount => state.length;

  /// Get total number of clients across all campaigns
  int get totalClientsInCampaigns {
    return state.fold(0, (sum, campaign) => sum + campaign.clientCount);
  }

  /// Get total AUM across all campaigns
  double get totalAumInCampaigns {
    return state.fold(0.0, (sum, campaign) => sum + campaign.totalAum);
  }

  /// Get active campaigns (not deleted)
  List<Campaign> get activeCampaigns {
    return state.where((c) => !c.isDeleted).toList();
  }

  /// Get deleted campaigns (in recycle bin)
  List<Campaign> get deletedCampaigns {
    return state.where((c) => c.isDeleted).toList();
  }

  /// Get count of active campaigns
  int get activeCampaignCount => activeCampaigns.length;

  /// Get count of deleted campaigns
  int get deletedCampaignCount => deletedCampaigns.length;

  /// Sort campaigns by specified type
  List<Campaign> sortCampaigns(CampaignSortType type) {
    final sorted = [...state];
    switch (type) {
      case CampaignSortType.dateNewest:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case CampaignSortType.dateOldest:
        sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case CampaignSortType.titleAZ:
        sorted.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case CampaignSortType.titleZA:
        sorted.sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
        break;
      case CampaignSortType.clientCount:
        sorted.sort((a, b) => b.clientCount.compareTo(a.clientCount));
        break;
    }
    return sorted;
  }
}

/// Provider for CampaignsNotifier
final campaignsProvider = StateNotifierProvider<CampaignsNotifier, List<Campaign>>(
  (ref) => CampaignsNotifier(),
);


/// Enum for campaign sorting options














