
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../host_part/home/controller/home_controller.dart';

class NotificationScreen extends StatelessWidget {
  final HomeController controller = Get.find<HomeController>();
   NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchNotifications();
    });
    return NotificationScreen();
  }
}
