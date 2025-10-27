class NotificationResponse {
  bool success;
  String message;
  NotificationData data;

  NotificationResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: NotificationData.fromJson(json['data'] ?? {}),
    );
  }
}

class NotificationData {
  Meta meta;
  List<DriverNotification> driverNotification;

  NotificationData({
    required this.meta,
    required this.driverNotification,
  });

  factory NotificationData.fromJson(Map<String, dynamic> json) {
    return NotificationData(
      meta: Meta.fromJson(json['meta'] ?? {}),
      driverNotification: (json['driverNotification'] as List<dynamic>? ?? [])
          .map((e) => DriverNotification.fromJson(e))
          .toList(),
    );
  }
}

class Meta {
  int page;
  int limit;
  int total;
  int totalPage;

  Meta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPage,
  });

  factory Meta.fromJson(Map<String, dynamic> json) {
    return Meta(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPage: json['totalPage'] ?? 1,
    );
  }
}

class DriverNotification {
  String id;
  String title;
  String content;
  String createdAt;
  UserInfo user;

  DriverNotification({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.user,
  });

  factory DriverNotification.fromJson(Map<String, dynamic> json) {
    return DriverNotification(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      createdAt: json['createdAt'] ?? '',
      user: UserInfo.fromJson(json['userId'] ?? {}),
    );
  }
}

class UserInfo {
  String id;
  String photo;

  UserInfo({
    required this.id,
    required this.photo,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id'] ?? '',
      photo: json['photo'] ?? '',
    );
  }
}
