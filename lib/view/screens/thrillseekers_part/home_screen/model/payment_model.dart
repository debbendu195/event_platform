class StripeResponse {
  final bool success;
  final String message;
  final StripeData data;

  StripeResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory StripeResponse.fromJson(Map<String, dynamic> json) {
    return StripeResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? "",
      data: StripeData.fromJson(json['data'] ?? {}),
    );
  }
}

class StripeData {
  final OnboardingUrl onboardingUrl;

  StripeData({required this.onboardingUrl});

  factory StripeData.fromJson(Map<String, dynamic> json) {
    return StripeData(
      onboardingUrl: OnboardingUrl.fromJson(json['onboardingUrl'] ?? {}),
    );
  }
}

class OnboardingUrl {
  final String? url;
  final String? cardPayments;
  final String? transfers;

  OnboardingUrl({this.url, this.cardPayments, this.transfers});

  factory OnboardingUrl.fromJson(Map<String, dynamic> json) {
    return OnboardingUrl(
      url: json['onboardingUrl'],
      cardPayments: json['card_payments'],
      transfers: json['transfers'],
    );
  }
}



// class StripeResponse {
//   final bool success;
//   final String message;
//   final StripeData? data;
//
//   StripeResponse({
//     required this.success,
//     required this.message,
//     this.data,
//   });
//
//   factory StripeResponse.fromJson(Map<String, dynamic> json) {
//     return StripeResponse(
//       success: json['success'] ?? false,
//       message: json['message'] ?? '',
//       data: json['data'] != null ? StripeData.fromJson(json['data']) : null,
//     );
//   }
// }
//
// class StripeData {
//   final OnboardingUrl? onboardingUrl;
//
//   StripeData({this.onboardingUrl});
//
//   factory StripeData.fromJson(Map<String, dynamic> json) {
//     return StripeData(
//       onboardingUrl: json['onboardingUrl'] != null
//           ? OnboardingUrl.fromJson(json['onboardingUrl'])
//           : null,
//     );
//   }
// }
//
// class OnboardingUrl {
//   final String? onboardingUrl;
//
//   OnboardingUrl({this.onboardingUrl});
//
//   factory OnboardingUrl.fromJson(Map<String, dynamic> json) {
//     return OnboardingUrl(
//       onboardingUrl: json['onboardingUrl'],
//     );
//   }
// }
