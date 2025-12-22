import 'package:flutter/material.dart';

/// Context for draft generation
enum DraftContext {
  general,
  birthday,
  sipReminder,
  marketUpdate,
  goalReview,
  renewal,
  thankYou,
  followUp,
}

/// Quick template for instant sending
class QuickTemplate {
  final String id;
  final String title;
  final String emoji;
  final String preview;
  final String content;
  final DraftContext context;

  const QuickTemplate({
    required this.id,
    required this.title,
    required this.emoji,
    required this.preview,
    required this.content,
    required this.context,
  });
}

/// SOP (Standard Operating Procedure) template
class SOPTemplate {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final List<String> steps;
  final String fullContent;

  const SOPTemplate({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.steps,
    required this.fullContent,
  });
}

/// Investment proposal template
class ProposalTemplate {
  final String id;
  final String title;
  final String description;
  final ProposalTone tone;
  final String content;
  final List<String> placeholders;

  const ProposalTemplate({
    required this.id,
    required this.title,
    required this.description,
    required this.tone,
    required this.content,
    required this.placeholders,
  });
}

enum ProposalTone {
  formal,
  friendly,
  urgent,
  educational,
}

/// Document to send via WhatsApp
class WhatsAppDocument {
  final String id;
  final String fileName;
  final String filePath;
  final DocumentType type;
  final int sizeBytes;
  final bool isOptimized;
  final DateTime createdAt;

  const WhatsAppDocument({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.type,
    required this.sizeBytes,
    required this.isOptimized,
    required this.createdAt,
  });
}

enum DocumentType {
  cheque,
  signedForm,
  kyc,
  statement,
  proposal,
  other,
}

/// Message history entry
class MessageHistory {
  final String id;
  final String clientId;
  final String clientName;
  final String message;
  final DraftContext context;
  final DateTime sentAt;
  final bool wasOpened;
  final bool wasReplied;

  const MessageHistory({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.message,
    required this.context,
    required this.sentAt,
    required this.wasOpened,
    required this.wasReplied,
  });
}









