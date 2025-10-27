import 'dart:convert';

ConvarsationModel convarsationModelFromJson(String str) =>
    ConvarsationModel.fromJson(json.decode(str));

String convarsationModelToJson(ConvarsationModel data) =>
    json.encode(data.toJson());

class ConvarsationModel {
  final String? id;
  final String? sender;
  final String? recipient;
  final String? content;
  final bool? isRead;
  final String? type;
  final List<String>? attachments;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;

  ConvarsationModel({
    this.id,
    this.sender,
    this.recipient,
    this.content,
    this.isRead,
    this.type,
    this.attachments,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  ConvarsationModel copyWith({
    String? id,
    String? sender,
    String? recipient,
    String? content,
    bool? isRead,
    String? type,
    List<String>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? v,
  }) =>
      ConvarsationModel(
        id: id ?? this.id,
        sender: sender ?? this.sender,
        recipient: recipient ?? this.recipient,
        content: content ?? this.content,
        isRead: isRead ?? this.isRead,
        type: type ?? this.type,
        attachments: attachments ?? this.attachments,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        v: v ?? this.v,
      );

  factory ConvarsationModel.fromJson(Map<String, dynamic> json) =>
      ConvarsationModel(
        id: json["_id"],
        sender: json["sender"],
        recipient: json["recipient"],
        content: json["content"],
        isRead: json["is_read"],
        type: json["type"],
        attachments: json["attachments"] != null
            ? List<String>.from(json["attachments"])
            : null,
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "sender": sender,
    "recipient": recipient,
    "content": content,
    "is_read": isRead,
    "type": type,
    "attachments": attachments,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "__v": v,
  };
}
