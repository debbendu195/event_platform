import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../helper/shared_prefe/shared_prefe.dart';
import '../../../../../service/api_check.dart';
import '../../../../../service/api_client.dart';
import '../../../../../service/api_url.dart';
import '../../../../../service/socket_service.dart';
import '../../../../../utils/app_const/app_const.dart';
import '../message_screen/model/groupChatModel.dart';

class GroupChatController extends GetxController {

  RxList<File> selectedImages = <File>[].obs;
  RxList<String> imageUrls = <String>[].obs;
  final ImagePicker _picker = ImagePicker();


  Future<void> pickImagesFromGallery() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      selectedImages.addAll(images.map((e) => File(e.path)));
      refresh();
    }
  }

  Future<void> pickImageFromCamera() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      selectedImages.add(File(image.path));
      refresh();
    }
  }

  //============================ UPLOAD FILE & SEND MESSAGE ============================
  Future<void> uploadFileAndSendMessage({required String eventId}) async {
    if (selectedImages.isEmpty) {
      debugPrint("⚠️ No images selected");
      return;
    }

    if (receiverId == null) {
      debugPrint("❌ No receiver ID");
      Get.snackbar("Error", "Cannot send message - no receiver found");
      return;
    }

    try {
      // Create multipart file list
      List<MultipartBody> fileList = [];
      for (var file in selectedImages) {
        fileList.add(MultipartBody('imageUrl', file));
      }

      // Get text message
      final text = messageController2.value.text.trim();

      // Prepare body data as Map<String, String>
      Map<String, String> body = {
        'receiverId': receiverId!,
        'eventId': eventId,
      };

      // Add text if exists
      if (text.isNotEmpty) {
        body['text'] = text;
      }

      debugPrint("📤 Uploading ${selectedImages.length} images with message: $text");

      // Create optimistic message for UI
      final optimisticMsg = Message(
        id: 'tmp-${DateTime.now().millisecondsSinceEpoch}',
        text: text,
        imageUrl: selectedImages.map((f) => f.path).toList(),
        audioUrl: '',
        seen: false,
        msgByUserId: MsgByUser(
          id: currentUserId,
          name: 'You',
          email: '',
          photo: null,
        ),
        conversationId: currentEventId,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add to UI immediately
      conversationList.add(optimisticMsg);
      _sortMessages();
      update();

      // Send via API
      var response = await ApiClient.postMultipartData(
        ApiUrl.uploadFile,
        body,
        multipartBody: fileList,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("✅ Message with images sent successfully");

        // Remove optimistic message
        conversationList.removeWhere((msg) => msg.id == optimisticMsg.id);

        // Parse response properly
        try {
          final responseData = response.body;
          debugPrint(" Response structure: $responseData");

          // Direct check - don't use subscript operators
          if (responseData != null) {
            final data = responseData['data'];

            if (data != null && data is Map<String, dynamic>) {
              debugPrint("New Message: $data");

              final newMsg = Message.fromJson(data);
              conversationList.add(newMsg);
              _sortMessages();
              update();

              debugPrint("Message successfully added to conversation list");
            }
          }
        } catch (parseError, parseStack) {
          debugPrint(" Parse error: $parseError");
          debugPrint("Stack: $parseStack");
        }

        // Clear inputs
        selectedImages.clear();
        imageUrls.clear();
        messageController2.value.clear();
        update();

      } else {
        debugPrint("❌ Failed to send: ${response.statusCode}");
        conversationList.removeWhere((msg) => msg.id == optimisticMsg.id);
        update();
        ApiChecker.checkApi(response);
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Error uploading files: $e");
      debugPrint("Stack trace: $stackTrace");

      conversationList.removeWhere((msg) => msg.id.startsWith('tmp-'));
      update();

      Get.snackbar(
        "Error",
        "Failed to send message",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }


  var isLoadingGroupChat = false.obs;
  var conversationList = <Message>[].obs;
  var groupChat = Rxn<EventWiseData>();

  late String currentUserId;
  late String currentEventId;
  String? receiverId;

  RxInt currentPage = 1.obs;
  RxBool hasMoreMessages = true.obs;
  RxBool isLoadingMore = false.obs;

  Rx<TextEditingController> messageController2 = TextEditingController().obs;

  @override
  void onInit() async {
    super.onInit();
    currentUserId = await SharePrefsHelper.getString(AppConstants.userId);
    debugPrint("🔹 Current user ID: $currentUserId");

    // Initialize socket ONCE
    if (!SocketApi.isConnected) {
      SocketApi.init(ApiUrl.socketUrl, currentUserId);
    }
    // Setup listeners AFTER socket init
    _listenToSocketEvents();
  }

  //============================ SOCKET LISTENERS ============================
  void _listenToSocketEvents() {
    // Remove old listeners to prevent duplicates
    SocketApi.off("new-message");
    SocketApi.off("messages-seen");
    SocketApi.off("conversation-created");

    // Listen for new messages
    SocketApi.on("new-message", (data) {
      debugPrint("✅ New Message: $data");
      try {
        final newMsg = Message.fromJson(data);

        // Remove optimistic temp message if this is our own message
        if (newMsg.msgByUserId.id == currentUserId) {
          conversationList.removeWhere((msg) =>
          msg.id.startsWith('tmp-') && msg.text == newMsg.text
          );
        }

        // Add new message if not already exists
        if (!conversationList.any((msg) => msg.id == newMsg.id)) {
          conversationList.add(newMsg);
          _sortMessages();
        }

        update();
      } catch (e) {
        debugPrint("⚠️ Error parsing message: $e");
      }
    });

    // Listen for seen status
    SocketApi.on("messages-seen", (data) {
      debugPrint("👁️ Messages Seen: $data");
      try {
        final ids = List<String>.from(data['messageIds'] ?? []);
        conversationList.value = conversationList.map((msg) {
          if (ids.contains(msg.id)) {
            return Message(
              id: msg.id,
              text: msg.text,
              imageUrl: msg.imageUrl,
              audioUrl: msg.audioUrl,
              seen: true, // Mark as seen
              msgByUserId: msg.msgByUserId,
              conversationId: msg.conversationId,
              createdAt: msg.createdAt,
              updatedAt: msg.updatedAt,
            );
          }
          return msg;
        }).toList();
        update();
      } catch (e) {
        debugPrint("⚠️ Seen event error: $e");
      }
    });

    SocketApi.on("conversation-created", (data) {
      debugPrint("🆕 Conversation Created: $data");
    });
  }

  //============================ API CALL ============================
  Future<void> getGroupChatList({required String eventId, bool loadMore = false}) async {
    if (loadMore) {
      if (isLoadingMore.value || !hasMoreMessages.value) return;
      isLoadingMore.value = true;
    } else {
      isLoadingGroupChat.value = true;
      currentPage.value = 1;
      hasMoreMessages.value = true;
      conversationList.clear();
    }

    currentEventId = eventId;

    try {
      final response = await ApiClient.getData(
          ApiUrl.getGroupChat(eventId: eventId, page: currentPage.value.toString())
      );

      if (response.statusCode == 200) {
        final jsonBody = response.body is String
            ? jsonDecode(response.body)
            : response.body;

        final model = EventWiseConversation.fromJson(jsonBody);

        if (loadMore) {
          conversationList.addAll(model.data.messages);
        } else {
          conversationList.value = model.data.messages;
          groupChat.value = model.data;
        }
        final meta = model.data.meta;
        hasMoreMessages.value = currentPage.value < meta.totalPage;

        if (model.data.messages.isNotEmpty) {
          currentPage.value++;
        }

        _sortMessages();

        if (!loadMore) {
          _resolveReceiverId();
        }

        debugPrint("✅ Loaded ${model.data.messages.length} messages (Total: ${conversationList.length})");
        debugPrint("📄 Page ${currentPage.value - 1}/${meta.totalPage} | Has more: ${hasMoreMessages.value}");

      } else {
        Get.snackbar("Error", "Failed to load chat");
      }
    } catch (e) {
      debugPrint("❌ Error fetching chat: $e");
    } finally {
      if (loadMore) {
        isLoadingMore.value = false;
      } else {
        isLoadingGroupChat.value = false;
      }
    }
  }

// ✅ Load more method for scroll listener
  void loadMoreMessages() {
    if (currentEventId != null) {
      getGroupChatList(eventId: currentEventId!, loadMore: true);
    }
  }

// ✅ Refresh method for pull-to-refresh
  Future<void> refreshMessages() async {
    if (currentEventId != null) {
      await getGroupChatList(eventId: currentEventId!, loadMore: false);
    }
  }

  //============================ RESOLVE RECEIVER ID ============================
  void _resolveReceiverId() {
    // Find first message from someone else
    final otherUserMsg = conversationList.firstWhereOrNull(
            (msg) => msg.msgByUserId.id != currentUserId
    );

    if (otherUserMsg != null) {
      receiverId = otherUserMsg.msgByUserId.id;
      debugPrint("✅ Receiver ID resolved: $receiverId");
    } else {
      debugPrint("⚠️ No receiver ID found - using host as fallback");
      // You can set host ID here as fallback if needed
    }
  }

  //============================ SORT MESSAGES ============================
  void _sortMessages() {
    conversationList.sort((a, b) =>
        a.createdAt.compareTo(b.createdAt)
    );
  }

  //============================ SEND MESSAGE ============================
  //============================ SEND TEXT MESSAGE ============================
  void sendMessage() {
    final text = messageController2.value.text.trim();

    // If has images, use upload function instead
    if (selectedImages.isNotEmpty) {
      uploadFileAndSendMessage(eventId: currentEventId);
      return;
    }

    if (text.isEmpty) {
      debugPrint("⚠️ Empty message");
      return;
    }

    if (receiverId == null) {
      debugPrint("❌ No receiver ID");
      Get.snackbar("Error", "Cannot send message - no receiver found");
      return;
    }

    // Create optimistic message
    final optimisticMsg = Message(
      id: 'tmp-${DateTime.now().millisecondsSinceEpoch}',
      text: text,
      imageUrl: [],
      audioUrl: '',
      seen: false,
      msgByUserId: MsgByUser(
        id: currentUserId,
        name: 'You',
        email: '',
        photo: null,
      ),
      conversationId: currentEventId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Add optimistic message to UI immediately
    conversationList.add(optimisticMsg);
    _sortMessages();
    update();

    // Emit via socket
    final body = {
      "text": text,
      "receiverId": receiverId,
      "eventId": currentEventId,
    };

    SocketApi.emit("send-message", body);
    messageController2.value.clear();

    debugPrint("📤 Text message sent: $text");
  }

  //============================ MARK SEEN ============================
  void markSeen(List<String> messageIds) {
    if (messageIds.isEmpty) return;
    SocketApi.emit("messages-seen", {"messageIds": messageIds});
  }

  @override
  void onClose() {
    SocketApi.off("new-message");
    SocketApi.off("messages-seen");
    SocketApi.off("conversation-created");
    super.onClose();
  }
}