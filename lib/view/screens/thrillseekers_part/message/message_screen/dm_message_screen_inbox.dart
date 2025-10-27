import 'package:event_platform/view/components/custom_gradient/custom_gradient.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import '../../../../../helper/time_converter/time_converter.dart';
import '../../../../../service/api_url.dart';
import '../../../../../utils/app_colors/app_colors.dart';
import '../../../../../utils/app_const/app_const.dart';
import '../../../../components/custom_loader/custom_loader.dart';
import '../../../../components/custom_netwrok_image/custom_network_image.dart';
import '../../../../components/custom_text/custom_text.dart';
import '../../../../components/custom_text_field/custom_text_field.dart';
import '../controller/group_chat_controller.dart';

class DmMessageScreenInbox extends StatefulWidget {
  const DmMessageScreenInbox({super.key});

  @override
  State<DmMessageScreenInbox> createState() => _DmMessageScreenInboxState();
}

class _DmMessageScreenInboxState extends State<DmMessageScreenInbox> {
  final args = Get.arguments as List;
  late final String eventId = args[0];
  late final String groupPhoto = args[2];
  late final String groupName = args[1];

  final GroupChatController controller = Get.put(GroupChatController());
  final ScrollController _scrollController = ScrollController();
  double _previousScrollOffset = 0;
  int _previousMessageCount = 0;

  @override
  void initState() {
    super.initState();
    controller.getGroupChatList(eventId: eventId);
    // ✅ Pagination listener with position tracking
    _scrollController.addListener(() {
      if (_scrollController.position.pixels <= 100 &&
          !controller.isLoadingMore.value &&
          controller.hasMoreMessages.value) {
        // Save current position before loading
        _previousScrollOffset = _scrollController.offset;
        _previousMessageCount = controller.conversationList.length;

        controller.loadMoreMessages();
      }
    });

    // ✅ Restore scroll position after loading more
    ever(controller.conversationList, (_) {
      if (controller.isLoadingMore.value == false &&
          controller.conversationList.length > _previousMessageCount) {
        // New messages loaded, maintain scroll position
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            // Calculate new offset based on new items
            final newItemsCount = controller.conversationList.length - _previousMessageCount;
            final estimatedItemHeight = 80.0; // Adjust based on your message height
            final additionalHeight = newItemsCount * estimatedItemHeight;

            _scrollController.jumpTo(_previousScrollOffset + additionalHeight);
          }
        });
      } else if (_previousMessageCount == 0) {
        // First load or new message - scroll to bottom
        _scrollToBottom();
      }

      _previousMessageCount = controller.conversationList.length;
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() =>
        CustomGradient(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: _buildAppBar(),
            body: Stack(
              children: [
                Column(
                  children: [
                    Expanded(child: _buildMessageList()),
                    _buildMessageInput(),
                  ],
                ),
                ZegoUIKitPrebuiltCallMiniOverlayPage(
                    contextQuery: () => Get.context!),
              ],
            ),
          ),
        ));
  }

  //============================ APP BAR ============================
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 1,
      backgroundColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.black),
        onPressed: () => Get.back(),
      ),
      title: Row(
        children: [
          CustomNetworkImage(
            imageUrl: '${ApiUrl.baseUrl}/$groupPhoto',
            height: 40.h,
            width: 40.w,
            boxShape: BoxShape.circle,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: groupName,
                  fontSize: 14.w,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const CustomText(
                  text: 'Active now',
                  fontSize: 10,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //============================ MESSAGE LIST ============================
  Widget _buildMessageList() {
    return controller.isLoadingGroupChat.value
        ? const Center(
      child: CustomLoader(),
    )
        : Obx(() {
      if (controller.conversationList.isEmpty) {
        return const Center(
          child: Text('No messages yet\nStart the conversation!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.refreshMessages,
        child: ListView.builder(
          controller: _scrollController,
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
          itemCount: controller.conversationList.length +
              (controller.isLoadingMore.value ? 1 : 0),
          itemBuilder: (context, index) {
            // ✅ Show loading at top when loading more
            if (index == 0 && controller.isLoadingMore.value) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CustomLoader(),
                ),
              );
            }

            // ✅ Adjust index if loading indicator is shown
            final messageIndex = controller.isLoadingMore.value ? index - 1 : index;
            final message = controller.conversationList[messageIndex];
            final isMe = message.msgByUserId.id == controller.currentUserId;

            return CustomInboxMessage(
              key: ValueKey(message.id),
              isMe: isMe,
              message: message.text,
              type: message.imageUrl.isNotEmpty ? 'image' : 'text',
              img: '${ApiUrl.baseUrl}/${message.msgByUserId.photo}',
              messageTime: DateConverter.formatTimeAgo(
                  message.createdAt.toString()),
              imageUrls: message.imageUrl,
              isSeen: message.seen,
            );
          },
        ),
      );
    });
  }


  //============================ MESSAGE INPUT ============================
  Widget _buildMessageInput() {
    return Padding(
      padding: EdgeInsets.only(
          bottom: 30.h, left: 10.w, right: 15.w, top: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (controller.selectedImages.isNotEmpty)
            SizedBox(
              height: 100.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: controller.selectedImages.length,
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            controller.selectedImages[index],
                            height: 100.h,
                            width: 100.w,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () {
                            controller.selectedImages.removeAt(index);
                            controller.update();
                          },
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary,
                            ),
                            child:
                            Icon(Icons.close, color: Colors.white, size: 20.w),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.attach_file, color: AppColors.black),
                onPressed: () async {
                  await controller.pickImagesFromGallery();
                  controller.update();
                },
              ),
              Expanded(
                child: CustomTextField(
                  inputTextStyle: const TextStyle(color: AppColors.black),
                  cursorColor: AppColors.white,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.send, color: AppColors.primary),
                    onPressed: () {
                      if (controller.messageController2.value.text.isNotEmpty &&
                          controller.selectedImages.isEmpty) {
                        controller.sendMessage();
                      } else if (controller.selectedImages.isNotEmpty) {
                        controller.uploadFileAndSendMessage(eventId: eventId);
                      }
                    },
                  ),
                  textEditingController: controller.messageController2.value,
                  hintText: 'Type a message',
                  hintStyle: const TextStyle(color: AppColors.black),
                  fieldBorderColor: AppColors.primary.withOpacity(.3),
                  fillColor: AppColors.white,

                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

}

//============================ MESSAGE BUBBLE ============================
class CustomInboxMessage extends StatelessWidget {
  final bool isMe;
  final String message;
  final String? messageTime;
  final String type;
  final List<String>? imageUrls;
  final String? img;
  final bool isSeen;

  const CustomInboxMessage({
    super.key,
    required this.isMe,
    required this.message,
    this.messageTime,
    required this.type,
    this.imageUrls,
    this.img,
    this.isSeen = false,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Row(
          mainAxisAlignment:
          isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe) _buildAvatar(),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: isMe
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  _buildMessageContent(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return CircleAvatar(
      radius: 17,
      backgroundColor: Colors.transparent,
      child: CustomNetworkImage(
        boxShape: BoxShape.circle,
        imageUrl: img ?? AppConstants.profileImage,
        height: 40,
        width: 40,
      ),
    );
  }

  // ✅ UNIFIED MESSAGE CONTENT (Text + Images)
  Widget _buildMessageContent(BuildContext context) {
    final hasImages = imageUrls != null && imageUrls!.isNotEmpty;
    final hasText = message.isNotEmpty;

    return Container(
      constraints:
      BoxConstraints(maxWidth: MediaQuery
          .of(context)
          .size
          .width * 0.75),
      decoration: BoxDecoration(
        color: isMe ? Colors.white : Colors.amber.shade50,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(12),
          topRight: const Radius.circular(12),
          bottomLeft: isMe ? const Radius.circular(12) : Radius.zero,
          bottomRight: isMe ? Radius.zero : const Radius.circular(12),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ IMAGES
          if (hasImages) _buildImagesSection(),

          // ✅ TEXT
          if (hasText)
            Padding(
              padding: EdgeInsets.only(
                left: 12,
                right: 12,
                top: hasImages ? 8 : 12,
                bottom: 8,
              ),
              child: Text(
                message,
                style: const TextStyle(fontSize: 15, color: Colors.black87),
              ),
            ),

          // ✅ TIME & SEEN STATUS
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 12, bottom: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  messageTime ?? '',
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    isSeen ? Icons.done_all : Icons.done,
                    size: 16,
                    color: isSeen ? Colors.blue : Colors.grey,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ BUILD IMAGES SECTION
  Widget _buildImagesSection() {
    if (imageUrls == null || imageUrls!.isEmpty) {
      return const SizedBox.shrink();
    }

    // Single image
    if (imageUrls!.length == 1) {
      return Padding(
        padding: const EdgeInsets.all(4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CustomNetworkImage(
            imageUrl: '${ApiUrl.baseUrl}/${imageUrls!.first}',
            height: 200,
            width: 200,
          ),
        ),
      );
    }

    // Multiple images
    return Container(
      padding: const EdgeInsets.all(4),
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: imageUrls!.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(right: 4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CustomNetworkImage(
                imageUrl: '${ApiUrl.baseUrl}/${imageUrls![index]}',
                height: 200,
                width: 200,
              ),
            ),
          );
        },
      ),
    );
  }
}