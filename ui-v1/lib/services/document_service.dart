import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../features/documents/models/document_models.dart';

/// Service for document processing - KYC, Cheques, and file optimization
class DocumentService {
  static final DocumentService _instance = DocumentService._internal();
  factory DocumentService() => _instance;
  DocumentService._internal();

  final _uuid = const Uuid();
  final _picker = ImagePicker();

  // ============================================================================
  // FILE PICKING
  // ============================================================================

  /// Pick an image from camera or gallery
  Future<Uint8List?> pickImage({bool fromCamera = false}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 2000,
        maxHeight: 2000,
        imageQuality: 90,
      );
      if (image == null) return null;
      return await image.readAsBytes();
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  /// Pick a document file (image or PDF)
  Future<({Uint8List bytes, String fileName, String extension})?> pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'webp'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return null;
      
      final file = result.files.first;
      if (file.bytes == null) return null;
      
      return (
        bytes: file.bytes!,
        fileName: file.name,
        extension: file.extension ?? 'jpg',
      );
    } catch (e) {
      debugPrint('Error picking document: $e');
      return null;
    }
  }

  /// Pick multiple documents
  Future<List<({Uint8List bytes, String fileName, String extension})>> pickMultipleDocuments() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'webp'],
        allowMultiple: true,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return [];
      
      return result.files
          .where((f) => f.bytes != null)
          .map((f) => (
            bytes: f.bytes!,
            fileName: f.name,
            extension: f.extension ?? 'jpg',
          ))
          .toList();
    } catch (e) {
      debugPrint('Error picking documents: $e');
      return [];
    }
  }

  // ============================================================================
  // IMAGE PROCESSING
  // ============================================================================

  /// Resize image to specific dimensions
  Future<Uint8List?> resizeImage(
    Uint8List imageBytes, {
    required int targetWidth,
    required int targetHeight,
    bool maintainAspectRatio = true,
  }) async {
    try {
      // Decode image
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      int newWidth = targetWidth;
      int newHeight = targetHeight;

      if (maintainAspectRatio) {
        final aspectRatio = image.width / image.height;
        if (aspectRatio > 1) {
          newHeight = (targetWidth / aspectRatio).round();
        } else {
          newWidth = (targetHeight * aspectRatio).round();
        }
      }

      // Create a picture recorder
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, newWidth.toDouble(), newHeight.toDouble()));
      
      // Draw the resized image
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(0, 0, newWidth.toDouble(), newHeight.toDouble()),
        Paint()..filterQuality = FilterQuality.high,
      );

      // Convert to image
      final picture = recorder.endRecording();
      final resizedImage = await picture.toImage(newWidth, newHeight);
      final byteData = await resizedImage.toByteData(format: ui.ImageByteFormat.png);
      
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error resizing image: $e');
      return null;
    }
  }

  /// Crop image to specific rect
  Future<Uint8List?> cropImage(
    Uint8List imageBytes, {
    required int x,
    required int y,
    required int width,
    required int height,
  }) async {
    try {
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()));
      
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(x.toDouble(), y.toDouble(), width.toDouble(), height.toDouble()),
        Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        Paint()..filterQuality = FilterQuality.high,
      );

      final picture = recorder.endRecording();
      final croppedImage = await picture.toImage(width, height);
      final byteData = await croppedImage.toByteData(format: ui.ImageByteFormat.png);
      
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error cropping image: $e');
      return null;
    }
  }

  /// Compress image to target size
  Future<Uint8List?> compressImage(
    Uint8List imageBytes, {
    int targetSizeKb = 100,
    int minQuality = 50,
  }) async {
    try {
      int quality = 95;
      Uint8List result = imageBytes;
      
      while (result.length > targetSizeKb * 1024 && quality > minQuality) {
        final codec = await ui.instantiateImageCodec(imageBytes);
        final frame = await codec.getNextFrame();
        final image = frame.image;
        
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) break;
        
        result = byteData.buffer.asUint8List();
        quality -= 10;
      }
      
      return result;
    } catch (e) {
      debugPrint('Error compressing image: $e');
      return null;
    }
  }

  /// Get image dimensions
  Future<({int width, int height})?> getImageDimensions(Uint8List imageBytes) async {
    try {
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      return (width: frame.image.width, height: frame.image.height);
    } catch (e) {
      debugPrint('Error getting dimensions: $e');
      return null;
    }
  }

  // ============================================================================
  // FORMAT CONVERSION
  // ============================================================================

  /// Convert image to PDF
  Future<Uint8List?> imageToPdf(Uint8List imageBytes, {String title = 'Document'}) async {
    try {
      final pdf = pw.Document();
      final image = pw.MemoryImage(imageBytes);
      
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) => pw.Center(
            child: pw.Image(image, fit: pw.BoxFit.contain),
          ),
        ),
      );
      
      return await pdf.save();
    } catch (e) {
      debugPrint('Error converting to PDF: $e');
      return null;
    }
  }

  /// Convert multiple images to single PDF
  Future<Uint8List?> imagesToPdf(List<Uint8List> images, {String title = 'Document'}) async {
    try {
      final pdf = pw.Document();
      
      for (final imageBytes in images) {
        final image = pw.MemoryImage(imageBytes);
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (context) => pw.Center(
              child: pw.Image(image, fit: pw.BoxFit.contain),
            ),
          ),
        );
      }
      
      return await pdf.save();
    } catch (e) {
      debugPrint('Error converting to PDF: $e');
      return null;
    }
  }

  // ============================================================================
  // SIGNATURE HANDLING
  // ============================================================================

  /// Add signature to document
  Future<Uint8List?> addSignatureToImage(
    Uint8List documentBytes,
    Uint8List signatureBytes, {
    required double x,
    required double y,
    required double signatureWidth,
    required double signatureHeight,
  }) async {
    try {
      // Decode document
      final docCodec = await ui.instantiateImageCodec(documentBytes);
      final docFrame = await docCodec.getNextFrame();
      final docImage = docFrame.image;

      // Decode signature
      final sigCodec = await ui.instantiateImageCodec(signatureBytes);
      final sigFrame = await sigCodec.getNextFrame();
      final sigImage = sigFrame.image;

      // Create combined image
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, docImage.width.toDouble(), docImage.height.toDouble()),
      );

      // Draw document
      canvas.drawImage(docImage, Offset.zero, Paint());

      // Draw signature
      canvas.drawImageRect(
        sigImage,
        Rect.fromLTWH(0, 0, sigImage.width.toDouble(), sigImage.height.toDouble()),
        Rect.fromLTWH(x, y, signatureWidth, signatureHeight),
        Paint()..filterQuality = FilterQuality.high,
      );

      final picture = recorder.endRecording();
      final combinedImage = await picture.toImage(docImage.width, docImage.height);
      final byteData = await combinedImage.toByteData(format: ui.ImageByteFormat.png);

      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error adding signature: $e');
      return null;
    }
  }

  // ============================================================================
  // FILE SAVING
  // ============================================================================

  /// Save document to local storage
  Future<String?> saveDocument(
    Uint8List bytes, {
    required String fileName,
    String folder = 'documents',
  }) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final folderPath = '${dir.path}/$folder';
      await Directory(folderPath).create(recursive: true);
      
      final filePath = '$folderPath/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(bytes);
      
      return filePath;
    } catch (e) {
      debugPrint('Error saving document: $e');
      return null;
    }
  }

  /// Load document from local storage
  Future<Uint8List?> loadDocument(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
      return null;
    } catch (e) {
      debugPrint('Error loading document: $e');
      return null;
    }
  }

  /// Delete document from local storage
  Future<bool> deleteDocument(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error deleting document: $e');
      return false;
    }
  }

  // ============================================================================
  // KYC DOCUMENT MANAGEMENT
  // ============================================================================

  /// Create a new KYC document entry
  KycDocument createKycDocument({
    required String clientId,
    String? clientName,
    required KycDocumentType type,
    required String fileName,
    Uint8List? fileBytes,
    FileFormat format = FileFormat.jpg,
  }) {
    return KycDocument(
      id: _uuid.v4(),
      clientId: clientId,
      clientName: clientName,
      type: type,
      fileName: fileName,
      fileBytes: fileBytes,
      format: format,
      createdAt: DateTime.now(),
      fileSizeBytes: fileBytes?.length,
    );
  }

  /// Process KYC document with optimizations
  Future<KycDocument> processKycDocument(
    KycDocument document, {
    DocumentDimensions? targetDimensions,
    FileSizePreset? sizePreset,
    Uint8List? signature,
    double? signatureX,
    double? signatureY,
  }) async {
    if (document.fileBytes == null) return document;

    Uint8List processedBytes = document.fileBytes!;
    bool isCropped = document.isCropped;
    bool isSigned = document.isSigned;
    bool isOptimized = document.isOptimized;

    // Resize to target dimensions
    if (targetDimensions != null) {
      final resized = await resizeImage(
        processedBytes,
        targetWidth: targetDimensions.width,
        targetHeight: targetDimensions.height,
      );
      if (resized != null) {
        processedBytes = resized;
        isCropped = true;
      }
    }

    // Add signature if provided
    if (signature != null && signatureX != null && signatureY != null) {
      final signed = await addSignatureToImage(
        processedBytes,
        signature,
        x: signatureX,
        y: signatureY,
        signatureWidth: 150,
        signatureHeight: 50,
      );
      if (signed != null) {
        processedBytes = signed;
        isSigned = true;
      }
    }

    // Compress to target size
    if (sizePreset != null) {
      final compressed = await compressImage(
        processedBytes,
        targetSizeKb: sizePreset.maxSizeKb,
        minQuality: sizePreset.quality,
      );
      if (compressed != null) {
        processedBytes = compressed;
        isOptimized = true;
      }
    }

    // Get final dimensions
    final dimensions = await getImageDimensions(processedBytes);

    return document.copyWith(
      fileBytes: processedBytes,
      fileSizeBytes: processedBytes.length,
      width: dimensions?.width,
      height: dimensions?.height,
      isCropped: isCropped,
      isSigned: isSigned,
      isOptimized: isOptimized,
      updatedAt: DateTime.now(),
      status: DocumentStatus.ready,
    );
  }

  // ============================================================================
  // CHEQUE PROCESSING
  // ============================================================================

  /// Create a new cheque document entry
  ChequeDocument createChequeDocument({
    required String clientId,
    String? clientName,
    required String fileName,
    Uint8List? fileBytes,
  }) {
    return ChequeDocument(
      id: _uuid.v4(),
      clientId: clientId,
      clientName: clientName,
      fileName: fileName,
      fileBytes: fileBytes,
      createdAt: DateTime.now(),
    );
  }

  /// Process cheque with standard dimensions
  Future<ChequeDocument> processCheque(
    ChequeDocument cheque, {
    bool optimize = true,
  }) async {
    if (cheque.fileBytes == null) return cheque;

    Uint8List processedBytes = cheque.fileBytes!;

    // Resize to cheque dimensions
    final resized = await resizeImage(
      processedBytes,
      targetWidth: DocumentDimensions.chequePresets.first.width,
      targetHeight: DocumentDimensions.chequePresets.first.height,
    );
    if (resized != null) {
      processedBytes = resized;
    }

    // Compress if needed
    if (optimize) {
      final compressed = await compressImage(
        processedBytes,
        targetSizeKb: 150,
      );
      if (compressed != null) {
        processedBytes = compressed;
      }
    }

    return cheque.copyWith(
      fileBytes: processedBytes,
      isProcessed: true,
      isCropped: true,
      isOptimized: optimize,
    );
  }

  // ============================================================================
  // SIP RENEWALS
  // ============================================================================

  /// Calculate SIP renewal status
  SipRenewalStatus calculateRenewalStatus(SipRenewal renewal) {
    if (renewal.endDate == null) return SipRenewalStatus.active;
    
    final now = DateTime.now();
    final daysUntilEnd = renewal.endDate!.difference(now).inDays;
    
    if (daysUntilEnd < 0) return SipRenewalStatus.overdue;
    if (daysUntilEnd <= 30) return SipRenewalStatus.dueSoon;
    
    return SipRenewalStatus.active;
  }

  /// Get SIP renewals due within days
  List<SipRenewal> getRenewalsDueSoon(List<SipRenewal> renewals, {int withinDays = 30}) {
    final now = DateTime.now();
    return renewals.where((r) {
      if (r.endDate == null) return false;
      final daysUntil = r.endDate!.difference(now).inDays;
      return daysUntil >= 0 && daysUntil <= withinDays;
    }).toList()
      ..sort((a, b) => a.endDate!.compareTo(b.endDate!));
  }

  /// Get overdue SIP renewals
  List<SipRenewal> getOverdueRenewals(List<SipRenewal> renewals) {
    final now = DateTime.now();
    return renewals.where((r) {
      if (r.endDate == null) return false;
      return r.endDate!.isBefore(now);
    }).toList()
      ..sort((a, b) => a.endDate!.compareTo(b.endDate!));
  }

  /// Group renewals by month
  Map<String, List<SipRenewal>> groupRenewalsByMonth(List<SipRenewal> renewals) {
    final grouped = <String, List<SipRenewal>>{};
    
    for (final renewal in renewals) {
      if (renewal.endDate == null) continue;
      final key = '${renewal.endDate!.year}-${renewal.endDate!.month.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(renewal);
    }
    
    return grouped;
  }

  /// Calculate total SIP amount at risk
  double calculateAtRiskAmount(List<SipRenewal> renewals, {int withinDays = 30}) {
    final dueSoon = getRenewalsDueSoon(renewals, withinDays: withinDays);
    return dueSoon.fold(0, (sum, r) => sum + r.sipAmount);
  }

  /// Generate unique ID
  String generateId() => _uuid.v4();
}









