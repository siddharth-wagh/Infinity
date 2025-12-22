import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/auth_service.dart';
import '../../shared/date_utils.dart' as CustomDateUtils;
import '../../shared/uppercase_text_formatter.dart';
import '../../services/voice_task_assistant.dart';
import '../../widgets/uppercase_text_field.dart';
import '../../widgets/premium_dropdown.dart';
import '../../widgets/voice_ui_components.dart';

class NewTouchpointScreen extends ConsumerStatefulWidget {
  final String? clientId;
  
  const NewTouchpointScreen({super.key, this.clientId});

  @override
  ConsumerState<NewTouchpointScreen> createState() => _NewTouchpointScreenState();
}

class _NewTouchpointScreenState extends ConsumerState<NewTouchpointScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _clientSearchController = TextEditingController();
  
  DateTime? _selectedDate;
  String _selectedType = 'meeting';
  TouchpointStatus _selectedStatus = TouchpointStatus.scheduled;
  Client? _selectedClient;
  List<Client> _clientSuggestions = [];
  bool _isSearching = false;
  Timer? _searchDebounceTimer;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    
    // If clientId is provided, pre-select that client
    if (widget.clientId != null) {
      _loadClient(widget.clientId!);
    }
  }

  /// Start voice task creation for Touchpoint
  Future<void> _startVoiceTaskCreation(BuildContext context) async {
    // TODO: Restore voice task assistant provider when available
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voice task creation not yet implemented')),
    );
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _titleController.dispose();
    _notesController.dispose();
    _clientSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadClient(String clientId) async {
    final clientsAsync = ref.read(clientsProvider);
    clientsAsync.whenData((clients) {
      final client = clients.firstWhere(
        (c) => c.id == clientId,
        orElse: () => throw Exception('Client not found'),
      );
      setState(() {
        _selectedClient = client;
        _clientSearchController.text = client.name;
      });
    });
  }

  void _searchClients(String query) {
    // Cancel previous timer
    _searchDebounceTimer?.cancel();
    
    // Set new timer for debounced search
    _searchDebounceTimer = Timer(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      
      if (query.isEmpty) {
        setState(() {
          _clientSuggestions = [];
          _isSearching = false;
        });
        return;
      }

      setState(() {
        _isSearching = true;
      });

      final clientsAsync = ref.read(clientsProvider);
      clientsAsync.whenData((clients) {
        final suggestions = clients
            .where((client) =>
                client.name.toLowerCase().startsWith(query.toLowerCase()) ||
                (client.email?.toLowerCase().startsWith(query.toLowerCase()) ?? false))
            .take(5)
            .toList();

        if (mounted) {
          setState(() {
            _clientSuggestions = suggestions;
            _isSearching = false;
          });
        }
      });
    });
  }

  Future<void> _submitTouchpoint() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a client'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a date'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Get current user ID for assignment
      final currentUser = ref.read(currentUserProvider);
      final supabaseService = ref.read(supabaseDataServiceProvider);
      
      // Create Touchpoint object
      final touchpoint = Touchpoint(
        id: const Uuid().v4(),
        clientId: _selectedClient!.id,
        title: _titleController.text,
        date: _selectedDate!,
        type: _selectedType,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        status: _selectedStatus,
        assignedMfdUserId: currentUser?.id,
      );

      await supabaseService.addTouchpoint(touchpoint);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Touchpoint created successfully'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating touchpoint: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Touchpoint'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: VoiceMicButton(
              onPressed: () => _startVoiceTaskCreation(context),
              isActive: false, // TODO: Restore voice task assistant provider
              tooltip: 'Voice Task Creation',
              size: 40,
            ),
          ),
          TextButton(
            onPressed: _submitTouchpoint,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Voice status display
          VoiceStatusDisplay(),
          
          // Form content
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Client Selection
              Text(
                'Client',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _clientSearchController,
                decoration: InputDecoration(
                  hintText: 'Search for a client...',
                  prefixIcon: const Icon(Icons.person),
                  suffixIcon: _selectedClient != null
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _selectedClient = null;
                              _clientSearchController.clear();
                              _clientSuggestions = [];
                            });
                          },
                        )
                      : null,
                  border: const OutlineInputBorder(),
                ),
                onChanged: _searchClients,
                validator: (value) {
                  if (_selectedClient == null) {
                    return 'Please select a client';
                  }
                  return null;
                },
              ),
              
              // Client Suggestions
              if (_clientSuggestions.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _clientSuggestions.length,
                    itemBuilder: (context, index) {
                      final client = _clientSuggestions[index];
                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(client.name.isNotEmpty ? client.name[0].toUpperCase() : '?'),
                        ),
                        title: Text(client.name),
                        subtitle: Text(client.email ?? 'No email'),
                        onTap: () {
                          setState(() {
                            _selectedClient = client;
                            _clientSearchController.text = client.name;
                            _clientSuggestions = [];
                          });
                        },
                      );
                    },
                  ),
                ),
              
              // No results found
              if (_clientSearchController.text.isNotEmpty && _clientSuggestions.isEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade50,
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off, size: 32, color: Colors.grey),
                        SizedBox(height: 8),
                        Text(
                          'No results found',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Try a different search term',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              
              const SizedBox(height: 24),
              
              // Title
              Text(
                'Title',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              UppercaseGeneralField(
                controller: _titleController,
                label: '',
                hint: 'Enter touchpoint title...',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 24),
              
              // Type
              Text(
                'Type',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              PremiumDropdown<String>(
                value: _selectedType,
                items: [
                  'meeting',
                  'call',
                  'email',
                  'other',
                  'birthday',
                ].map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                  });
                },
              ),
              
              const SizedBox(height: 24),
              
              // Date
              Text(
                'Date',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    setState(() {
                      _selectedDate = date;
                    });
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _selectedDate != null
                        ? CustomDateUtils.DateUtils.formatDate(_selectedDate!)
                        : 'Select Date',
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Status
              Text(
                'Status',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              PremiumDropdown<TouchpointStatus>(
                value: _selectedStatus,
                items: TouchpointStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                },
              ),
              
              const SizedBox(height: 24),
              
              // Notes
              Text(
                'Notes',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              UppercaseGeneralField(
                controller: _notesController,
                label: '',
                hint: 'Enter any additional notes...',
                maxLines: 3,
              ),
              
              const SizedBox(height: 32),
              
              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitTouchpoint,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Create Touchpoint',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
            ),
          ),
        ],
      ),
    );
  }
}
