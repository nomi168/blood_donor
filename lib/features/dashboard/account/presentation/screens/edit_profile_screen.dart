import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/account/presentation/controllers/edit_profile_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatelessWidget {
  final UserModel model;
  const EditProfileScreen({super.key, required this.model});

  Future<void> _choosePhoto(
      BuildContext context, EditProfileController controller) async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Change your photo', style: AppText.title),
              const SizedBox(height: 12),
              MenuRow(
                  icon: Icons.photo_camera_outlined,
                  title: 'Take a photo',
                  onTap: () => Navigator.pop(sheet, ImageSource.camera)),
              MenuRow(
                  icon: Icons.photo_library_outlined,
                  title: 'Choose from gallery',
                  onTap: () => Navigator.pop(sheet, ImageSource.gallery)),
            ],
          ),
        ),
      ),
    );
    if (source != null) controller.getImage(source);
  }

  Future<void> _save(EditProfileController controller) async {
    if (controller.fname.text.trim().isEmpty) {
      return AppSnack.info('Enter your first name.');
    }
    if (controller.lname.text.trim().isEmpty) {
      return AppSnack.info('Enter your last name.');
    }
    if (controller.location.text.trim().isEmpty) {
      return AppSnack.info('Enter your address.');
    }
    if (controller.selectedBloodGroup.trim().isEmpty) {
      return AppSnack.info('Choose your blood group.');
    }
    final UserModel? result = await controller.updateProfile({
      'firstname': controller.fname.text.trim(),
      'lastname': controller.lname.text.trim(),
      'location': controller.location.text.trim(),
      'bloodgroup': controller.selectedBloodGroup,
      'image': controller.image == null || controller.image!.path.isEmpty
          ? model.image
          : controller.image!.path,
    });
    if (result == null) return;
    UserController.to.userModel = result;
    UserController.to.update();
    AppSnack.success('Your profile has been updated.');
    Get.offAll(() => Dashboard());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar('Edit profile'),
      body: SafeArea(
        child: GetBuilder<EditProfileController>(
          init: EditProfileController(payload: model),
          builder: (controller) => Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Center(
                    child: Pressable(
                      semanticLabel: 'Change your photo',
                      onTap: () => _choosePhoto(context, controller),
                      child: Stack(clipBehavior: Clip.none, children: [
                        DropAvatar(
                            url: model.image,
                            image: controller.image == null
                                ? null
                                : FileImage(controller.image!),
                            name: '${model.firstname} ${model.lastname}',
                            size: 124),
                        const Positioned(
                          right: -6,
                          bottom: -2,
                          child: DropIcon(Icons.photo_camera_outlined,
                              size: 42, filled: true),
                        ),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 30),
                  AppField(
                      label: 'First name',
                      icon: Icons.person_outline_rounded,
                      controller: controller.fname,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next),
                  const SizedBox(height: 18),
                  AppField(
                      label: 'Last name',
                      icon: Icons.person_outline_rounded,
                      controller: controller.lname,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next),
                  const SizedBox(height: 18),
                  AppField(
                      label: 'Address',
                      icon: Icons.location_on_outlined,
                      controller: controller.location,
                      helper: 'Include the city. It decides which requests you see.',
                      textCapitalization: TextCapitalization.words),
                  const SizedBox(height: 22),
                  Text('Blood group', style: AppText.label),
                  const SizedBox(height: 10),
                  BloodGroupPicker(
                    selected: controller.selectedBloodGroup,
                    onSelected: (group) {
                      controller.selectedBloodGroup = group;
                      controller.update();
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: AppButton('Save changes',
                  onPressed: () => _save(controller)),
            ),
          ]),
        ),
      ),
    );
  }
}
