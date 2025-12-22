import 'package:advisor_360/data/models.dart';

/// Campaign model for storing filtered client groups from Shardul queries
class Campaign {
  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final List<Client> clients;
  final String? query; // Original query that generated this campaign
  final String? category; // Optional category for grouping campaigns
  final List<String>? tags; // Optional tags for filtering
  final bool isDeleted; // Soft delete flag for recycle bin functionality

  const Campaign({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.clients,
    this.query,
    this.category,
    this.tags,
    this.isDeleted = false,
  });

  Campaign copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? createdAt,
    List<Client>? clients,
    String? query,
    String? category,
    List<String>? tags,
    bool? isDeleted,
  }) {
    return Campaign(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      clients: clients ?? this.clients,
      query: query ?? this.query,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  /// Get total AUM for all clients in this campaign
  double get totalAum {
    return clients.fold(0.0, (sum, client) => sum + (client.aum ?? 0.0));
  }

  /// Get total SIP for all clients in this campaign
  double get totalSip {
    return clients.fold(0.0, (sum, client) => sum + (client.sipAmount ?? 0.0));
  }

  /// Get count of clients in this campaign
  int get clientCount => clients.length;

  @override
  String toString() {
    return 'Campaign(id: $id, title: $title, clients: ${clients.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is Campaign &&
      other.id == id &&
      other.title == title &&
      other.description == description;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      title.hashCode ^
      description.hashCode ^
      createdAt.hashCode;
  }
}




















