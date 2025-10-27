class FollowedListResponse {
  final bool success;
  final String message;
  final FollowedListData data;

  FollowedListResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory FollowedListResponse.fromJson(Map<String, dynamic> json) {
    return FollowedListResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: FollowedListData.fromJson(json['data']),
    );
  }
}

class FollowedListData {
  final Meta meta;
  final List<FollowItem> allMyFollowupList;

  FollowedListData({
    required this.meta,
    required this.allMyFollowupList,
  });

  factory FollowedListData.fromJson(Map<String, dynamic> json) {
    return FollowedListData(
      meta: Meta.fromJson(json['meta']),
      allMyFollowupList: (json['all_my_followupList'] as List)
          .map((e) => FollowItem.fromJson(e))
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
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 0,
      total: json['total'] ?? 0,
      totalPage: json['totalPage'] ?? 0,
    );
  }
}

class FollowItem {
  final String id;
  final String userId; // actual follower user id
  final FollowedUser followup;
  final bool isFollowUp;
  final String createdAt;

  FollowItem({
    required this.id,
    required this.userId,
    required this.followup,
    required this.isFollowUp,
    required this.createdAt,
  });

  factory FollowItem.fromJson(Map<String, dynamic> json) {
    return FollowItem(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      followup: FollowedUser.fromJson(json['followupId']),
      isFollowUp: json['isFollowUp'] ?? false,
      createdAt: json['createdAt'] ?? '',
    );
  }
}

class FollowedUser {
  final String id;
  final String name;
  final String photo;

  FollowedUser({
    required this.id,
    required this.name,
    required this.photo,
  });

  factory FollowedUser.fromJson(Map<String, dynamic> json) {
    return FollowedUser(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      photo: json['photo'] ?? '',
    );
  }
}
