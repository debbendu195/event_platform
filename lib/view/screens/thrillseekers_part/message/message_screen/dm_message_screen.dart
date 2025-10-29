import 'package:event_platform/view/components/custom_loader/custom_loader.dart';
import 'package:event_platform/view/components/custom_nav_bar/dm_navbar.dart';
import 'package:flutter/material.dart';
import 'package:event_platform/utils/app_colors/app_colors.dart';
import 'package:event_platform/utils/app_strings/app_strings.dart';
import 'package:event_platform/view/components/custom_gradient/custom_gradient.dart';
import 'package:event_platform/view/components/custom_royel_appbar/custom_royel_appbar.dart';
import 'package:event_platform/view/components/custom_text_field/custom_text_field.dart';
import 'package:get/get.dart';
import '../../../../../service/api_url.dart';
import '../controller/message_controller.dart';
import '../widgets/custom_message_list_card.dart';
import 'dm_message_screen_inbox.dart';

class DmMessageScreen extends StatelessWidget {
  DmMessageScreen({super.key});

  final MessageController controller = Get.put(MessageController());
  final TextEditingController searchController = TextEditingController();
  final RxString searchText = ''.obs;
  final ScrollController scrollController = ScrollController();

  void _setupPagination() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 100 &&
          !controller.isMoreLoading.value &&
          controller.hasNextPage) {
        controller.getOneToOneConversationList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Trigger pagination setup once (safe for stateless)
    if (!scrollController.hasListeners) {
      _setupPagination();
      controller.getOneToOneConversationList();
    }

    return CustomGradient(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomRoyelAppbar(leftIcon: false, titleName: "message".tr),

        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Search Field ---
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: CustomTextField(
                hintText: "search".tr,
                fillColor: Colors.transparent,
                hintStyle: TextStyle(color: AppColors.black_80),
                textEditingController: searchController,
                fieldBorderColor: const Color(0xff96C9B8),
                inputTextStyle: const TextStyle(color: Colors.black),
                onChanged: (value) => searchText.value = value.toLowerCase(),
              ),
            ),

            // --- Conversation List ---
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.oneToOneConversation.isEmpty) {
                  return const Center(child: CustomLoader());
                }

                final filteredConversations =
                controller.oneToOneConversation.where((conversation) {
                  final participant = conversation.participants.firstWhere(
                        (p) => p.id != controller.currentUserId,
                    orElse: () => conversation.participants.first,
                  );
                  return participant.name
                      .toLowerCase()
                      .contains(searchText.value);
                }).toList();

                if (filteredConversations.isEmpty) {
                  return const Center(child: Text("No conversations found"));
                }

                return ListView.separated(
                  controller: scrollController,
                  padding: EdgeInsets.zero,
                  itemCount: filteredConversations.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index < filteredConversations.length) {
                      final conversation = filteredConversations[index];
                      final participant = conversation.participants.firstWhere(
                            (p) => p.id != controller.currentUserId,
                        orElse: () => conversation.participants.first,
                      );

                      return GestureDetector(
                        onTap: () {
                          Get.to(
                                () => DmMessageScreenInbox(),
                            arguments: [
                              participant.id,
                              participant.name,
                              participant.photo
                            ],
                          );
                        },
                        child: CustomMessageList(
                          title: participant.name,
                          subtitle: conversation.lastMessage?.text,
                          time: formatMessageTime(conversation.updatedAt),
                          img: '${ApiUrl.baseUrl}/${participant.photo}',
                        ),
                      );
                    } else {
                      return Obx(() => controller.isMoreLoading.value
                          ? const Padding(padding: EdgeInsets.all(20.0),
                        child: Center(child: CustomLoader()),
                      )
                          : const SizedBox.shrink());
                    }
                  },
                );
              }),
            ),
          ],
        ),
        bottomNavigationBar: const DmNavBar(currentIndex: 2),
      ),
    );
  }
}

// --- Time formatting ---
String formatMessageTime(DateTime dateTime) {
  final now = DateTime.now();
  final difference = now.difference(dateTime);

  if (difference.inSeconds < 60) {
    return "Just now";
  } else if (difference.inMinutes < 60) {
    return "${difference.inMinutes} min ago";
  } else if (difference.inHours < 24 && dateTime.day == now.day) {
    return "${difference.inHours}h ago";
  } else if (difference.inDays == 1 ||
      (difference.inHours < 48 && dateTime.day != now.day)) {
    return "Yesterday";
  } else if (dateTime.year == now.year) {
    return "${dateTime.day} ${_monthShort(dateTime.month)}";
  } else {
    return "${dateTime.day} ${_monthShort(dateTime.month)}, ${dateTime.year}";
  }
}

String _monthShort(int month) {
  const months = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ];
  return months[month - 1];
}
