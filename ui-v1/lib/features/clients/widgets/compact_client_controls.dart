import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../providers/filter_provider.dart';
import '../../../services/export_service.dart';
import '../../../widgets/export_dropdown_button.dart';

/// Compact controls section with search, view toggle, and add button
/// Optimized for horizontal space efficiency
class CompactClientControls extends ConsumerStatefulWidget {
  final TextEditingController searchController;
  final bool isTableView;
  final Function(bool) onViewModeChanged;
  final VoidCallback onAddClient;

  const CompactClientControls({
    super.key,
    required this.searchController,
    required this.isTableView,
    required this.onViewModeChanged,
    required this.onAddClient,
  });

  @override
  ConsumerState<CompactClientControls> createState() => _CompactClientControlsState();
}

class _CompactClientControlsState extends ConsumerState<CompactClientControls> {
  // Premium color palette
  static const Color primaryGold = Color(0xFFD8B04E);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFF8FAFC);
  static const Color subtleGrey = Color(0xFF64748B);

  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context) {
    final filteredClients = ref.watch(filteredClientsProvider);
    const headers = ['Name', 'Age', 'Risk Profile', 'AUM', 'SIP', 'Email', 'Phone'];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          // Search Bar - 40% width
          Expanded(
            flex: 4,
            child: Container(
              height: 44,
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
              child: TextField(
                controller: widget.searchController,
                decoration: InputDecoration(
                  hintText: 'Search clients...',
                  hintStyle: TextStyle(
                    color: subtleGrey.withOpacity(0.6),
                    fontSize: 14,
                  ),
                  prefixIcon: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: primaryGold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.search,
                      color: primaryGold,
                      size: 18,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryGold, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onChanged: (value) {
                  ref.read(filterProvider.notifier).updateSearchQuery(value.toLowerCase());
                },
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // View Mode Toggle
          Container(
            height: 44,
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildViewModeButton(
                  'Row View',
                  Icons.menu,
                  !widget.isTableView,
                  () => widget.onViewModeChanged(false),
                ),
                Container(
                  width: 1,
                  height: 24,
                  color: subtleGrey.withOpacity(0.2),
                ),
                _buildViewModeButton(
                  'Table View',
                  Icons.table_chart,
                  widget.isTableView,
                  () => widget.onViewModeChanged(true),
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 12),
          
          ExportDropdownButton(
            enabled: filteredClients.isNotEmpty,
            onDownloadPdf: () {
              final rows = _buildClientRows(filteredClients);
              ExportService.downloadPdf(context, 'Clients', headers, rows);
            },
            onPrint: () {
              final rows = _buildClientRows(filteredClients);
              ExportService.printData(context, 'Clients', headers, rows);
            },
            onExportExcel: () {
              final rows = _buildClientRows(filteredClients);
              ExportService.exportExcel(context, 'Clients', headers, rows);
            },
          ),

          const SizedBox(width: 12),

          // Add Client Button
          Container(
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: primaryGold.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: widget.onAddClient,
              icon: const Icon(Icons.add, color: Colors.white, size: 18),
              label: const Text(
                'Add Client',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGold,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<List<String>> _buildClientRows(List<Client> clients) {
    return clients.map((client) {
      return [
        client.name,
        client.age.toString(),
        client.riskProfile,
        _formatCurrency(client.aum),
        _formatCurrency(client.sipAmount),
        client.email?.trim().isNotEmpty == true ? client.email!.trim() : '-',
        client.phone?.trim().isNotEmpty == true ? client.phone!.trim() : '-',
      ];
    }).toList();
  }

  String _formatCurrency(double? value) {
    if (value == null || value == 0) {
      return '₹0';
    }
    return _currencyFormatter.format(value);
  }

  Widget _buildViewModeButton(String label, IconData icon, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryGold : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : subtleGrey,
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : subtleGrey,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
