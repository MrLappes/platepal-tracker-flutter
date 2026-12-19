enum MessageSender { user, assistant }

enum MessageStatus { sending, sent, failed }

class ChatMessage {
  final String id;
  final String content;
  final MessageSender sender;
  final DateTime timestamp;
  final MessageStatus status;
  final String? imageUrl;
  final Map<String, dynamic>? metadata;

  /// `X-PlatePal-Request-Id` of the managed AI response that produced this
  /// message; null for user messages, own-key replies and older history.
  final String? requestId;

  /// Model that produced this reply, when the provider reported one.
  final String? model;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.sender,
    required this.timestamp,
    this.status = MessageStatus.sent,
    this.imageUrl,
    this.metadata,
    this.requestId,
    this.model,
  });

  ChatMessage copyWith({
    String? id,
    String? content,
    MessageSender? sender,
    DateTime? timestamp,
    MessageStatus? status,
    String? imageUrl,
    Map<String, dynamic>? metadata,
    String? requestId,
    String? model,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      sender: sender ?? this.sender,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      metadata: metadata ?? this.metadata,
      requestId: requestId ?? this.requestId,
      model: model ?? this.model,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'sender': sender.name,
      'timestamp': timestamp.toIso8601String(),
      'status': status.name,
      'imageUrl': imageUrl,
      'metadata': metadata,
      if (requestId != null) 'requestId': requestId,
      if (model != null) 'model': model,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      content: json['content'] as String,
      sender: MessageSender.values.firstWhere(
        (e) => e.name == json['sender'],
        orElse: () => MessageSender.user,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MessageStatus.sent,
      ),
      imageUrl: json['imageUrl'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      requestId: json['requestId'] as String?,
      model: json['model'] as String?,
    );
  }

  bool get isFromUser => sender == MessageSender.user;
  bool get isFromAssistant => sender == MessageSender.assistant;
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
  bool get isSending => status == MessageStatus.sending;
  bool get hasFailed => status == MessageStatus.failed;
}
