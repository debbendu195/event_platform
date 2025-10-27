import 'package:event_platform/view/screens/thrillseekers_part/home_screen/view/dm_followers_screen/dm_followers_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../thrillseekers_part/home_screen/controller/home_controller/dm_home_controller.dart';

class HostFollowersScreen extends StatelessWidget {
  final DmHomeController dmHomeController = Get.put(DmHomeController());
   HostFollowersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DmFollowersScreen();
  }
}
