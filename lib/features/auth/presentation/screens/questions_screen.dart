import 'package:blood_donor/common/ui/ui.dart';
import 'package:blood_donor/features/auth/presentation/controllers/questions_controller.dart';
import 'package:blood_donor/features/dashboard/home/presentation/screens/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

const List<(String, String)> _questions = [
  ('Do you have diabetes?', 'کیا آپ کو ذیابیطس ہے؟'),
  (
    'Have you ever had problems with your heart or lungs?',
    'کیا آپ کو کبھی دل یا پھیپھڑوں کے مسائل ہوئے ہیں؟'
  ),
  (
    'In the last 28 days have you had COVID-19?',
    'کیا آپ کو پچھلے 28 دنوں میں کوویڈ 19 ہوا ہے؟'
  ),
  (
    'Have you ever had a positive test for the HIV/AIDS virus?',
    'کیا آپ کا کبھی ایچ آئی وی/ایڈز وائرس کے لیے ٹیسٹ مثبت آیا ہے؟'
  ),
  ('Have you ever had cancer?', 'کیا آپ کو کبھی کینسر ہوا ہے؟'),
  (
    'In the last 3 months have you had a vaccination?',
    'کیا آپ نے پچھلے 3 ماہ میں کوئی ویکسین لگوائی ہے؟'
  ),
];

/// One health question at a time. Each answer fills one of the six drops, and
/// tapping a drop goes back to its question.
class QuestionsScreen extends StatefulWidget {
  final Map<String, dynamic> payload;

  /// Asked again before a taker becomes a donor. Nothing is created then: the
  /// page closes with true when it is safe to give blood, otherwise false.
  final bool isSwitching;
  const QuestionsScreen({super.key, required this.payload})
      : isSwitching = false;
  const QuestionsScreen.beforeSwitching({super.key})
      : payload = const {},
        isSwitching = true;

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen> {
  int _step = 0;

  List<String> _answers(QuestionsController c) =>
      [c.Q1, c.Q2, c.Q3, c.Q4, c.Q5, c.Q6];

  void _answer(QuestionsController c, String value) {
    switch (_step) {
      case 0:
        c.Q1 = value;
      case 1:
        c.Q2 = value;
      case 2:
        c.Q3 = value;
      case 3:
        c.Q4 = value;
      case 4:
        c.Q5 = value;
      case 5:
        c.Q6 = value;
    }
    c.update();
    setState(() {
      final int open = _answers(c).indexWhere((answer) => answer.isEmpty);
      _step = open == -1 ? _questions.length : open;
    });
  }

  Future<void> _submit(QuestionsController c) async {
    if (c.type != 'Yes') {
      return AppSnack.error('Accept the terms and conditions to continue.');
    }
    if (_answers(c).any((answer) => answer.isEmpty)) {
      return AppSnack.error('Answer every question first.');
    }
    final bool receiveOnly =
        c.Q1 == 'Yes' || c.Q2 == 'Yes' || c.Q4 == 'Yes' || c.Q5 == 'Yes';
    if (widget.isSwitching) return _finishSwitching(safe: !receiveOnly);
    if (!receiveOnly) return _createAccount(c, type: 'donor');

    final bool create = await confirmDialog(
      context,
      icon: Icons.favorite_border_rounded,
      title: 'You can receive blood, but not donate',
      message:
          'Your answers show that donating would not be safe. You can still create an account to request blood.',
      confirmLabel: 'Create account',
      cancelLabel: 'Check my answers',
    );
    if (create) await _createAccount(c, type: 'taker');
  }

  Future<void> _finishSwitching({required bool safe}) async {
    if (!safe) {
      final bool stay = await confirmDialog(
        context,
        icon: Icons.favorite_border_rounded,
        title: 'You stay a taker',
        message:
            'Your answers show that giving blood would not be safe for you or the patient. You can still request blood.',
        confirmLabel: 'Okay',
        cancelLabel: 'Check my answers',
      );
      if (!stay) return;
    }
    if (mounted) Navigator.pop(context, safe);
  }

  Future<void> _createAccount(QuestionsController c,
      {required String type}) async {
    c.payload
      ..assignAll(widget.payload)
      ..addAll({
        'deviceToken': c.token,
        'type': type,
        'status': false,
        'availabledonate': false,
      });
    final bool created = await c.addUser(c.payload);
    if (!created) return;

    Get.offAll(() => Dashboard());
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? id = prefs.getString('user_uid');
    if (id == null) return;
    c.usereligible(id, flag: type == 'donor');
    c.userAddLocation(
        id,
        '${widget.payload['firstname']} ${widget.payload['lastname']}',
        widget.payload['location']);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<QuestionsController>(
      init: QuestionsController(),
      builder: (controller) {
        final List<String> answers = _answers(controller);
        final bool review = _step >= _questions.length;
        return Scaffold(
          appBar: AppTopBar('Health check', actions: [
            LanguageToggle(
              isUrdu: controller.isUrdu,
              onTap: () {
                controller.isUrdu = !controller.isUrdu;
                controller.update();
              },
            ),
          ]),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(children: [
                _AnswerDrops(
                  answers: answers,
                  current: _step,
                  onTap: (index) => setState(() => _step = index),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 360),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                                begin: const Offset(.12, 0), end: Offset.zero)
                            .animate(animation),
                        child: child,
                      ),
                    ),
                    child: review
                        ? _Review(
                            key: const ValueKey('review'),
                            controller: controller,
                            answers: answers,
                            onEdit: (index) => setState(() => _step = index),
                          )
                        : _QuestionCard(
                            key: ValueKey(_step),
                            index: _step,
                            isUrdu: controller.isUrdu,
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                if (review)
                  AppButton(widget.isSwitching ? 'Continue' : 'Create account',
                      onPressed: () => _submit(controller))
                else
                  Row(children: [
                    for (final String value in const ['No', 'Yes']) ...[
                      if (value == 'Yes') const SizedBox(width: 12),
                      Expanded(
                        child: ChoiceTile(
                          controller.isUrdu
                              ? (value == 'Yes' ? 'ہاں' : 'نہیں')
                              : value,
                          height: 68,
                          textStyle: AppText.title,
                          selected: answers[_step] == value,
                          onTap: () => _answer(controller, value),
                        ),
                      ),
                    ],
                  ]),
              ]),
            ),
          ),
        );
      },
    );
  }
}

class _AnswerDrops extends StatelessWidget {
  final List<String> answers;
  final int current;
  final ValueChanged<int> onTap;
  const _AnswerDrops(
      {required this.answers, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < answers.length; i++)
          Pressable(
            semanticLabel: 'Question ${i + 1}',
            onTap: () => onTap(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              child: AnimatedScale(
                scale: i == current ? 1.22 : 1,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                child: ClipPath(
                  clipper: const BloodDropClipper(),
                  child: Container(
                    width: 26,
                    height: 34,
                    color: AppColors.blushStrong,
                    child: LiquidFill(
                        level: answers[i].isEmpty ? 0 : 1, amplitude: 2),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final int index;
  final bool isUrdu;
  const _QuestionCard({super.key, required this.index, required this.isUrdu});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration:
          BoxDecoration(color: AppColors.blush, borderRadius: dropRadius(36)),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Text(
            isUrdu ? _questions[index].$2 : _questions[index].$1,
            textAlign: TextAlign.center,
            textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
            style: AppText.display
                .copyWith(fontSize: 28, height: isUrdu ? 1.8 : 1.25),
          ),
        ),
      ),
    );
  }
}

class _Review extends StatelessWidget {
  final QuestionsController controller;
  final List<String> answers;
  final ValueChanged<int> onEdit;
  const _Review(
      {super.key,
      required this.controller,
      required this.answers,
      required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final bool isUrdu = controller.isUrdu;
    final bool accepted = controller.type == 'Yes';
    return ListView(children: [
      const Text('Check your answers', style: AppText.title),
      const SizedBox(height: 8),
      for (int i = 0; i < _questions.length; i++)
        InkWell(
          onTap: () => onEdit(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Expanded(
                child: Text(
                  isUrdu ? _questions[i].$2 : _questions[i].$1,
                  textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                  style: AppText.body,
                ),
              ),
              const SizedBox(width: 14),
              StatusPill(
                  isUrdu ? (answers[i] == 'Yes' ? 'ہاں' : 'نہیں') : answers[i],
                  filled: answers[i] == 'Yes'),
            ]),
          ),
        ),
      const SizedBox(height: 10),
      InkWell(
        borderRadius: dropRadius(18),
        onTap: () {
          controller.type = accepted ? '' : 'Yes';
          controller.terms = !accepted;
          controller.update();
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: AppColors.blush, borderRadius: dropRadius(18)),
          child: Row(children: [
            Icon(
                accepted
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: AppColors.red),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('I agree to the terms and conditions',
                  style: AppText.label),
            ),
          ]),
        ),
      ),
    ]);
  }
}
