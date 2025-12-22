import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../goal_identification/retirement_calculator.dart';
import '../goal_identification/child_education_calculator_new.dart';
import '../goal_identification/surplus_calculator.dart';
import '../../shared/section_card.dart';
import 'package:animations/animations.dart';
import '../../data/providers.dart';
import '../../shared/uppercase_text_formatter.dart';

class GoalIdentificationScreen extends ConsumerStatefulWidget {
  final String clientId;

  const GoalIdentificationScreen({super.key, required this.clientId});

  @override
  ConsumerState<GoalIdentificationScreen> createState() => _GoalIdentificationScreenState();
}

class _GoalIdentificationScreenState extends ConsumerState<GoalIdentificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  ToolType _selectedType = ToolType.risk;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _showAddToolDialog() {
    _notesController.clear();
    _selectedDate = DateTime.now();
    _selectedType = ToolType.risk;

    showDialog(
      context: context,
      builder: (context) => _buildToolDialog(),
    );
  }

  void _showEditToolDialog(UsedTool tool) {
    _notesController.text = tool.notes ?? '';
    _selectedDate = tool.date;
    _selectedType = tool.type;

    showDialog(
      context: context,
      builder: (context) => _buildToolDialog(tool: tool),
    );
  }

  Widget _buildToolDialog({UsedTool? tool}) {
    return AlertDialog(
      title: Text(tool == null ? 'Add Tool Usage' : 'Edit Tool Usage'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<ToolType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Tool Type',
                  border: OutlineInputBorder(),
                ),
                items: ToolType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_getToolDisplayName(type)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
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
                    labelText: 'Date Used',
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _selectedDate != null
                        ? DateFormat('MMM dd, yyyy').format(_selectedDate!)
                        : 'Select Date',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(,
inputFormatters: [UppercaseTextFormatter()],
),
                  hintText: 'Enter any observations or results...',
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_selectedDate != null) {
              final firestoreService = ref.read(firestoreServiceProvider);
              
              if (tool == null) {
                // Add new tool usage
                final newTool = UsedTool(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  clientId: widget.clientId, // Add this line
                  type: _selectedType,
                  date: _selectedDate!,
                  notes: _notesController.text.isEmpty ? null : _notesController.text,
                );
                
                await firestoreService.addClientUsedTool(widget.clientId, newTool);
              } else {
                // Update existing tool usage
                final updatedTool = tool.copyWith(
                  clientId: widget.clientId, // Add this line
                  type: _selectedType,
                  date: _selectedDate!,
                  notes: _notesController.text.isEmpty ? null : _notesController.text,
                );
                
                await firestoreService.updateClientUsedTool(widget.clientId, updatedTool);
              }
              
              if (mounted) {
                Navigator.of(context).pop();
                ref.invalidate(clientUsedToolsProvider(widget.clientId));
              }
            }
          },
          child: Text(tool == null ? 'Add' : 'Update'),
        ),
      ],
    );
  }

  String _getToolDisplayName(ToolType type) {
    switch (type) {
      case ToolType.risk:
        return 'Risk Assessment Tool';
      case ToolType.hlv:
        return 'Human Life Value (HLV) Calculator';
      case ToolType.surplus:
        return 'Surplus Calculator';
      case ToolType.cashSurplus:
        return 'Cash Surplus Calculator';
      case ToolType.childEducation:
        return 'Child Education Calculator';
      case ToolType.other:
        return 'Other Tool';
    }
  }

  IconData _getToolIcon(ToolType type) {
    switch (type) {
      case ToolType.risk:
        return Icons.assessment;
      case ToolType.hlv:
        return Icons.person;
      case ToolType.surplus:
        return Icons.calculate;
      case ToolType.cashSurplus:
        return Icons.account_balance_wallet;
      case ToolType.childEducation:
        return Icons.school;
      case ToolType.other:
        return Icons.build;
    }
  }

  Color _getToolColor(ToolType type) {
    switch (type) {
      case ToolType.risk:
        return Colors.purple;
      case ToolType.hlv:
        return Colors.blue;
      case ToolType.surplus:
        return Colors.green;
      case ToolType.cashSurplus:
        return Colors.orange;
      case ToolType.childEducation:
        return Colors.green;
      case ToolType.other:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final toolsAsync = ref.watch(clientUsedToolsProvider(widget.clientId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Goal Identification'),
        actions: [
          IconButton(
            tooltip: 'Retirement Calculator',
            icon: const Icon(Icons.calculate),
            onPressed: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 350),
                  reverseTransitionDuration: const Duration(milliseconds: 250),
                  pageBuilder: (_, __, ___) => RetirementCalculatorScreen(clientId: widget.clientId),
                  transitionsBuilder: (_, animation, secondary, child) {
                    return SharedAxisTransition(
                      animation: animation,
                      secondaryAnimation: secondary,
                      transitionType: SharedAxisTransitionType.scaled,
                      child: child,
                    );
                  },
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Education Calculator',
            icon: const Icon(Icons.school),
            onPressed: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 350),
                  reverseTransitionDuration: const Duration(milliseconds: 250),
                  pageBuilder: (_, __, ___) => EducationCalculatorScreen(clientId: widget.clientId),
                  transitionsBuilder: (_, animation, secondary, child) {
                    return SharedAxisTransition(
                      animation: animation,
                      secondaryAnimation: secondary,
                      transitionType: SharedAxisTransitionType.scaled,
                      child: child,
                    );
                  },
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Cash Surplus Calculator',
            icon: const Icon(Icons.savings),
            onPressed: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 350),
                  reverseTransitionDuration: const Duration(milliseconds: 250),
                  pageBuilder: (_, __, ___) => SurplusCalculatorScreen(clientId: widget.clientId),
                  transitionsBuilder: (_, animation, secondary, child) {
                    return SharedAxisTransition(
                      animation: animation,
                      secondaryAnimation: secondary,
                      transitionType: SharedAxisTransitionType.scaled,
                      child: child,
                    );
                  },
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddToolDialog,
          ),
        ],
      ),
      body: toolsAsync.when(
        data: (tools) {
          if (tools.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SectionCard(
                    title: 'Plan Your Retirement',
                    subtitle: 'Quickly estimate corpus and required savings',
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            PageRouteBuilder(
                              transitionDuration: const Duration(milliseconds: 350),
                              reverseTransitionDuration: const Duration(milliseconds: 250),
                              pageBuilder: (_, __, ___) => RetirementCalculatorScreen(clientId: widget.clientId),
                              transitionsBuilder: (_, animation, secondary, child) {
                                return SharedAxisTransition(
                                  animation: animation,
                                  secondaryAnimation: secondary,
                                  transitionType: SharedAxisTransitionType.scaled,
                                  child: child,
                                );
                              },
                            ),
                          );
                        },
                        icon: const Icon(Icons.calculate),
                        label: const Text('Open Calculator'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SectionCard(
                    title: 'Child Education Planning',
                    subtitle: 'Plan for your child\'s education expenses',
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            PageRouteBuilder(
                              transitionDuration: const Duration(milliseconds: 350),
                              reverseTransitionDuration: const Duration(milliseconds: 250),
                              pageBuilder: (_, __, ___) => ChildEducationCalculatorNewScreen(clientId: widget.clientId),
                              transitionsBuilder: (_, animation, secondary, child) {
                                return SharedAxisTransition(
                                  animation: animation,
                                  secondaryAnimation: secondary,
                                  transitionType: SharedAxisTransitionType.scaled,
                                  child: child,
                                );
                              },
                            ),
                          );
                        },
                        icon: const Icon(Icons.school),
                        label: const Text('Open Calculator'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SectionCard(
                    title: 'Cash Surplus Analysis',
                    subtitle: 'Calculate your savings potential and projections',
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            PageRouteBuilder(
                              transitionDuration: const Duration(milliseconds: 350),
                              reverseTransitionDuration: const Duration(milliseconds: 250),
                              pageBuilder: (_, __, ___) => SurplusCalculatorScreen(clientId: widget.clientId),
                              transitionsBuilder: (_, animation, secondary, child) {
                                return SharedAxisTransition(
                                  animation: animation,
                                  secondaryAnimation: secondary,
                                  transitionType: SharedAxisTransitionType.scaled,
                                  child: child,
                                );
                              },
                            ),
                          );
                        },
                        icon: const Icon(Icons.savings),
                        label: const Text('Open Calculator'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.build, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No goal identification tools used yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        SizedBox(height: 8),
                        Text('Track which goal identification tools you use with this client', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          // Sort tools by date (most recent first)
          final sortedTools = List<UsedTool>.from(tools)
            ..sort((a, b) => b.date.compareTo(a.date));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedTools.length,
            itemBuilder: (context, index) {
              final tool = sortedTools[index];
              
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getToolColor(tool.type),
                    child: Icon(
                      _getToolIcon(tool.type),
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    _getToolDisplayName(tool.type),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat('MMM dd, yyyy').format(tool.date),
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      if (tool.notes != null && tool.notes!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          tool.notes!,
                          style: const TextStyle(fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showEditToolDialog(tool);
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(tool);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'goalIdentificationFab_${widget.clientId}',
        onPressed: _showAddToolDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showDeleteConfirmation(UsedTool tool) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Tool Usage'),
        content: Text('Are you sure you want to delete the "${_getToolDisplayName(tool.type)}" entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final firestoreService = ref.read(firestoreServiceProvider);
              await firestoreService.deleteClientUsedTool(widget.clientId, tool.id);
              
              if (mounted) {
                Navigator.of(context).pop();
                ref.invalidate(clientUsedToolsProvider(widget.clientId));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
} 