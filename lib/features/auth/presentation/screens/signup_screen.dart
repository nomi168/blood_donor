import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/core/validate_test_field.dart';
import 'package:blood_donor/features/auth/presentation/controllers/signup_controller.dart';
import 'package:blood_donor/features/auth/presentation/screens/login_screen.dart';
import 'package:blood_donor/features/auth/presentation/screens/questions_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  /// How much of the form is filled in, shown by the tube at the top.
  double _progress(SignupController c) {
    final List<bool> done = [
      c.image != null && c.image!.path.isNotEmpty,
      c.fname.text.trim().isNotEmpty,
      c.lname.text.trim().isNotEmpty,
      c.phonenumber.text.trim().isNotEmpty,
      c.email.text.trim().isNotEmpty,
      c.location.text.trim().isNotEmpty,
      c.selectedIndex1.isNotEmpty,
      c.selectedIndex.isNotEmpty,
      c.password.text.isNotEmpty,
    ];
    return done.where((item) => item).length / done.length;
  }

  Future<void> _submit(BuildContext context, SignupController c) async {
    final bool fieldsValid = c.formkey.currentState?.validate() ?? false;
    if (c.image == null || c.image!.path.isEmpty) {
      return AppSnack.error('Add a photo of yourself first.');
    }
    if (c.phonenumber.text.trim().isEmpty) {
      return AppSnack.error('Enter your phone number.');
    }
    if (c.selectedIndex1.isEmpty) {
      return AppSnack.error('Choose your blood group.');
    }
    if (c.selectedIndex.isEmpty) {
      return AppSnack.error('Choose your gender.');
    }
    if (!fieldsValid) {
      return AppSnack.error(
          'Some details need a correction. See the red notes.');
    }
    if (!c.hasNumber.hasMatch(c.password.text.trim()) ||
        !c.hasSpecialChar.hasMatch(c.password.text.trim())) {
      return AppSnack.error(
          'Your password needs at least one number and one special character.');
    }

    final bool? available = await c.checkEmail(c.email.text.trim());
    if (available == null) return;
    if (!available) {
      c.email.clear();
      return AppSnack.error(
          'This email already has an account. Log in or use another email.');
    }

    final Map<String, dynamic> payload = {
      'firstname': c.fname.text.trim(),
      'lastname': c.lname.text.trim(),
      'phonenumber':
          c.isPakistanNumber ? '0${c.phonenumber.text.trim()}' : c.phone,
      'email': c.email.text.trim(),
      'location': c.location.text.trim(),
      'bloodgroup': c.selectedIndex1,
      'gender': c.selectedIndex,
      'password': c.password.text.trim(),
      'image': c.image,
      'blood_count': 0,
      'created_at': Timestamp.fromDate(DateTime.now()),
    };
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuestionsScreen(payload: payload)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GetBuilder<SignupController>(
          init: SignupController(),
          builder: (controller) {
            void refresh([_]) => controller.update();
            return Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: _ProgressTube(level: _progress(controller)),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: Form(
                    key: controller.formkey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Reveal(child: _PhotoPicker(controller)),
                        const SizedBox(height: 30),
                        const SectionTitle('About you'),
                        const SizedBox(height: 14),
                        AppField(
                          controller: controller.fname,
                          label: 'First name',
                          icon: Icons.person_outline_rounded,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.givenName],
                          validator: validateFirstName,
                          onChanged: refresh,
                        ),
                        const SizedBox(height: 16),
                        AppField(
                          controller: controller.lname,
                          label: 'Last name',
                          icon: Icons.person_outline_rounded,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.familyName],
                          validator: validateLastName,
                          onChanged: refresh,
                        ),
                        const SizedBox(height: 16),
                        const Text('Gender', style: AppText.label),
                        const SizedBox(height: 7),
                        Row(children: [
                          for (final String gender in controller.nomi) ...[
                            if (gender != controller.nomi.first)
                              const SizedBox(width: 8),
                            Expanded(
                              child: ChoiceTile(
                                gender,
                                height: 52,
                                selected: controller.selectedIndex == gender,
                                onTap: () {
                                  controller.selectedIndex = gender;
                                  controller.update();
                                },
                              ),
                            ),
                          ],
                        ]),
                        const SizedBox(height: 32),
                        const SectionTitle('Your blood group'),
                        const SizedBox(height: 14),
                        BloodGroupPicker(
                          selected: controller.selectedIndex1,
                          onSelected: (group) {
                            controller.selectedIndex1 = group;
                            controller.update();
                          },
                        ),
                        const SizedBox(height: 32),
                        const SectionTitle('How to reach you'),
                        const SizedBox(height: 14),
                        const Text('Phone number', style: AppText.label),
                        const SizedBox(height: 7),
                        IntlPhoneField(
                          controller: controller.phonenumber,
                          initialCountryCode: 'PK',
                          keyboardType: TextInputType.phone,
                          style: AppText.body
                              .copyWith(fontWeight: FontWeight.w500),
                          dropdownTextStyle: AppText.body
                              .copyWith(fontWeight: FontWeight.w500),
                          dropdownIcon: const Icon(
                              Icons.arrow_drop_down_rounded,
                              color: AppColors.inkSoft),
                          flagsButtonPadding: const EdgeInsets.only(left: 12),
                          decoration: appInputDecoration(hint: '300 1234567')
                              .copyWith(counterText: ''),
                          onChanged: (phone) {
                            controller.phone = phone.completeNumber;
                            controller.isPakistanNumber =
                                phone.countryISOCode == 'PK';
                            controller.update();
                          },
                        ),
                        const SizedBox(height: 16),
                        AppField(
                          controller: controller.email,
                          label: 'Email',
                          hint: 'name@email.com',
                          icon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          validator: validateEmail,
                          onChanged: refresh,
                        ),
                        const SizedBox(height: 16),
                        AppField(
                          controller: controller.location,
                          label: 'Address',
                          hint: 'House, street, area, city',
                          helper:
                              'Write the full address with the city name, so nearby patients can be found.',
                          icon: Icons.location_on_outlined,
                          textCapitalization: TextCapitalization.words,
                          validator: validateLocation,
                          onChanged: refresh,
                        ),
                        const SizedBox(height: 32),
                        const SectionTitle('Protect your account'),
                        const SizedBox(height: 14),
                        AppField(
                          controller: controller.password,
                          label: 'Password',
                          helper:
                              'At least 6 characters, with a number and one of @ ! , . # & % ^ *',
                          icon: Icons.lock_outline_rounded,
                          obscure: controller.obscureText,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          validator: validatePassword,
                          onChanged: refresh,
                          suffix: ObscureToggle(
                            obscured: controller.obscureText,
                            onTap: () {
                              controller.obscureText = !controller.obscureText;
                              controller.update();
                            },
                          ),
                        ),
                        const SizedBox(height: 30),
                        AppButton('Continue',
                            onPressed: () => _submit(context, controller)),
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const LoginScreen()),
                            ),
                            child: const Text('I already have an account'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

/// A sample tube lying on its side that fills as the form does.
class _ProgressTube extends StatelessWidget {
  final double level;
  const _ProgressTube({required this.level});

  @override
  Widget build(BuildContext context) {
    final int percent = (level * 100).round();
    return Row(children: [
      const Expanded(
          flex: 5, child: Text('Create account', style: AppText.title)),
      Expanded(
        flex: 4,
        child: Semantics(
          label: '$percent percent filled in',
          excludeSemantics: true,
          child: Container(
            height: 22,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.blushStrong,
              borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(3), right: Radius.circular(11)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(2), right: Radius.circular(8)),
              child: LayoutBuilder(
                builder: (_, box) => Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    width: box.maxWidth * level,
                    height: 16,
                    color: AppColors.red,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

class _PhotoPicker extends StatelessWidget {
  final SignupController controller;
  const _PhotoPicker(this.controller);

  @override
  Widget build(BuildContext context) {
    final bool hasPhoto = controller.image != null;
    return Pressable(
      semanticLabel: hasPhoto ? 'Change photo' : 'Add photo',
      onTap: () => controller.showPickerOptions(context),
      child: Row(children: [
        DropAvatar(
          name: '${controller.fname.text} ${controller.lname.text}',
          size: 96,
          ring: hasPhoto ? AppColors.red : AppColors.blushStrong,
          image: hasPhoto ? FileImage(controller.image!) : null,
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(hasPhoto ? 'Looking good' : 'Add your photo',
                  style: AppText.heading),
              const SizedBox(height: 3),
              const Text(
                  'A clear photo of your face helps people recognise you at the hospital.',
                  style: AppText.caption),
              const SizedBox(height: 10),
              StatusPill(hasPhoto ? 'Change photo' : 'Choose photo',
                  icon: Icons.photo_camera_outlined),
            ],
          ),
        ),
      ]),
    );
  }
}
