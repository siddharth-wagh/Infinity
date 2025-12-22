import 'dart:typed_data';

/// Types of KYC documents
enum KycDocumentType {
  aadhaar,
  pan,
  passport,
  voterId,
  drivingLicense,
  bankStatement,
  addressProof,
  photograph,
  signature,
  cancelledCheque,
  other,
}

/// Document processing status
enum DocumentStatus {
  pending,
  processing,
  ready,
  submitted,
  verified,
  rejected,
}

/// File format types for conversion
enum FileFormat {
  jpg,
  png,
  pdf,
  webp,
}

/// Model for KYC Document
class KycDocument {
  final String id;
  final String clientId;
  final String? clientName;
  final KycDocumentType type;
  final String fileName;
  final String? filePath;
  final Uint8List? fileBytes;
  final FileFormat format;
  final DocumentStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isSigned;
  final bool isCropped;
  final bool isOptimized;
  final int? fileSizeBytes;
  final int? width;
  final int? height;
  final String? notes;
  final String? rejectionReason;

  KycDocument({
    required this.id,
    required this.clientId,
    this.clientName,
    required this.type,
    required this.fileName,
    this.filePath,
    this.fileBytes,
    required this.format,
    this.status = DocumentStatus.pending,
    required this.createdAt,
    this.updatedAt,
    this.isSigned = false,
    this.isCropped = false,
    this.isOptimized = false,
    this.fileSizeBytes,
    this.width,
    this.height,
    this.notes,
    this.rejectionReason,
  });

  KycDocument copyWith({
    String? id,
    String? clientId,
    String? clientName,
    KycDocumentType? type,
    String? fileName,
    String? filePath,
    Uint8List? fileBytes,
    FileFormat? format,
    DocumentStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSigned,
    bool? isCropped,
    bool? isOptimized,
    int? fileSizeBytes,
    int? width,
    int? height,
    String? notes,
    String? rejectionReason,
  }) {
    return KycDocument(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      type: type ?? this.type,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      fileBytes: fileBytes ?? this.fileBytes,
      format: format ?? this.format,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSigned: isSigned ?? this.isSigned,
      isCropped: isCropped ?? this.isCropped,
      isOptimized: isOptimized ?? this.isOptimized,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      width: width ?? this.width,
      height: height ?? this.height,
      notes: notes ?? this.notes,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  String get typeLabel {
    switch (type) {
      case KycDocumentType.aadhaar:
        return 'Aadhaar Card';
      case KycDocumentType.pan:
        return 'PAN Card';
      case KycDocumentType.passport:
        return 'Passport';
      case KycDocumentType.voterId:
        return 'Voter ID';
      case KycDocumentType.drivingLicense:
        return 'Driving License';
      case KycDocumentType.bankStatement:
        return 'Bank Statement';
      case KycDocumentType.addressProof:
        return 'Address Proof';
      case KycDocumentType.photograph:
        return 'Photograph';
      case KycDocumentType.signature:
        return 'Signature';
      case KycDocumentType.cancelledCheque:
        return 'Cancelled Cheque';
      case KycDocumentType.other:
        return 'Other Document';
    }
  }

  String get formatLabel => format.name.toUpperCase();

  String get fileSizeLabel {
    if (fileSizeBytes == null) return 'Unknown';
    if (fileSizeBytes! < 1024) return '${fileSizeBytes}B';
    if (fileSizeBytes! < 1024 * 1024) return '${(fileSizeBytes! / 1024).toStringAsFixed(1)}KB';
    return '${(fileSizeBytes! / (1024 * 1024)).toStringAsFixed(2)}MB';
  }

  String get dimensionsLabel {
    if (width == null || height == null) return 'Unknown';
    return '${width}x$height';
  }
}

/// Model for Cheque processing
class ChequeDocument {
  final String id;
  final String clientId;
  final String? clientName;
  final String fileName;
  final String? filePath;
  final Uint8List? fileBytes;
  final String? bankName;
  final String? accountNumber;
  final String? ifscCode;
  final String? chequeNumber;
  final double? amount;
  final DateTime? chequeDate;
  final bool isProcessed;
  final bool isCropped;
  final bool isOptimized;
  final DateTime createdAt;
  final String? notes;

  ChequeDocument({
    required this.id,
    required this.clientId,
    this.clientName,
    required this.fileName,
    this.filePath,
    this.fileBytes,
    this.bankName,
    this.accountNumber,
    this.ifscCode,
    this.chequeNumber,
    this.amount,
    this.chequeDate,
    this.isProcessed = false,
    this.isCropped = false,
    this.isOptimized = false,
    required this.createdAt,
    this.notes,
  });

  ChequeDocument copyWith({
    String? id,
    String? clientId,
    String? clientName,
    String? fileName,
    String? filePath,
    Uint8List? fileBytes,
    String? bankName,
    String? accountNumber,
    String? ifscCode,
    String? chequeNumber,
    double? amount,
    DateTime? chequeDate,
    bool? isProcessed,
    bool? isCropped,
    bool? isOptimized,
    DateTime? createdAt,
    String? notes,
  }) {
    return ChequeDocument(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      fileBytes: fileBytes ?? this.fileBytes,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      chequeNumber: chequeNumber ?? this.chequeNumber,
      amount: amount ?? this.amount,
      chequeDate: chequeDate ?? this.chequeDate,
      isProcessed: isProcessed ?? this.isProcessed,
      isCropped: isCropped ?? this.isCropped,
      isOptimized: isOptimized ?? this.isOptimized,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }
}

/// SIP Renewal status
enum SipRenewalStatus {
  active,
  dueSoon,      // Due within 30 days
  overdue,      // Past due date
  renewed,
  paused,
  cancelled,
}

/// Model for SIP Renewal tracking
class SipRenewal {
  final String id;
  final String clientId;
  final String clientName;
  final String? folioNumber;
  final String? schemeName;
  final String? amcName;
  final double sipAmount;
  final int dayOfMonth;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? lastRenewalDate;
  final DateTime? nextRenewalDate;
  final SipRenewalStatus status;
  final int? tenure; // In months
  final int? completedInstallments;
  final int? totalInstallments;
  final String? bankName;
  final String? mandateId;
  final bool hasMandate;
  final String? notes;
  final DateTime createdAt;

  SipRenewal({
    required this.id,
    required this.clientId,
    required this.clientName,
    this.folioNumber,
    this.schemeName,
    this.amcName,
    required this.sipAmount,
    required this.dayOfMonth,
    required this.startDate,
    this.endDate,
    this.lastRenewalDate,
    this.nextRenewalDate,
    this.status = SipRenewalStatus.active,
    this.tenure,
    this.completedInstallments,
    this.totalInstallments,
    this.bankName,
    this.mandateId,
    this.hasMandate = false,
    this.notes,
    required this.createdAt,
  });

  SipRenewal copyWith({
    String? id,
    String? clientId,
    String? clientName,
    String? folioNumber,
    String? schemeName,
    String? amcName,
    double? sipAmount,
    int? dayOfMonth,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? lastRenewalDate,
    DateTime? nextRenewalDate,
    SipRenewalStatus? status,
    int? tenure,
    int? completedInstallments,
    int? totalInstallments,
    String? bankName,
    String? mandateId,
    bool? hasMandate,
    String? notes,
    DateTime? createdAt,
  }) {
    return SipRenewal(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      folioNumber: folioNumber ?? this.folioNumber,
      schemeName: schemeName ?? this.schemeName,
      amcName: amcName ?? this.amcName,
      sipAmount: sipAmount ?? this.sipAmount,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      lastRenewalDate: lastRenewalDate ?? this.lastRenewalDate,
      nextRenewalDate: nextRenewalDate ?? this.nextRenewalDate,
      status: status ?? this.status,
      tenure: tenure ?? this.tenure,
      completedInstallments: completedInstallments ?? this.completedInstallments,
      totalInstallments: totalInstallments ?? this.totalInstallments,
      bankName: bankName ?? this.bankName,
      mandateId: mandateId ?? this.mandateId,
      hasMandate: hasMandate ?? this.hasMandate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  int get daysUntilRenewal {
    if (nextRenewalDate == null) return -1;
    return nextRenewalDate!.difference(DateTime.now()).inDays;
  }

  double get progressPercentage {
    if (totalInstallments == null || totalInstallments == 0) return 0;
    return ((completedInstallments ?? 0) / totalInstallments!) * 100;
  }

  String get statusLabel {
    switch (status) {
      case SipRenewalStatus.active:
        return 'Active';
      case SipRenewalStatus.dueSoon:
        return 'Due Soon';
      case SipRenewalStatus.overdue:
        return 'Overdue';
      case SipRenewalStatus.renewed:
        return 'Renewed';
      case SipRenewalStatus.paused:
        return 'Paused';
      case SipRenewalStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Preset dimensions for document optimization
class DocumentDimensions {
  final String name;
  final int width;
  final int height;
  final String description;

  const DocumentDimensions({
    required this.name,
    required this.width,
    required this.height,
    required this.description,
  });

  static const List<DocumentDimensions> kycPresets = [
    DocumentDimensions(name: 'Aadhaar', width: 800, height: 500, description: 'Standard Aadhaar size'),
    DocumentDimensions(name: 'PAN', width: 800, height: 500, description: 'Standard PAN card size'),
    DocumentDimensions(name: 'Passport Photo', width: 413, height: 531, description: '35mm x 45mm at 300dpi'),
    DocumentDimensions(name: 'Signature', width: 400, height: 100, description: 'Standard signature size'),
    DocumentDimensions(name: 'A4 Document', width: 2480, height: 3508, description: 'A4 at 300dpi'),
    DocumentDimensions(name: 'Letter', width: 2550, height: 3300, description: 'Letter at 300dpi'),
  ];

  static const List<DocumentDimensions> chequePresets = [
    DocumentDimensions(name: 'Cheque Standard', width: 1200, height: 500, description: 'Standard cheque dimensions'),
    DocumentDimensions(name: 'Cheque HD', width: 1800, height: 750, description: 'High resolution cheque'),
  ];
}

/// Size presets for optimization
class FileSizePreset {
  final String name;
  final int maxSizeKb;
  final int quality;
  final String description;

  const FileSizePreset({
    required this.name,
    required this.maxSizeKb,
    required this.quality,
    required this.description,
  });

  static const List<FileSizePreset> presets = [
    FileSizePreset(name: 'Minimal', maxSizeKb: 50, quality: 60, description: 'Under 50KB'),
    FileSizePreset(name: 'Standard', maxSizeKb: 100, quality: 75, description: 'Under 100KB'),
    FileSizePreset(name: 'High Quality', maxSizeKb: 200, quality: 85, description: 'Under 200KB'),
    FileSizePreset(name: 'Maximum', maxSizeKb: 500, quality: 95, description: 'Under 500KB'),
  ];
}









