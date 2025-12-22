import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../data/providers.dart';

/// Quick Links card for managing external portal links
class QuickLinksCard extends ConsumerStatefulWidget {
  const QuickLinksCard({super.key});

  @override
  ConsumerState<QuickLinksCard> createState() => _QuickLinksCardState();
}

class _QuickLinksCardState extends ConsumerState<QuickLinksCard> with TickerProviderStateMixin {
  bool _isExpanded = true;
  DateTime? _lastUpdated;
  late TabController _tabController;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _lastUpdated = DateTime.now();
    _tabController = TabController(length: 1, vsync: this, initialIndex: 0);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quickLinksAsync = ref.watch(quickLinksProvider);

    return Container(
      height: 700,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.withOpacity(0.1),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.link,
                      color: Color(0xFF2563EB),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Quick Links to Portals',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                        fontFamily: 'SF Pro Display',
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 20),
                    color: const Color(0xFF2563EB),
                    onPressed: () {
                      ref.invalidate(quickLinksProvider);
                      setState(() {
                        _lastUpdated = DateTime.now();
                      });
                    },
                    tooltip: 'Refresh',
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: const Color(0xFF6B7280),
                  ),
                ],
              ),
            ),
          ),

          // Content
          if (_isExpanded)
            Expanded(
              child: quickLinksAsync.when(
                data: (links) {
                  if (links.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: _buildEmptyState(),
                    );
                  }
                  
                  final groupedLinks = _groupLinksByCategory(links);
                  final categories = ['All', ...groupedLinks.keys.toList()..sort()];
                  
                  if (_tabController.length != categories.length) {
                    final oldIndex = _tabController.index;
                    _tabController.dispose();
                    _tabController = TabController(
                      length: categories.length,
                      vsync: this,
                      initialIndex: oldIndex < categories.length ? oldIndex : 0,
                    );
                    _tabController.addListener(() {
                      if (mounted) {
                        setState(() {
                          _selectedCategory = categories[_tabController.index];
                        });
                      }
                    });
                  }
                  
                  final filteredLinks = _selectedCategory == 'All'
                      ? links
                      : groupedLinks[_selectedCategory] ?? [];
                  
                  return Column(
                    children: [
                      // Category Tabs
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          border: Border(
                            bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                          ),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          isScrollable: true,
                          labelColor: const Color(0xFF2563EB),
                          unselectedLabelColor: Colors.grey.shade600,
                          indicatorColor: const Color(0xFF2563EB),
                          tabs: categories.map((cat) => Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(cat, style: const TextStyle(fontFamily: 'SF Pro Display')),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: cat == _selectedCategory
                                        ? const Color(0xFF2563EB).withOpacity(0.2)
                                        : Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    cat == 'All'
                                        ? '${links.length}'
                                        : '${groupedLinks[cat]?.length ?? 0}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: cat == _selectedCategory
                                          ? const Color(0xFF2563EB)
                                          : Colors.grey.shade700,
                                      fontFamily: 'SF Pro Display',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )).toList(),
                        ),
                      ),
                      
                      // Scrollable Links List
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (filteredLinks.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(40),
                                    child: Column(
                                      children: [
                                        Icon(Icons.category_outlined, size: 48, color: Colors.grey.shade400),
                                        const SizedBox(height: 16),
                                        Text(
                                          'No links in this category',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontFamily: 'SF Pro Display',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                ...filteredLinks.map((link) => _buildLinkItem(link)),
                              const SizedBox(height: 16),
                              _buildAddButton(),
                              if (_lastUpdated != null) ...[
                                const SizedBox(height: 16),
                                _buildLastUpdated(),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stack) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 48),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading links: $error',
                          style: const TextStyle(color: Colors.red, fontFamily: 'SF Pro Display'),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => ref.refresh(quickLinksProvider),
                          child: const Text('Retry', style: TextStyle(fontFamily: 'SF Pro Display')),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const Icon(Icons.link_off, size: 64, color: Color(0xFF9CA3AF)),
        const SizedBox(height: 16),
        const Text(
          'No links added yet',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF6B7280),
            fontFamily: 'SF Pro Display',
          ),
        ),
        const SizedBox(height: 24),
        _buildAddButton(),
      ],
    );
  }

  Map<String, List<Map<String, dynamic>>> _groupLinksByCategory(List<Map<String, dynamic>> links) {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final link in links) {
      final category = link['category'] as String? ?? 'Other';
      grouped.putIfAbsent(category, () => []).add(link);
    }
    return grouped;
  }

  Widget _buildLinkItem(Map<String, dynamic> link) {
    final title = link['title'] as String? ?? 'Untitled';
    final url = link['url'] as String? ?? '';
    final id = link['id'] as String;
    final category = link['category'] as String? ?? 'Other';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.link,
              color: Color(0xFF2563EB),
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1F2937),
                          fontFamily: 'SF Pro Display',
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(category).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: _getCategoryColor(category).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: _getCategoryColor(category),
                          fontFamily: 'SF Pro Display',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  url,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                    fontFamily: 'SF Pro Display',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.open_in_new, size: 20),
            color: const Color(0xFF2563EB),
            onPressed: () async {
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            tooltip: 'Open link',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            color: Colors.red,
            onPressed: () => _deleteLink(id),
            tooltip: 'Delete link',
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Regulatory':
        return const Color(0xFFDC2626);
      case 'RTA Platforms':
        return const Color(0xFF2563EB);
      case 'Exchange Platforms':
        return const Color(0xFF059669);
      case 'AMC Portals':
        return const Color(0xFF7C3AED);
      case 'Tax & Compliance':
        return const Color(0xFFEA580C);
      case 'Market Data':
        return const Color(0xFF0891B2);
      case 'Educational':
        return const Color(0xFFCA8A04);
      case 'Financial Tools':
        return const Color(0xFF10B981);
      case 'Distributor Platforms':
        return const Color(0xFFEC4899);
      case 'Banks & Financial':
        return const Color(0xFF6366F1);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Widget _buildAddButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _showAddLinkDialog,
        icon: const Icon(Icons.add, size: 20),
        label: const Text(
          'Add New Link',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: 'SF Pro Display',
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildLastUpdated() {
    return Text(
      'Last updated: ${DateFormat('MMM dd, yyyy HH:mm').format(_lastUpdated!)}',
      style: const TextStyle(
        fontSize: 12,
        color: Color(0xFF9CA3AF),
        fontFamily: 'SF Pro Display',
      ),
    );
  }

  void _showAddLinkDialog() {
    final titleController = TextEditingController();
    final urlController = TextEditingController();
    String? selectedCategory;

    final categories = [
      'Regulatory',
      'RTA Platforms',
      'Exchange Platforms',
      'AMC Portals',
      'Tax & Compliance',
      'Market Data',
      'Educational',
      'Financial Tools',
      'Distributor Platforms',
      'Banks & Financial',
      'Other',
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            'Add New Link',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              fontFamily: 'SF Pro Display',
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Link Title',
                  hintText: 'e.g., AMFI Portal',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                style: const TextStyle(fontFamily: 'SF Pro Display'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  labelText: 'URL',
                  hintText: 'https://example.com',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.link),
                ),
                keyboardType: TextInputType.url,
                style: const TextStyle(fontFamily: 'SF Pro Display'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                style: const TextStyle(fontFamily: 'SF Pro Display'),
                items: categories.map((cat) {
                  return DropdownMenuItem(
                    value: cat,
                    child: Text(cat, style: const TextStyle(fontFamily: 'SF Pro Display')),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() {
                    selectedCategory = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(fontFamily: 'SF Pro Display')),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty && urlController.text.isNotEmpty) {
                  await _addLink(titleController.text, urlController.text, selectedCategory);
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
              child: const Text('Save Link', style: TextStyle(fontFamily: 'SF Pro Display')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addLink(String title, String url, String? category) async {
    final service = ref.read(resourcesServiceProvider);
    final result = await service.addQuickLink(title: title, url: url, category: category);

    if (result != null && mounted) {
      ref.invalidate(quickLinksProvider);
      setState(() {
        _lastUpdated = DateTime.now();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Link added successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Failed to add link. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteLink(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Link', style: TextStyle(fontFamily: 'SF Pro Display')),
        content: const Text('Are you sure you want to delete this link?', style: TextStyle(fontFamily: 'SF Pro Display')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(fontFamily: 'SF Pro Display')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(fontFamily: 'SF Pro Display')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final service = ref.read(resourcesServiceProvider);
      final success = await service.deleteQuickLink(id);

      if (success && mounted) {
        ref.invalidate(quickLinksProvider);
        setState(() {
          _lastUpdated = DateTime.now();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🗑️ Link removed.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }
}













