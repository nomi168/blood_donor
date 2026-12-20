import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/auth/presentation/controllers/user_controller.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/controllers/post_request_controller.dart';
import 'package:blood_donor/features/dashboard/post_blood/presentation/screens/map_request_screen.dart';
import 'package:blood_donor/features/dashboard/widgets/app_map.dart';
import 'package:blood_donor/features/dashboard/widgets/request_ticket.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A blood request in three short steps. One drop fills per step.
class PostRequestScreen extends StatefulWidget {
  final String? blood;

  /// Step to open on.
  final int step;
  const PostRequestScreen({super.key, this.blood, this.step = 0});

  @override
  State<PostRequestScreen> createState() => _PostRequestScreenState();
}

class _PostRequestScreenState extends State<PostRequestScreen> {
  late int _step = widget.step;

  static const List<String> _titles = [
    'What is needed?',
    'Where and when?',
    'Check and send'
  ];

  final ScrollController _scroll = ScrollController();

  void _goTo(int step) {
    setState(() => _step = step);
    _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// What still has to be filled in on this step, or null.
  String? _missing(PostRequestController form) {
    switch (_step) {
      case 0:
        if (form.blood.text.isEmpty) return 'Choose the blood group.';
        if (form.selectedBlood.isEmpty) return 'Choose what is needed.';
      case 1:
        if (form.hospital.text.trim().isEmpty) {
          return 'Enter the name of the hospital.';
        }
        if (form.location.text.trim().isEmpty) {
          return 'Enter the address of the hospital.';
        }
      case 2:
        if (form.selectedImage == null)
          return "Add a photo of the doctor's slip.";
        if (form.note.text.trim().isEmpty)
          return 'Write a short note for donors.';
        if (!form.isTerm) return 'Accept the terms and conditions to continue.';
    }
    return null;
  }

  Future<void> _next(PostRequestController form) async {
    final String? missing = _missing(form);
    if (missing != null) return AppSnack.info(missing);
    FocusScope.of(context).unfocus();
    if (_step < 2) return _goTo(_step + 1);

    final String time = form.selectedTime.format(context);
    await form.prepareDonors();
    if (!mounted) return;
    final UserModel user = UserController.to.userModel!;
    openPage(
      context,
      MapRequestScreen(
        userList: form.userList,
        userLocationList: form.filteredList,
        imageList: form.imageList,
        otherDonors: form.otherDonors,
        payload: {
          'taker_id': user.id,
          'email': user.email,
          'name': '${user.firstname} ${user.lastname}',
          'number': user.phonenumber,
          'image': user.image,
          'hospitalname': form.hospital.text.trim(),
          'blood_type': form.selectedBlood,
          'date': _date(form),
          'time': time,
          'location': form.location.text.trim(),
          'unit': '1',
          'note': form.note.text.trim(),
          'blood': form.blood.text.trim(),
          'situation': form.selectedValue,
          'blood_image': form.selectedImage!.path,
          'rating': '0.0',
          'emergency_help': form.isEmergencyHelp,
          'status': false,
        },
      ),
    );
  }

  String _date(PostRequestController form) =>
      form.selectedDate.toLocal().toString().split(' ')[0];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _goTo(_step - 1);
      },
      child: GetBuilder<PostRequestController>(
        init: PostRequestController(bloodgroup: widget.blood ?? ''),
        builder: (form) => Scaffold(
          appBar: const AppTopBar('Request blood'),
          body: SafeArea(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: _StepDrops(step: _step, count: _titles.length),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  child: Column(children: [
                    // Outside the steps, so the map stays while they change
                    _DonorsMap(form),
                    const SizedBox(height: 24),
                    AnimatedSwitcher(
                      layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            ...previous,
                            if (current != null) current
                          ]),
                      duration: const Duration(milliseconds: 320),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(
                                  begin: const Offset(.08, 0), end: Offset.zero)
                              .animate(animation),
                          child: child,
                        ),
                      ),
                      child: Column(
                        key: ValueKey(_step),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(_titles[_step],
                              style: AppText.display.copyWith(fontSize: 30)),
                          const SizedBox(height: 20),
                          ...switch (_step) {
                            0 => _bloodStep(form),
                            1 => _placeStep(form),
                            _ => _sendStep(form),
                          },
                        ],
                      ),
                    ),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: AppButton(_step < 2 ? 'Next' : 'Find donors',
                    onPressed: () => _next(form)),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  List<Widget> _bloodStep(PostRequestController form) => [
        BloodGroupPicker(
          selected: form.blood.text,
          onSelected: (group) {
            form.blood.text = group;
            form.update();
          },
        ),
        const SizedBox(height: 26),
        Text('Type', style: AppText.label),
        const SizedBox(height: 10),
        for (final String type in form.bloodType)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ChoiceTile(type,
                height: 54, selected: form.selectedBlood == type, onTap: () {
              form.selectedBlood = type;
              form.update();
            }),
          ),
        const SizedBox(height: 16),
        Text('How is the patient?', style: AppText.label),
        const SizedBox(height: 10),
        Row(children: [
          for (final (int index, String value) in form.patientCase.indexed) ...[
            if (index > 0) const SizedBox(width: 10),
            Expanded(
              child: ChoiceTile(value.capitalizeFirst!,
                  height: 54, selected: form.selectedValue == value, onTap: () {
                form.selectedValue = value;
                form.update();
              }),
            ),
          ],
        ]),
      ];

  List<Widget> _placeStep(PostRequestController form) => [
        AppField(
            label: 'Hospital',
            hint: 'Name of the hospital',
            icon: Icons.local_hospital_outlined,
            controller: form.hospital,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next),
        const SizedBox(height: 18),
        AppField(
          label: 'Address',
          hint: 'Street, area and city',
          helper: 'Include the city, so donors near it can be found.',
          icon: Icons.location_on_outlined,
          controller: form.location,
          suffix: form.isLoading
              ? const Padding(
                  padding: EdgeInsets.all(15),
                  child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.4)))
              : IconButton(
                  tooltip: 'Use my location',
                  onPressed: form.getCurrentAddress,
                  icon: const Icon(Icons.my_location_rounded,
                      color: AppColors.red)),
        ),
        const SizedBox(height: 26),
        Text('Needed by', style: AppText.label),
        const SizedBox(height: 10),
        _PickerTile(
            icon: Icons.calendar_today_outlined,
            label: 'Date',
            value: formatDay(_date(form)),
            onTap: () => form.selectDate(context)),
        const SizedBox(height: 10),
        _PickerTile(
            icon: Icons.schedule_rounded,
            label: 'Time',
            value: form.selectedTime.format(context),
            onTap: () => form.selectTime(context)),
      ];

  List<Widget> _sendStep(PostRequestController form) {
    final UserModel user = UserController.to.userModel!;
    return [
      Text('Donors will see this:', style: AppText.caption),
      const SizedBox(height: 10),
      RequestTicket(
        name: '${user.firstname} ${user.lastname}',
        image: user.image,
        caption: form.selectedBlood,
        group: form.blood.text,
        hospital: form.hospital.text,
        location: form.location.text,
        when: formatWhen(_date(form), form.selectedTime.format(context)),
        situation: form.selectedValue,
      ),
      const SizedBox(height: 26),
      Text("Doctor's slip", style: AppText.label),
      const SizedBox(height: 8),
      Pressable(
        semanticLabel: "Choose a photo of the doctor's slip",
        onTap: form.pickImage,
        child: Container(
          height: 150,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              color: AppColors.blush, borderRadius: dropRadius(22)),
          child: form.selectedImage != null
              ? Image.file(form.selectedImage!,
                  fit: BoxFit.cover, width: double.infinity)
              : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.add_a_photo_outlined,
                      color: AppColors.red, size: 30),
                  const SizedBox(height: 10),
                  Text('Add a photo',
                      style: AppText.label.copyWith(color: AppColors.red)),
                ]),
        ),
      ),
      const SizedBox(height: 20),
      AppField(
          label: 'Note for donors',
          hint: 'Ward, contact person, anything that helps',
          controller: form.note,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 3),
      const SizedBox(height: 18),
      CheckRow('Allow access to emergency help', value: form.isEmergencyHelp,
          onChanged: (value) {
        form.isEmergencyHelp = value;
        form.update();
      }),
      CheckRow('I agree to the terms and conditions', value: form.isTerm,
          onChanged: (value) {
        form.isTerm = value;
        form.update();
      }),
    ];
  }
}

/// Every donor with their blood group. The chosen group turns red.
class _DonorsMap extends StatelessWidget {
  final PostRequestController form;
  const _DonorsMap(this.form);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: (MediaQuery.sizeOf(context).height * .3).clamp(170, 260),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                color: AppColors.blush, borderRadius: dropRadius(26)),
            child: AppMap(
              isCard: true,
              hospital: form.hospitalPlace,
              area: form.area,
              donors: form.donorPlaces,
              radiusInKm: PostRequestController.radiusInKm.toDouble(),
              problem: form.mapProblem,
              onRetry: form.retryMap,
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.water_drop_rounded,
                color: AppColors.red, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(form.donorsInWords, style: AppText.label)),
          ]),
        ],
      );
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  const _PickerTile(
      {required this.icon,
      required this.label,
      required this.value,
      required this.onTap});

  @override
  Widget build(BuildContext context) => Pressable(
        semanticLabel: '$label, $value',
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
              color: AppColors.blush, borderRadius: dropRadius(18)),
          child: Row(children: [
            Icon(icon, color: AppColors.red, size: 20),
            const SizedBox(width: 14),
            Expanded(
                child: Text(label,
                    style: AppText.body.copyWith(color: AppColors.inkSoft))),
            Text(value, style: AppText.label.copyWith(fontSize: 16)),
          ]),
        ),
      );
}

/// Finished steps are full drops, the current one is half full.
class _StepDrops extends StatelessWidget {
  final int step;
  final int count;
  const _StepDrops({required this.step, required this.count});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step ${step + 1} of $count',
      child: Row(children: [
        for (int i = 0; i < count; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                    color: AppColors.blushStrong,
                    borderRadius: BorderRadius.circular(3)),
                alignment: Alignment.centerLeft,
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeInOutCubic,
                  widthFactor: step >= i ? 1 : 0,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: AppColors.red,
                        borderRadius: BorderRadius.circular(3)),
                  ),
                ),
              ),
            ),
          ClipPath(
            clipper: const BloodDropClipper(),
            child: SizedBox(
              width: 30,
              height: 38,
              child: ColoredBox(
                color: AppColors.blushStrong,
                child: LiquidFill(
                    amplitude: 2, level: i < step ? 1 : (i == step ? .5 : 0)),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}
