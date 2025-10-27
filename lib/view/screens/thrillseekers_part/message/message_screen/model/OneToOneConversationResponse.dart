class OneToOneConversationResponse {
  final bool success;
  final String message;
  final OneToOneData data;

  OneToOneConversationResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory OneToOneConversationResponse.fromJson(Map<String, dynamic> json) {
    return OneToOneConversationResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: OneToOneData.fromJson(json['data'] as Map<String, dynamic>),
    );
  }
}

class OneToOneData {
  final Meta meta;
  final List<Conversation> allConversations;

  OneToOneData({
    required this.meta,
    required this.allConversations,
  });

  factory OneToOneData.fromJson(Map<String, dynamic> json) {
    return OneToOneData(
      meta: Meta.fromJson(json['meta'] as Map<String, dynamic>),
      allConversations: (json['allConversations'] as List)
          .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Meta {
  final int page;
  final int limit;
  final int total;
  final int totalPage;

  Meta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPage,
  });

  factory Meta.fromJson(Map<String, dynamic> json) {
    return Meta(
      page: json['page'] as int,
      limit: json['limit'] as int,
      total: json['total'] as int,
      totalPage: json['totalPage'] as int,
    );
  }
}

class Conversation {
  final String id;
  final List<Participant> participants;
  final LastMessage? lastMessage;
  final String chat;
  final bool isDelete;
  final DateTime createdAt;
  final DateTime updatedAt;

  Conversation({
    required this.id,
    required this.participants,
    required this.chat,
    required this.isDelete,
    required this.createdAt,
    required this.updatedAt,
    this.lastMessage,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['_id'] as String,
      participants: (json['participants'] as List)
          .map((e) => Participant.fromJson(e as Map<String, dynamic>))
          .toList(),
      chat: json['chat'] as String,
      isDelete: json['isDelete'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      lastMessage: json['lastMessage'] != null
          ? LastMessage.fromJson(json['lastMessage'])
          : null,
    );
  }
}

class LastMessage {
  final String id;
  final String text;
  final DateTime createdAt;

  LastMessage({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  factory LastMessage.fromJson(Map<String, dynamic> json) {
    return LastMessage(
      id: json['_id'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class Participant {
  final String id;
  final String name;
  final String email;
  final String? photo;

  Participant({
    required this.id,
    required this.name,
    required this.email,
    this.photo,
  });

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      id: json['id'] ?? json['_id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      photo: json['photo'] as String?,
    );
  }
}
