import 'package:event_platform/utils/app_const/app_const.dart';
import 'package:event_platform/view/components/custom_netwrok_image/custom_network_image.dart';
import 'package:event_platform/view/components/custom_royel_appbar/custom_royel_appbar.dart';
import 'package:event_platform/view/screens/host_part/social/social_screen/social_screen.dart';
import 'package:event_platform/view/screens/host_part/social/widgets/custom_post.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../core/app_routes/app_routes.dart';
import '../../../../../../utils/app_colors/app_colors.dart';
import '../../../../../service/api_url.dart';
import '../../../../components/custom_gradient/custom_gradient.dart';
import '../../../../components/custom_loader/custom_loader.dart';
import '../../../../components/custom_text/custom_text.dart';
import '../../../../components/custom_text_field/custom_text_field.dart';
import '../../../thrillseekers_part/home_screen/controller/home_controller/dm_home_controller.dart';
import '../../../thrillseekers_part/home_screen/widget/custom_live_details_post/custom_live_details_post.dart';
import '../../../thrillseekers_part/profile/controller/dm_profile_controller.dart';
import '../controller/social_controller.dart';
import '../widgets/comment_screen.dart';


class IndividualGroupDetails extends StatelessWidget {
  IndividualGroupDetails({super.key});
  final DmHomeController dmHomeController = Get.put(DmHomeController());
  final DmProfileController dmProfileController = Get.put(DmProfileController());
  final SocialController socialController = Get.put(SocialController());

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      dmHomeController.getLiveEventDetails();
      dmHomeController.getAllPosts();
      socialController.fetchInitialPost();
    });
    final groupId = Get.arguments;
    return CustomGradient(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomRoyelAppbar(leftIcon: true, titleName: 'groupDetails'.tr),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          child: Obx(() {
            if (dmHomeController.rxLiveEventRequestStatus.value == Status.loading) {
              return const Center(child: CustomLoader());
            }
            if (dmHomeController.rxLiveEventRequestStatus.value == Status.error) {
              return  Center(child: Text("Failed to load Events Details"));
            }
            if (dmHomeController.specificEvent.value ==  null) {
              return  Center(child: Text("No live events details found"));
            }
            final event = dmHomeController.specificEvent.value!;
            return Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Column(
                children: [
                  // Group Img
                  CustomNetworkImage(
                    imageUrl:'${ApiUrl.baseUrl}/${event.photo }',
                    height: 200.h,
                    width: MediaQuery.sizeOf(context).width,
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20)),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //before 1st divider
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            //Group Name
                            CustomText(
                              text: event.eventTitle??" ",
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              bottom: 4,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: 'publicGroup'.tr,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                                SizedBox(width:30,),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.groups, color: AppColors.black,),
                                    SizedBox(width: 5),
                                    CustomText(
                                      text: '${1} members'.tr,
                                      color: AppColors.black,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ],
                                ),

                              ],
                            ),
                            SizedBox(height:20,),
                            // joined+Invited+18+
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.greyLight,
                                    borderRadius: BorderRadius.circular(
                                      10,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.group),
                                      SizedBox(width: 5),
                                      CustomText(
                                        text: 'joined'.tr,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ],
                                  ),
                                ),
                                 SizedBox(width:30,),
                                GestureDetector(
                                  onTap: (){
                                    Get.toNamed(AppRoutes.invitedScreen);
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: AppColors.red,
                                      borderRadius: BorderRadius.circular(
                                        10,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.group_add,
                                          color: AppColors.white,
                                        ),
                                        SizedBox(width: 5),
                                        CustomText(
                                          text: 'invite'.tr,
                                          color: AppColors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 13),
                          ],
                        ),
                      ),
                      Divider(thickness: 1, color: AppColors.primary,),
                      // write something
                      Padding(
                        padding: const EdgeInsets.symmetric( horizontal: 10, vertical: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CustomNetworkImage(
                              imageUrl:dmProfileController.userProfileModel.value.photo != null?"${ApiUrl.baseUrl}/${dmProfileController.userProfileModel.value.photo}" : AppConstants.profileImage,
                              height: 50.h,
                              width: 50.w,
                              boxShape: BoxShape.circle,
                            ),
                            SizedBox( width: 5,),
                            Expanded(
                              child: CustomTextField(
                                onTap: () {
                                  Get.toNamed(AppRoutes.createPostLive,arguments: {"eventId": event.id});
                                },
                                hintText: 'writeSomething'.tr,
                                hintStyle: TextStyle( color: AppColors.black_80,),
                                fillColor: Colors.transparent,
                                fieldBorderColor: Colors.black,
                                readOnly: true,
                                fieldBorderRadius: 15,
                              ),
                            ),
                            SizedBox(width: 22),
                            InkWell(
                              onTap: () {
                                Get.toNamed(AppRoutes.createPostLive,arguments: {"eventId": event.id});
                              },
                              child: Icon(Icons.image),
                            ),
                          ],
                        ),
                      ),

                      Obx(() {
                        return ListView.builder(
                          itemCount: dmHomeController.posts.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final post = dmHomeController.posts[index];
                            final postId = post.id ?? '';

                            return CustomLiveDetailsPost(
                              name: post.userId?.name ?? "Unknown User",
                              profileImage: (post.userId?.photo != null && post.userId!.photo!.isNotEmpty)
                                  ? '${ApiUrl.baseUrl}/${post.userId!.photo}'
                                  : AppConstants.profileImage,
                              time: post.createdAt ?? DateTime.now(),
                              userName: dmHomeController.getUserName(post.userId?.name ?? ""),
                              postImage: (post.content != null && post.content!.isNotEmpty)
                                  ? '${ApiUrl.baseUrl}/${post.content}'
                                  : "",
                              caption: post.caption ?? '',
                              totalReacts: post.react ?? 0,
                              totalComments: post.comment ?? 0,
                              share: post.share,
                              isReacted: post.isReacted,
                              onLikePressed: () {
                                dmHomeController.toggleReact(post.id!);
                              },
                              onCommentPressed: () async {
                                final String postId = post.id!;
                                final String userId = post.userId?.id ?? "";
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  useSafeArea: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) {
                                    return Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20,),
                                      child: CommentScreen(userId: userId, postId: postId),
                                    );
                                  },
                                );
                              },
                              onProfileClicked: () {
                                Get.toNamed(
                                  AppRoutes.personProfileScreen,
                                  arguments: [
                                    post.userId?.id ?? "",
                                    post.userId?.photo,
                                    post.userId?.name,
                                  ],
                                );
                              },
                              onSharePressed: () async {
                                Get.dialog(
                                  const Center(child: CustomLoader()), barrierDismissible: false,);
                                final String caption = post.caption ??
                                    'Hay! Check this out!';
                                final String? mediaUrl = (post.content != null && post.content!.isNotEmpty)
                                    ? '${ApiUrl.baseUrl}/${post.content}'
                                    : null;

                                await shareEventPost(
                                  caption: caption,
                                  fileUrl: mediaUrl,
                                );

                                Get.back();
                              },
                              onFollowPressed: () {
                                dmHomeController.toggleFollow( userId:post.id!);
                              },
                              post: null,
                            );
                          },
                        );
                      }),



                    ],
                  ),
                ],
              ),
            );


          }),
        ),
      ),
    );
  }
}
