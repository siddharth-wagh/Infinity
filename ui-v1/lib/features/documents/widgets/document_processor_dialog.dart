import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/document_models.dart';
import '../../../services/document_service.dart';
import 'signature_pad_widget.dart';

/// Government-style Document Processor Dialog
class DocumentProcessorDialog extends StatefulWidget {
  final KycDocument document;
  final Function(KycDocument) onSave;

  const DocumentProcessorDialog({
    super.key,
    required this.document,
    required this.onSave,
  });

  @override
  State<DocumentProcessorDialog> createState() => _DocumentProcessorDialogState();
}

class _DocumentProcessorDialogState extends State<DocumentProcessorDialog> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _documentService = DocumentService();
  
  // Government color palette
  static const Color primaryNavy = Color(0xFF1A237E);
  static const Color accentSaffron = Color(0xFFFF9933);
  static const Color accentGreen = Color(0xFF138808);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color borderGray = Color(0xFFE0E0E0);
  
  late KycDocument _currentDoc;
  Uint8List? _signatureBytes;
  bool _isProcessing = false;
  
  DocumentDimensions? _selectedDimensions;
  FileSizePreset? _selectedSizePreset;
  FileFormat _targetFormat = FileFormat.jpg;
  double _signatureX = 50;
  double _signatureY = 350;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _currentDoc = widget.document;
    _targetFormat = widget.document.format;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Preview
            _buildPreview(),
            
            // Tabs
            _buildTabBar(),
            
            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildResizeTab(),
                  _buildCropTab(),
                  _buildSignTab(),
                  _buildConvertTab(),
                ],
              ),
            ),
            
            // Actions
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: primaryNavy,
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.edit_document, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROCESS: ${_currentDoc.typeLabel.toUpperCase()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  '${_currentDoc.fileSizeLabel} • ${_currentDoc.formatLabel}${_currentDoc.width != null ? ' • ${_currentDoc.dimensionsLabel}' : ''}',
                  style: const TextStyle(color: Colors.white60, fontSize: 11),
                ),
              ],
            ),
          ),
          if (_isProcessing)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          else
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white70),
              onPressed: () => Navigator.pop(context),
            ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    return Container(
      height: 160,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightGray,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderGray),
      ),
      child: _currentDoc.fileBytes != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(_currentDoc.fileBytes!, fit: BoxFit.contain),
                  if (_signatureBytes != null)
                    Positioned(
                      left: _signatureX,
                      top: _signatureY / 3,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: primaryNavy, width: 1),
                        ),
                        child: Image.memory(
                          _signatureBytes!,
                          width: 100,
                          height: 30,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                ],
              ),
            )
          : const Center(
              child: Icon(Icons.image_not_supported, size: 48, color: Colors.grey),
            ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        indicatorColor: primaryNavy,
        indicatorWeight: 3,
        labelColor: primaryNavy,
        unselectedLabelColor: Colors.grey,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: 0.5),
        tabs: const [
          Tab(icon: Icon(Icons.aspect_ratio, size: 18), text: 'RESIZE'),
          Tab(icon: Icon(Icons.crop, size: 18), text: 'CROP'),
          Tab(icon: Icon(Icons.draw, size: 18), text: 'SIGN'),
          Tab(icon: Icon(Icons.transform, size: 18), text: 'CONVERT'),
        ],
      ),
    );
  }

  Widget _buildResizeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('PRESET DIMENSIONS', 'Select optimal size for KYC requirements'),
          const SizedBox(height: 12),
          
          ...DocumentDimensions.kycPresets.map((preset) => _buildPresetTile(
            preset,
            isSelected: _selectedDimensions?.name == preset.name,
            onTap: () => setState(() => _selectedDimensions = preset),
          )),
          
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),
          
          _buildSectionHeader('FILE SIZE OPTIMIZATION', 'Compress to meet upload limits'),
          const SizedBox(height: 12),
          
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: FileSizePreset.presets.map((preset) => _buildSizePresetChip(preset)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: primaryNavy,
            letterSpacing: 0.5,
          ),
        ),
        Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildPresetTile(DocumentDimensions preset, {required bool isSelected, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? primaryNavy.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: isSelected ? primaryNavy : borderGray),
      ),
      child: ListTile(
        onTap: onTap,
        dense: true,
        leading: Icon(Icons.aspect_ratio, color: isSelected ? primaryNavy : Colors.grey),
        title: Text(
          preset.name.toUpperCase(),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: isSelected ? primaryNavy : Colors.black87,
            letterSpacing: 0.3,
          ),
        ),
        subtitle: Text(
          '${preset.width}x${preset.height} - ${preset.description}',
          style: const TextStyle(fontSize: 10),
        ),
        trailing: Icon(
          isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isSelected ? primaryNavy : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildSizePresetChip(FileSizePreset preset) {
    final isSelected = _selectedSizePreset?.name == preset.name;
    return InkWell(
      onTap: () => setState(() => _selectedSizePreset = isSelected ? null : preset),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryNavy : Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: isSelected ? primaryNavy : borderGray),
        ),
        child: Column(
          children: [
            Text(
              preset.name.toUpperCase(),
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w700,
                fontSize: 11,
                letterSpacing: 0.3,
              ),
            ),
            Text(
              preset.description,
              style: TextStyle(
                color: isSelected ? Colors.white70 : Colors.grey,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCropTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('CROP OPTIONS', 'Auto-detect and crop document edges'),
          const SizedBox(height: 16),
          
          _buildCropOption(
            icon: Icons.crop_free,
            title: 'AUTO CROP',
            subtitle: 'Automatically detect document boundaries',
            onTap: () => _autoCrop(),
          ),
          _buildCropOption(
            icon: Icons.crop_square,
            title: 'SQUARE CROP',
            subtitle: 'Crop to 1:1 aspect ratio',
            onTap: () => _cropToAspectRatio(1),
          ),
          _buildCropOption(
            icon: Icons.crop_16_9,
            title: 'ID CARD RATIO',
            subtitle: 'Standard ID card aspect ratio (1.586:1)',
            onTap: () => _cropToAspectRatio(1.586),
          ),
          _buildCropOption(
            icon: Icons.crop_portrait,
            title: 'PASSPORT PHOTO',
            subtitle: 'Standard passport photo ratio (3:4)',
            onTap: () => _cropToAspectRatio(0.75),
          ),
          
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentSaffron.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: accentSaffron.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: accentSaffron, size: 20),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'TIP: Ensure document is well-lit and placed on contrasting background.',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderGray),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accentGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(icon, color: accentGreen, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, letterSpacing: 0.3),
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 10)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }

  Widget _buildSignTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('DIGITAL SIGNATURE', 'Draw or upload your signature'),
          const SizedBox(height: 16),
          
          SignaturePadWidget(
            onSignatureCaptured: (signature) {
              setState(() => _signatureBytes = signature);
            },
          ),
          
          const SizedBox(height: 20),
          
          if (_signatureBytes != null) ...[
            _buildSectionHeader('SIGNATURE POSITION', 'Adjust placement on document'),
            const SizedBox(height: 12),
            _buildSliderRow('X POSITION', _signatureX, 0, 300, (v) => setState(() => _signatureX = v)),
            _buildSliderRow('Y POSITION', _signatureY, 0, 500, (v) => setState(() => _signatureY = v)),
          ],
          
          const SizedBox(height: 16),
          
          OutlinedButton.icon(
            onPressed: _uploadSignature,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              side: const BorderSide(color: primaryNavy),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            icon: const Icon(Icons.upload_file, size: 18),
            label: const Text('UPLOAD SIGNATURE IMAGE', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderRow(String label, double value, double min, double max, Function(double) onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            activeColor: primaryNavy,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 40,
          child: Text('${value.toInt()}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _buildConvertTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('OUTPUT FORMAT', 'Select target file format'),
          const SizedBox(height: 16),
          
          ...FileFormat.values.map((format) => _buildFormatOption(format)),
          
          const SizedBox(height: 20),
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: lightGray,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: borderGray),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FORMAT COMPARISON',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: primaryNavy, letterSpacing: 0.5),
                ),
                const SizedBox(height: 8),
                _buildFormatInfo('JPG', 'Best for photos, smaller size'),
                _buildFormatInfo('PNG', 'Lossless quality, transparency'),
                _buildFormatInfo('PDF', 'Universal document format'),
                _buildFormatInfo('WEBP', 'Modern, excellent compression'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormatOption(FileFormat format) {
    final isSelected = _targetFormat == format;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? primaryNavy.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: isSelected ? primaryNavy : borderGray),
      ),
      child: ListTile(
        onTap: () => setState(() => _targetFormat = format),
        dense: true,
        leading: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? primaryNavy : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            format.name.toUpperCase(),
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ),
        title: Text(
          _getFormatTitle(format),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
        trailing: Icon(
          isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isSelected ? primaryNavy : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildFormatInfo(String format, String info) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            width: 40,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2),
              border: Border.all(color: borderGray),
            ),
            child: Text(
              format,
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 8),
          Text(info, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  String _getFormatTitle(FileFormat format) {
    switch (format) {
      case FileFormat.jpg: return 'JPEG Image';
      case FileFormat.png: return 'PNG Image';
      case FileFormat.pdf: return 'PDF Document';
      case FileFormat.webp: return 'WebP Image';
    }
  }

  Widget _buildActions() {
    return Container(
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
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: primaryNavy),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: const Text('CANCEL', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : _processDocument,
              style: ElevatedButton.styleFrom(
                backgroundColor: accentGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: _isProcessing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      'APPLY & SAVE',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // ACTIONS
  // ============================================================================

  Future<void> _processDocument() async {
    if (_currentDoc.fileBytes == null) return;
    
    setState(() => _isProcessing = true);
    
    try {
      var processed = await _documentService.processKycDocument(
        _currentDoc,
        targetDimensions: _selectedDimensions,
        sizePreset: _selectedSizePreset,
        signature: _signatureBytes,
        signatureX: _signatureBytes != null ? _signatureX : null,
        signatureY: _signatureBytes != null ? _signatureY : null,
      );
      
      if (_targetFormat == FileFormat.pdf && processed.fileBytes != null) {
        final pdfBytes = await _documentService.imageToPdf(processed.fileBytes!);
        if (pdfBytes != null) {
          processed = processed.copyWith(
            fileBytes: pdfBytes,
            format: FileFormat.pdf,
            fileSizeBytes: pdfBytes.length,
          );
        }
      }
      
      setState(() {
        _currentDoc = processed;
        _isProcessing = false;
      });
      
      widget.onSave(processed);
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document processed successfully')),
        );
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _autoCrop() async {
    if (_currentDoc.fileBytes == null) return;
    
    setState(() => _isProcessing = true);
    
    final dimensions = await _documentService.getImageDimensions(_currentDoc.fileBytes!);
    if (dimensions != null) {
      final cropped = await _documentService.cropImage(
        _currentDoc.fileBytes!,
        x: (dimensions.width * 0.05).round(),
        y: (dimensions.height * 0.05).round(),
        width: (dimensions.width * 0.9).round(),
        height: (dimensions.height * 0.9).round(),
      );
      
      if (cropped != null) {
        setState(() {
          _currentDoc = _currentDoc.copyWith(
            fileBytes: cropped,
            isCropped: true,
            fileSizeBytes: cropped.length,
          );
        });
      }
    }
    
    setState(() => _isProcessing = false);
  }

  Future<void> _cropToAspectRatio(double ratio) async {
    if (_currentDoc.fileBytes == null) return;
    
    setState(() => _isProcessing = true);
    
    final dimensions = await _documentService.getImageDimensions(_currentDoc.fileBytes!);
    if (dimensions != null) {
      int newWidth, newHeight, x, y;
      
      if (ratio > 1) {
        newWidth = dimensions.width;
        newHeight = (dimensions.width / ratio).round();
        x = 0;
        y = ((dimensions.height - newHeight) / 2).round();
      } else {
        newHeight = dimensions.height;
        newWidth = (dimensions.height * ratio).round();
        x = ((dimensions.width - newWidth) / 2).round();
        y = 0;
      }
      
      final cropped = await _documentService.cropImage(
        _currentDoc.fileBytes!,
        x: x.clamp(0, dimensions.width),
        y: y.clamp(0, dimensions.height),
        width: newWidth.clamp(1, dimensions.width),
        height: newHeight.clamp(1, dimensions.height),
      );
      
      if (cropped != null) {
        setState(() {
          _currentDoc = _currentDoc.copyWith(
            fileBytes: cropped,
            isCropped: true,
            fileSizeBytes: cropped.length,
          );
        });
      }
    }
    
    setState(() => _isProcessing = false);
  }

  Future<void> _uploadSignature() async {
    final result = await _documentService.pickDocument();
    if (result != null) {
      setState(() => _signatureBytes = result.bytes);
    }
  }
}









