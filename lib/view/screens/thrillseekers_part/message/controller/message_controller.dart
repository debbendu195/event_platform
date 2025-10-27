import 'dart:convert';
import 'dart:io';
import 'package:event_platform/view/screens/thrillseekers_part/profile/controller/dm_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../service/api_check.dart';
import '../../../../../service/api_client.dart';
import '../../../../../service/api_url.dart';
import '../message_screen/model/OneToOneConversationResponse.dart';
import '../message_screen/model/groupChatModel.dart';

final dmProfileController = Get.find<DmProfileController>();
enum Status { loading, completed, error }

class MessageController extends GetxController {
  @override
  void onInit() async {
    super.onInit();
    final prefs = await SharedPreferences.getInstance();
    currentUserId = prefs.getString('userId') ?? '';
    getOneToOneConversationList();
  }

  //==================================================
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
    Future<void> uploadFile({required String eventId}) async {
      if (selectedImages.isEmpty) return;

      List<MultipartBody> fileList = [];
      for (var file in selectedImages) {
        fileList.add(MultipartBody('images', file));
      }

      try {
        var response = await ApiClient.postMultipartData(
          ApiUrl.uploadFile,
          {},
          multipartBody: fileList,
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          final data = response.body['data'] as List<dynamic>;
          imageUrls.value = data.whereType<String>().toList();
          debugPrint("Uploaded file URLs: $imageUrls");
          selectedImages.clear();
        } else {
          ApiChecker.checkApi(response);
        }
      } catch (e) {
        debugPrint("Error uploading files: $e");
      }
      refresh();
    }

    //======================= OneToOneConversation List(Message screen)===========================
  Rx<Status> status = Status.loading.obs;
  RxBool isLoading = false.obs;
  RxBool isMoreLoading = false.obs;
  RxList<Conversation> oneToOneConversation = <Conversation>[].obs;

  late String currentUserId;

  int currentPage = 1;
  int totalPages = 1;
  bool hasNextPage = true;

  /// 🧠 Fetch conversations (supports pagination)
  Future<void> getOneToOneConversationList({bool isRefresh = false}) async {
    if (isLoading.value || isMoreLoading.value) return;

    if (isRefresh) {
      currentPage = 1;
      oneToOneConversation.clear();
      hasNextPage = true;
    }

    if (!hasNextPage) return;

    if (currentPage == 1) {
      isLoading.value = true;
    } else {
      isMoreLoading.value = true;
    }

    try {
      final response = await ApiClient.getData(ApiUrl.singleMessageList(page: currentPage),);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> jsonBody = response.body is String
            ? jsonDecode(response.body)
            : response.body;

        final model = OneToOneConversationResponse.fromJson(jsonBody);

        if (model.data.allConversations.isNotEmpty) {
          oneToOneConversation.addAll(model.data.allConversations);
          currentPage++;

          // If API includes pagination info:
          totalPages = model.data.meta.totalPage;
          hasNextPage = currentPage <= totalPages;
        } else {
          hasNextPage = false;
        }

        status.value = Status.completed;
      } else {
        status.value = Status.error;
        Get.snackbar("Error", "Failed to load conversations");
      }
    } catch (e, stack) {
      debugPrint("Error fetching 1-to-1 conversations: $e");
      debugPrint(stack.toString());
      status.value = Status.error;
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;
    }
  }
}

