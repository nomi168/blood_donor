import 'package:blood_donor/common/ui/feedback.dart';
import 'package:blood_donor/core/constants.dart';
import 'package:email_otp/email_otp.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class OtpController extends GetxController {
  final String userEmail;
  OtpController({required this.userEmail});
  TextEditingController email = TextEditingController();
  TextEditingController otp = TextEditingController();
  EmailOTP myauth = EmailOTP();
  bool _isClicked = false;
  bool _isClickedResend = false;

  bool get isClicked => _isClicked;
  bool get isClickedResend => _isClickedResend;
  @override
  void onInit() {
    email.text = userEmail;
    onLoadSend();
    super.onInit();
  }

  void sendOTP(bool value) {
    _isClicked = value;
    update();
  }

  void resendOTP(bool value) {
    _isClickedResend = value;
    update();
  }

  Future<void> onLoadSend() async {
    try {
      showLoader('sending otp...');
      sendOTP(true);
      EmailOTP.config(
          appEmail: "me@rohitchouhan.com",
          appName: "Email OTP",
          otpLength: 4,
          otpType: OTPType.numeric);
      if (await EmailOTP.sendOTP(email: email.text.trim()) == true) {
        AppSnack.success("OTP has been sent.");
      }
    } catch (e) {
      AppSnack.error("Oops, OTP send failed.");
    } finally {
      await EasyLoading.dismiss();
    }
  }
}
