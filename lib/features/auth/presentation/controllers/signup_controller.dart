import 'dart:io';

import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/constants.dart';
import 'package:blood_donor/core/utils/api_response.dart';
import 'package:blood_donor/core/utils/console_logs.dart';
import 'package:blood_donor/features/auth/domain/auth_repository.dart';
import 'package:blood_donor/features/auth/presentation/screens/animate_camera_screen.dart';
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

  static const int _maxFileSize = 1024 * 1024;

  Future<void> getImage(ImageSource source) async {
    try {
      final String? picked = source == ImageSource.camera
          ? (await Get.to(() => const FaceScanCamera()) as File?)?.path
          : (await ImagePicker().pickImage(source: source))?.path;
      if (picked != null) await _usePhoto(File(picked));
    } catch (e) {
      logError('Photo failed: $e');
      AppSnack.error('This photo could not be used. Please try another one.');
    }
  }

  Future<void> _usePhoto(File photo) async {
    if (await photo.length() > _maxFileSize) {
      final File? smaller = await _compressImage(photo);
      if (smaller == null) {
        return AppSnack.error(
            'This photo is too large. Please choose a smaller one.');
      }
      photo = smaller;
    }
    if (!await hasFace(photo)) {
      return AppSnack.error('Please use a photo that clearly shows your face.');
    }
    image = photo;
    update();
  }

  /// Lowers the quality step by step. Null when the photo stays over 1 MB.
  Future<File?> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    for (final int quality in const [80, 60, 40, 20]) {
      // A new name each time, or the old photo would stay in the image cache.
      final String target = path.join(dir.absolute.path,
          'profile_${DateTime.now().microsecondsSinceEpoch}.jpg');
      final result = await FlutterImageCompress.compressAndGetFile(
          file.absolute.path, target,
          quality: quality);
      if (result != null && await result.length() <= _maxFileSize) {
        return File(result.path);
      }
    }
    return null;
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
                  onTap: () {
                    Navigator.pop(context);
                    getImage(ImageSource.camera);
                  }),
              MenuRow(
                  icon: Icons.photo_library_outlined,
                  title: 'Choose from gallery',
                  onTap: () {
                    Navigator.pop(context);
                    getImage(ImageSource.gallery);
                  }),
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

  /// True when no account uses [email] yet, null when it could not be
  /// checked (the reason has already been shown).
  Future<bool?> checkEmail(String email) async {
    try {
      showLoader('checking email');
      return await _authRepository.checkEmail(email);
    } catch (e) {
      Helper.handleError(e, "Error while checking email!");
      return null;
    } finally {
      await EasyLoading.dismiss();
    }
  }
}
