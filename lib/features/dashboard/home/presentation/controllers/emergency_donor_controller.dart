import 'package:blood_donor/common/ui/feedback.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyDonorController extends GetxController {
  bool isLanguage = false;
  Future<void> callEmergencyNumber() async {
    final Uri telLaunchUri = Uri(
      scheme: 'tel',
      path: '15',
    );
    if (await canLaunchUrl(telLaunchUri)) {
      await launchUrl(
        telLaunchUri,
        mode: LaunchMode.externalApplication,
      );
    } else {
      AppSnack.error('The phone app could not be opened. Dial 15 yourself.');
    }
  }
 
}
