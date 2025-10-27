import 'package:event_platform/view/components/custom_button/custom_button.dart';
import 'package:event_platform/view/components/custom_gradient/custom_gradient.dart';
import 'package:event_platform/view/components/custom_loader/custom_loader.dart';
import 'package:event_platform/view/screens/authentication_screen/controller/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/app_routes/app_routes.dart';
import '../../../../utils/app_colors/app_colors.dart';
import '../../../components/custom_from_card/custom_from_card.dart';
import '../../../components/custom_text/custom_text.dart';

class SignUpScreen extends StatelessWidget {
  SignUpScreen({super.key});
  final authController = Get.put(AuthController());
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return CustomGradient(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: 'createYourAccount'.tr,
                  fontSize: 20.w,
                  fontWeight: FontWeight.w600,
                  bottom: 40.h,
                ),
                Form(
                  key: formKey,
                  child: Obx(() {
                    return Column(
                      children: [
                        CustomFormCard(
                          title: 'name'.tr,
                          hintText: 'enterName'.tr,
                          maxLine: 1,
                          controller: authController.nameController.value,
                          validator: (value) =>
                          value == null || value.isEmpty
                              ? 'enterName'.tr
                              : null,
                        ),
                        CustomFormCard(
                          title: 'email'.tr,
                          hintText: 'exampleEmail'.tr,
                          maxLine: 1,
                          controller: authController.emailController.value,
                          validator: (value) =>
                          value == null || value.isEmpty
                              ? 'enterYourEmail'.tr
                              : null,
                        ),
                        CustomFormCard(
                          title: 'phoneNumber'.tr,
                          maxLine: 1,
                          hintText: "+62 654567890",
                          controller: authController.phoneNumberController.value,
                          validator: (value) =>
                          value == null || value.isEmpty
                              ? 'phoneNumber'.tr
                              : null,
                        ),
                        CustomFormCard(
                          readOnly: true,
                          onTap: () => authController.pickDate(context),
                          title: 'dateOfBirthday'.tr,
                          maxLine: 1,
                          hintText: 'selectDate'.tr,
                          suffixIcon: Icon(Icons.calendar_today,
                              color: AppColors.primary),
                          controller:
                          authController.dateOfBirthController.value,
                          validator: (value) =>
                          value == null || value.isEmpty
                              ? 'typeYourDate'.tr
                              : null,
                        ),
                        CustomFormCard(
                          title: 'password'.tr,
                          hintText: 'passwordHint'.tr,
                          isPassword: true,
                          maxLine: 1,
                          controller: authController.passwordController.value,
                          validator: (value) =>
                          value == null || value.isEmpty
                              ? 'enterYourPassword'.tr
                              : null,
                        ),
                        CustomFormCard(
                          title: 'confirmPassword'.tr,
                          hintText: 'passwordHint'.tr,
                          isPassword: true,
                          maxLine: 1,
                          controller:
                          authController.confirmPasswordController.value,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'confirmPassword'.tr;
                            } else if (value !=
                                authController.passwordController.value.text) {
                              return 'passwordNotMatch'.tr;
                            }
                            return null;
                          },
                        ),
                      ],
                    );
                  }),
                ),
                SizedBox(height: 30.h),
                Obx(() {
                  return authController.signUpLoading.value
                      ? CustomLoader()
                      : CustomButton(
                    onTap: () {
                      if (formKey.currentState!.validate()) {
                        authController.signUp();
                      }
                    },
                    title: 'signUp'.tr,
                  );
                }),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomText(
                      text: 'alreadyHaveAccount'.tr,
                      fontSize: 16.w,
                      fontWeight: FontWeight.w400,
                      color: AppColors.black_02,
                    ),
                    GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.loginScreen),
                      child: CustomText(
                        text: 'login'.tr,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
