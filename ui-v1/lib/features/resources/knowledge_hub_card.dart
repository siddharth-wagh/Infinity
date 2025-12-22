import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../data/providers.dart';

/// Knowledge Hub card for managing learning resources and presentations
class KnowledgeHubCard extends ConsumerStatefulWidget {
  const KnowledgeHubCard({super.key});

  @override
  ConsumerState<KnowledgeHubCard> createState() => _KnowledgeHubCardState();
}

class _KnowledgeHubCardState extends ConsumerState<KnowledgeHubCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = true;
  int _selectedTab = 0;
  String _searchQuery = '';
  DateTime? _lastUpdated;
  late TabController _tabController;
  Uint8List? _selectedFileBytes;
  String? _selectedFileName;

  final List<String> _categories = ['MFD Stories', 'Product Knowledge', 'Sales / Presentation Decks'];
  final List<String> _categoryValues = ['stories', 'knowledge', 'presentations'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _lastUpdated = DateTime.now();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentCategory = _categoryValues[_selectedTab];
    final filters = {'category': currentCategory, 'search': _searchQuery.isEmpty ? null : _searchQuery};
    final resourcesAsync = ref.watch(knowledgeResourcesProvider(filters));

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
                      color: const Color(0xFF7C3AED).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.menu_book,
                      color: Color(0xFF7C3AED),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Knowledge & Presentation Hub',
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
                    color: const Color(0xFF7C3AED),
                    onPressed: () {
                      final filters = {'category': _categoryValues[_selectedTab], 'search': _searchQuery.isEmpty ? null : _searchQuery};
                      ref.invalidate(knowledgeResourcesProvider(filters));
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
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar
                  TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                      ref.invalidate(knowledgeResourcesProvider(filters));
                    },
                    decoration: InputDecoration(
                      hintText: 'Search resources...',
                      hintStyle: const TextStyle(fontFamily: 'SF Pro Display'),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _searchQuery = '';
                                });
                                ref.invalidate(knowledgeResourcesProvider(filters));
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                    ),
                    style: const TextStyle(fontFamily: 'SF Pro Display'),
                  ),
                  const SizedBox(height: 16),

                  // Tabs
                  TabBar(
                    controller: _tabController,
                    onTap: (index) {
                      setState(() {
                        _selectedTab = index;
                      });
                      ref.invalidate(knowledgeResourcesProvider(filters));
                    },
                    labelColor: const Color(0xFF7C3AED),
                    unselectedLabelColor: const Color(0xFF6B7280),
                    indicatorColor: const Color(0xFF7C3AED),
                    tabs: _categories.map((cat) => Tab(
                      child: Text(cat, style: const TextStyle(fontFamily: 'SF Pro Display')),
                    )).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Resources List
                  SizedBox(
                    height: 400,
                    child: resourcesAsync.when(
                      data: (resources) {
                        if (resources.isEmpty) {
                          return _buildEmptyState();
                        }
                        return _buildResourcesGrid(resources);
                      },
                      loading: () => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      error: (error, stack) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 48),
                            const SizedBox(height: 16),
                            Text(
                              'Error loading resources: $error',
                              style: const TextStyle(color: Colors.red, fontFamily: 'SF Pro Display'),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => ref.invalidate(knowledgeResourcesProvider(filters)),
                              child: const Text('Retry', style: TextStyle(fontFamily: 'SF Pro Display')),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Upload Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _showUploadDialog,
                      icon: const Icon(Icons.upload, size: 20),
                      label: const Text(
                        'Upload Resource',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'SF Pro Display',
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C3AED),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  if (_lastUpdated != null) ...[
                    const SizedBox(height: 16),
                    _buildLastUpdated(),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.description_outlined, size: 64, color: Color(0xFF9CA3AF)),
          const SizedBox(height: 16),
          Text(
            'No ${_categories[_selectedTab].toLowerCase()} resources yet',
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF6B7280),
              fontFamily: 'SF Pro Display',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResourcesGrid(List<Map<String, dynamic>> resources) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: resources.length,
      itemBuilder: (context, index) {
        return _buildResourceCard(resources[index]);
      },
    );
  }

  Widget _buildResourceCard(Map<String, dynamic> resource) {
    final title = resource['title'] as String? ?? 'Untitled';
    final fileUrl = resource['file_url'] as String? ?? '';
    final uploadedAt = resource['uploaded_at'] as String?;
    final category = resource['category'] as String? ?? '';

    final fileType = _getFileType(fileUrl);
    final icon = _getFileIcon(fileType);
    final color = _getFileTypeColor(fileType);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openFile(fileUrl),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 32),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                      fontFamily: 'SF Pro Display',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    fileType.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: color,
                      fontFamily: 'SF Pro Display',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (uploadedAt != null)
                  Text(
                    DateFormat('MMM dd, yyyy').format(DateTime.parse(uploadedAt)),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9CA3AF),
                      fontFamily: 'SF Pro Display',
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.preview, size: 18),
                      color: const Color(0xFF7C3AED),
                      onPressed: () => _openFile(fileUrl),
                      tooltip: 'Preview',
                    ),
                    IconButton(
                      icon: const Icon(Icons.download, size: 18),
                      color: const Color(0xFF7C3AED),
                      onPressed: () => _downloadFile(fileUrl),
                      tooltip: 'Download',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getFileType(String url) {
    if (url.toLowerCase().endsWith('.pdf')) return 'pdf';
    if (url.toLowerCase().endsWith('.pptx') || url.toLowerCase().endsWith('.ppt')) return 'pptx';
    if (url.toLowerCase().endsWith('.docx') || url.toLowerCase().endsWith('.doc')) return 'docx';
    return 'file';
  }

  IconData _getFileIcon(String fileType) {
    switch (fileType) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'pptx':
        return Icons.slideshow;
      case 'docx':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getFileTypeColor(String fileType) {
    switch (fileType) {
      case 'pdf':
        return Colors.red;
      case 'pptx':
        return Colors.orange;
      case 'docx':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Future<void> _openFile(String url) async {
    if (url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _downloadFile(String url) async {
    if (url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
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

  void _showUploadDialog() {
    final titleController = TextEditingController();
    final selectedCategory = ValueNotifier<String?>(null);
    final dialogFileBytes = ValueNotifier<Uint8List?>(null);
    final dialogFileName = ValueNotifier<String?>(null);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            'Upload Resource',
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
                  labelText: 'Title',
                  hintText: 'Enter resource title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                style: const TextStyle(fontFamily: 'SF Pro Display'),
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder<String?>(
                valueListenable: selectedCategory,
                builder: (context, category, _) => DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category),
                  ),
                  style: const TextStyle(fontFamily: 'SF Pro Display'),
                  items: _categories.asMap().entries.map((entry) {
                    return DropdownMenuItem(
                      value: _categoryValues[entry.key],
                      child: Text(entry.value, style: const TextStyle(fontFamily: 'SF Pro Display')),
                    );
                  }).toList(),
                  onChanged: (value) {
                    selectedCategory.value = value;
                  },
                ),
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder<String?>(
                valueListenable: dialogFileName,
                builder: (context, fileName, _) => ElevatedButton.icon(
                  onPressed: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf', 'pptx', 'docx', 'ppt', 'doc'],
                      withData: true,
                    );

                    if (result != null && result.files.single.path != null) {
                      final file = result.files.single;
                      Uint8List? bytes = file.bytes;
                      
                      if (bytes == null && file.path != null && !kIsWeb) {
                        bytes = await File(file.path!).readAsBytes();
                      }

                      if (bytes == null) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Unable to read file'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                        return;
                      }

                      dialogFileBytes.value = bytes;
                      dialogFileName.value = file.name;
                    }
                  },
                  icon: const Icon(Icons.upload_file),
                  label: Text(fileName ?? 'Select File', style: const TextStyle(fontFamily: 'SF Pro Display')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(fontFamily: 'SF Pro Display')),
            ),
            ValueListenableBuilder<String?>(
              valueListenable: selectedCategory,
              builder: (context, category, _) => ValueListenableBuilder<Uint8List?>(
                valueListenable: dialogFileBytes,
                builder: (context, fileBytes, _) => ValueListenableBuilder<String?>(
                  valueListenable: dialogFileName,
                  builder: (context, fileName, _) => ElevatedButton(
                    onPressed: () async {
                      if (titleController.text.isNotEmpty && 
                          category != null && 
                          fileBytes != null &&
                          fileName != null) {
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Uploading file...'),
                              backgroundColor: Colors.blue,
                            ),
                          );
                        }

                        final service = ref.read(resourcesServiceProvider);
                        final fileUrl = await service.uploadFile(
                          fileBytes: fileBytes!,
                          fileName: fileName!,
                          bucketName: 'knowledge_base',
                        );

                        if (fileUrl != null) {
                          final resource = await service.uploadKnowledgeResource(
                            title: titleController.text,
                            category: category!,
                            fileUrl: fileUrl,
                          );

                          if (resource != null && context.mounted) {
                            setState(() {
                              _lastUpdated = DateTime.now();
                            });
                            
                            ref.invalidate(knowledgeResourcesProvider({
                              'category': category,
                              'search': _searchQuery.isEmpty ? null : _searchQuery,
                            }));
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✅ Resource uploaded successfully.'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        } else if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('❌ Failed to upload file. Please try again.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please fill all fields and select a file'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C3AED),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Upload', style: TextStyle(fontFamily: 'SF Pro Display')),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

