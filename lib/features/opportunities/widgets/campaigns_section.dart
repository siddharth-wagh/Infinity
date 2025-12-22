import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:advisor_360/providers/campaigns_provider.dart';
import 'package:advisor_360/models/campaign_model.dart';
import '../../../shared/indian_currency_utils.dart';

/// Campaigns section widget for the Opportunities Dashboard
/// Displays AI-suggested client groupings and campaigns created by Shardul
class CampaignsSection extends HookConsumerWidget {
  const CampaignsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaigns = ref.watch(campaignsProvider);
    final selectedSort = useState(CampaignSortType.dateNewest);
    final searchQuery = useState('');
    final selectedFilter = useState('All Time');
    final showDeleted = useState(false); // Toggle between active and recycle bin

    // Filter by deleted status first
    final statusFilteredCampaigns = campaigns.where((c) => 
      showDeleted.value ? c.isDeleted : !c.isDeleted
    ).toList();

    // Apply sorting
    final sortedCampaigns = _sortCampaignsList(statusFilteredCampaigns, selectedSort.value);

    // Apply date filter
    final now = DateTime.now();
    final filteredCampaigns = sortedCampaigns.where((c) {
      if (selectedFilter.value == 'This Week') {
        return c.createdAt.isAfter(now.subtract(const Duration(days: 7)));
      } else if (selectedFilter.value == 'This Month') {
        return c.createdAt.month == now.month && c.createdAt.year == now.year;
      }
      return true;
    }).toList();

    // Apply search filter
    final searchedCampaigns = filteredCampaigns.where((c) =>
      c.title.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
      c.description.toLowerCase().contains(searchQuery.value.toLowerCase())
    ).toList();

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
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
        border: Border.all(
          color: const Color(0xFFD8B04E).withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                showDeleted.value ? Icons.delete_rounded : Icons.campaign_rounded,
                color: showDeleted.value ? Colors.red : const Color(0xFFD8B04E),
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                showDeleted.value ? 'Recycle Bin' : 'Campaigns',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0B3D91),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  if (!showDeleted.value)
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: Color(0xFFD8B04E), size: 22),
                      tooltip: 'Add New Campaign',
                      onPressed: () => _showNewCampaignDialog(context, ref),
                      padding: const EdgeInsets.all(4),
                    ),
                  IconButton(
                    icon: Icon(
                      showDeleted.value ? Icons.folder_open : Icons.delete_outline,
                      color: showDeleted.value ? const Color(0xFF0B3D91) : const Color(0xFFD8B04E),
                      size: 22,
                    ),
                    tooltip: showDeleted.value ? 'Back to Campaigns' : 'Open Recycle Bin',
                    onPressed: () => showDeleted.value = !showDeleted.value,
                    padding: const EdgeInsets.all(4),
                  ),
                  if (statusFilteredCampaigns.isNotEmpty && !showDeleted.value) ...[
                    const SizedBox(width: 4),
                    _buildSortDropdown(selectedSort),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            showDeleted.value
                ? 'Deleted campaigns can be restored or permanently removed.'
                : 'AI-suggested client groupings and campaigns created by Shardul.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 12),

          // Search and Filter Row
          if (statusFilteredCampaigns.isNotEmpty && !showDeleted.value)
            _buildSearchAndFilterRow(searchQuery, selectedFilter),

          const SizedBox(height: 16),

          // Content
          if (statusFilteredCampaigns.isEmpty)
            _buildEmptyPlaceholder(showDeleted.value)
          else if (searchedCampaigns.isEmpty)
            _buildNoResultsPlaceholder()
          else
            _buildCampaignsList(searchedCampaigns, ref, showDeleted.value),
        ],
      ),
    );
  }

  /// Build sort dropdown
  Widget _buildSortDropdown(ValueNotifier<CampaignSortType> selectedSort) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<CampaignSortType>(
        value: selectedSort.value,
        items: const [
          DropdownMenuItem(
            value: CampaignSortType.dateNewest,
            child: Text('Newest First'),
          ),
          DropdownMenuItem(
            value: CampaignSortType.dateOldest,
            child: Text('Oldest First'),
          ),
          DropdownMenuItem(
            value: CampaignSortType.titleAZ,
            child: Text('Title A-Z'),
          ),
          DropdownMenuItem(
            value: CampaignSortType.titleZA,
            child: Text('Title Z-A'),
          ),
          DropdownMenuItem(
            value: CampaignSortType.clientCount,
            child: Text('Client Count'),
          ),
        ],
        onChanged: (value) {
          if (value != null) selectedSort.value = value;
        },
        icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFD8B04E), size: 18),
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(12),
        style: const TextStyle(fontSize: 13, color: Color(0xFF0B3D91), fontWeight: FontWeight.w600),
      ),
    );
  }

  /// Build search and filter row
  Widget _buildSearchAndFilterRow(ValueNotifier<String> searchQuery, ValueNotifier<String> selectedFilter) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: TextField(
            onChanged: (value) => searchQuery.value = value,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, color: Color(0xFFD8B04E), size: 18),
              hintText: 'Search campaigns...',
              hintStyle: TextStyle(color: Colors.grey[500], fontSize: 13),
              contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFD8B04E), width: 1.5),
              ),
            ),
            style: const TextStyle(fontSize: 13),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: DropdownButtonFormField<String>(
            value: selectedFilter.value,
            onChanged: (val) => selectedFilter.value = val ?? 'All Time',
            items: const [
              DropdownMenuItem(value: 'All Time', child: Text('All Time')),
              DropdownMenuItem(value: 'This Month', child: Text('This Month')),
              DropdownMenuItem(value: 'This Week', child: Text('This Week')),
            ],
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFD8B04E), width: 1.5),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
            icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFD8B04E), size: 18),
            dropdownColor: Colors.white,
            style: const TextStyle(fontSize: 13, color: Color(0xFF0B3D91)),
          ),
        ),
      ],
    );
  }

  /// Helper method to sort campaigns list
  List<Campaign> _sortCampaignsList(List<Campaign> campaigns, CampaignSortType type) {
    final sorted = [...campaigns];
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

  /// Build empty state placeholder
  Widget _buildEmptyPlaceholder(bool isRecycleBin) {
    return SizedBox(
      height: 200,
      child: Center(
        child: Opacity(
          opacity: 0.5,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isRecycleBin ? Icons.delete_sweep : Icons.auto_graph_outlined,
                size: 60,
                color: Colors.grey,
              ),
              const SizedBox(height: 8),
              Text(
                isRecycleBin ? 'Recycle bin is empty' : 'No campaigns yet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                isRecycleBin
                    ? 'Deleted campaigns will appear here.'
                    : 'When Shardul stores a query or filtered\nclient list, it\'ll appear here.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build no results placeholder
  Widget _buildNoResultsPlaceholder() {
    return SizedBox(
      height: 150,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 50,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 8),
            Text(
              'No campaigns found',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Try adjusting your search or filters',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build campaigns list
  Widget _buildCampaignsList(List<Campaign> campaigns, WidgetRef ref, bool isRecycleBin) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: campaigns.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final campaign = campaigns[index];
        return _buildCampaignCard(campaign, ref, isRecycleBin);
      },
    );
  }

  /// Build individual campaign card with expansion
  Widget _buildCampaignCard(Campaign campaign, WidgetRef ref, bool isRecycleBin) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFD8B04E).withOpacity(0.2),
        ),
      ),
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
          splashColor: const Color(0xFFD8B04E).withOpacity(0.1),
          highlightColor: const Color(0xFFD8B04E).withOpacity(0.05),
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.all(16),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF0B3D91).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isRecycleBin ? Icons.delete_forever : Icons.group_outlined,
              color: isRecycleBin ? Colors.red : const Color(0xFF0B3D91),
              size: 20,
            ),
          ),
          title: Text(
            campaign.title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: Color(0xFF0B3D91),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                'Created ${DateFormat('dd MMM yyyy, hh:mm a').format(campaign.createdAt)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  _buildStatChip(
                    Icons.people_outline,
                    '${campaign.clientCount} clients',
                    Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _buildStatChip(
                    Icons.currency_rupee,
                    '₹${_formatAmount(campaign.totalAum)} AUM',
                    Colors.green,
                  ),
                ],
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isRecycleBin) ...[
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: Color(0xFF0B3D91), size: 20),
                  onPressed: () => _showEditDialog(campaign, ref),
                  tooltip: 'Edit campaign',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  onPressed: () => _confirmSoftDelete(campaign, ref),
                  tooltip: 'Move to recycle bin',
                ),
              ] else ...[
                IconButton(
                  icon: const Icon(Icons.restore, color: Colors.green, size: 20),
                  onPressed: () => _confirmRestore(campaign, ref),
                  tooltip: 'Restore campaign',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.red, size: 20),
                  onPressed: () => _confirmPermanentDelete(campaign, ref),
                  tooltip: 'Delete permanently',
                ),
              ],
            ],
          ),
          children: [
            _buildCampaignDetails(campaign),
          ],
        ),
      ),
    );
  }

  /// Build stat chip
  Widget _buildStatChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Build campaign details (expanded content)
  Widget _buildCampaignDetails(Campaign campaign) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description
        if (campaign.description.isNotEmpty) ...[
          Text(
            campaign.description,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Clients table
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 40,
              dataRowHeight: 48,
              headingRowColor: MaterialStateProperty.all(
                const Color(0xFFD8B04E).withOpacity(0.15),
              ),
              columns: const [
                DataColumn(
                  label: Text(
                    'Client Name',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF0B3D91),
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'SIP (₹)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF0B3D91),
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'AUM (₹)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF0B3D91),
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'Area',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF0B3D91),
                    ),
                  ),
                ),
              ],
              rows: campaign.clients.map((client) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        client.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        client.sipAmount != null
                            ? '₹${_formatAmount(client.sipAmount!)}'
                            : '—',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    DataCell(
                      Text(
                        client.aum != null
                            ? '₹${_formatAmount(client.aum!)}'
                            : '—',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    DataCell(
                      Text(
                        client.area ?? '—',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),

        // Summary stats
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0B3D91).withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryStat(
                'Total Clients',
                '${campaign.clientCount}',
                Icons.people,
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.grey[300],
              ),
              _buildSummaryStat(
                'Total SIP',
                '₹${_formatAmount(campaign.totalSip)}',
                Icons.trending_up,
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.grey[300],
              ),
              _buildSummaryStat(
                'Total AUM',
                '₹${_formatAmount(campaign.totalAum)}',
                Icons.account_balance_wallet,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build summary stat
  Widget _buildSummaryStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF0B3D91), size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B3D91),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  /// Format amount with K/L/Cr suffix
  String _formatAmount(double amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(2)} Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(2)} L';
    } else {
      // Use Indian comma system (no K suffix)
      return IndianCurrencyUtils.formatNumberFull(amount);
    }
  }

  /// Show dialog for editing a campaign
  void _showEditDialog(Campaign campaign, WidgetRef ref) {
    final titleController = TextEditingController(text: campaign.title);
    final descController = TextEditingController(text: campaign.description);
    String? selectedCategory = campaign.category;
    final categories = [
      'Client Retention',
      'Upsell',
      'Cross-sell',
      'Awareness',
      'Insurance Gap',
      'AUM Growth',
      'Risk Profile',
      'SIP Opportunities',
      'Custom',
    ];

    showDialog(
      context: ref.context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: const [
                  Icon(Icons.edit, color: Color(0xFF0B3D91), size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Edit Campaign',
                    style: TextStyle(
                      color: Color(0xFF0B3D91),
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 500,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: titleController,
                        decoration: InputDecoration(
                          labelText: 'Campaign Title *',
                          labelStyle: const TextStyle(color: Color(0xFF0B3D91)),
                          prefixIcon: const Icon(Icons.title, color: Color(0xFFD8B04E)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFD8B04E), width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: descController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          labelStyle: const TextStyle(color: Color(0xFF0B3D91)),
                          prefixIcon: const Icon(Icons.description, color: Color(0xFFD8B04E)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFD8B04E), width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        onChanged: (val) => setState(() => selectedCategory = val),
                        items: categories
                            .map((cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat),
                                ))
                            .toList(),
                        decoration: InputDecoration(
                          labelText: 'Category (Optional)',
                          labelStyle: const TextStyle(color: Color(0xFF0B3D91)),
                          prefixIcon: const Icon(Icons.category_outlined, color: Color(0xFFD8B04E)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFD8B04E), width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Save Changes'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD8B04E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onPressed: () {
                    if (titleController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a campaign title'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    ref.read(campaignsProvider.notifier).editCampaign(
                          campaign.id,
                          titleController.text.trim(),
                          descController.text.trim(),
                          selectedCategory,
                        );

                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: const [
                            Icon(Icons.check_circle, color: Colors.white),
                            SizedBox(width: 8),
                            Text('Campaign updated successfully!'),
                          ],
                        ),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Confirm soft delete (move to recycle bin)
  void _confirmSoftDelete(Campaign campaign, WidgetRef ref) {
    showDialog(
      context: ref.context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: const [
            Icon(Icons.delete_outline, color: Colors.orange, size: 24),
            SizedBox(width: 8),
            Text(
              'Move to Recycle Bin?',
              style: TextStyle(
                color: Color(0xFF0B3D91),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Text(
          'This campaign will be moved to the Recycle Bin. You can restore it later.',
          style: TextStyle(color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.delete, size: 18),
            label: const Text('Move to Bin'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: () {
              ref.read(campaignsProvider.notifier).softDelete(campaign.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: const [
                      Icon(Icons.delete, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Campaign moved to recycle bin'),
                    ],
                  ),
                  backgroundColor: Colors.orange,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Confirm restore from recycle bin
  void _confirmRestore(Campaign campaign, WidgetRef ref) {
    showDialog(
      context: ref.context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: const [
            Icon(Icons.restore, color: Colors.green, size: 24),
            SizedBox(width: 8),
            Text(
              'Restore Campaign?',
              style: TextStyle(
                color: Color(0xFF0B3D91),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Text(
          'This campaign will be restored to the active campaigns list.',
          style: TextStyle(color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.restore, size: 18),
            label: const Text('Restore'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: () {
              ref.read(campaignsProvider.notifier).restore(campaign.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: const [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Campaign restored successfully!'),
                    ],
                  ),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Confirm permanent delete
  void _confirmPermanentDelete(Campaign campaign, WidgetRef ref) {
    showDialog(
      context: ref.context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: const [
            Icon(Icons.warning, color: Colors.red, size: 24),
            SizedBox(width: 8),
            Text(
              'Delete Permanently?',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Text(
          'This campaign will be permanently deleted. This action cannot be undone!',
          style: TextStyle(color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.delete_forever, size: 18),
            label: const Text('Delete Forever'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: () {
              ref.read(campaignsProvider.notifier).deleteForever(campaign.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: const [
                      Icon(Icons.delete_forever, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Campaign deleted permanently'),
                    ],
                  ),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Show dialog for creating a new campaign manually
  void _showNewCampaignDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String? selectedCategory;
    final categories = [
      'Client Retention',
      'Upsell',
      'Cross-sell',
      'Awareness',
      'Insurance Gap',
      'AUM Growth',
      'Risk Profile',
      'SIP Opportunities',
      'Custom',
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: const [
                  Icon(Icons.add_circle, color: Color(0xFFD8B04E), size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Create New Campaign',
                    style: TextStyle(
                      color: Color(0xFF0B3D91),
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 500,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Campaign Title
                      TextField(
                        controller: titleController,
                        decoration: InputDecoration(
                          labelText: 'Campaign Title *',
                          labelStyle: const TextStyle(color: Color(0xFF0B3D91)),
                          prefixIcon: const Icon(Icons.title, color: Color(0xFFD8B04E)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFD8B04E), width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Description
                      TextField(
                        controller: descController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          labelStyle: const TextStyle(color: Color(0xFF0B3D91)),
                          prefixIcon: const Icon(Icons.description, color: Color(0xFFD8B04E)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFD8B04E), width: 2),
                          ),
                          hintText: 'Describe the purpose of this campaign...',
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Category Dropdown
                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        onChanged: (val) => setState(() => selectedCategory = val),
                        items: categories
                            .map((cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat),
                                ))
                            .toList(),
                        decoration: InputDecoration(
                          labelText: 'Category (Optional)',
                          labelStyle: const TextStyle(color: Color(0xFF0B3D91)),
                          prefixIcon: const Icon(Icons.category_outlined, color: Color(0xFFD8B04E)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFD8B04E), width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Client Attachment Placeholder
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.people_outline, color: Color(0xFFD8B04E), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Client attachment (optional)',
                                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Client picker coming soon!'),
                                    backgroundColor: Color(0xFFD8B04E),
                                  ),
                                );
                              },
                              child: const Text(
                                'Attach',
                                style: TextStyle(color: Color(0xFF0B3D91)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '* Required field',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Create Campaign'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD8B04E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onPressed: () {
                    // Validate title
                    if (titleController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a campaign title'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    // Create campaign
                    final newCampaign = Campaign(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: titleController.text.trim(),
                      description: descController.text.trim(),
                      createdAt: DateTime.now(),
                      clients: [], // Initially empty
                      category: selectedCategory,
                      query: 'Manually created campaign',
                    );

                    // Add to provider
                    ref.read(campaignsProvider.notifier).addCampaign(newCampaign);

                    // Close dialog
                    Navigator.pop(context);

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: const [
                            Icon(Icons.check_circle, color: Colors.white),
                            SizedBox(width: 8),
                            Text('Campaign created successfully!'),
                          ],
                        ),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}







