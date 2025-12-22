import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/document_models.dart';
import '../../../services/document_service.dart';

/// Government-style SIP Renewals Screen
class SipRenewalsScreen extends StatefulWidget {
  const SipRenewalsScreen({super.key});

  @override
  State<SipRenewalsScreen> createState() => _SipRenewalsScreenState();
}

class _SipRenewalsScreenState extends State<SipRenewalsScreen> {
  final _documentService = DocumentService();
  List<SipRenewal> _renewals = [];
  String _selectedFilter = 'all';
  String _sortBy = 'dueDate';

  // Government color palette
  static const Color primaryNavy = Color(0xFF1A237E);
  static const Color darkNavy = Color(0xFF0D1442);
  static const Color accentSaffron = Color(0xFFFF9933);
  static const Color accentGreen = Color(0xFF138808);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color borderGray = Color(0xFFE0E0E0);
  static const Color warningRed = Color(0xFFD32F2F);

  @override
  void initState() {
    super.initState();
    _loadSampleData();
  }

  void _loadSampleData() {
    final now = DateTime.now();
    _renewals = [
      SipRenewal(
        id: '1',
        clientId: 'c1',
        clientName: 'Rajesh Sharma',
        schemeName: 'HDFC Mid-Cap Opportunities Fund',
        amcName: 'HDFC MF',
        sipAmount: 10000,
        dayOfMonth: 5,
        startDate: now.subtract(const Duration(days: 365)),
        endDate: now.add(const Duration(days: 15)),
        status: SipRenewalStatus.dueSoon,
        completedInstallments: 11,
        totalInstallments: 12,
        hasMandate: true,
        createdAt: now,
      ),
      SipRenewal(
        id: '2',
        clientId: 'c2',
        clientName: 'Priya Patel',
        schemeName: 'SBI Blue Chip Fund',
        amcName: 'SBI MF',
        sipAmount: 25000,
        dayOfMonth: 10,
        startDate: now.subtract(const Duration(days: 730)),
        endDate: now.subtract(const Duration(days: 5)),
        status: SipRenewalStatus.overdue,
        completedInstallments: 24,
        totalInstallments: 24,
        hasMandate: false,
        createdAt: now,
      ),
      SipRenewal(
        id: '3',
        clientId: 'c3',
        clientName: 'Amit Verma',
        schemeName: 'Axis Long Term Equity Fund',
        amcName: 'Axis MF',
        sipAmount: 15000,
        dayOfMonth: 15,
        startDate: now.subtract(const Duration(days: 180)),
        endDate: now.add(const Duration(days: 180)),
        status: SipRenewalStatus.active,
        completedInstallments: 6,
        totalInstallments: 12,
        hasMandate: true,
        createdAt: now,
      ),
      SipRenewal(
        id: '4',
        clientId: 'c4',
        clientName: 'Sunita Mehta',
        schemeName: 'ICICI Prudential Bluechip Fund',
        amcName: 'ICICI Pru MF',
        sipAmount: 50000,
        dayOfMonth: 1,
        startDate: now.subtract(const Duration(days: 365)),
        endDate: now.add(const Duration(days: 25)),
        status: SipRenewalStatus.dueSoon,
        completedInstallments: 12,
        totalInstallments: 12,
        hasMandate: true,
        createdAt: now,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: lightGray,
      child: Column(
        children: [
          // Alert Banner for urgent items
          _buildAlertBanner(),
          
          // Summary Cards
          _buildSummarySection(),
          
          // Filter & Sort Bar
          _buildFilterBar(),
          
          // Renewals List
          Expanded(
            child: _renewals.isEmpty
                ? _buildEmptyState()
                : _buildRenewalsList(),
          ),
          
          // Action Bar
          _buildActionBar(),
        ],
      ),
    );
  }

  Widget _buildAlertBanner() {
    final overdue = _documentService.getOverdueRenewals(_renewals);
    if (overdue.isEmpty) return const SizedBox.shrink();
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: warningRed,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: Colors.white, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'URGENT: OVERDUE RENEWALS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  '${overdue.length} SIP(s) require immediate attention',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _selectedFilter = 'overdue'),
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: const Text(
              'VIEW',
              style: TextStyle(
                color: warningRed,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    final dueSoon = _documentService.getRenewalsDueSoon(_renewals);
    final overdue = _documentService.getOverdueRenewals(_renewals);
    final atRiskAmount = _documentService.calculateAtRiskAmount(_renewals);
    final totalSip = _renewals.fold(0.0, (sum, r) => sum + r.sipAmount);
    
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderGray),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: primaryNavy,
              borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
            ),
            child: Row(
              children: [
                const Icon(Icons.analytics, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'SIP RENEWAL DASHBOARD',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                Text(
                  'Total: ${_renewals.length} SIPs',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          
          // Main stats
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Total SIP Row
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: accentGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: accentGreen.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet, color: accentGreen, size: 32),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TOTAL SIP UNDER MANAGEMENT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: accentGreen,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              '₹${_formatAmount(totalSip)}/month',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: accentGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                // Stats row
                Row(
                  children: [
                    _buildStatCard('AT RISK', '₹${_formatAmount(atRiskAmount)}', warningRed, Icons.warning),
                    const SizedBox(width: 12),
                    _buildStatCard('DUE SOON', '${dueSoon.length}', accentSaffron, Icons.schedule),
                    const SizedBox(width: 12),
                    _buildStatCard('OVERDUE', '${overdue.length}', warningRed, Icons.error),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          const Icon(Icons.filter_list, color: primaryNavy, size: 20),
          const SizedBox(width: 8),
          const Text(
            'VIEW:',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: primaryNavy,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 12),
          
          _buildFilterChip('ALL', 'all'),
          const SizedBox(width: 8),
          _buildFilterChip('DUE SOON', 'dueSoon'),
          const SizedBox(width: 8),
          _buildFilterChip('OVERDUE', 'overdue'),
          const SizedBox(width: 8),
          _buildFilterChip('ACTIVE', 'active'),
          
          const Spacer(),
          
          // Sort dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              border: Border.all(color: borderGray),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButton<String>(
              value: _sortBy,
              underline: const SizedBox(),
              isDense: true,
              icon: const Icon(Icons.sort, size: 16, color: primaryNavy),
              style: const TextStyle(fontSize: 11, color: Colors.black87),
              items: const [
                DropdownMenuItem(value: 'dueDate', child: Text('By Due Date')),
                DropdownMenuItem(value: 'amount', child: Text('By Amount')),
                DropdownMenuItem(value: 'client', child: Text('By Client')),
              ],
              onChanged: (v) => setState(() => _sortBy = v ?? 'dueDate'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? primaryNavy : Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: isSelected ? primaryNavy : borderGray),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderGray),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryNavy.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.autorenew, size: 48, color: primaryNavy),
            ),
            const SizedBox(height: 20),
            const Text(
              'NO SIP RENEWALS',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: primaryNavy,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add SIP renewal entries to track due dates',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRenewalsList() {
    final filtered = _getFilteredRenewals();
    final sorted = _getSortedRenewals(filtered);
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sorted.length,
      itemBuilder: (context, index) => _buildRenewalCard(sorted[index]),
    );
  }

  List<SipRenewal> _getFilteredRenewals() {
    switch (_selectedFilter) {
      case 'dueSoon':
        return _documentService.getRenewalsDueSoon(_renewals);
      case 'overdue':
        return _documentService.getOverdueRenewals(_renewals);
      case 'active':
        return _renewals.where((r) => r.status == SipRenewalStatus.active).toList();
      default:
        return _renewals;
    }
  }

  List<SipRenewal> _getSortedRenewals(List<SipRenewal> list) {
    switch (_sortBy) {
      case 'amount':
        return list..sort((a, b) => b.sipAmount.compareTo(a.sipAmount));
      case 'client':
        return list..sort((a, b) => a.clientName.compareTo(b.clientName));
      default:
        return list..sort((a, b) {
          if (a.endDate == null) return 1;
          if (b.endDate == null) return -1;
          return a.endDate!.compareTo(b.endDate!);
        });
    }
  }

  Widget _buildRenewalCard(SipRenewal renewal) {
    final daysLeft = renewal.daysUntilRenewal;
    final statusColor = _getStatusColor(renewal.status);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderGray),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Status Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
              border: Border(bottom: BorderSide(color: statusColor.withOpacity(0.3))),
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        renewal.clientName.toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: primaryNavy,
                          letterSpacing: 0.3,
                        ),
                      ),
                      Text(
                        renewal.schemeName ?? 'Unknown Scheme',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${_formatAmount(renewal.sipAmount)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: primaryNavy,
                      ),
                    ),
                    const Text(
                      '/MONTH',
                      style: TextStyle(fontSize: 9, color: Colors.grey, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Progress bar
                if (renewal.totalInstallments != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'PROGRESS: ${renewal.completedInstallments ?? 0}/${renewal.totalInstallments} INSTALLMENTS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                          letterSpacing: 0.3,
                        ),
                      ),
                      Text(
                        '${renewal.progressPercentage.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: renewal.progressPercentage / 100,
                      backgroundColor: lightGray,
                      valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                
                // Info row
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: lightGray,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: borderGray),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _buildInfoItem('AMC', renewal.amcName ?? 'N/A')),
                      Container(width: 1, height: 30, color: borderGray),
                      Expanded(child: _buildInfoItem('SIP DATE', '${renewal.dayOfMonth}th')),
                      Container(width: 1, height: 30, color: borderGray),
                      Expanded(child: _buildInfoItem('MANDATE', renewal.hasMandate ? 'ACTIVE' : 'NONE')),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                // Action row
                Row(
                  children: [
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_getStatusIcon(renewal.status), size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            _getDueDateText(renewal, daysLeft),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const Spacer(),
                    
                    // Action buttons
                    _buildActionButton(
                      icon: Icons.phone,
                      label: 'CALL',
                      onTap: () => _callClient(renewal),
                    ),
                    const SizedBox(width: 8),
                    _buildActionButton(
                      icon: Icons.check_circle,
                      label: 'RENEW',
                      onTap: () => _markRenewed(renewal),
                      isPrimary: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: primaryNavy,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isPrimary ? accentGreen : Colors.white,
          border: Border.all(color: isPrimary ? accentGreen : primaryNavy),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: isPrimary ? Colors.white : primaryNavy),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isPrimary ? Colors.white : primaryNavy,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: borderGray)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _addRenewal,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryNavy,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'ADD SIP RENEWAL',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: primaryNavy),
              borderRadius: BorderRadius.circular(4),
            ),
            child: IconButton(
              onPressed: _importFromExcel,
              icon: const Icon(Icons.upload_file, color: primaryNavy),
              tooltip: 'Import from Excel',
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // HELPERS
  // ============================================================================

  String _formatAmount(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
    return amount.toStringAsFixed(0);
  }

  Color _getStatusColor(SipRenewalStatus status) {
    switch (status) {
      case SipRenewalStatus.active:
        return accentGreen;
      case SipRenewalStatus.dueSoon:
        return accentSaffron;
      case SipRenewalStatus.overdue:
        return warningRed;
      case SipRenewalStatus.renewed:
        return primaryNavy;
      case SipRenewalStatus.paused:
        return Colors.grey;
      case SipRenewalStatus.cancelled:
        return warningRed;
    }
  }

  IconData _getStatusIcon(SipRenewalStatus status) {
    switch (status) {
      case SipRenewalStatus.active:
        return Icons.check_circle;
      case SipRenewalStatus.dueSoon:
        return Icons.schedule;
      case SipRenewalStatus.overdue:
        return Icons.warning;
      case SipRenewalStatus.renewed:
        return Icons.autorenew;
      case SipRenewalStatus.paused:
        return Icons.pause_circle;
      case SipRenewalStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _getDueDateText(SipRenewal renewal, int daysLeft) {
    if (renewal.endDate == null) return 'NO END DATE';
    
    if (daysLeft < 0) {
      return 'OVERDUE ${-daysLeft}D';
    } else if (daysLeft == 0) {
      return 'DUE TODAY';
    } else if (daysLeft <= 30) {
      return 'DUE IN ${daysLeft}D';
    } else {
      return 'DUE ${DateFormat('dd MMM').format(renewal.endDate!)}';
    }
  }

  // ============================================================================
  // ACTIONS
  // ============================================================================

  void _addRenewal() {
    showDialog(
      context: context,
      builder: (context) => _AddRenewalDialog(
        onAdd: (renewal) {
          setState(() => _renewals.add(renewal));
        },
      ),
    );
  }

  void _importFromExcel() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Excel import functionality coming soon')),
    );
  }

  void _callClient(SipRenewal renewal) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Calling ${renewal.clientName}...')),
    );
  }

  void _markRenewed(SipRenewal renewal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: accentGreen),
            const SizedBox(width: 12),
            const Text('CONFIRM RENEWAL', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text('Mark SIP for ${renewal.clientName} as renewed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              final index = _renewals.indexWhere((r) => r.id == renewal.id);
              if (index != -1) {
                setState(() {
                  _renewals[index] = renewal.copyWith(
                    status: SipRenewalStatus.renewed,
                    lastRenewalDate: DateTime.now(),
                  );
                });
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('SIP marked as renewed')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: accentGreen,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: const Text('CONFIRM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// Government-style Add Renewal Dialog
class _AddRenewalDialog extends StatefulWidget {
  final Function(SipRenewal) onAdd;

  const _AddRenewalDialog({required this.onAdd});

  @override
  State<_AddRenewalDialog> createState() => _AddRenewalDialogState();
}

class _AddRenewalDialogState extends State<_AddRenewalDialog> {
  static const Color primaryNavy = Color(0xFF1A237E);
  static const Color accentGreen = Color(0xFF138808);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color borderGray = Color(0xFFE0E0E0);

  final _formKey = GlobalKey<FormState>();
  final _clientController = TextEditingController();
  final _schemeController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime _endDate = DateTime.now().add(const Duration(days: 365));
  int _dayOfMonth = 5;

  @override
  void dispose() {
    _clientController.dispose();
    _schemeController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: primaryNavy,
                borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.add_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text(
                    'ADD SIP RENEWAL',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTextField(_clientController, 'Client Name', required: true),
                    const SizedBox(height: 12),
                    _buildTextField(_schemeController, 'Scheme Name', required: true),
                    const SizedBox(height: 12),
                    _buildTextField(_amountController, 'SIP Amount (₹)', 
                      keyboardType: TextInputType.number, required: true),
                    const SizedBox(height: 12),
                    
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SIP DATE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: primaryNavy,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: borderGray),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: DropdownButton<int>(
                                  value: _dayOfMonth,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  items: List.generate(28, (i) => i + 1).map((day) => 
                                    DropdownMenuItem(
                                      value: day,
                                      child: Text('$day'),
                                    ),
                                  ).toList(),
                                  onChanged: (v) => setState(() => _dayOfMonth = v ?? 5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'END DATE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: primaryNavy,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              InkWell(
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: _endDate,
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                                  );
                                  if (date != null) setState(() => _endDate = date);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: borderGray),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          DateFormat('dd MMM yyyy').format(_endDate),
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ),
                                      const Icon(Icons.calendar_today, size: 16, color: primaryNavy),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: lightGray,
                border: Border(top: BorderSide(color: borderGray)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: primaryNavy),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      child: const Text('CANCEL', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentGreen,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      child: const Text(
                        'ADD',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {
    TextInputType keyboardType = TextInputType.text,
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: primaryNavy,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: borderGray),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: borderGray),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: primaryNavy, width: 2),
            ),
          ),
          validator: required ? (v) => v?.isEmpty ?? true ? 'Required' : null : null,
        ),
      ],
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    
    final renewal = SipRenewal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      clientId: 'new_client',
      clientName: _clientController.text,
      schemeName: _schemeController.text,
      sipAmount: double.tryParse(_amountController.text) ?? 0,
      dayOfMonth: _dayOfMonth,
      startDate: DateTime.now(),
      endDate: _endDate,
      status: SipRenewalStatus.active,
      createdAt: DateTime.now(),
    );
    
    widget.onAdd(renewal);
    Navigator.pop(context);
  }
}









