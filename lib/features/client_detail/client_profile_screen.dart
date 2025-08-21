import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/firestore_service.dart';

class ClientProfileScreen extends ConsumerStatefulWidget {
  final String clientId;
  final bool isNewClient;

  const ClientProfileScreen({
    super.key,
    required this.clientId,
    this.isNewClient = false,
  });

  @override
  ConsumerState<ClientProfileScreen> createState() => _ClientProfileScreenState();
}

class _ClientProfileScreenState extends ConsumerState<ClientProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Text controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _aadhaarController = TextEditingController();
  final _panController = TextEditingController();
  final _sipAmountController = TextEditingController();
  final _aumController = TextEditingController();
  final _areaController = TextEditingController();
  final _sourceController = TextEditingController();
  final _sourcedByController = TextEditingController();
  
  // Form values
  DateTime? _dateOfBirth;
  String _riskProfile = 'Moderate';
  bool _newsletterOptIn = true;
  
  bool _isLoading = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isNewClient) {
      _loadClientData();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _aadhaarController.dispose();
    _panController.dispose();
    _sipAmountController.dispose();
    _aumController.dispose();
    _areaController.dispose();
    _sourceController.dispose();
    _sourcedByController.dispose();
    super.dispose();
  }

  Future<void> _loadClientData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      final client = await firestoreService.getClient(widget.clientId);
      
      // Populate form fields
      _nameController.text = client.name;
      _ageController.text = client.age.toString();
      _riskProfile = client.riskProfile;
      
      if (client.email != null) _emailController.text = client.email!;
      if (client.phone != null) _phoneController.text = client.phone!;
      if (client.address != null) _addressController.text = client.address!;
      if (client.aadhaarNumber != null) _aadhaarController.text = client.aadhaarNumber!;
      if (client.panNumber != null) _panController.text = client.panNumber!;
      if (client.sipAmount != null) _sipAmountController.text = client.sipAmount!.toString();
      if (client.aum != null) _aumController.text = client.aum!.toString();
      if (client.dateOfBirth != null) _dateOfBirth = client.dateOfBirth;
      if (client.newsletterOptIn != null) _newsletterOptIn = client.newsletterOptIn!;
      if (client.area != null) _areaController.text = client.area!;
      if (client.source != null) _sourceController.text = client.source!;
      if (client.sourcedBy != null) _sourcedByController.text = client.sourcedBy!;
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading client data: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveClient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      
      // Create client object from form data
      final client = Client(
        id: widget.isNewClient ? '' : widget.clientId,
        name: _nameController.text,
        age: int.parse(_ageController.text),
        riskProfile: _riskProfile,
        email: _emailController.text.isEmpty ? null : _emailController.text,
        phone: _phoneController.text.isEmpty ? null : _phoneController.text,
        address: _addressController.text.isEmpty ? null : _addressController.text,
        aadhaarNumber: _aadhaarController.text.isEmpty ? null : _aadhaarController.text,
        panNumber: _panController.text.isEmpty ? null : _panController.text,
        sipAmount: _sipAmountController.text.isEmpty ? null : double.parse(_sipAmountController.text),
        aum: _aumController.text.isEmpty ? null : double.parse(_aumController.text),
        area: _areaController.text.isEmpty ? null : _areaController.text,
        source: _sourceController.text.isEmpty ? null : _sourceController.text,
        sourcedBy: _sourcedByController.text.isEmpty ? null : _sourcedByController.text,
        dateOfBirth: _dateOfBirth,
        newsletterOptIn: _newsletterOptIn,
        netWorthHistory: const [], // Will be populated separately
        events: const [], // Will be populated separately
        tasks: const [], // Will be populated separately
      );
      
      if (widget.isNewClient) {
        await firestoreService.addClient(client);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Client added successfully')),
          );
          Navigator.pop(context);
        }
      } else {
        await firestoreService.updateClient(client);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Client updated successfully')),
          );
        }
      }
      
      // Refresh clients list
      ref.invalidate(clientsProvider);
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving client: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _selectDateOfBirth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime.now().subtract(const Duration(days: 365 * 30)), // Default to 30 years ago
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    
    if (picked != null && picked != _dateOfBirth) {
      setState(() {
        _dateOfBirth = picked;
        // Update age based on date of birth
        final age = DateTime.now().year - picked.year;
        _ageController.text = age.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
          tooltip: 'Back to Dashboard',
        ),
        title: Text(widget.isNewClient ? 'Add New Client' : 'Edit Client Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isSaving ? null : _saveClient,
            tooltip: 'Save',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Financial Information Section (moved to top)
                    _buildSectionHeader('Financial Information'),
                    
                    // Risk Profile Dropdown
                    DropdownButtonFormField<String>(
                      value: _riskProfile,
                      decoration: const InputDecoration(
                        labelText: 'Risk Profile',
                        prefixIcon: Icon(Icons.trending_up),
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Conservative', child: Text('Conservative')),
                        DropdownMenuItem(value: 'Moderate', child: Text('Moderate')),
                        DropdownMenuItem(value: 'Aggressive', child: Text('Aggressive')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _riskProfile = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Investment Information Section
                    _buildSectionHeader('Investment Information'),
                    _buildTextField(
                      controller: _sipAmountController,
                      label: 'SIP Amount',
                      icon: Icons.currency_rupee,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _aumController,
                      label: 'AUM',
                      icon: Icons.account_balance_wallet,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    
                    // ID Documents Section
                    _buildSectionHeader('ID Documents'),
                    _buildTextField(
                      controller: _aadhaarController,
                      label: 'Aadhaar Number',
                      icon: Icons.badge,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _panController,
                      label: 'PAN Number',
                      icon: Icons.credit_card,
                      textCapitalization: TextCapitalization.characters,
                    ),
                    const SizedBox(height: 16),
                    
                    // Basic Information Section (moved below financial)
                    _buildSectionHeader('Basic Information'),
                    _buildTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      icon: Icons.person,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter client name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Date of Birth and Age Row
                    Row(
                      children: [
                        // Date of Birth
                        Expanded(
                          child: InkWell(
                            onTap: _selectDateOfBirth,
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Date of Birth',
                                prefixIcon: Icon(Icons.calendar_today),
                                border: OutlineInputBorder(),
                              ),
                              child: Text(
                                _dateOfBirth == null
                                    ? 'Select Date'
                                    : DateFormat('dd/MM/yyyy').format(_dateOfBirth!),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        
                        // Age
                        Expanded(
                          child: TextFormField(
                            controller: _ageController,
                            decoration: const InputDecoration(
                              labelText: 'Age',
                              prefixIcon: Icon(Icons.person_outline),
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter age';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Please enter a valid number';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Client Source Information
                    _buildSectionHeader('Client Source Information'),
                    _buildTextField(
                      controller: _areaController,
                      label: 'Area',
                      icon: Icons.location_on,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _sourceController,
                      label: 'Source',
                      icon: Icons.source,
                      hint: 'Natural market, business club, social club, referral, etc.',
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _sourcedByController,
                      label: 'Sourced By',
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 16),
                    
                    // Contact Information Section (moved below)
                    _buildSectionHeader('Contact Information'),
                    _buildTextField(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _phoneController,
                      label: 'Phone',
                      icon: Icons.phone,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _addressController,
                      label: 'Address',
                      icon: Icons.home,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    
                    // Newsletter Opt-in
                    SwitchListTile(
                      title: const Text('Newsletter Opt-in'),
                      subtitle: const Text('Receive weekly financial insights'),
                      value: _newsletterOptIn,
                      onChanged: (value) {
                        setState(() {
                          _newsletterOptIn = value;
                        });
                      },
                      secondary: const Icon(Icons.mail),
                    ),
                    const SizedBox(height: 24),
                    
                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveClient,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: _isSaving
                            ? const CircularProgressIndicator()
                            : Text(widget.isNewClient ? 'Add Client' : 'Update Client'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const Divider(),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        hintText: hint,
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      textCapitalization: textCapitalization,
    );
  }
}