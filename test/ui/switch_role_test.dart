import 'package:blood_donor/features/auth/presentation/controllers/questions_controller.dart';
import 'package:blood_donor/features/dashboard/account/presentation/controllers/user_swticher_controller.dart';
import 'package:blood_donor/features/dashboard/account/presentation/screens/user_swticher.dart';
import 'package:blood_donor/features/dashboard/assistant/presentation/blood_bot_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fakes.dart';
import 'harness.dart';

// ignore_for_file: must_call_super

class _Switcher extends UserSwticherController {
  final List<String> switched = [];
  @override
  void onInit() {}
  @override
  Future<void> switchTo(String role) async => switched.add(role);
}

class _Questions extends QuestionsController {
  @override
  void onInit() {}
}

void main() {
  setUpAll(prepareApp);
  tearDown(Get.reset);

  /// Opens the page as a taker who was a donor before ([wasDonor]) or never.
  Future<_Switcher> open(WidgetTester t, String name, Size size,
      {bool wasDonor = false}) async {
    signIn('taker');
    final _Switcher controller = _Switcher()..checkExistDonor = wasDonor;
    Get.put<UserSwticherController>(controller);
    Get.put<QuestionsController>(_Questions());
    await showPage(t, name, const UserSwitcherScreen(), size: size,
        tearDownPage: false, then: () async {
      await t.ensureVisible(find.text('Donor'));
      await t.tap(find.text('Donor'));
    });
    return controller;
  }

  Future<void> tap(WidgetTester t, String label) async {
    await t.ensureVisible(find.text(label).last);
    await t.tap(find.text(label).last);
    await settle(t);
  }

  Future<void> answer(WidgetTester t, {int? yesAt}) async {
    for (int i = 0; i < 6; i++) {
      await tap(t, i == yesAt ? 'Yes' : 'No');
    }
    // Below the answers on small phones
    await t.scrollUntilVisible(
        find.text('I agree to the terms and conditions'), 120,
        scrollable: find.byType(Scrollable).last);
    await tap(t, 'I agree to the terms and conditions');
    await tap(t, 'Continue');
  }

  for (final (String suffix, Size size) in const [
    ('', Size(390, 844)),
    ('_small', Size(320, 600)),
  ]) {
    testWidgets('a healthy taker becomes a donor$suffix', (t) async {
      final _Switcher c = await open(t, 'switch_taker$suffix', size);
      await tap(t, 'Switch to donor');
      expect(c.switched, isEmpty);
      await answer(t);
      expect(c.switched, ['donor']);
      expect(t.takeException(), isNull);
    });

    testWidgets('unsafe answers keep the account a taker$suffix', (t) async {
      final _Switcher c = await open(t, 'switch_unsafe$suffix', size);
      await tap(t, 'Switch to donor');
      await answer(t, yesAt: 3); // HIV
      expect(find.text('You stay a taker'), findsOneWidget);
      await saveShot(t, 'switch_stay$suffix');
      await tap(t, 'Okay');
      expect(c.switched, isEmpty);
      expect(find.text('Give or receive?'), findsOneWidget);
    });
  }

  testWidgets('leaving the questions changes nothing', (t) async {
    final _Switcher c = await open(t, 'switch_left', const Size(390, 844));
    await tap(t, 'Switch to donor');
    await t.tap(find.bySemanticsLabel('Back'));
    await settle(t);
    expect(c.switched, isEmpty);
  });

  testWidgets('somebody who was a donor switches right away', (t) async {
    final _Switcher c =
        await open(t, 'switch_back', const Size(390, 844), wasDonor: true);
    await tap(t, 'Switch to donor');
    expect(c.switched, ['donor']);
  });

  testWidgets('the assistant icon moves, and rests when asked to', (t) async {
    Widget icon({required bool still}) => MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: const Center(child: BloodBotIcon(size: 78)));
    await t.pumpWidget(icon(still: false));
    await t.pump(const Duration(milliseconds: 50));
    expect(t.binding.hasScheduledFrame, isTrue);
    await t.pumpWidget(icon(still: true));
    await t.pump();
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}
