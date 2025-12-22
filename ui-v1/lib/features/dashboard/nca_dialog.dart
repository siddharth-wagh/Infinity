import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/auth_service.dart';
import '../../services/google_sheets_auto_sync_service.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../shared/universal_text_formatters.dart';
import '../../shared/indian_currency_formatter.dart';
import '../../widgets/money_field_with_watermark.dart';
import '../../widgets/premium_dropdown.dart';
import '../../widgets/blink_highlight.dart';
import '../../widgets/time_picker_clock.dart';
import '../../widgets/voice_record_button.dart';
class NcaEbuDialog extends ConsumerStatefulWidget {
  final dynamic entry;
  final bool isNca;
  final void Function({required bool isNca, required String entryId, required bool isNew})? onSave;
  const NcaEbuDialog({
    super.key,
    this.entry,
    required this.isNca,
    this.onSave,
  });
  @override
  ConsumerState<NcaEbuDialog> createState() => _NcaEbuDialogState();
}
class _NcaEbuDialogState extends ConsumerState<NcaEbuDialog> {
  final _formKey = GlobalKey<FormState>();
  
  // Common form controllers
  final _amountController = TextEditingController();
  final _processController = TextEditingController();
  final _taskTypeController = TextEditingController();
  final _taskDescriptionController = TextEditingController();
  final _taskMediumController = TextEditingController();
  final _remarkController = TextEditingController();
  final _productController = TextEditingController();
  final _notesController = TextEditingController();
  final _turnaroundTimeController = TextEditingController();
  final _prospectNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _areaController = TextEditingController();
  final _sourceDescriptionController = TextEditingController();
  final _prospectSearchController = TextEditingController();
  final _dependantsController = TextEditingController();
  final _sourcedByController = TextEditingController();
  
  // Search debounce timer
  Timer? _searchDebounceTimer;
  
  // EBU specific controllers
  final _taskSubTypeController = TextEditingController();
  
  // State variables
  String? _selectedClientId;
  DateTime? _selectedDate;
  DateTime? _selectedDueDate;
  DateTime? _selectedClosingDate;
  int? _turnaroundTime;
  // Time fields
  TimeOfDay? _selectedTime;
  bool _isAllDay = false;
  
  // EBU specific state
  BusinessOpportunity _selectedBusinessOpportunity = BusinessOpportunity.none;
  bool _businessOpportunityOpened = false;
  String? _selectedTaskMedium;
  String? _selectedTaskSubcategory;
  EbuStatus? _selectedStatus;
  String? _selectedOpportunity;
  List<String> _selectedTools = []; // Multiple tools selection
  bool _isToolsDropdownExpanded = false; // Tools dropdown expansion state
  String? _selectedProductType; // SIP, Lumpsum, SWP, Term, Mediclaim, Other
  
  // NCA specific state variables
  String? _selectedAgeGroup; // 18-24, 25-40, 40-50, 50-60, 60+
  String? _selectedGender; // Male, Female, Other
  String? _selectedMaritalStatus; // Married, Unmarried, Divorcee, Widowed
  String? _selectedOccupation; // Retired, Service, Business, Professional, Self Employed, Housemaker
  String? _selectedIncomeGroup; // 0-3L, 3-6L, 6-12L, 12-25L, 25-50L, 50L+
  String? _selectedSource; // Natural Market, IAP, Business group networking, etc.
  String? _selectedSourcedBy; // Sourced By field
  
  // Prospect search functionality
  List<String> _existingProspects = [];
  List<String> _filteredProspects = [];
  int _entriesAdded = 0;
  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    
    // Add listener to prospect name controller for immediate updates
    _prospectNameController.addListener(() {
      setState(() {});
    });
    
    // Populate form if editing
    if (widget.entry != null) {
      _populateForm();
    }
    
    // Load existing prospects from NCA entries
    _loadExistingProspects();
  }
  
  void _loadExistingProspects() {
    // Load prospects from NCA entries provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ncaAsync = ref.read(ncaEntriesProvider);
      ncaAsync.whenData((ncaEntries) {
        // Extract unique prospect names
        final prospectNames = ncaEntries
            .where((nca) => nca.prospectName != null && nca.prospectName!.isNotEmpty)
            .map((nca) => nca.prospectName!)
            .toSet()
            .toList()
          ..sort();
        
        if (mounted) {
          setState(() {
            _existingProspects = prospectNames;
          });
        }
      });
    });
  }
  
  void _refreshExistingProspects() {
    // Refresh prospects list - call this when dialog opens
    final ncaAsync = ref.read(ncaEntriesProvider);
    ncaAsync.whenData((ncaEntries) {
      // Extract unique prospect names
      final prospectNames = ncaEntries
          .where((nca) => nca.prospectName != null && nca.prospectName!.isNotEmpty)
          .map((nca) => nca.prospectName!)
          .toSet()
          .toList()
        ..sort();
      
      _existingProspects = prospectNames;
    });
  }
  List<DropdownMenuItem<String>> _subcategoryItemsFor(String? medium) {
    final List<String> items;
    switch (medium) {
      case 'Online':
        items = const ['Appointment Booking', 'Review', 'Audit', 'Goal Identification', '7 Step Process', 'Information Update', 'Awareness', 'Survey'];
        break;
      case 'Offline':
        items = const ['Appointment Booking', 'Review', 'Audit', 'Goal Identification', '7 Step Process', 'Information Update', 'Awareness', 'Survey'];
        break;
      case 'Tele':
        items = const ['Appointment Booking', 'Review', 'Audit', 'Goal Identification', '7 Step Process', 'Information Update', 'Awareness', 'Survey'];
        break;
      case 'Hybrid':
        items = const ['Appointment Booking', 'Review', 'Audit', 'Goal Identification', '7 Step Process', 'Information Update', 'Awareness', 'Survey'];
        break;
      default:
        items = const ['Appointment Booking', 'Review', 'Audit', 'Goal Identification', '7 Step Process', 'Information Update', 'Awareness', 'Survey'];
    }
    return items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList();
  }
  Widget _buildToolsUsedDropdown() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dropdown header
          InkWell(
            onTap: () {
              setState(() {
                _isToolsDropdownExpanded = !_isToolsDropdownExpanded;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Text(
                    'Tools Used',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _selectedTools.isEmpty 
                        ? 'Select tools...' 
                        : '${_selectedTools.length} selected',
                    style: TextStyle(
                      fontSize: 14,
                      color: _selectedTools.isEmpty ? Colors.grey[500] : Colors.blue[600],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isToolsDropdownExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          // Dropdown content
          if (_isToolsDropdownExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  'Retirement',
                  'Cash Surplus',
                  'Risk Appetite',
                  'Child Education',
                  'SIP/SWP Calc',
                ].map((tool) => _buildToolChip(tool)).toList(),
              ),
            ),
        ],
      ),
    );
  }
  Widget _buildToolCheckbox(String tool) {
    final isSelected = _selectedTools.contains(tool);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: CheckboxListTile(
        title: Text(
          tool,
          style: const TextStyle(fontSize: 14),
        ),
        value: isSelected,
        onChanged: (selected) {
          setState(() {
            if (selected == true) {
              _selectedTools.add(tool);
            } else {
              _selectedTools.remove(tool);
            }
          });
        },
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        dense: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        activeColor: Colors.blue,
      ),
    );
  }
  Widget _buildToolChip(String tool) {
    final isSelected = _selectedTools.contains(tool);
    return FilterChip(
      label: Text(
        tool,
        style: TextStyle(
          fontSize: 12,
          color: isSelected ? Colors.white : Colors.grey[700],
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _selectedTools.add(tool);
          } else {
            _selectedTools.remove(tool);
          }
        });
      },
      selectedColor: Colors.blue,
      checkmarkColor: Colors.white,
      backgroundColor: Colors.grey[100],
      side: BorderSide(color: Colors.grey[300]!),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
  
  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _amountController.dispose();
    _processController.dispose();
    _taskTypeController.dispose();
    _taskDescriptionController.dispose();
    _taskMediumController.dispose();
    _remarkController.dispose();
    _productController.dispose();
    _notesController.dispose();
    _taskSubTypeController.dispose();
    _turnaroundTimeController.dispose();
    _prospectNameController.dispose();
    _contactController.dispose();
    _areaController.dispose();
    _sourceDescriptionController.dispose();
    _prospectSearchController.dispose();
    _dependantsController.dispose();
    _sourcedByController.dispose();
    super.dispose();
  }
  Widget _buildSearchableClientSelector(List<Client> clients) {
    // Get the selected client name
    String selectedClientName = 'Search and select a client...';
    if (_selectedClientId != null) {
      try {
        final selectedClient = clients.firstWhere((c) => c.id == _selectedClientId);
        selectedClientName = selectedClient.name;
      } catch (e) {
        selectedClientName = 'Search and select a client...';
      }
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Client',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showClientSearchDialog(clients),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedClientName,
                    style: TextStyle(
                      color: _selectedClientId != null ? Colors.black : Colors.grey.shade600,
                      fontWeight: _selectedClientId != null ? FontWeight.w500 : FontWeight.normal,
                    ),
                  ),
                ),
                const Icon(Icons.search, color: Colors.grey),
              ],
            ),
          ),
        ),
        if (_selectedClientId == null)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Please select a client',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
  InputDecoration _buildCompactInputDecoration(String labelText, {String? hintText, String? prefixText}) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixText: prefixText,
      border: const OutlineInputBorder(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      isDense: true,
    );
  }
  Widget _buildSearchableProspectSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Prospect Name',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showProspectSearchDialog(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _prospectNameController.text.isEmpty 
                        ? 'Search existing prospects or enter new name...' 
                        : _prospectNameController.text,
                    style: TextStyle(
                      color: _prospectNameController.text.isNotEmpty ? Colors.black : Colors.grey.shade600,
                      fontWeight: _prospectNameController.text.isNotEmpty ? FontWeight.w500 : FontWeight.normal,
                    ),
                  ),
                ),
                const Icon(Icons.search, color: Colors.grey),
              ],
            ),
          ),
        ),
        if (_prospectNameController.text.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Please enter prospect name',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
  void _showProspectSearchDialog() {
    final searchController = TextEditingController();
    List<String> filteredProspects = List.from(_existingProspects);
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          // Load prospects when dialog opens
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final ncaAsync = ref.read(ncaEntriesProvider);
            ncaAsync.whenData((ncaEntries) {
              final prospectNames = ncaEntries
                  .where((nca) => nca.prospectName != null && nca.prospectName!.isNotEmpty)
                  .map((nca) => nca.prospectName!)
                  .toSet()
                  .toList()
                ..sort();
              
              _existingProspects = prospectNames;
              setDialogState(() {
                if (searchController.text.isEmpty) {
                  filteredProspects = List.from(_existingProspects);
                } else {
                  filteredProspects = _existingProspects.where((prospect) {
                    return prospect.toLowerCase().startsWith(searchController.text.toLowerCase());
                  }).toList();
                }
              });
            });
          });
          
          return AlertDialog(
            title: const Text('Select or Add Prospect'),
            content: SizedBox(
              width: 400,
              height: 400,
              child: Column(
                children: [
                  TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      hintText: 'SEARCH EXISTING PROSPECTS OR ENTER NEW NAME...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    inputFormatters: UniversalTextFormatters.getNameFormatters(),
                    onChanged: (value) {
                      // Cancel previous timer
                      _searchDebounceTimer?.cancel();
                      
                      // Set new timer for debounced search
                      _searchDebounceTimer = Timer(const Duration(milliseconds: 200), () {
                        setDialogState(() {
                          if (value.isEmpty) {
                            filteredProspects = List.from(_existingProspects);
                          } else {
                            filteredProspects = _existingProspects.where((prospect) {
                              return prospect.toLowerCase().startsWith(value.toLowerCase());
                            }).toList();
                          }
                        });
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredProspects.length + 1, // +1 for "Add new" option
                      itemBuilder: (context, index) {
                        if (index == filteredProspects.length) {
                          // "Add new prospect" option
                          return ListTile(
                            leading: const Icon(Icons.add, color: Colors.blue),
                            title: Text(
                              searchController.text.isEmpty 
                                  ? 'Enter new prospect name above' 
                                  : 'Add "${searchController.text}" as new prospect',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            onTap: searchController.text.isEmpty ? null : () {
                              _prospectNameController.text = searchController.text;
                              if (!_existingProspects.contains(searchController.text)) {
                                _existingProspects.add(searchController.text);
                              }
                              Navigator.of(context).pop();
                              // Trigger rebuild of the main form
                              this.setState(() {});
                            },
                          );
                        }
                        
                        final prospect = filteredProspects[index];
                        final isSelected = prospect == _prospectNameController.text;
                        
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSelected ? Colors.blue : Colors.grey.shade300,
                            child: Text(
                              prospect.isNotEmpty ? prospect[0].toUpperCase() : '?',
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.grey.shade600,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            prospect,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? Colors.blue : Colors.black87,
                            ),
                          ),
                          trailing: isSelected ? const Icon(Icons.check, color: Colors.blue) : null,
                          onTap: () {
                            _prospectNameController.text = prospect;
                            Navigator.of(context).pop();
                            // Trigger rebuild of the main form
                            this.setState(() {});
                          },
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
                child: const Text('Cancel'),
              ),
              if (searchController.text.isNotEmpty)
                ElevatedButton(
                  onPressed: () {
                    _prospectNameController.text = searchController.text;
                    if (!_existingProspects.contains(searchController.text)) {
                      _existingProspects.add(searchController.text);
                    }
                    Navigator.of(context).pop();
                    // Trigger rebuild of the main form
                    this.setState(() {});
                  },
                  child: const Text('Add New'),
                ),
            ],
          );
        },
      ),
    );
  }
  void _showClientSearchDialog(List<Client> clients) {
    final searchController = TextEditingController();
    // Exclude system prospect clients from availability in EBU/NCA selection
    final visibleClients = clients
        .where((c) => !c.id.startsWith('system_prospect_client'))
        .toList();
    List<Client> filteredClients = List.from(visibleClients);
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Select Client'),
            content: SizedBox(
              width: 400,
              height: 400,
              child: Column(
                children: [
                  TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      hintText: 'SEARCH CLIENTS...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    inputFormatters: UniversalTextFormatters.getTextFormatters(),
                    onChanged: (value) {
                      setState(() {
                        filteredClients = visibleClients.where((client) {
                          return client.name.toLowerCase().startsWith(value.toLowerCase());
                        }).toList();
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: filteredClients.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off, size: 48, color: Colors.grey),
                                SizedBox(height: 16),
                                Text(
                                  'No results found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Try a different search term',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredClients.length,
                            itemBuilder: (context, index) {
                              final client = filteredClients[index];
                        final isSelected = client.id == _selectedClientId;
                        
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSelected ? Colors.blue : Colors.grey.shade300,
                            child: Text(
                              client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            client.name,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          subtitle: Text('ID: ${client.id}'),
                          trailing: isSelected ? const Icon(Icons.check, color: Colors.blue) : null,
                          onTap: () {
                            // Update the parent widget's state
                            this.setState(() {
                              _selectedClientId = client.id;
                            });
                            Navigator.of(context).pop();
                          },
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
                child: const Text('Cancel'),
              ),
            ],
          );
        },
      ),
    );
  }
  
  void _populateForm() {
    final entry = widget.entry;
    
    // Common fields
    _selectedClientId = entry.clientId;
    // Format amount with Indian commas for proper display
    _amountController.text = _formatAmountForDisplay(entry.amount);
    _processController.text = entry.process ?? '';
    _taskTypeController.text = entry.taskType ?? '';
    _taskDescriptionController.text = entry.taskDescription ?? '';
    _taskMediumController.text = entry.taskMedium ?? '';
    _remarkController.text = entry.remark ?? '';
    _productController.text = entry.product ?? '';
    _notesController.text = entry.notes ?? '';
    _selectedDate = entry.date;
    _selectedDueDate = entry.dueDate;
    _selectedClosingDate = entry.closingDate;
    _turnaroundTime = entry is NCA ? entry.turnaroundTime : null;
    
    // Populate time fields
    if (entry is NCA) {
      _isAllDay = entry.isAllDay;
      if (entry.time != null && !_isAllDay) {
        final timeParts = entry.time!.split(':');
        if (timeParts.length == 2) {
          _selectedTime = TimeOfDay(
            hour: int.tryParse(timeParts[0]) ?? 0,
            minute: int.tryParse(timeParts[1]) ?? 0,
          );
        }
      }
    } else if (entry is EBU) {
      _isAllDay = entry.isAllDay;
      if (entry.time != null && !_isAllDay) {
        final timeParts = entry.time!.split(':');
        if (timeParts.length == 2) {
          _selectedTime = TimeOfDay(
            hour: int.tryParse(timeParts[0]) ?? 0,
            minute: int.tryParse(timeParts[1]) ?? 0,
          );
        }
      }
    }
    
    
    // Populate turnaround time controller
    if (_turnaroundTime != null) {
      _turnaroundTimeController.text = _turnaroundTime.toString();
    }
    
    // NCA specific fields
    if (widget.isNca && entry is NCA) {
      _prospectNameController.text = entry.prospectName ?? '';
      _selectedAgeGroup = entry.ageGroup;
      _selectedGender = entry.gender;
      _selectedMaritalStatus = entry.maritalStatus;
      _selectedOccupation = entry.occupation;
      _selectedIncomeGroup = entry.incomeGroup;
      _contactController.text = entry.contact ?? '';
      _areaController.text = entry.area ?? '';
      _selectedSource = entry.source;
      _sourceDescriptionController.text = entry.sourceDescription ?? '';
      _dependantsController.text = entry.dependants?.toString() ?? '';
      _sourcedByController.text = entry.sourcedBy ?? '';
      _selectedTools = entry.toolsUsed ?? [];
      _isToolsDropdownExpanded = false; // Reset dropdown state
    }
    
    // EBU specific fields
    if (!widget.isNca && entry is EBU) {
      // Validate taskMedium value against dropdown options
      const validTaskMediums = ['Online', 'Offline', 'Telephone', 'Hybrid'];
      _selectedTaskMedium = validTaskMediums.contains(entry.taskMedium) ? entry.taskMedium : null;
      _selectedTaskSubcategory = entry.taskSubType;
      _taskSubTypeController.text = entry.taskSubType ?? '';
      _businessOpportunityOpened = entry.businessOpportunityOpened ?? false;
      _selectedBusinessOpportunity = entry.businessOpportunityType ?? BusinessOpportunity.none;
      _selectedStatus = entry.status;
      _selectedProductType = entry.product;
      _selectedTools = entry.toolsUsed ?? [];
      _isToolsDropdownExpanded = false; // Reset dropdown state
    }
  }
  
  /// Format amount with Indian comma system for display
  String _formatAmountForDisplay(double amount) {
    String text = amount.toStringAsFixed(0);
    
    // Indian numbering system: first comma after 3 digits from right, then every 2 digits
    if (text.length <= 3) return text;
    
    // Reverse the string to work from right to left
    String reversed = text.split('').reversed.join('');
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
  
  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsProvider);
    
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.entry == null 
                          ? 'Add ${widget.isNca ? "Prospect" : "EBU"} Entry' 
                          : 'Edit ${widget.isNca ? "Prospect" : "EBU"} Entry',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  VoiceRecordButton(
                    onTaskAdded: (taskText) {
                      _taskDescriptionController.text = taskText;
                      setState(() {});
                    },
                  ),
                  if (widget.entry == null && _entriesAdded > 0) ...[
                    const SizedBox(width: 12),
                  BlinkHighlight(
                    trigger: _entriesAdded,
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle, size: 14, color: Colors.green),
                          const SizedBox(width: 4),
                          Text(
                            '$_entriesAdded added',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ],
                ],
              ),
              const SizedBox(height: 24),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Main content in rows
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left column
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Prospect Name (NCA only) - Searchable prospect selector
                                  if (widget.isNca)
                                    _buildSearchableProspectSelector(),
                                  if (widget.isNca)
                                    const SizedBox(height: 16),
                                  
                                  const SizedBox(height: 16),
                                  
                                  // Process - REMOVED as per requirements
                                  
                                  // Age Group (NCA only)
                                  if (widget.isNca)
                                    PremiumDropdown<String>(
                                      value: _selectedAgeGroup,
                                      labelText: 'Age Group',
                                      items: const [
                                        DropdownMenuItem(value: '18-24', child: Text('18-24')),
                                        DropdownMenuItem(value: '25-40', child: Text('25-40')),
                                        DropdownMenuItem(value: '40-50', child: Text('40-50')),
                                        DropdownMenuItem(value: '50-60', child: Text('50-60')),
                                        DropdownMenuItem(value: '60+', child: Text('60+')),
                                      ],
                                      onChanged: (v) => setState(() => _selectedAgeGroup = v),
                                    ),
                                  if (widget.isNca)
                                    const SizedBox(height: 16),
                                  
                                  // Gender (NCA only)
                                  if (widget.isNca)
                                    PremiumDropdown<String>(
                                      value: _selectedGender,
                                      labelText: 'Gender',
                                      items: const [
                                        DropdownMenuItem(value: 'Male', child: Text('Male')),
                                        DropdownMenuItem(value: 'Female', child: Text('Female')),
                                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                                      ],
                                      onChanged: (v) => setState(() => _selectedGender = v),
                                    ),
                                  if (widget.isNca)
                                    const SizedBox(height: 16),
                                  
                                  // Marital Status (NCA only)
                                  if (widget.isNca)
                                    PremiumDropdown<String>(
                                      value: _selectedMaritalStatus,
                                      labelText: 'Marital Status',
                                      items: const [
                                        DropdownMenuItem(value: 'Married', child: Text('Married')),
                                        DropdownMenuItem(value: 'Unmarried', child: Text('Unmarried')),
                                        DropdownMenuItem(value: 'Divorcee', child: Text('Divorcee')),
                                        DropdownMenuItem(value: 'Widowed', child: Text('Widowed')),
                                      ],
                                      onChanged: (v) => setState(() => _selectedMaritalStatus = v),
                                    ),
                                  if (widget.isNca)
                                    const SizedBox(height: 16),
                                  
                                  // Occupation (NCA only)
                                  if (widget.isNca)
                                    PremiumDropdown<String>(
                                      value: _selectedOccupation,
                                      labelText: 'Occupation',
                                      items: const [
                                        DropdownMenuItem(value: 'Retired', child: Text('Retired')),
                                        DropdownMenuItem(value: 'Service', child: Text('Service')),
                                        DropdownMenuItem(value: 'Business', child: Text('Business')),
                                        DropdownMenuItem(value: 'Professional', child: Text('Professional')),
                                        DropdownMenuItem(value: 'Self Employed', child: Text('Self Employed')),
                                        DropdownMenuItem(value: 'Housemaker', child: Text('Housemaker')),
                                      ],
                                      onChanged: (v) => setState(() => _selectedOccupation = v),
                                    ),
                                  if (widget.isNca)
                                    const SizedBox(height: 16),
                                  
                                  // Income Group (NCA only)
                                  if (widget.isNca)
                                    PremiumDropdown<String>(
                                      value: _selectedIncomeGroup,
                                      labelText: 'Income Group',
                                      items: const [
                                        DropdownMenuItem(value: '0-3L', child: Text('0-3L')),
                                        DropdownMenuItem(value: '3-6L', child: Text('3-6L')),
                                        DropdownMenuItem(value: '6-12L', child: Text('6-12L')),
                                        DropdownMenuItem(value: '12-25L', child: Text('12-25L')),
                                        DropdownMenuItem(value: '25-50L', child: Text('25-50L')),
                                        DropdownMenuItem(value: '50L+', child: Text('50L+')),
                                      ],
                                      onChanged: (v) => setState(() => _selectedIncomeGroup = v),
                                    ),
                                  if (widget.isNca)
                                    const SizedBox(height: 16),
                                  
                                  // Contact (NCA only)
                                  if (widget.isNca)
                                    TextFormField(
                                      controller: _contactController,
                                      keyboardType: TextInputType.phone,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s\(\)]')),
                                        UppercaseTextFormatter(),
                                      ],
                                      decoration: const InputDecoration(
                                        labelText: 'Contact',
                                        border: OutlineInputBorder(),
                                        hintText: 'Phone number (numbers only)',
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter contact information';
                                        }
                                        // Validate that it contains only numbers and allowed characters
                                        if (!RegExp(r'^[0-9+\-\s\(\)]+$').hasMatch(value)) {
                                          return 'Please enter a valid phone number';
                                        }
                                        return null;
                                      },
                                    ),
                                  if (widget.isNca)
                                    const SizedBox(height: 16),
                                  
                                  // Dependants (NCA only)
                                  if (widget.isNca)
                                    TextFormField(
                                      controller: _dependantsController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      decoration: const InputDecoration(
                                        labelText: 'Dependants',
                                        border: OutlineInputBorder(),
                                        hintText: 'Number of dependants',
                                      ),
                                    ),
                                  if (widget.isNca)
                                    const SizedBox(height: 16),
                                  
                                  
                                  // EBU Form Fields (in exact order specified)
                                  if (!widget.isNca) ...[
                                    // 1. Clients
                                    clientsAsync.when(
                                      data: (clients) {
                                        return _buildSearchableClientSelector(clients);
                                      },
                                      loading: () => const CircularProgressIndicator(),
                                      error: (_, __) => const Text('Error loading clients'),
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // 2. Amount (EBU only)
                                    MoneyFieldWithWatermark(
                                      controller: _amountController,
                                      label: 'Amount',
                                      hint: 'Enter amount',
                                      icon: Icons.account_balance_wallet,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter an amount';
                                        }
                                        final amount = IndianCurrencyFormatter.extractValue(value);
                                        if (amount <= 0) {
                                          return 'Please enter a valid amount';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // 3. Task Medium
                                    PremiumDropdown<String>(
                                      value: _selectedTaskMedium,
                                      labelText: 'Task Medium',
                                      items: const [
                                        DropdownMenuItem(value: 'Online', child: Text('Online')),
                                        DropdownMenuItem(value: 'Offline', child: Text('Offline')),
                                        DropdownMenuItem(value: 'Telephone', child: Text('Telephone')),
                                        DropdownMenuItem(value: 'Hybrid', child: Text('Hybrid')),
                                      ],
                                      onChanged: (v) {
                                        setState(() {
                                          _selectedTaskMedium = v;
                                          _selectedTaskSubcategory = null;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // 3. Task Description
                                    TextFormField(
                                      controller: _taskDescriptionController,
                                      decoration: const InputDecoration(
                                        labelText: 'Task Description',
                                        border: OutlineInputBorder(),
                                      ),
                                      maxLines: 2,
                                      inputFormatters: [
                                        UppercaseTextFormatter(),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // 4. Product Type
                                    PremiumDropdown<String>(
                                      value: _selectedProductType,
                                      labelText: 'Product Type',
                                      items: const [
                                        DropdownMenuItem(value: 'SIP', child: Text('SIP')),
                                        DropdownMenuItem(value: 'Lumpsum', child: Text('Lumpsum')),
                                        DropdownMenuItem(value: 'SWP', child: Text('SWP')),
                                        DropdownMenuItem(value: 'Term', child: Text('Term')),
                                        DropdownMenuItem(value: 'Mediclaim', child: Text('Mediclaim')),
                                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                                      ],
                                      onChanged: (v) => setState(() => _selectedProductType = v),
                                    ),
                                    const SizedBox(height: 16),
                                    
                                  ],
                                  
                                  // Task Sub-Type (EBU only)
                                  // Task Sub-Type - REMOVED as per requirements
                                  
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            
                            // Right column - NCA and EBU fields moved here
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // NCA fields
                                  if (widget.isNca) ...[
                                    // Area (NCA only) - Moved to right column
                                    TextFormField(
                                      controller: _areaController,
                                      decoration: const InputDecoration(
                                        labelText: 'Area',
                                        border: OutlineInputBorder(),
                                        hintText: 'Location/Area',
                                      ),
                                      inputFormatters: [
                                        UppercaseTextFormatter(),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // Source (NCA only) - Moved to right column
                                    PremiumDropdown<String>(
                                      value: _selectedSource,
                                      labelText: 'Source',
                                      items: const [
                                        DropdownMenuItem(value: 'Natural Market', child: Text('Natural Market')),
                                        DropdownMenuItem(value: 'IAP', child: Text('IAP')),
                                        DropdownMenuItem(value: 'Business group networking', child: Text('Business group networking')),
                                        DropdownMenuItem(value: 'Social Group Networking', child: Text('Social Group Networking')),
                                        DropdownMenuItem(value: 'Social Media', child: Text('Social Media')),
                                        DropdownMenuItem(value: 'Advertisement', child: Text('Advertisement')),
                                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                                      ],
                                      onChanged: (v) => setState(() => _selectedSource = v),
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // Sourced By (NCA only)
                                    TextFormField(
                                      controller: _sourcedByController,
                                      decoration: const InputDecoration(
                                        labelText: 'Sourced By',
                                        border: OutlineInputBorder(),
                                        hintText: 'Who sourced this prospect',
                                      ),
                                      inputFormatters: [
                                        UppercaseTextFormatter(),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // Source Description (NCA only) - Moved to right column
                                    TextFormField(
                                      controller: _sourceDescriptionController,
                                      decoration: const InputDecoration(
                                        labelText: 'Source Description',
                                        border: OutlineInputBorder(),
                                        hintText: 'Additional details about the source',
                                      ),
                                      maxLines: 2,
                                      inputFormatters: [
                                        UppercaseTextFormatter(),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // Tools Used (NCA only) - Moved to right column
                                    _buildToolsUsedDropdown(),
                                    const SizedBox(height: 16),
                                    
                                    // Remark (NCA only) - Moved to right column under Tools Used
                                    TextFormField(
                                      controller: _notesController,
                                      decoration: const InputDecoration(
                                        labelText: 'Remark',
                                        border: OutlineInputBorder(),
                                      ),
                                      maxLines: 1,
                                      inputFormatters: [
                                        UppercaseTextFormatter(),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // Time picker (NCA only)
                                    TimePickerClock(
                                      label: 'Time (Optional)',
                                      initialTime: _selectedTime,
                                      isAllDay: _isAllDay,
                                      onTimeChanged: (time) {
                                        setState(() => _selectedTime = time);
                                      },
                                      onAllDayChanged: (value) {
                                        setState(() {
                                          _isAllDay = value;
                                          if (value) {
                                            _selectedTime = null;
                                          }
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  
                                  // EBU fields
                                  if (!widget.isNca) ...[
                                    // Tools Used (EBU only) - Moved to right column
                                    _buildToolsUsedDropdown(),
                                    const SizedBox(height: 16),
                                    
                                    // Due Date (EBU only) - Moved to right column
                                    Row(
                                      children: [
                                        Expanded(
                                          child: InkWell(
                                            onTap: () async {
                                              final date = await showDatePicker(
                                                context: context,
                                                initialDate: _selectedDueDate ?? DateTime.now().add(const Duration(days: 7)),
                                                firstDate: DateTime(2020),
                                                lastDate: DateTime(2030),
                                              );
                                              if (date != null) {
                                                setState(() {
                                                  _selectedDueDate = date;
                                                });
                                              }
                                            },
                                            child: InputDecorator(
                                              decoration: const InputDecoration(
                                                labelText: 'Due Date',
                                                border: OutlineInputBorder(),
                                              ),
                                              child: Text(
                                                _selectedDueDate != null
                                                    ? DateFormat('MMM dd, yyyy').format(_selectedDueDate!)
                                                    : 'Select Due Date',
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          onPressed: () {
                                            setState(() {
                                              _selectedDueDate = null;
                                            });
                                          },
                                          icon: const Icon(Icons.clear, color: Colors.red),
                                          tooltip: 'Clear Due Date',
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // Time picker (EBU only)
                                    TimePickerClock(
                                      label: 'Time (Optional)',
                                      initialTime: _selectedTime,
                                      isAllDay: _isAllDay,
                                      onTimeChanged: (time) {
                                        setState(() => _selectedTime = time);
                                      },
                                      onAllDayChanged: (value) {
                                        setState(() {
                                          _isAllDay = value;
                                          if (value) {
                                            _selectedTime = null;
                                          }
                                        });
                                      },
                                    ),
                                    
                                    // Business Opportunity (EBU only) - Moved to right column
                                    Row(
                                      children: [
                                        Expanded(
                                          child: SwitchListTile(
                                            title: const Text('Business Opportunity'),
                                            value: _businessOpportunityOpened,
                                            onChanged: (value) {
                                              setState(() {
                                                _businessOpportunityOpened = value;
                                              });
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (_businessOpportunityOpened) ...[
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller: _notesController,
                                        decoration: const InputDecoration(
                                          labelText: 'Business Opportunity Description',
                                          border: OutlineInputBorder(),
                                          hintText: 'Describe the business opportunity...',
                                        ),
                                        maxLines: 3,
                                        inputFormatters: [
                                          UppercaseTextFormatter(),
                                        ],
                                      ),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  if (widget.entry == null) ...[
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () => _saveEntry(keepDialogOpen: true),
                      icon: const Icon(Icons.playlist_add),
                      label: const Text('Add & Continue'),
                    ),
                  ],
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () => _saveEntry(),
                    child: Text(widget.entry == null ? 'Add' : 'Update'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  String _getBusinessOpportunityLabel(BusinessOpportunity type) {
    switch (type) {
      case BusinessOpportunity.none:
        return 'None';
      case BusinessOpportunity.newDemat:
        return 'New Demat';
      case BusinessOpportunity.sip:
        return 'SIP';
      case BusinessOpportunity.lumpsum:
        return 'Lumpsum';
      case BusinessOpportunity.swp:
        return 'SWP';
      case BusinessOpportunity.term:
        return 'Term';
      case BusinessOpportunity.mediclaim:
        return 'Mediclaim';
      case BusinessOpportunity.referrals:
        return 'Referrals';
      case BusinessOpportunity.other:
        return 'Other';
    }
  }
  
  String _getEbuStatusLabel(EbuStatus status) {
    switch (status) {
      case EbuStatus.followup:
        return 'Follow Up';
      case EbuStatus.closedBySelf:
        return 'Closed By Self';
      case EbuStatus.closedByOther:
        return 'Closed By Other';
      case EbuStatus.cancelled:
        return 'Cancelled';
    }
  }
  
  String? _formatSelectedTime() {
    if (_selectedTime == null || _isAllDay) return null;
    final hour = _selectedTime!.hour.toString().padLeft(2, '0');
    final minute = _selectedTime!.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
  
  Future<void> _saveEntry({bool keepDialogOpen = false}) async {
    if (_formKey.currentState!.validate() && _selectedDate != null &&
        (widget.isNca ? _prospectNameController.text.isNotEmpty : _selectedClientId != null)) {
      final firestoreService = ref.read(firestoreServiceProvider);
      final bool isNewEntry = widget.entry == null;
      String? createdEntryId;
      
      try {
        if (widget.isNca) {
          if (widget.entry == null) {
            // Use a per-user system client ID to avoid cross-tenant conflicts
            // Ensure we have current user to compute per-user ID
            final currentUser = ref.read(authServiceProvider).currentUser;
            if (currentUser == null) {
              throw Exception('User must be authenticated to create system prospect client');
            }
            final prospectClientId = 'system_prospect_client_${currentUser.id}';

            // Check if the system prospect client exists, if not create it
            try {
              final existingClients = await ref.read(clientsProvider.future);

              final systemClientExists = existingClients.any((c) => c.id == prospectClientId);
              
              print('DEBUG: Checking for system prospect client. Exists: $systemClientExists');
              
              if (!systemClientExists) {
                print('DEBUG: Creating system prospect client for foreign key constraint');
                
                // Create system client using the Supabase service
                try {
                  print('DEBUG: Creating system prospect client using Supabase service');
                  final supabaseService = ref.read(supabaseDataServiceProvider);
                  
                  final systemClient = Client(
                    id: prospectClientId,
                    name: 'System Prospect Client',
                    age: 0,
                    riskProfile: 'moderate',
                    area: null,
                    source: 'System',
                    sourcedBy: 'System',
                    email: null,
                    phone: null,
                    netWorthHistory: [],
                    events: [],
                    tasks: [],
                    assignedMfdUserId: currentUser.id, // Explicitly set to satisfy RLS
                  );
                  
                  await supabaseService.addClient(systemClient);
                  print('DEBUG: Successfully created system prospect client via service');
                } catch (directError) {
                  print('DEBUG: Direct insert failed: $directError');
                  // Fallback to using the service method
                  final systemClient = Client(
                    id: prospectClientId,
                    name: 'System Prospect Client',
                    age: 0,
                    riskProfile: 'moderate',
                    area: null,
                    source: 'System',
                    sourcedBy: 'System',
                    email: null,
                    phone: null,
                    netWorthHistory: [],
                    events: [],
                    tasks: [],
                    assignedMfdUserId: currentUser.id,
                  );
                  
                  print('DEBUG: Attempting to create system prospect client via service');
                  final clientId = await ref.read(addClientProvider(systemClient).future);
                  print('DEBUG: Successfully created system prospect client with ID: $clientId');
                }
                
                // Invalidate clients provider to refresh the list
                ref.invalidate(clientsProvider);
                print('DEBUG: Invalidated clients provider');
                
                // Small delay to ensure client is fully created
                await Future.delayed(const Duration(milliseconds: 1000));
              } else {
                print('DEBUG: System prospect client already exists');
              }
            } catch (e) {
              print('DEBUG: Error creating system prospect client: $e');
              print('DEBUG: Error type: ${e.runtimeType}');
              // Don't continue if we can't create the system client
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error creating system prospect client: $e')),
              );
              return;
            }
            
            // Create NCA entry using the special prospect client ID
            print('DEBUG: Creating NCA with prospect name: "${_prospectNameController.text}"');
            final newNca = NCA(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              clientId: prospectClientId, // Use the special prospect client ID
              date: _selectedDate!,
              amount: 0.0, // NCA doesn't have amount field anymore
              month: DateFormat('MMM').format(_selectedDate!),
              process: null, // Process field removed
              productType: null, // Product Type field removed
              taskType: null, // Task Type field removed
              taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
              taskMedium: _selectedTaskMedium,
              remark: _remarkController.text.isEmpty ? null : _remarkController.text,
              dueDate: _selectedDueDate,
              closingDate: null, // Closing Date field removed
              turnaroundTime: null, // TAT field removed
              product: null, // Product field removed
              notes: _notesController.text.isEmpty ? null : _notesController.text,
              toolsUsed: _selectedTools.isNotEmpty ? _selectedTools : null,
              // New NCA fields
              prospectName: _prospectNameController.text.isEmpty ? null : _prospectNameController.text,
              ageGroup: _selectedAgeGroup,
              gender: _selectedGender,
              maritalStatus: _selectedMaritalStatus,
              occupation: _selectedOccupation,
              incomeGroup: _selectedIncomeGroup,
              contact: _contactController.text.isEmpty ? null : _contactController.text,
              area: _areaController.text.isEmpty ? null : _areaController.text,
              source: _selectedSource,
              sourceDescription: _sourceDescriptionController.text.isEmpty ? null : _sourceDescriptionController.text,
              conversionDate: null, // Not shown in form, only in summary
              dependants: _dependantsController.text.isEmpty ? null : int.tryParse(_dependantsController.text),
              sourcedBy: _sourcedByController.text.isEmpty ? null : _sourcedByController.text,
              // Time fields
              time: _formatSelectedTime(),
              isAllDay: _isAllDay,
            );
            
            print('DEBUG: Creating NCA entry - date: ${_selectedDate}, dueDate: $_selectedDueDate, prospectName: ${_prospectNameController.text}');
            print('DEBUG: NCA clientId: ${newNca.clientId}, prospectName: ${newNca.prospectName}');
            print('DEBUG: NCA prospectName field: "${newNca.prospectName}"');
            
            try {
              await ref.read(addNCAProvider(newNca).future);
              print('DEBUG: Successfully created NCA entry for prospect: ${_prospectNameController.text}');
              
              // CRITICAL: Trigger auto-sync to Google Sheets
              print('⚡ Triggering auto-sync after NCA creation...');
              Future.delayed(const Duration(milliseconds: 1500), () async {
                print('⚡ AUTO-SYNC: Syncing NCA to Google Sheets...');
                final success = await GoogleSheetsAutoSyncService().syncNCAToSheets(silent: true);
                print(success ? '⚡ AUTO-SYNC SUCCESS' : '⚡ AUTO-SYNC FAILED');
              });
            } catch (e) {
              print('DEBUG: Error creating NCA entry: $e');
              rethrow;
            }
            
            // Show priority popup after successful NCA creation
            await _showNCAPriorityPopup(newNca, ref);
            createdEntryId = newNca.id;
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Prospect entry added successfully')),
            );
          } else {
            // Update existing NCA entry
            final updatedNca = (widget.entry as NCA).copyWith(
              clientId: _selectedClientId ?? 'new_prospect',
              date: _selectedDate!,
              amount: double.tryParse(_amountController.text) ?? 0.0,
              month: DateFormat('MMM').format(_selectedDate!),
              process: null, // Process field removed
              productType: null, // Product Type field removed
              taskType: null, // Task Type field removed
              taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
              taskMedium: _selectedTaskMedium,
              remark: _remarkController.text.isEmpty ? null : _remarkController.text,
              dueDate: _selectedDueDate,
              closingDate: null, // Closing Date field removed
              turnaroundTime: null, // TAT field removed
              product: null, // Product field removed
              notes: _notesController.text.isEmpty ? null : _notesController.text,
              toolsUsed: _selectedTools.isNotEmpty ? _selectedTools : null,
              // New NCA fields
              prospectName: _prospectNameController.text.isEmpty ? null : _prospectNameController.text,
              ageGroup: _selectedAgeGroup,
              gender: _selectedGender,
              maritalStatus: _selectedMaritalStatus,
              occupation: _selectedOccupation,
              incomeGroup: _selectedIncomeGroup,
              contact: _contactController.text.isEmpty ? null : _contactController.text,
              area: _areaController.text.isEmpty ? null : _areaController.text,
              source: _selectedSource,
              sourceDescription: _sourceDescriptionController.text.isEmpty ? null : _sourceDescriptionController.text,
              conversionDate: null, // Not shown in form, only in summary
              dependants: _dependantsController.text.isEmpty ? null : int.tryParse(_dependantsController.text),
              sourcedBy: _sourcedByController.text.isEmpty ? null : _sourcedByController.text,
              // Time fields
              time: _formatSelectedTime(),
              isAllDay: _isAllDay,
            );
            
            try {
              print('NCA Dialog: Updating NCA entry with ID: ${updatedNca.id}');
              await ref.read(updateNCAProvider(updatedNca).future);
              print('NCA Dialog: Successfully updated NCA entry');
              createdEntryId = updatedNca.id;
              
              // CRITICAL: Trigger auto-sync to Google Sheets
              print('⚡ Triggering auto-sync after NCA update...');
              Future.delayed(const Duration(milliseconds: 1500), () async {
                print('⚡ AUTO-SYNC: Syncing updated NCA to Google Sheets...');
                final success = await GoogleSheetsAutoSyncService().syncNCAToSheets(silent: true);
                print(success ? '⚡ AUTO-SYNC SUCCESS' : '⚡ AUTO-SYNC FAILED');
              });
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Prospect entry updated successfully'),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            } catch (e) {
              print('NCA Dialog: Error updating NCA entry: $e');
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error updating Prospect entry: $e'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 3),
                  ),
                );
              }
            }
          }
          
          // Refresh NCA entries
          ref.invalidate(ncaEntriesProvider);
          ref.invalidate(ncaBySelectedDateProvider);
        } else {
          // EBU logic
          if (widget.entry == null) {
            // Add new EBU entry
            final newEbu = EBU(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              clientId: _selectedClientId!,
              date: _selectedDate!,
              amount: double.tryParse(_amountController.text) ?? 0.0,
              month: DateFormat('MMM').format(_selectedDate!),
              process: _processController.text.isEmpty ? null : _processController.text,
              taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
              taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
              taskMedium: _selectedTaskMedium,
              taskSubType: _selectedTaskSubcategory,
              remark: _remarkController.text.isEmpty ? null : _remarkController.text,
              dueDate: _selectedDueDate,
              closingDate: _selectedClosingDate,
              businessOpportunityOpened: _businessOpportunityOpened,
              businessOpportunityType: _selectedBusinessOpportunity,
              status: _selectedStatus,
              product: _selectedProductType ?? (_productController.text.isEmpty ? null : _productController.text),
              notes: _notesController.text.isEmpty ? null : _notesController.text,
              toolsUsed: _selectedTools.isNotEmpty ? _selectedTools : null,
              // Time fields
              time: _formatSelectedTime(),
              isAllDay: _isAllDay,
            );
            
            await ref.read(addEBUProvider(newEbu).future);
            
            // DISABLED: Auto-sync EBU to Task - EBUs and Tasks should remain separate
            // try {
            //   final clientsAsync = ref.read(clientsProvider);
            //   clientsAsync.when(
            //     data: (clients) {
            //       final client = clients.firstWhere(
            //         (c) => c.id == _selectedClientId,
            //         orElse: () => Client(
            //           id: 'unknown',
            //           name: 'Unknown Client',
            //           age: 0,
            //           riskProfile: 'Unknown',
            //           netWorthHistory: [],
            //           events: [],
            //           tasks: [],
            //         ),
            //       );
            //       
            //       // Create task from EBU entry
            //       final task = EbuTaskSyncService.createTaskFromEbu(newEbu, client.name);
            //       
            //       // Add task to client
            //       ref.read(addTaskProvider((task: task, clientId: _selectedClientId!)).future);
            //       
            //       print('EBU Task Sync: Auto-created task "${task.title}" for client ${client.name}');
            //     },
            //     loading: () => null,
            //     error: (_, __) => null,
            //   );
            // } catch (e) {
            //   print('EBU Task Sync Error: $e');
            // }
            
            // Show priority popup after successful creation
            await _showPriorityPopup(newEbu, ref);
            createdEntryId = newEbu.id;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('EBU entry added successfully')),
            );
          } else {
            // Update existing EBU entry
            final updatedEbu = (widget.entry as EBU).copyWith(
              clientId: _selectedClientId!,
              date: _selectedDate!,
              amount: double.tryParse(_amountController.text) ?? 0.0,
              month: DateFormat('MMM').format(_selectedDate!),
              process: _processController.text.isEmpty ? null : _processController.text,
              taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
              taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
              taskMedium: _selectedTaskMedium,
              taskSubType: _selectedTaskSubcategory,
              remark: _remarkController.text.isEmpty ? null : _remarkController.text,
              dueDate: _selectedDueDate,
              closingDate: _selectedClosingDate,
              businessOpportunityOpened: _businessOpportunityOpened,
              businessOpportunityType: _selectedBusinessOpportunity,
              status: _selectedStatus,
              product: _selectedProductType ?? (_productController.text.isEmpty ? null : _productController.text),
              notes: _notesController.text.isEmpty ? null : _notesController.text,
              toolsUsed: _selectedTools.isNotEmpty ? _selectedTools : null,
              // Time fields
              time: _formatSelectedTime(),
              isAllDay: _isAllDay,
            );
            
            await ref.read(updateEBUProvider(updatedEbu).future);
            createdEntryId = updatedEbu.id;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('EBU entry updated successfully')),
            );
          }
          
          // Refresh EBU entries
          ref.invalidate(ebuEntriesProvider);
        }
        
        if (createdEntryId != null) {
          widget.onSave?.call(isNca: widget.isNca, entryId: createdEntryId, isNew: isNewEntry);
        }

        if (keepDialogOpen && isNewEntry) {
          if (mounted) {
            _resetFormForNextEntry();
          }
          return;
        }
        
        // Close dialog
        if (mounted) {
          Navigator.of(context).pop();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _resetFormForNextEntry() {
    setState(() {
      _entriesAdded++;
      _formKey.currentState?.reset();

      // Reset common controllers
      _amountController.clear();
      _processController.clear();
      _taskTypeController.clear();
      _taskDescriptionController.clear();
      _taskMediumController.clear();
      _remarkController.clear();
      _productController.clear();
      _notesController.clear();
      _turnaroundTimeController.clear();
      _taskSubTypeController.clear();
      _sourceDescriptionController.clear();

      // Reset NCA-specific controllers
      _prospectNameController.clear();
      _contactController.clear();
      _areaController.clear();
      _dependantsController.clear();
      _sourcedByController.clear();

      // Reset selection state
      _selectedDate = DateTime.now();
      _selectedDueDate = null;
      _selectedClosingDate = null;
      _selectedTaskMedium = null;
      _selectedTaskSubcategory = null;
      _selectedStatus = null;
      _selectedBusinessOpportunity = BusinessOpportunity.none;
      _businessOpportunityOpened = false;
      _selectedProductType = null;
      _selectedTools = [];
      _isToolsDropdownExpanded = false;
      _selectedOpportunity = null;
      _turnaroundTime = null;

      if (widget.isNca) {
        _selectedAgeGroup = null;
        _selectedGender = null;
        _selectedMaritalStatus = null;
        _selectedOccupation = null;
        _selectedIncomeGroup = null;
        _selectedSource = null;
        _selectedClientId = null;
      } else {
        _selectedClientId = null;
      }
    });

    if (widget.isNca) {
      _refreshExistingProspects();
    }
  }

  // Show priority popup after EBU creation
  Future<void> _showPriorityPopup(EBU newEbu, WidgetRef ref) async {
    if (!mounted) return;
    
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.priority_high, color: Colors.amber, size: 24),
            const SizedBox(width: 8),
            const Text('Mark as Priority Task?'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Would you like to mark this EBU as a priority task?',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade600, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Priority tasks appear in the Diary\'s Priority Tasks section',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No, Thanks'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.white,
            ),
            child: const Text('Yes, Mark as Priority'),
          ),
        ],
      ),
    );
    if (result == true) {
      // Mark EBU as priority
      final priorityEbu = newEbu.copyWith(isPriority: true);
      try {
        await ref.read(updateEBUProvider(priorityEbu).future);
        ref.invalidate(ebuEntriesProvider);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('EBU marked as priority task!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error marking as priority: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }
  // Show priority popup after NCA creation
  Future<void> _showNCAPriorityPopup(NCA newNca, WidgetRef ref) async {
    if (!mounted) return;
    
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.priority_high, color: Colors.amber, size: 24),
            const SizedBox(width: 8),
            const Text('Mark as Priority Task?'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Would you like to mark this NCA as a priority task?',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade600, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Priority tasks appear in the Diary\'s Priority Tasks section',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No, Thanks'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.white,
            ),
            child: const Text('Yes, Mark as Priority'),
          ),
        ],
      ),
    );
    if (result == true) {
      // Mark NCA as priority
      final priorityNca = newNca.copyWith(isPriority: true);
      try {
        await ref.read(updateNCAProvider(priorityNca).future);
        ref.invalidate(ncaEntriesProvider);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('NCA marked as priority task!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error marking as priority: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }
}