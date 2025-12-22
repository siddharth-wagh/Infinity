import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/uppercase_text_field.dart';
import '../shared/uppercase_text_formatter.dart';

/// Example screen demonstrating the uppercase text input functionality
class UppercaseDemoScreen extends StatefulWidget {
  const UppercaseDemoScreen({super.key});

  @override
  State<UppercaseDemoScreen> createState() => _UppercaseDemoScreenState();
}

class _UppercaseDemoScreenState extends State<UppercaseDemoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _generalController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _generalController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Uppercase Input Demo'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'All text fields below automatically convert letters to UPPERCASE regardless of Caps Lock state:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Using the specialized uppercase widgets
                const Text(
                  'Using Specialized Uppercase Widgets:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                UppercaseNameField(
                  controller: _nameController,
                  label: 'Full Name',
                  icon: Icons.person,
                  hint: 'Enter your full name',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                UppercaseAddressField(
                  controller: _addressController,
                  label: 'Address',
                  icon: Icons.location_on,
                  hint: 'Enter your full address',
                ),
                const SizedBox(height: 16),
                
                UppercaseGeneralField(
                  controller: _generalController,
                  label: 'General Text',
                  icon: Icons.text_fields,
                  hint: 'Enter any text (letters, numbers, basic punctuation)',
                ),
                const SizedBox(height: 24),
                
                // Using the base uppercase widget with custom settings
                const Text(
                  'Using Base Uppercase Widget with Custom Settings:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                UppercaseTextFormField(
                  controller: _notesController,
                  label: 'Notes',
                  icon: Icons.note,
                  hint: 'Enter your notes here',
                  maxLines: 3,
                  additionalFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s\.\-\,!?]')),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Using regular TextFormField with uppercase formatter
                const Text(
                  'Using Regular TextFormField with Uppercase Formatter:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Regular Field with Uppercase',
                    border: OutlineInputBorder(),
                    hintText: 'This field also converts to uppercase',
                  ),
                  inputFormatters: [
                    UppercaseTextFormatter(),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Submit button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Form submitted successfully!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Submit Form',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Display current values
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Current Values:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Name: ${_nameController.text}'),
                        Text('Address: ${_addressController.text}'),
                        Text('General: ${_generalController.text}'),
                        Text('Notes: ${_notesController.text}'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}






































