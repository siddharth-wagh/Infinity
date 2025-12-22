import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../shared/universal_text_formatters.dart';
import '../../widgets/uppercase_text_field.dart';
import '../../widgets/premium_dropdown.dart';
import '../../widgets/money_field_with_watermark.dart';
import '../../shared/indian_currency_formatter.dart';
import '../goal_identification/risk_appetite_tracker.dart';

class AddClientScreen extends ConsumerStatefulWidget {
  const AddClientScreen({super.key});

  @override
  ConsumerState<AddClientScreen> createState() => _AddClientScreenState();
}

class _AddClientScreenState extends ConsumerState<AddClientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _aumController = TextEditingController();
  final _sipAmountController = TextEditingController();
  final _notesController = TextEditingController();
  final _occupationController = TextEditingController();
  final _dependantsController = TextEditingController();
  final _investmentAgeController = TextEditingController();
  
  String _selectedRiskProfile = 'moderate';
  String _selectedArea = 'MUMBAI';
  String _selectedSource = 'REFERRAL';
  String _selectedGender = 'MALE';
  String _selectedMaritalStatus = 'SINGLE';
  String _selectedIncomeGroup = 'MEDIUM';
  
  bool _isLoading = false;

  final List<String> _riskProfiles = ['conservative', 'moderately conservative', 'moderate', 'moderately aggressive', 'aggressive'];
  final List<String> _areas = ['MUMBAI', 'DELHI', 'BANGALORE', 'CHENNAI', 'KOLKATA', 'OTHER'];
  final List<String> _sources = ['REFERRAL', 'WEBSITE', 'SOCIAL MEDIA', 'COLD CALL', 'EVENT', 'OTHER'];
  final List<String> _genders = ['MALE', 'FEMALE', 'OTHER'];
  final List<String> _maritalStatuses = ['SINGLE', 'MARRIED', 'DIVORCED', 'WIDOWED'];
  final List<String> _incomeGroups = ['LOW', 'MEDIUM', 'HIGH'];

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _aumController.dispose();
    _sipAmountController.dispose();
    _notesController.dispose();
    _occupationController.dispose();
    _dependantsController.dispose();
    _investmentAgeController.dispose();
    super.dispose();
  }

  Future<void> _saveClient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final client = Client(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim().toUpperCase(),
        age: int.parse(_ageController.text),
        riskProfile: _selectedRiskProfile,
        area: _selectedArea,
        source: _selectedSource,
        sourcedBy: 'Manual Entry',
        hlv: null,
        mediclaimNeed: null,
        aadhaarNumber: null,
        panNumber: null,
        dematAccountNumber: null,
        sipAmount: _sipAmountController.text.isNotEmpty 
            ? IndianCurrencyFormatter.extractValue(_sipAmountController.text) 
            : null,
        aum: _aumController.text.isNotEmpty 
            ? IndianCurrencyFormatter.extractValue(_aumController.text) 
            : null,
        email: _emailController.text.trim().isNotEmpty 
            ? _emailController.text.trim() 
            : null,
        phone: _phoneController.text.trim().isNotEmpty 
            ? _phoneController.text.trim() 
            : null,
        address: _addressController.text.trim().isNotEmpty 
            ? _addressController.text.trim() 
            : null,
        dateOfBirth: null,
        newsletterOptIn: false,
        netWorthHistory: [],
        events: [],
        tasks: [],
        // New fields
        notes: _notesController.text.trim().isNotEmpty 
            ? _notesController.text.trim() 
            : null,
        gender: _selectedGender,
        maritalStatus: _selectedMaritalStatus,
        occupation: _occupationController.text.trim().isNotEmpty 
            ? _occupationController.text.trim() 
            : null,
        incomeGroup: _selectedIncomeGroup,
        dependants: _dependantsController.text.isNotEmpty 
            ? int.tryParse(_dependantsController.text) 
            : null,
        investmentAge: _investmentAgeController.text.isNotEmpty 
            ? int.tryParse(_investmentAgeController.text) 
            : null,
      );

      await ref.read(addClientProvider(client).future);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Client added successfully!')),
        );
        
        // Show Risk Appetite Tool modal dialog
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1200, maxHeight: 800),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: RiskAppetiteTrackerScreen(clientId: client.id),
            ),
          ),
        );
        
        context.go('/clients');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding client: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Client'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/clients'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Basic Information Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Basic Information',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      UppercaseNameField(
                        controller: _nameController,
                        label: 'Full Name *',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _ageController,
                              decoration: const InputDecoration(
                                labelText: 'Age *',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Age is required';
                                }
                                final age = int.tryParse(value);
                                if (age == null || age < 18 || age > 120) {
                                  return 'Please enter a valid age (18-120)';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: PremiumDropdown<String>(
                              value: _selectedRiskProfile,
                              labelText: 'Risk Profile *',
                              items: _riskProfiles.map((profile) {
                                return DropdownMenuItem(
                                  value: profile,
                                  child: Text(profile),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedRiskProfile = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Personal Details Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Personal Details',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: PremiumDropdown<String>(
                              value: _selectedGender,
                              labelText: 'Gender *',
                              items: _genders.map((gender) {
                                return DropdownMenuItem(
                                  value: gender,
                                  child: Text(gender),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedGender = value!;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: PremiumDropdown<String>(
                              value: _selectedMaritalStatus,
                              labelText: 'Marital Status *',
                              items: _maritalStatuses.map((status) {
                                return DropdownMenuItem(
                                  value: status,
                                  child: Text(status),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedMaritalStatus = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _occupationController,
                              decoration: const InputDecoration(
                                labelText: 'Occupation',
                                border: OutlineInputBorder(),
                                hintText: 'e.g., SOFTWARE ENGINEER',
                              ),
                              inputFormatters: UniversalTextFormatters.getNameFormatters(),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: PremiumDropdown<String>(
                              value: _selectedIncomeGroup,
                              labelText: 'Income Group *',
                              items: _incomeGroups.map((group) {
                                return DropdownMenuItem(
                                  value: group,
                                  child: Text(group),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedIncomeGroup = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _dependantsController,
                              decoration: const InputDecoration(
                                labelText: 'Dependants',
                                border: OutlineInputBorder(),
                                hintText: 'Number of dependants',
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                              ],
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final dependants = int.tryParse(value);
                                  if (dependants == null || dependants < 0) {
                                    return 'Please enter a valid number';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _investmentAgeController,
                              decoration: const InputDecoration(
                                labelText: 'Investment Age (Years)',
                                border: OutlineInputBorder(),
                                hintText: 'Years of investment experience',
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                              ],
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final investmentAge = int.tryParse(value);
                                  if (investmentAge == null || investmentAge < 0) {
                                    return 'Please enter a valid number';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          border: OutlineInputBorder(),
                          hintText: 'ADDITIONAL INFORMATION ABOUT THE CLIENT',
                        ),
                        maxLines: 3,
                        inputFormatters: UniversalTextFormatters.getDescriptionFormatters(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Contact Information Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Contact Information',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                          hintText: 'client@example.com',
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                              return 'Please enter a valid email';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          border: OutlineInputBorder(),
                          hintText: '+91 98765 43210',
                        ),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s\(\)]')),
                        ],
                      ),
                      const SizedBox(height: 16),
                      UppercaseAddressField(
                        controller: _addressController,
                        label: 'Address',
                        hint: 'Enter full address',
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Business Information Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Business Information',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: PremiumDropdown<String>(
                              value: _selectedArea,
                              labelText: 'Area *',
                              items: _areas.map((area) {
                                return DropdownMenuItem(
                                  value: area,
                                  child: Text(area),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedArea = value!;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: PremiumDropdown<String>(
                              value: _selectedSource,
                              labelText: 'Source *',
                              items: _sources.map((source) {
                                return DropdownMenuItem(
                                  value: source,
                                  child: Text(source),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedSource = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: MoneyFieldWithWatermark(
                              controller: _aumController,
                              label: 'AUM',
                              hint: 'Enter AUM amount',
                              icon: Icons.account_balance_wallet,
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final aum = IndianCurrencyFormatter.extractValue(value);
                                  if (aum <= 0) {
                                    return 'Please enter a valid amount';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: MoneyFieldWithWatermark(
                              controller: _sipAmountController,
                              label: 'SIP Amount',
                              hint: 'Enter SIP amount',
                              icon: Icons.savings,
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final sip = IndianCurrencyFormatter.extractValue(value);
                                  if (sip <= 0) {
                                    return 'Please enter a valid amount';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveClient,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Save Client',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
