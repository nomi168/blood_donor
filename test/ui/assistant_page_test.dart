import 'package:blood_donor/features/dashboard/assistant/domain/assistant.dart';
import 'package:blood_donor/features/dashboard/assistant/presentation/assistant_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import 'harness.dart';

class _Source implements AssistantSource {
  bool offline = false;
  @override
  Future<List<BotDonor>> readyDonors() async {
    if (offline) throw Exception('no internet');
    return const [
      BotDonor(name: 'Bilal', group: 'B+', city: 'Lahore', online: true),
      BotDonor(name: 'Ayesha', group: 'AB-', city: 'Rahim Yar Khan'),
      BotDonor(name: 'Abdurrehmanuddin', group: 'O-', online: true),
      BotDonor(name: '', group: 'B+', city: 'Karachi'),
    ];
  }

  @override
  Future<List<String>> openRequests() async => const [];
  @override
  Future<DateTime?> myLastDonation() async => null;
}

void main() {
  setUpAll(prepareApp);

  Future<void> send(WidgetTester tester, String question) async {
    await tester.enterText(find.byType(TextField), question);
    await tester.tap(find.bySemanticsLabel('Send question'));
    await settle(tester);
  }

  for (final (String name, Size size) in const [
    ('', Size(390, 844)), // iPhone
    ('_small', Size(320, 568)), // the smallest phones
  ]) {
    testWidgets('assistant$name', (tester) async {
      signIn('taker');
      final Widget page = AssistantScreen(source: _Source());
      await showPage(tester, 'assistant_start$name', page, size: size,
          then: () async {
        expect(find.textContaining('Hello!'), findsOneWidget);
      }, tearDownPage: false);
      await showPage(tester, 'assistant_donors$name', page, size: size,
          then: () async {
        await tester.tap(find.text('Who are the active donors?'));
        await settle(tester);
        expect(find.text('Bilal'), findsOneWidget);
        expect(find.text('Online'), findsNWidgets(2));
      }, tearDownPage: false);
      await showPage(tester, 'assistant_illness$name', page, size: size,
          then: () async {
        await send(tester, 'Dengue wala khoon de sakta hai?');
        expect(find.textContaining('6 mahine'), findsOneWidget);
        await send(tester, 'thalassemia kya hai');
        expect(find.textContaining('khandani'), findsOneWidget);
      });
    });
  }

  testWidgets('without internet the question can be asked again',
      (tester) async {
    signIn('donor');
    final _Source source = _Source()..offline = true;
    await showPage(tester, 'assistant_offline', AssistantScreen(source: source),
        then: () async {
      await send(tester, 'B+ donors');
      expect(find.textContaining('Check your internet'), findsOneWidget);
      source.offline = false;
      await tester.tap(find.text('B+ donors').first);
      await settle(tester);
      expect(find.text('Bilal'), findsOneWidget);
    });
  });
}
