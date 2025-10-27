
import 'package:event_platform/utils/app_strings/app_strings.dart';
import 'package:event_platform/view/components/custom_gradient/custom_gradient.dart';
import 'package:event_platform/view/components/custom_loader/custom_loader.dart';
import 'package:event_platform/view/screens/host_part/home/controller/home_controller.dart';
import 'package:event_platform/view/screens/host_part/home/notification_screen/widget/custom_notifi_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../../service/api_url.dart';
import '../../../../components/custom_royel_appbar/custom_royel_appbar.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final ScrollController _scrollController = ScrollController();
  final HomeController controller = Get.find<HomeController>();

  @override
  void initState() {
    super.initState();
    controller.fetchNotifications(isRefresh: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      controller.fetchNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomGradient(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomRoyelAppbar(leftIcon: true, titleName: AppStrings.notification),

        body: Obx(() {
          if (controller.isNotificationLoading.value) {
            return const Center(child: CustomLoader());
          }

          if (controller.notificationList.isEmpty) {
            return const Center(child: Text("No notifications found.", style: TextStyle(color: Colors.white)));
          }


          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(top: 20),
                  itemCount: controller.notificationList.length,
                  itemBuilder: (context, index) {
                    final notification = controller.notificationList[index];


                    final dateTime = DateTime.tryParse(notification.createdAt) ?? DateTime.now();
                    final timeAgo = timeago.format(dateTime);

                    return NotificationCard(

                      title: notification.title,
                      subtitle: notification.content,
                      time: timeAgo,
                       img:'${ApiUrl.baseUrl}/${notification.user.photo}' ,
                    );
                  },
                ),
              ),
              if (controller.isMoreNotificationsLoading.value)
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Center(child:CustomLoader()),
                ),
            ],
          );
        }),
      ),
    );
  }
}

