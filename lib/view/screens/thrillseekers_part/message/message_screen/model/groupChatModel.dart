import 'package:flutter/cupertino.dart';

class EventWiseConversation {
  final bool success;
  final String message;
  final EventWiseData data;

  EventWiseConversation({
    required this.success,
    required this.message,
    required this.data,
  });

  factory EventWiseConversation.fromJson(Map<String, dynamic> json) {
    return EventWiseConversation(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: EventWiseData.fromJson(json['data'] as Map<String, dynamic>),
    );
  }
}

class EventWiseData {
  final bool success;
  final String message;
  final Meta meta;
  final List<Message> messages;

  EventWiseData({
    required this.success,
    required this.message,
    required this.meta,
    required this.messages,
  });

  factory EventWiseData.fromJson(Map<String, dynamic> json) {
    return EventWiseData(
      success: json['success'] as bool,
      message: json['message'] as String,
      meta: Meta.fromJson(json['meta'] as Map<String, dynamic>),
      messages: (json['messages'] as List)
          .map((e) => Message.fromJson(e as Map<String, dynamic>))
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

class Message {
  final String id;
  final String text;
  final List<String> imageUrl;
  final String audioUrl;
  final bool seen;
  final MsgByUser msgByUserId;
  final String conversationId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Message({
    required this.id,
    required this.text,
    required this.imageUrl,
    required this.audioUrl,
    required this.seen,
    required this.msgByUserId,
    required this.conversationId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    try {
      debugPrint("🔍 Parsing Message - Step 1: ID");
      String messageId = '';
      if (json['_id'] != null) {
        messageId = json['_id'].toString();
      } else if (json['id'] != null) {
        messageId = json['id'].toString();
      }
      debugPrint("✅ ID parsed: $messageId");

      debugPrint("🔍 Parsing Message - Step 2: text");
      final text = json['text']?.toString() ?? '';
      debugPrint("✅ Text parsed: $text");

      debugPrint("🔍 Parsing Message - Step 3: imageUrl");
      debugPrint("imageUrl type: ${json['imageUrl'].runtimeType}");
      debugPrint("imageUrl value: ${json['imageUrl']}");

      List<String> images = [];
      if (json['imageUrl'] != null) {
        if (json['imageUrl'] is List) {
          images = (json['imageUrl'] as List)
              .map((e) => e.toString())
              .toList();
        } else if (json['imageUrl'] is String) {
          images = [json['imageUrl'] as String];
        }
      }
      debugPrint("✅ Images parsed: $images");

      debugPrint("🔍 Parsing Message - Step 4: audioUrl");
      final audioUrl = json['audioUrl']?.toString() ?? '';
      debugPrint("✅ AudioUrl parsed: $audioUrl");

      debugPrint("🔍 Parsing Message - Step 5: seen");
      final seen = json['seen'] as bool? ?? false;
      debugPrint("✅ Seen parsed: $seen");

      debugPrint("🔍 Parsing Message - Step 6: msgByUserId");
      final msgByUser = MsgByUser.fromJson(
          json['msgByUserId'] as Map<String, dynamic>
      );
      debugPrint("✅ MsgByUser parsed");

      debugPrint("🔍 Parsing Message - Step 7: conversationId");
      final conversationId = json['conversationId']?.toString() ?? '';
      debugPrint("✅ ConversationId parsed: $conversationId");

      debugPrint("🔍 Parsing Message - Step 8: dates");
      final createdAt = DateTime.parse(json['createdAt'] as String);
      final updatedAt = DateTime.parse(json['updatedAt'] as String);
      debugPrint("✅ Dates parsed");

      return Message(
        id: messageId,
        text: text,
        imageUrl: images,
        audioUrl: audioUrl,
        seen: seen,
        msgByUserId: msgByUser,
        conversationId: conversationId,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
    } catch (e, stack) {
      debugPrint("❌ Error in Message.fromJson: $e");
      debugPrint("Stack: $stack");
      rethrow;
    }
  }
}

class MsgByUser {
  final String id;
  final String name;
  final String? email;
  final String? photo;

  MsgByUser({
    required this.id,
    required this.name,
    this.email,
    this.photo,
  });

  factory MsgByUser.fromJson(Map<String, dynamic> json) {
    try {
      debugPrint("🔍 Parsing MsgByUser");
      debugPrint("JSON: $json");

      String userId = '';
      if (json['id'] != null) {
        debugPrint("Found 'id': ${json['id']} (${json['id'].runtimeType})");
        userId = json['id'].toString();
      } else if (json['_id'] != null) {
        debugPrint("Found '_id': ${json['_id']} (${json['_id'].runtimeType})");
        userId = json['_id'].toString();
      }

      final name = json['name']?.toString() ?? 'Unknown User';
      final email = json['email']?.toString();
      final photo = json['photo']?.toString();

      debugPrint("✅ MsgByUser parsed - id: $userId, name: $name");

      return MsgByUser(
        id: userId,
        name: name,
        email: email,
        photo: photo,
      );
    } catch (e, stack) {
      debugPrint("❌ Error in MsgByUser.fromJson: $e");
      debugPrint("Stack: $stack");
      rethrow;
    }
  }
}
