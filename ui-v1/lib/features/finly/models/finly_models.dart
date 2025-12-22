// Temporarily removed Freezed to fix compilation issues

/// Intent types that Shardul can handle
enum ShardulIntent {
  nca,
  ebu,
  task,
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

/// Conversation state
enum ConversationState {
  initial,
  intentDetected,
  selectingClient,
  fillingFields,
  confirming,
  completed,
  idle,
}

/// Intent types for Shardul (expanded)
enum ShardulIntentType {
  createTask,
  createEbu,
  createNca,
  createTouchpoint,
  listClients,
  filterClients,
  analyzeClient,
  clientAnalysis,
  unknown,
}

/// Task creation states for voice task creation
enum TaskCreationState {
  idle,
  listening,
  collectingClient,
  collectingDate,
  collectingDescription,
  collectingPriority,
  confirming,
  creating,
}

/// Message sender type
enum MessageSender {
  user,
  shardul,
  system,
}

/// Message type for different message categories
enum ShardulMessageType {
  text,
  card,
  table,
  error,
  system,
}

/// Chat message model
class ShardulMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final bool isTyping;
  final ShardulMessageType type;
  final Map<String, dynamic>? metadata;

  const ShardulMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    this.isTyping = false,
    this.type = ShardulMessageType.text,
    this.metadata,
  });

  /// Static constructor for user messages
  factory ShardulMessage.user({required String content}) {
    return ShardulMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: content,
      sender: MessageSender.user,
      timestamp: DateTime.now(),
      type: ShardulMessageType.text,
    );
  }

  /// Static constructor for system messages
  factory ShardulMessage.system({required String content}) {
    return ShardulMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: content,
      sender: MessageSender.system,
      timestamp: DateTime.now(),
      type: ShardulMessageType.system,
    );
  }

  /// Static constructor for assistant messages
  factory ShardulMessage.assistant({
    required String content,
    ShardulMessageType type = ShardulMessageType.text,
    Map<String, dynamic>? metadata,
  }) {
    return ShardulMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: content,
      sender: MessageSender.shardul,
      timestamp: DateTime.now(),
      type: type,
      metadata: metadata,
    );
  }
}

/// Client model for dropdown
class ShardulClient {
  final String id;
  final String name;
  final String? email;
  final String? phone;

  const ShardulClient({
    required this.id,
    required this.name,
    this.email,
    this.phone,
  });
}

/// Form field definition (renamed to avoid conflict with Flutter's FormField)
class ShardulFormField {
  final String key;
  final String label;
  final String fieldType; // text, number, date, dropdown, etc.
  final bool required;
  final bool filled;
  final dynamic value;
  final List<String>? options;

  const ShardulFormField({
    required this.key,
    required this.label,
    required this.fieldType,
    this.required = true,
    this.filled = false,
    this.value,
    this.options,
  });

  ShardulFormField copyWith({
    String? key,
    String? label,
    String? fieldType,
    bool? required,
    bool? filled,
    dynamic value,
    List<String>? options,
  }) {
    return ShardulFormField(
      key: key ?? this.key,
      label: label ?? this.label,
      fieldType: fieldType ?? this.fieldType,
      required: required ?? this.required,
      filled: filled ?? this.filled,
      value: value ?? this.value,
      options: options ?? this.options,
    );
  }
}

/// NCA form data
class NcaFormData {
  final String? prospectName;
  final String? contact;
  final String? ageGroup;
  final String? gender;
  final String? maritalStatus;
  final String? occupation;
  final String? incomeGroup;
  final String? area;
  final String? source;
  final String? sourceDescription;
  final String? taskMedium;
  final String? taskDescription;
  final String? toolsUsed;
  final DateTime? dueDate;
  final String? remark;
  final String? notes;

  const NcaFormData({
    this.prospectName,
    this.contact,
    this.ageGroup,
    this.gender,
    this.maritalStatus,
    this.occupation,
    this.incomeGroup,
    this.area,
    this.source,
    this.sourceDescription,
    this.taskMedium,
    this.taskDescription,
    this.toolsUsed,
    this.dueDate,
    this.remark,
    this.notes,
  });
}

/// EBU form data
class EbuFormData {
  final String? clientId;
  final String? clientName;
  final double? amount;
  final String? process;
  final String? taskType;
  final String? taskMedium;
  final String? taskSubType;
  final String? taskDescription;
  final String? product;
  final String? toolsUsed;
  final String? remark;
  final DateTime? dueDate;
  final DateTime? closingDate;
  final bool? businessOpportunityOpened;
  final String? businessOpportunityType;
  final String? status;
  final String? notes;

  const EbuFormData({
    this.clientId,
    this.clientName,
    this.amount,
    this.process,
    this.taskType,
    this.taskMedium,
    this.taskSubType,
    this.taskDescription,
    this.product,
    this.toolsUsed,
    this.remark,
    this.dueDate,
    this.closingDate,
    this.businessOpportunityOpened,
    this.businessOpportunityType,
    this.status,
    this.notes,
  });
}

/// Task form data
class TaskFormData {
  final String? title;
  final String? description;
  final DateTime? dueDate;
  final String? time;
  final String? priority;

  const TaskFormData({
    this.title,
    this.description,
    this.dueDate,
    this.time,
    this.priority,
  });
}

/// Touchpoint form data
class TouchpointFormData {
  final String? clientId;
  final String? clientName;
  final String? title;
  final String? type; // meeting, call, email, other, birthday
  final DateTime? date;
  final String? status; // scheduled, completed, cancelled
  final String? notes;

  const TouchpointFormData({
    this.clientId,
    this.clientName,
    this.title,
    this.type,
    this.date,
    this.status,
    this.notes,
  });
}

/// Quick reply model
class ShardulQuickReply {
  final String id;
  final String text;

  const ShardulQuickReply({
    required this.id,
    required this.text,
  });
}

/// Intent with entities (for natural language understanding)
class ShardulIntentWithEntities {
  final ShardulIntent type;
  final Map<String, dynamic> entities;

  const ShardulIntentWithEntities({
    required this.type,
    required this.entities,
  });

  T? getEntity<T>(String key) {
    return entities[key] as T?;
  }
}

/// Conversation session model
class ShardulSession {
  final String id;
  final ConversationState state;
  final ShardulIntent intent;
  final ShardulClient? selectedClient;
  final List<ShardulFormField>? formFields;
  final Map<String, dynamic>? formData;
  final List<ShardulMessage> messages;
  final ShardulIntentWithEntities? currentIntent;
  final Map<String, dynamic> context;

  const ShardulSession({
    required this.id,
    required this.state,
    required this.intent,
    this.selectedClient,
    this.formFields,
    this.formData,
    this.messages = const [],
    this.currentIntent,
    this.context = const {},
  });

  /// Add a message to the session
  ShardulSession addMessage(ShardulMessage message) {
    return ShardulSession(
      id: id,
      state: state,
      intent: intent,
      selectedClient: selectedClient,
      formFields: formFields,
      formData: formData,
      messages: [...messages, message],
      currentIntent: currentIntent,
      context: context,
    );
  }

  /// Update the intent
  ShardulSession updateIntent(ShardulIntentWithEntities intentData) {
    return ShardulSession(
      id: id,
      state: state,
      intent: intent,
      selectedClient: selectedClient,
      formFields: formFields,
      formData: formData,
      messages: messages,
      currentIntent: intentData,
      context: context,
    );
  }

  /// Copy with method
  ShardulSession copyWith({
    String? id,
    ConversationState? state,
    ShardulIntent? intent,
    ShardulClient? selectedClient,
    List<ShardulFormField>? formFields,
    Map<String, dynamic>? formData,
    List<ShardulMessage>? messages,
    ShardulIntentWithEntities? currentIntent,
    Map<String, dynamic>? context,
  }) {
    return ShardulSession(
      id: id ?? this.id,
      state: state ?? this.state,
      intent: intent ?? this.intent,
      selectedClient: selectedClient ?? this.selectedClient,
      formFields: formFields ?? this.formFields,
      formData: formData ?? this.formData,
      messages: messages ?? this.messages,
      currentIntent: currentIntent ?? this.currentIntent,
      context: context ?? this.context,
    );
  }
}
