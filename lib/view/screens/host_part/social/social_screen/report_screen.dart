import 'package:event_platform/view/components/custom_gradient/custom_gradient.dart';
import 'package:event_platform/view/components/custom_royel_appbar/custom_royel_appbar.dart';
import 'package:event_platform/view/components/custom_button/custom_button.dart';
import 'package:event_platform/view/screens/host_part/social/controller/social_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../components/custom_from_card/custom_from_card.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SocialController controller = Get.find<SocialController>();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final String reason = args['reason'] ?? '';
    final String postId = args['postId'] ?? '';

    // Other (Custom Reason) হলে editable
    final bool isCustomReason = reason == "Other (Custom Reason)";

    final TextEditingController reportController =
    TextEditingController(text: isCustomReason ? "" : reason);

    return CustomGradient(
      child: Scaffold(
        appBar: const CustomRoyelAppbar(
          leftIcon: true,
          titleName: 'Report Post',
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomFormCard(
                readOnly: !isCustomReason, // Only editable if Other reason
                title: isCustomReason
                    ? "Provide more details"
                    : "Selected Reason",
                hintText: isCustomReason
                    ? "Describe why you are reporting..."
                    : "",
                maxLine: 5,
                controller: reportController,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  title: "Submit",
                  onTap: () {
                    final String details = reportController.text.trim();

                    // যদি Other reason হয় কিন্তু ফাঁকা থাকে
                    if (isCustomReason && details.isEmpty) {
                      Get.snackbar(
                        "Required",
                        "Please provide details for your report.",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.orange,
                      );
                      return;
                    }

                    // Other reason হলে TextField থেকে নাও, অন্য reason হলে original reason
                    final String finalDetails =
                    isCustomReason ? details : reason;

                    debugPrint("----------- Reporting Post -----------");
                    debugPrint("Post ID: $postId");
                    debugPrint("Original Reason: $reason");
                    debugPrint("Details from TextField: $details");
                    debugPrint("------------------------------------");

                    controller.reportPost(
                      postId: postId,
                      reason: reason,
                      details: finalDetails,
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
        resizeToAvoidBottomInset: true,
      ),
    );
  }
}
