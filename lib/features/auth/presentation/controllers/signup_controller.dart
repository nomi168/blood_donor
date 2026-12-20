import 'dart:io';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/features/auth/domain/auth_repository.dart';
import 'package:blood_donor/features/auth/presentation/screens/animate_camera_screen.dart';
import 'package:blood_donor/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class SignupController extends GetxController {
  final AuthRepository _authRepository = AuthRepository();
  final GlobalKey<FormState> formkey = GlobalKey<FormState>();
  TextEditingController phonenumber = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController conpassword = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController location = TextEditingController();
  TextEditingController fname = TextEditingController();

  TextEditingController lname = TextEditingController();
  List<String> nomi = ['Male', 'Female'];
  String selectedIndex = '';
  List<String> nomi1 = ['A+', 'B+', 'O+', 'AB+', 'A-', 'B-', 'O-', 'AB-'];
  String selectedIndex1 = '';
  String phone = '';
  bool isPakistanNumber = true;
  bool obscureText = true;
  final hasNumber = RegExp(r'[0-9]');
  final hasSpecialChar = RegExp(r'[!@#\$&*~%^()_+\-=\[\]{};:\\|,.<>\/?]');

  File? image;

  Future<void> getImage(ImageSource source) async {
    final picker = ImagePicker();
    debugPrint("Hello $source");
    final pickedFile;
    if (ImageSource.camera == source) {
      pickedFile = await Get.to(() => const FaceScanCamera());
    } else {
      pickedFile = await picker.pickImage(source: source);
    }

    if (pickedFile != null) {
      final fileSize = await File(pickedFile.path).length();
      const maxFileSize = 1 * 1024 * 1024; // 1MB in bytes

      if (fileSize > maxFileSize) {
        final compressedFile = await _compressImage(File(pickedFile.path));
        final compressedFileSize = await compressedFile.length();

        if (compressedFileSize > maxFileSize) {
          _showFileSizeExceededMessage();
        } else {
          final faceDetected = await hasFace(compressedFile);

          if (faceDetected) {
            image = compressedFile;
            update();
          } else {
            AppSnack.error('Please use a photo that clearly shows your face.');
          }

          update();
        }
      } else {
        final faceDetected = await hasFace(File(pickedFile.path));

        if (faceDetected) {
          image = File(pickedFile.path);
          update();
        } else {
          AppSnack.error('Please use a photo that clearly shows your face.');
        }
        update();
      }
    } else {
      print('No image selected.');
    }
    Navigator.pop(navigatorKey.currentContext!);
  }

  Future<File> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath = path.join(dir.absolute.path, 'temp.jpg');

    var result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 80,
    );

    while ((await result!.length()) > 1 * 1024 * 1024) {
      result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 70, // Adjust quality parameter to further reduce file size
      );
    }
    // log(result.path);
    return File(result.path);
  }

  void _showFileSizeExceededMessage() {
    AppSnack.error('This photo is too large. Please choose a smaller one.');
  }

  Future<void> showPickerOptions(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add your photo', style: AppText.title),
              const SizedBox(height: 4),
              Text('Your face has to be clearly visible.',
                  style: AppText.body.copyWith(color: AppColors.inkSoft)),
              const SizedBox(height: 14),
              MenuRow(
                  icon: Icons.photo_camera_outlined,
                  title: 'Take a photo',
                  onTap: () => getImage(ImageSource.camera)),
              MenuRow(
                  icon: Icons.photo_library_outlined,
                  title: 'Choose from gallery',
                  onTap: () => getImage(ImageSource.gallery)),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> hasFace(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);

    final faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableContours: false,
        enableLandmarks: false,
        performanceMode: FaceDetectorMode.fast,
      ),
    );

    final faces = await faceDetector.processImage(inputImage);
    faceDetector.close();

    return faces.isNotEmpty; // ✅ true if face detected
  }

  Future<bool> checkEmail(String email) async {
    try {
      showLoader('checking email');
      return await _authRepository.checkEmail(email);
    } catch (e) {
      Helper.handleError(e, "Error while checking email!");
      return false;
    } finally {
      await EasyLoading.dismiss();
    }
  }
}
