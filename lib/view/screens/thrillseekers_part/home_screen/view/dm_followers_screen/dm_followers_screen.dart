import 'package:event_platform/view/components/custom_loader/custom_loader.dart';
import 'package:event_platform/view/components/custom_royel_appbar/custom_royel_appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../service/api_url.dart';
import '../../../../../../utils/app_colors/app_colors.dart';
import '../../../../../components/custom_gradient/custom_gradient.dart';
import '../../../../../components/custom_text/custom_text.dart';
import '../../../../../components/custom_text_field/custom_text_field.dart';
import '../../../favorite/widget/custom_invite_card/custom_invite_card.dart';
import '../../controller/home_controller/dm_home_controller.dart';

class DmFollowersScreen extends StatefulWidget {
  const DmFollowersScreen({super.key});

  @override
  State<DmFollowersScreen> createState() => _DmFollowersScreenState();
}

class _DmFollowersScreenState extends State<DmFollowersScreen> {
  final DmHomeController dmHomeController = Get.put(DmHomeController());
  final RxString searchText = ''.obs;


  @override
  void initState() {
    super.initState();
    dmHomeController.fetchFollowerList();
  }

  Widget optionItem(String text, String userId) {
    IconData iconData;
    if (text.toLowerCase().startsWith("block")) {
      iconData = Icons.block;
    } else if (text.toLowerCase().startsWith("unfollow")) {
      iconData = Icons.person_remove;
    } else if (text.toLowerCase().startsWith("follow")) {
      iconData = Icons.person_add;
    } else {
      iconData = Icons.help;
    }

    return InkWell(
      onTap: () {
        dmHomeController.toggleFollow(userId:userId);
        Get.back();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          children: [
            Icon(iconData, size: 16),
            SizedBox(width: 10.w),
            CustomText(text: text),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomGradient(
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const CustomRoyelAppbar(
            leftIcon: true,
            titleName: "Followers",
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 21, horizontal: 20),
              child: Column(
                children: [
                  CustomTextField(
                    fillColor: AppColors.white,
                    inputTextStyle: TextStyle(color: Colors.black),
                    fieldBorderRadius: 30,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 12.0),
                      child: Icon(
                        Icons.search,
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
                    hintText: "Search",
                    hintStyle: const TextStyle(color: AppColors.black_02),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Obx(() => CustomText(
                        text: "Followers (${dmHomeController.totalFollowers.value})",
                        fontSize: 16.w,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryLight,
                      )),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Obx(() {
                    if (dmHomeController.isFollowerListLoading.value) {
                      return const Center(child: CustomLoader());
                    }

                    if (dmHomeController.followerList.isEmpty) {
                      return const Center(child: Text("No followers found"));
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      itemCount: dmHomeController.followerList.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      separatorBuilder: (_, __) => const SizedBox(height: 18),
                      itemBuilder: (context, index) {
                        final follower = dmHomeController.followerList[index];
                        final user = follower.followup; // updated line

                        return CustomInviteCard(
                          title: user.name,
                          img: '${ApiUrl.baseUrl}/${user.photo}',
                          isChecked: false,
                          moreIcon: false,
                          checkedColor: AppColors.primary,
                          onChanged: (value) {},
                          onChangedFollowing: (value) {

                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                              ),
                              builder: (context) {
                                return SizedBox(
                                  height: MediaQuery.of(context).size.height * 0.11,
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: ListView(
                                            children: [
                                              optionItem("Unfollow ${user.name}",user.id),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
