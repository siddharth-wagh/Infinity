import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/shardul_models.dart';
import '../../../data/models.dart';
import '../../../shared/uppercase_text_formatter.dart';
import 'shardul_client_dropdown.dart';

class ShardulFormView extends StatefulWidget {
  final List<ShardulFormField> formFields;
  final Map<String, dynamic> formData;
  final Function(String key, dynamic value) onFieldChanged;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;
  final ShardulIntent intent;

  const ShardulFormView({
    super.key,
    required this.formFields,
    required this.formData,
    required this.onFieldChanged,
    required this.onSubmit,
    required this.onCancel,
    required this.intent,
  });

  @override
  State<ShardulFormView> createState() => _ShardulFormViewState();
}

class _ShardulFormViewState extends State<ShardulFormView> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};

  @override
  void dispose() {
    // Dispose all controllers
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _getController(String key, String? initialValue) {
    if (!_controllers.containsKey(key)) {
      _controllers[key] = TextEditingController(text: initialValue ?? '');
    }
    return _controllers[key]!;
  }

  @override
  Widget build(BuildContext context) {
    String getIntentTitle() {
      switch (widget.intent) {
        case ShardulIntent.nca:
          return 'Create New Client Acquisition';
        case ShardulIntent.ebu:
          return 'Create Existing Business Update';
        case ShardulIntent.task:
          return 'Create Task';
        case ShardulIntent.touchpoint:
          return 'Create Touchpoint';
        default:
          return 'Create Entry';
      }
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF667EEA),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                const Icon(Icons.edit_note, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    getIntentTitle(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: widget.onCancel,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),

          // Form fields - Scrollable
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: widget.formFields.length,
                itemBuilder: (context, index) {
                  final field = widget.formFields[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildFormField(context, field),
                  );
                },
              ),
            ),
          ),

          // Action buttons - Fixed at bottom
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: widget.onCancel,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Color(0xFF667EEA)),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF667EEA),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          widget.onSubmit();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF667EEA),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Create',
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
        ],
      ),
    );
  }

  Widget _buildFormField(BuildContext context, ShardulFormField field) {
    switch (field.fieldType) {
      case 'client_dropdown':
        return _buildClientDropdown(context, field);
      
      case 'dropdown':
        return _buildDropdownField(context, field);
      
      case 'date':
        return _buildDateField(context, field);
      
      case 'number':
        return _buildNumberField(context, field);
      
      case 'phone':
        return _buildPhoneField(context, field);
      
      case 'email':
        return _buildEmailField(context, field);
      
      case 'textarea':
        return _buildTextAreaField(context, field);
      
      case 'checkbox':
        return _buildCheckboxField(context, field);
      
      case 'text':
      default:
        return _buildTextField(context, field);
    }
  }

  Widget _buildClientDropdown(BuildContext context, ShardulFormField field) {
    // If client is already selected, show it as disabled field
    if (widget.formData['clientId'] != null && widget.formData['clientName'] != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel(field),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.person, color: Colors.grey),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.formData['clientName'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
          ),
        ],
      );
    }
    
    // Otherwise show client dropdown
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        ShardulClientDropdown(
          onClientSelected: (client) {
            widget.onFieldChanged(field.key, client.name);
            widget.onFieldChanged('clientId', client.id);
          },
        ),
      ],
    );
  }

  Widget _buildDropdownField(BuildContext context, ShardulFormField field) {
    final currentValue = widget.formData[field.key];
    final isValidValue = currentValue != null && 
                         field.options != null && 
                         field.options!.contains(currentValue);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: isValidValue ? currentValue : null, // Only set value if it's valid
          decoration: InputDecoration(
            hintText: 'Select ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          items: field.options?.map((option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              widget.onFieldChanged(field.key, value);
            }
          },
          validator: field.required
              ? (value) => value == null ? 'Please select ${field.label}' : null
              : null,
        ),
      ],
    );
  }

  Widget _buildDateField(BuildContext context, ShardulFormField field) {
    final selectedDate = widget.formData[field.key] is DateTime 
        ? widget.formData[field.key] as DateTime 
        : null;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (date != null) {
              widget.onFieldChanged(field.key, date);
            }
          },
          child: InputDecorator(
            decoration: InputDecoration(
              hintText: 'Select ${field.label}',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            child: Text(
              selectedDate != null
                  ? DateFormat('MMM dd, yyyy').format(selectedDate)
                  : 'Select ${field.label}',
              style: TextStyle(
                color: selectedDate != null ? Colors.black : Colors.grey[600],
              ),
            ),
          ),
        ),
        if (field.required && selectedDate == null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 12),
            child: Text(
              'Please select ${field.label}',
              style: TextStyle(
                color: Colors.red[700],
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNumberField(BuildContext context, ShardulFormField field) {
    final controller = _getController(field.key, widget.formData[field.key]?.toString());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Enter ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            prefixIcon: const Icon(Icons.currency_rupee),
          ),
          onChanged: (value) {
            widget.onFieldChanged(field.key, value);
          },
          validator: field.required
              ? (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter ${field.label}';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildPhoneField(BuildContext context, ShardulFormField field) {
    final controller = _getController(field.key, widget.formData[field.key]?.toString());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: 'Enter ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            prefixIcon: const Icon(Icons.phone),
          ),
          onChanged: (value) {
            widget.onFieldChanged(field.key, value);
          },
          validator: field.required
              ? (value) => value == null || value.isEmpty 
                  ? 'Please enter ${field.label}' 
                  : null
              : null,
        ),
      ],
    );
  }

  Widget _buildEmailField(BuildContext context, ShardulFormField field) {
    final controller = _getController(field.key, widget.formData[field.key]?.toString());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'Enter ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            prefixIcon: const Icon(Icons.email),
          ),
              onChanged: (value) {
              widget.onFieldChanged(field.key, value);
            },
          validator: field.required
              ? (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter ${field.label}';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildTextAreaField(BuildContext context, ShardulFormField field) {
    final controller = _getController(field.key, widget.formData[field.key]?.toString());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Enter ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          onChanged: (value) {
            widget.onFieldChanged(field.key, value);
          },
          validator: field.required
              ? (value) => value == null || value.isEmpty 
                  ? 'Please enter ${field.label}' 
                  : null
              : null,
          inputFormatters: [UppercaseTextFormatter()],
        ),
      ],
    );
  }

  Widget _buildCheckboxField(BuildContext context, ShardulFormField field) {
    final isChecked = widget.formData[field.key] == true || 
                      widget.formData[field.key] == 'true';
    
    return CheckboxListTile(
      title: Text(
        field.label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      value: isChecked,
      onChanged: (value) {
        widget.onFieldChanged(field.key, value ?? false);
      },
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Widget _buildTextField(BuildContext context, ShardulFormField field) {
    final controller = _getController(field.key, widget.formData[field.key]?.toString());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Enter ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          onChanged: (value) {
            widget.onFieldChanged(field.key, value);
          },
          validator: field.required
              ? (value) => value == null || value.isEmpty 
                  ? 'Please enter ${field.label}' 
                  : null
              : null,
          inputFormatters: [UppercaseTextFormatter()],
        ),
      ],
    );
  }

  Widget _buildLabel(ShardulFormField field) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
        children: [
          TextSpan(text: field.label),
          if (field.required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red),
            ),
        ],
      ),
    );
  }
}


import '../models/shardul_models.dart';
import '../../../data/models.dart';
import '../../../shared/uppercase_text_formatter.dart';
import 'shardul_client_dropdown.dart';

class ShardulFormView extends StatefulWidget {
  final List<ShardulFormField> formFields;
  final Map<String, dynamic> formData;
  final Function(String key, dynamic value) onFieldChanged;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;
  final ShardulIntent intent;

  const ShardulFormView({
    super.key,
    required this.formFields,
    required this.formData,
    required this.onFieldChanged,
    required this.onSubmit,
    required this.onCancel,
    required this.intent,
  });

  @override
  State<ShardulFormView> createState() => _ShardulFormViewState();
}

class _ShardulFormViewState extends State<ShardulFormView> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};

  @override
  void dispose() {
    // Dispose all controllers
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _getController(String key, String? initialValue) {
    if (!_controllers.containsKey(key)) {
      _controllers[key] = TextEditingController(text: initialValue ?? '');
    }
    return _controllers[key]!;
  }

  @override
  Widget build(BuildContext context) {
    String getIntentTitle() {
      switch (widget.intent) {
        case ShardulIntent.nca:
          return 'Create New Client Acquisition';
        case ShardulIntent.ebu:
          return 'Create Existing Business Update';
        case ShardulIntent.task:
          return 'Create Task';
        case ShardulIntent.touchpoint:
          return 'Create Touchpoint';
        default:
          return 'Create Entry';
      }
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF667EEA),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                const Icon(Icons.edit_note, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    getIntentTitle(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: widget.onCancel,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),

          // Form fields - Scrollable
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: widget.formFields.length,
                itemBuilder: (context, index) {
                  final field = widget.formFields[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildFormField(context, field),
                  );
                },
              ),
            ),
          ),

          // Action buttons - Fixed at bottom
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: widget.onCancel,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Color(0xFF667EEA)),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF667EEA),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          widget.onSubmit();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF667EEA),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Create',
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
        ],
      ),
    );
  }

  Widget _buildFormField(BuildContext context, ShardulFormField field) {
    switch (field.fieldType) {
      case 'client_dropdown':
        return _buildClientDropdown(context, field);
      
      case 'dropdown':
        return _buildDropdownField(context, field);
      
      case 'date':
        return _buildDateField(context, field);
      
      case 'number':
        return _buildNumberField(context, field);
      
      case 'phone':
        return _buildPhoneField(context, field);
      
      case 'email':
        return _buildEmailField(context, field);
      
      case 'textarea':
        return _buildTextAreaField(context, field);
      
      case 'checkbox':
        return _buildCheckboxField(context, field);
      
      case 'text':
      default:
        return _buildTextField(context, field);
    }
  }

  Widget _buildClientDropdown(BuildContext context, ShardulFormField field) {
    // If client is already selected, show it as disabled field
    if (widget.formData['clientId'] != null && widget.formData['clientName'] != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel(field),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.person, color: Colors.grey),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.formData['clientName'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
          ),
        ],
      );
    }
    
    // Otherwise show client dropdown
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        ShardulClientDropdown(
          onClientSelected: (client) {
            widget.onFieldChanged(field.key, client.name);
            widget.onFieldChanged('clientId', client.id);
          },
        ),
      ],
    );
  }

  Widget _buildDropdownField(BuildContext context, ShardulFormField field) {
    final currentValue = widget.formData[field.key];
    final isValidValue = currentValue != null && 
                         field.options != null && 
                         field.options!.contains(currentValue);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: isValidValue ? currentValue : null, // Only set value if it's valid
          decoration: InputDecoration(
            hintText: 'Select ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          items: field.options?.map((option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              widget.onFieldChanged(field.key, value);
            }
          },
          validator: field.required
              ? (value) => value == null ? 'Please select ${field.label}' : null
              : null,
        ),
      ],
    );
  }

  Widget _buildDateField(BuildContext context, ShardulFormField field) {
    final selectedDate = widget.formData[field.key] is DateTime 
        ? widget.formData[field.key] as DateTime 
        : null;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (date != null) {
              widget.onFieldChanged(field.key, date);
            }
          },
          child: InputDecorator(
            decoration: InputDecoration(
              hintText: 'Select ${field.label}',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            child: Text(
              selectedDate != null
                  ? DateFormat('MMM dd, yyyy').format(selectedDate)
                  : 'Select ${field.label}',
              style: TextStyle(
                color: selectedDate != null ? Colors.black : Colors.grey[600],
              ),
            ),
          ),
        ),
        if (field.required && selectedDate == null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 12),
            child: Text(
              'Please select ${field.label}',
              style: TextStyle(
                color: Colors.red[700],
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNumberField(BuildContext context, ShardulFormField field) {
    final controller = _getController(field.key, widget.formData[field.key]?.toString());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Enter ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            prefixIcon: const Icon(Icons.currency_rupee),
          ),
          onChanged: (value) {
            widget.onFieldChanged(field.key, value);
          },
          validator: field.required
              ? (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter ${field.label}';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildPhoneField(BuildContext context, ShardulFormField field) {
    final controller = _getController(field.key, widget.formData[field.key]?.toString());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: 'Enter ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            prefixIcon: const Icon(Icons.phone),
          ),
          onChanged: (value) {
            widget.onFieldChanged(field.key, value);
          },
          validator: field.required
              ? (value) => value == null || value.isEmpty 
                  ? 'Please enter ${field.label}' 
                  : null
              : null,
        ),
      ],
    );
  }

  Widget _buildEmailField(BuildContext context, ShardulFormField field) {
    final controller = _getController(field.key, widget.formData[field.key]?.toString());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'Enter ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            prefixIcon: const Icon(Icons.email),
          ),
              onChanged: (value) {
              widget.onFieldChanged(field.key, value);
            },
          validator: field.required
              ? (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter ${field.label}';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildTextAreaField(BuildContext context, ShardulFormField field) {
    final controller = _getController(field.key, widget.formData[field.key]?.toString());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Enter ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          onChanged: (value) {
            widget.onFieldChanged(field.key, value);
          },
          validator: field.required
              ? (value) => value == null || value.isEmpty 
                  ? 'Please enter ${field.label}' 
                  : null
              : null,
          inputFormatters: [UppercaseTextFormatter()],
        ),
      ],
    );
  }

  Widget _buildCheckboxField(BuildContext context, ShardulFormField field) {
    final isChecked = widget.formData[field.key] == true || 
                      widget.formData[field.key] == 'true';
    
    return CheckboxListTile(
      title: Text(
        field.label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      value: isChecked,
      onChanged: (value) {
        widget.onFieldChanged(field.key, value ?? false);
      },
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Widget _buildTextField(BuildContext context, ShardulFormField field) {
    final controller = _getController(field.key, widget.formData[field.key]?.toString());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(field),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Enter ${field.label}',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          onChanged: (value) {
            widget.onFieldChanged(field.key, value);
          },
          validator: field.required
              ? (value) => value == null || value.isEmpty 
                  ? 'Please enter ${field.label}' 
                  : null
              : null,
          inputFormatters: [UppercaseTextFormatter()],
        ),
      ],
    );
  }

  Widget _buildLabel(ShardulFormField field) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
        children: [
          TextSpan(text: field.label),
          if (field.required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red),
            ),
        ],
      ),
    );
  }
}





















