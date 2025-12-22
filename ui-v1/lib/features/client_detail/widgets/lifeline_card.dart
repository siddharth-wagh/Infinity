import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';

class LifelineCard extends ConsumerStatefulWidget {
  final String clientId;

  const LifelineCard({
    super.key,
    required this.clientId,
  });

  @override
  ConsumerState<LifelineCard> createState() => _LifelineCardState();
}

class _LifelineCardState extends ConsumerState<LifelineCard> {
  bool _isEditMode = false;
  DateTime? _editingDob;
  int? _editingRetirementAge;
  final _retirementAgeController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _retirementAgeController.dispose();
    super.dispose();
  }

  void _enableEditMode(Client client) {
    setState(() {
      _isEditMode = true;
      _editingDob = client.dateOfBirth;
      _editingRetirementAge = client.retirementAge ?? 60;
      _retirementAgeController.text = (_editingRetirementAge ?? 60).toString();
    });
  }

  void _cancelEdit() {
    setState(() {
      _isEditMode = false;
      _editingDob = null;
      _editingRetirementAge = null;
      _retirementAgeController.clear();
    });
  }

  Future<void> _saveChanges() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final client = ref.read(selectedClientProvider(widget.clientId));

      if (client == null) {
        throw Exception('Client not found');
      }

      // Validate retirement age
      final retirementAge = int.tryParse(_retirementAgeController.text);
      if (retirementAge == null || retirementAge < 50 || retirementAge > 70) {
        throw Exception('Retirement age must be between 50 and 70');
      }

      // Validate DOB
      if (_editingDob != null && _editingDob!.isAfter(DateTime.now())) {
        throw Exception('Date of Birth cannot be in the future');
      }

      // Calculate current age for validation
      if (_editingDob != null) {
        final currentAge = _calculateCurrentAge(_editingDob!);
        if (retirementAge <= currentAge) {
          throw Exception('Retirement age must be greater than current age');
        }
      }

      // Update client - use provider to trigger auto-sync
      final updatedClient = client.copyWith(
        dateOfBirth: _editingDob,
        retirementAge: retirementAge,
      );

      await ref.read(updateClientProvider(updatedClient).future);

      // Refresh client data
      ref.invalidate(selectedClientProvider(widget.clientId));
      ref.invalidate(clientsProvider);

      setState(() {
        _isEditMode = false;
        _isSaving = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Lifeline updated successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating lifeline: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  int _calculateCurrentAge(DateTime dob) {
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }

  int? _calculateYearsToRetirement(DateTime? dob, int? retirementAge) {
    if (dob == null || retirementAge == null) return null;
    final currentAge = _calculateCurrentAge(dob);
    return retirementAge - currentAge;
  }

  @override
  Widget build(BuildContext context) {
    final client = ref.watch(selectedClientProvider(widget.clientId));

    if (client == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    final dob = _isEditMode ? _editingDob : client.dateOfBirth;
    final retirementAge = _isEditMode
        ? (_editingRetirementAge ?? client.retirementAge ?? 60)
        : (client.retirementAge ?? 60);

    final currentAge = dob != null ? _calculateCurrentAge(dob) : null;
    final yearsToRetire = _calculateYearsToRetirement(dob, retirementAge);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Lifeline',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                    color: Color(0xFF202124),
                  ),
                ),
                if (!_isEditMode)
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: () => _enableEditMode(client),
                    tooltip: 'Edit Lifeline Info',
                    color: const Color(0xFF5F6368),
                  )
                else
                  Row(
                    children: [
                      TextButton(
                        onPressed: _isSaving ? null : _cancelEdit,
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: _isSaving ? null : _saveChanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A73E8),
                          foregroundColor: Colors.white,
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text('Save'),
                      ),
                    ],
                  ),
              ],
            ),
            const Divider(height: 24),

            // Fields Grid
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 600) {
                  // Two columns for wide screens
                  return Row(
                    children: [
                      Expanded(
                        child: _buildDobField(dob),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildRetirementAgeField(retirementAge),
                      ),
                    ],
                  );
                } else {
                  // Single column for narrow screens
                  return Column(
                    children: [
                      _buildDobField(dob),
                      const SizedBox(height: 16),
                      _buildRetirementAgeField(retirementAge),
                    ],
                  );
                }
              },
            ),

            const Divider(height: 24),

            // Computed Values Chips
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                if (currentAge != null)
                  _buildInfoChip(
                    label: 'Current Age',
                    value: '$currentAge years',
                    color: const Color(0xFF5A4FF3),
                  ),
                if (yearsToRetire != null)
                  _buildInfoChip(
                    label: 'Years to Retirement',
                    value: '$yearsToRetire years',
                    color: const Color(0xFFFF6584),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDobField(DateTime? dob) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Date of Birth',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            fontFamily: 'Inter',
            color: Color(0xFF5F6368),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _isEditMode
              ? () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: dob ?? DateTime(1990),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() {
                      _editingDob = picked;
                    });
                  }
                }
              : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isEditMode
                    ? const Color(0xFF5A4FF3)
                    : const Color(0xFFDADCE0),
                width: _isEditMode ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dob != null
                      ? DateFormat('dd MMM yyyy').format(dob)
                      : 'Not set',
                  style: TextStyle(
                    fontSize: 14,
                    color: dob != null
                        ? const Color(0xFF202124)
                        : Colors.grey.shade400,
                    fontWeight: dob != null ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
                if (_isEditMode)
                  const Icon(
                    Icons.calendar_today,
                    size: 18,
                    color: Color(0xFF5A4FF3),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRetirementAgeField(int retirementAge) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Retirement Age (Years)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                fontFamily: 'Inter',
                color: Color(0xFF5F6368),
              ),
            ),
            const SizedBox(width: 4),
            Tooltip(
              message: 'Standard retirement age in India is 60, adjust if applicable.',
              child: const Icon(
                Icons.info_outline,
                size: 14,
                color: Color(0xFF9AA0A6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_isEditMode)
          TextFormField(
            controller: _retirementAgeController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '60',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFDADCE0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFDADCE0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFFF6584), width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            ),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF202124),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Required';
              }
              final age = int.tryParse(value);
              if (age == null || age < 50 || age > 70) {
                return 'Must be 50-70';
              }
              return null;
            },
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFDADCE0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$retirementAge years',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF202124),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildInfoChip({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color,
            color.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              fontFamily: 'Inter',
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }
}

