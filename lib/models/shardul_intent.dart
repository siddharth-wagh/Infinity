import 'package:flutter/material.dart';

// Original Finly models - restored for compatibility

/// Enum for conversation states
enum ConversationState {
  initial,
  intentDetected,
  selectingClient,
  fillingFields,
  confirming,
  completed,
}

/// Enum for Shardul intents (original Finly format)
enum ShardulIntent {
  task,
  nca,
  ebu,
  touchpoint,
  clientProfile,
  clientTouchpoints,
  filterClientsBySip,
  filterClientsByAum,
  dailyPlannerSummary,
  upsellCrosssellSummary,
  incompleteTasks,
  unknown,
}

/// Client model for Shardul
class ShardulClient {
  final String id;
  final String name;
  final String phone;

  const ShardulClient({
    required this.id,
    required this.name,
    required this.phone,
  });
}

/// Message model (original Finly format)
class ShardulMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final bool isTyping;

  const ShardulMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    this.isTyping = false,
  });
}

/// Message sender enum
enum MessageSender {
  user,
  shardul,
  system,
}

/// Form field widget for Shardul forms
class ShardulFormField {
  final String key;
  final String label;
  final String fieldType;
  final bool required;
  final List<String>? options;
  final String? placeholder;
  final bool filled;
  final dynamic value;

  const ShardulFormField({
    required this.key,
    required this.label,
    required this.fieldType,
    this.required = false,
    this.options,
    this.placeholder,
    this.filled = false,
    this.value,
  });

  ShardulFormField copyWith({
    String? key,
    String? label,
    String? fieldType,
    bool? required,
    List<String>? options,
    String? placeholder,
    bool? filled,
    dynamic value,
  }) {
    return ShardulFormField(
      key: key ?? this.key,
      label: label ?? this.label,
      fieldType: fieldType ?? this.fieldType,
      required: required ?? this.required,
      options: options ?? this.options,
      placeholder: placeholder ?? this.placeholder,
      filled: filled ?? this.filled,
      value: value ?? this.value,
    );
  }
}

/// Form data models
class TaskFormData {
  final String title;
  final String description;
  final DateTime? dueDate;
  final String time;
  final String priority;

  const TaskFormData({
    required this.title,
    required this.description,
    this.dueDate,
    required this.time,
    required this.priority,
  });
}

class NcaFormData {
  final String prospectName;
  final String contact;
  final String ageGroup;
  final String gender;
  final String maritalStatus;
  final String occupation;
  final String incomeGroup;
  final String area;
  final String source;
  final String sourceDescription;
  final String taskMedium;
  final String taskDescription;
  final String toolsUsed;
  final DateTime? dueDate;
  final String remark;
  final String notes;

  const NcaFormData({
    required this.prospectName,
    required this.contact,
    required this.ageGroup,
    required this.gender,
    required this.maritalStatus,
    required this.occupation,
    required this.incomeGroup,
    required this.area,
    required this.source,
    required this.sourceDescription,
    required this.taskMedium,
    required this.taskDescription,
    required this.toolsUsed,
    this.dueDate,
    required this.remark,
    required this.notes,
  });
}

class EbuFormData {
  final String clientId;
  final String clientName;
  final double? amount;
  final String process;
  final String taskType;
  final String taskMedium;
  final String taskSubType;
  final String taskDescription;
  final String product;
  final String toolsUsed;
  final String remark;
  final DateTime? dueDate;
  final DateTime? closingDate;
  final bool businessOpportunityOpened;
  final String businessOpportunityType;
  final String status;
  final String notes;

  const EbuFormData({
    required this.clientId,
    required this.clientName,
    this.amount,
    required this.process,
    required this.taskType,
    required this.taskMedium,
    required this.taskSubType,
    required this.taskDescription,
    required this.product,
    required this.toolsUsed,
    required this.remark,
    this.dueDate,
    this.closingDate,
    required this.businessOpportunityOpened,
    required this.businessOpportunityType,
    required this.status,
    required this.notes,
  });
}

class TouchpointFormData {
  final String clientId;
  final String clientName;
  final String title;
  final String type;
  final DateTime? date;
  final String status;
  final String notes;

  const TouchpointFormData({
    required this.clientId,
    required this.clientName,
    required this.title,
    required this.type,
    this.date,
    required this.status,
    required this.notes,
  });
}

















