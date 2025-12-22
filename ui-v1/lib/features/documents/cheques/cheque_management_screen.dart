import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/document_models.dart';
import '../../../services/document_service.dart';

/// Government-style Cheque Management Screen
class ChequeManagementScreen extends StatefulWidget {
  const ChequeManagementScreen({super.key});

  @override
  State<ChequeManagementScreen> createState() => _ChequeManagementScreenState();
}

class _ChequeManagementScreenState extends State<ChequeManagementScreen> {
  final _documentService = DocumentService();
  final List<ChequeDocument> _cheques = [];
  bool _isLoading = false;
  String _filterStatus = 'all';

  // Government color palette
  static const Color primaryNavy = Color(0xFF1A237E);
  static const Color darkNavy = Color(0xFF0D1442);
  static const Color accentSaffron = Color(0xFFFF9933);
  static const Color accentGreen = Color(0xFF138808);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color borderGray = Color(0xFFE0E0E0);
  static const Color warningRed = Color(0xFFD32F2F);

  @override
  Widget build(BuildContext context) {
    final filtered = _getFilteredCheques();
    
    return Container(
      color: lightGray,
      child: Column(
        children: [
          // Stats Banner
          _buildStatsBanner(),
          
          // Filter Bar
          _buildFilterBar(),
          
          // Cheque List
          Expanded(
            child: _cheques.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => _buildChequeCard(filtered[index]),
                  ),
          ),
          
          // Action Bar
          _buildActionBar(),
        ],
      ),
    );
  }

  List<ChequeDocument> _getFilteredCheques() {
    if (_filterStatus == 'all') return _cheques;
    if (_filterStatus == 'processed') return _cheques.where((c) => c.isProcessed).toList();
    if (_filterStatus == 'pending') return _cheques.where((c) => !c.isProcessed).toList();
    return _cheques;
  }

  Widget _buildStatsBanner() {
    final processed = _cheques.where((c) => c.isProcessed).length;
    final pending = _cheques.where((c) => !c.isProcessed).length;
    
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderGray),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: primaryNavy,
              borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
            ),
            child: Row(
              children: [
                const Icon(Icons.account_balance, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'CHEQUE PROCESSING STATUS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                Text(
                  'Total: ${_cheques.length}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          
          // Stats row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildStatBox('TOTAL', _cheques.length, primaryNavy, Icons.receipt_long),
                const SizedBox(width: 12),
                _buildStatBox('PROCESSED', processed, accentGreen, Icons.check_circle),
                const SizedBox(width: 12),
                _buildStatBox('PENDING', pending, accentSaffron, Icons.pending_actions),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, int count, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          const Icon(Icons.filter_list, color: primaryNavy, size: 20),
          const SizedBox(width: 8),
          const Text(
            'FILTER:',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: primaryNavy,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 12),
          
          _buildFilterChip('ALL', 'all'),
          const SizedBox(width: 8),
          _buildFilterChip('PROCESSED', 'processed'),
          const SizedBox(width: 8),
          _buildFilterChip('PENDING', 'pending'),
          
          const Spacer(),
          
          TextButton.icon(
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('REFRESH', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            style: TextButton.styleFrom(foregroundColor: primaryNavy),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterStatus == value;
    return InkWell(
      onTap: () => setState(() => _filterStatus = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? primaryNavy : Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: isSelected ? primaryNavy : borderGray),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderGray),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryNavy.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.account_balance_wallet, size: 48, color: primaryNavy),
            ),
            const SizedBox(height: 20),
            const Text(
              'NO CHEQUES UPLOADED',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: primaryNavy,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Upload cancelled cheques for NACH mandate verification',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _addCheque,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryNavy,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              icon: const Icon(Icons.upload_file, color: Colors.white),
              label: const Text(
                'UPLOAD CHEQUE',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChequeCard(ChequeDocument cheque) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderGray),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Cheque Image Preview
          if (cheque.fileBytes != null)
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
                image: DecorationImage(
                  image: MemoryImage(cheque.fileBytes!),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.3)],
                  ),
                ),
              ),
            ),
          
          // Status Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: cheque.isProcessed 
                  ? accentGreen.withOpacity(0.1) 
                  : accentSaffron.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(
                  color: cheque.isProcessed 
                      ? accentGreen.withOpacity(0.3) 
                      : accentSaffron.withOpacity(0.3),
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  cheque.isProcessed ? Icons.check_circle : Icons.pending_actions,
                  color: cheque.isProcessed ? accentGreen : accentSaffron,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  cheque.isProcessed ? 'PROCESSED' : 'PENDING VERIFICATION',
                  style: TextStyle(
                    color: cheque.isProcessed ? accentGreen : accentSaffron,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                Text(
                  DateFormat('dd MMM yyyy').format(cheque.createdAt),
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          
          // Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Client Name
                Row(
                  children: [
                    const Icon(Icons.person, size: 18, color: primaryNavy),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cheque.clientName ?? 'Unknown Client',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: primaryNavy,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Bank Details Grid
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: lightGray,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: borderGray),
                  ),
                  child: Column(
                    children: [
                      _buildDetailRow('BANK NAME', cheque.bankName ?? 'Not specified'),
                      const Divider(height: 16),
                      _buildDetailRow('ACCOUNT NO.', cheque.accountNumber != null 
                          ? '****${cheque.accountNumber!.substring(cheque.accountNumber!.length > 4 ? cheque.accountNumber!.length - 4 : 0)}'
                          : 'Not specified'),
                      const Divider(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildDetailRow('IFSC CODE', cheque.ifscCode ?? 'N/A')),
                          Expanded(child: _buildDetailRow('CHEQUE NO.', cheque.chequeNumber ?? 'N/A')),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                // Processing badges and actions
                Row(
                  children: [
                    if (cheque.isCropped) _buildProcessBadge('CROPPED', accentGreen),
                    if (cheque.isOptimized) _buildProcessBadge('OPTIMIZED', primaryNavy),
                    const Spacer(),
                    _buildActionButton(
                      icon: Icons.edit,
                      label: 'PROCESS',
                      onTap: () => _openChequeProcessor(cheque),
                    ),
                    const SizedBox(width: 8),
                    _buildActionButton(
                      icon: Icons.delete_outline,
                      label: 'DELETE',
                      onTap: () => _deleteCheque(cheque),
                      isDestructive: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
              letterSpacing: 0.3,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProcessBadge(String label, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? warningRed : primaryNavy;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: borderGray)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _addCheque,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryNavy,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              icon: const Icon(Icons.upload_file, color: Colors.white),
              label: const Text(
                'UPLOAD CHEQUE',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: primaryNavy),
              borderRadius: BorderRadius.circular(4),
            ),
            child: IconButton(
              onPressed: _addFromCamera,
              icon: const Icon(Icons.camera_alt, color: primaryNavy),
              tooltip: 'Scan Cheque',
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // ACTIONS
  // ============================================================================

  Future<void> _addCheque() async {
    final result = await _documentService.pickDocument();
    if (result == null) return;

    final cheque = _documentService.createChequeDocument(
      clientId: 'temp_client_id',
      fileName: result.fileName,
      fileBytes: result.bytes,
    );

    setState(() => _cheques.add(cheque));
    _openChequeProcessor(cheque);
  }

  Future<void> _addFromCamera() async {
    final imageBytes = await _documentService.pickImage(fromCamera: true);
    if (imageBytes == null) return;

    final cheque = _documentService.createChequeDocument(
      clientId: 'temp_client_id',
      fileName: 'cheque_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.jpg',
      fileBytes: imageBytes,
    );

    setState(() => _cheques.add(cheque));
    _openChequeProcessor(cheque);
  }

  void _openChequeProcessor(ChequeDocument cheque) {
    showDialog(
      context: context,
      builder: (context) => _ChequeProcessorDialog(
        cheque: cheque,
        onSave: (processed) {
          final index = _cheques.indexWhere((c) => c.id == cheque.id);
          if (index != -1) {
            setState(() => _cheques[index] = processed);
          }
        },
      ),
    );
  }

  void _deleteCheque(ChequeDocument cheque) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Row(
          children: [
            const Icon(Icons.warning, color: warningRed),
            const SizedBox(width: 12),
            const Text('DELETE CHEQUE', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        content: const Text('Are you sure you want to delete this cheque?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _cheques.removeWhere((c) => c.id == cheque.id));
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: warningRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: const Text('DELETE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// Government-style Cheque Processor Dialog
class _ChequeProcessorDialog extends StatefulWidget {
  final ChequeDocument cheque;
  final Function(ChequeDocument) onSave;

  const _ChequeProcessorDialog({
    required this.cheque,
    required this.onSave,
  });

  @override
  State<_ChequeProcessorDialog> createState() => _ChequeProcessorDialogState();
}

class _ChequeProcessorDialogState extends State<_ChequeProcessorDialog> {
  static const Color primaryNavy = Color(0xFF1A237E);
  static const Color accentGreen = Color(0xFF138808);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color borderGray = Color(0xFFE0E0E0);

  final _documentService = DocumentService();
  late ChequeDocument _currentCheque;
  bool _isProcessing = false;
  
  final _bankController = TextEditingController();
  final _accountController = TextEditingController();
  final _ifscController = TextEditingController();
  final _chequeNumberController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentCheque = widget.cheque;
    _bankController.text = widget.cheque.bankName ?? '';
    _accountController.text = widget.cheque.accountNumber ?? '';
    _ifscController.text = widget.cheque.ifscCode ?? '';
    _chequeNumberController.text = widget.cheque.chequeNumber ?? '';
  }

  @override
  void dispose() {
    _bankController.dispose();
    _accountController.dispose();
    _ifscController.dispose();
    _chequeNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 500,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: primaryNavy,
                borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance, color: Colors.white),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'PROCESS CHEQUE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Preview
                    Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: lightGray,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: borderGray),
                        image: _currentCheque.fileBytes != null
                            ? DecorationImage(
                                image: MemoryImage(_currentCheque.fileBytes!),
                                fit: BoxFit.contain,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Quick Actions
                    const Text(
                      'QUICK ACTIONS',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: primaryNavy,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildQuickAction('AUTO CROP', Icons.crop, _autoCrop),
                        _buildQuickAction('OPTIMIZE', Icons.compress, _optimize),
                        _buildQuickAction('STANDARD SIZE', Icons.aspect_ratio, _resizeToStandard),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // Bank Details Form
                    const Text(
                      'BANK DETAILS',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: primaryNavy,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(_bankController, 'Bank Name'),
                    const SizedBox(height: 12),
                    _buildTextField(_accountController, 'Account Number'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_ifscController, 'IFSC Code')),
                        const SizedBox(width: 12),
                        Expanded(child: _buildTextField(_chequeNumberController, 'Cheque Number')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: lightGray,
                border: Border(top: BorderSide(color: borderGray)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: primaryNavy),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      child: const Text('CANCEL', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentGreen,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text(
                              'SAVE & PROCESS',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: primaryNavy),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: primaryNavy),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: primaryNavy,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: borderGray),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: borderGray),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: primaryNavy, width: 2),
        ),
      ),
    );
  }

  Future<void> _autoCrop() async {
    if (_currentCheque.fileBytes == null) return;
    setState(() => _isProcessing = true);
    
    final processed = await _documentService.processCheque(_currentCheque);
    setState(() {
      _currentCheque = processed;
      _isProcessing = false;
    });
  }

  Future<void> _optimize() async {
    if (_currentCheque.fileBytes == null) return;
    setState(() => _isProcessing = true);
    
    final compressed = await _documentService.compressImage(
      _currentCheque.fileBytes!,
      targetSizeKb: 100,
    );
    if (compressed != null) {
      setState(() {
        _currentCheque = _currentCheque.copyWith(
          fileBytes: compressed,
          isOptimized: true,
        );
      });
    }
    
    setState(() => _isProcessing = false);
  }

  Future<void> _resizeToStandard() async {
    if (_currentCheque.fileBytes == null) return;
    setState(() => _isProcessing = true);
    
    final resized = await _documentService.resizeImage(
      _currentCheque.fileBytes!,
      targetWidth: 1200,
      targetHeight: 500,
    );
    if (resized != null) {
      setState(() {
        _currentCheque = _currentCheque.copyWith(
          fileBytes: resized,
          isCropped: true,
        );
      });
    }
    
    setState(() => _isProcessing = false);
  }

  void _save() {
    final updated = _currentCheque.copyWith(
      bankName: _bankController.text.isNotEmpty ? _bankController.text : null,
      accountNumber: _accountController.text.isNotEmpty ? _accountController.text : null,
      ifscCode: _ifscController.text.isNotEmpty ? _ifscController.text : null,
      chequeNumber: _chequeNumberController.text.isNotEmpty ? _chequeNumberController.text : null,
      isProcessed: true,
    );
    
    widget.onSave(updated);
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cheque processed successfully')),
    );
  }
}









