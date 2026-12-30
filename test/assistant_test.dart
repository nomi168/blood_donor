import 'package:blood_donor/features/dashboard/assistant/data/app_assistant_source.dart';
import 'package:blood_donor/features/dashboard/assistant/data/blood_facts.dart';
import 'package:blood_donor/features/dashboard/assistant/domain/assistant.dart';
import 'package:blood_donor/features/dashboard/assistant/domain/question.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _today = DateTime(2026, 12, 30, 12);

class _Source implements AssistantSource {
  List<BotDonor> donors = const [
    BotDonor(name: 'Ali', group: 'B+', city: 'Lahore', online: true),
    BotDonor(name: 'Sana', group: 'B+', city: 'Karachi'),
    BotDonor(name: 'Omar', group: 'O-', city: 'Lahore'),
  ];
  List<String> requests = const ['B+', 'O-', 'B+'];
  DateTime? last;
  @override
  Future<List<BotDonor>> readyDonors() async => donors;
  @override
  Future<List<String>> openRequests() async => requests;
  @override
  Future<DateTime?> myLastDonation() async => last;
}

void main() {
  late _Source source;
  Assistant bot({bool isDonor = true, bool isWoman = false}) => Assistant(
      source: source,
      user: BotUser(
          group: 'B+', city: 'Lahore', isDonor: isDonor, isWoman: isWoman),
      now: () => _today);
  setUp(() => source = _Source());

  Future<List<String>> names(String question) async =>
      [for (final d in (await bot().answer(question)).donors) d.name];

  /// The fact a question leads to, or null.
  Future<String?> factFor(String question) async {
    final String text = (await bot().answer(question)).text;
    for (final BloodFact fact in bloodFacts) {
      for (final String? it in [
        fact.text, fact.textUr, fact.giving, fact.givingUr //
      ]) {
        if (it != null && it.length > 6 && text.contains(it)) return fact.id;
      }
    }
    return 'other: $text';
  }

  test('red cells follow the ABO and Rh rules', () {
    const Map<String, String> takes = {
      'O-': 'O-',
      'O+': 'O+ O-',
      'A-': 'A- O-',
      'A+': 'A+ A- O+ O-',
      'B-': 'B- O-',
      'B+': 'B+ B- O+ O-',
      'AB-': 'A- B- O- AB-',
      'AB+': 'A+ A- B+ B- O+ O- AB+ AB-',
    };
    for (final String to in takes.keys) {
      for (final String from in takes.keys) {
        expect(canGiveTo(from, to), takes[to]!.split(' ').contains(from),
            reason: '$from to $to');
      }
    }
  });

  test('blood groups are found however they are written', () {
    const Map<String, List<String>> typed = {
      'B+': ['B+'],
      'o -ve': ['O-'],
      'O negative donors': ['O-'],
      'ab positive': ['AB+'],
      'ab+ve blood': ['AB+'],
      'a plus': ['A+'],
      '0+ donor': ['O+'],
      'can A+ give to O-?': ['A+', 'O-'],
      'O-, B-': ['O-', 'B-'],
      'او نیگیٹو': ['O-'],
      'a positive test for hiv': [],
      'what is a donor': [],
      'blood b12': [],
      'about positive people': [],
    };
    typed.forEach((text, groups) =>
        expect(Question(text).groups, groups, reason: text));
  });

  group('live donors', () {
    test('every way of asking', () async {
      for (final String question in [
        'Who are the active donors?',
        'Active donors kaun hain?',
        'is time active donors kon se hain',
        'is waqt kon kon donor available hai',
        'donors',
        'show me donors',
        'kitne donors hain',
        'active donor ka blood group kya hai',
        'abhi kaun blood de sakta hai',
        'who can donate right now',
        'mujhe blood chahiye',
        'i need blood',
        'ابھی کون سے ڈونر دستیاب ہیں',
      ]) {
        expect(await names(question), unorderedEquals(['Ali', 'Sana', 'Omar']),
            reason: question);
      }
    });

    test('by group and city', () async {
      expect(await names('B+ donors'), ['Ali', 'Sana']);
      expect(await names('mujhe b positive khoon chahiye'), ['Ali', 'Sana']);
      expect(await names('lahore me donors'), ['Ali', 'Omar']);
      expect(await names('O- donor in Lahore'), ['Omar']);
      expect(await names('donors near me'), ['Ali', 'Omar']);
      expect(await names('kaun sa donor online hai'), ['Ali']);
    });

    test('nobody: says so and names groups that also fit', () async {
      final BotAnswer answer = await bot().answer('A+ donors in Lahore');
      expect(answer.donors, isEmpty);
      expect(answer.text, contains('No A+ donor in Lahore'));
      expect(answer.text, contains('O- (1)'));
      expect(answer.text, isNot(contains('B+ (')));
    });

    test('a short follow-up keeps the subject', () async {
      final Assistant it = bot();
      await it.answer('active donors');
      expect((await it.answer('aur O-?')).donors.single.name, 'Omar');
      expect((await it.answer('karachi')).donors.single.name, 'Sana');
    });
  });

  test('only first name, group and city of rested donors get out', () {
    Map<String, dynamic> donor(String id, {bool online = false}) => {
          'id': id, 'firstname': 'Ali Raza', 'lastname': 'Khan', //
          'email': '$id@test.com', 'phonenumber': '03001234567',
          'bloodgroup': 'B+', 'status': online,
          'location': 'House 14, Street 7, Johar Town, Lahore, Pakistan',
        };
    Map<String, dynamic> gave(String id, int daysAgo) => {
          'email': '$id@test.com', 'status': true, //
          'createdAt':
              Timestamp.fromDate(_today.subtract(Duration(days: daysAgo))),
        };
    final List<BotDonor> ready = readyDonorsFrom(
        donors: [donor('me'), donor('a', online: true), donor('b'), donor('c')],
        donations: [gave('b', 10), gave('c', 91)],
        places: [
          {'user_id': 'c', 'donor_location': 'Saddar, Karachi, Pakistan'}
        ],
        myId: 'me',
        now: _today);
    expect(ready.map((it) => '${it.name} ${it.group} ${it.city} ${it.online}'),
        ['Ali B+ Lahore true', 'Ali B+ Karachi false']);
  });

  group('blood groups', () {
    test('who gives to whom', () async {
      expect((await bot().answer('can O- give to A+?')).text,
          allOf(contains('O- can give to A+.'), contains('A+ cannot give to O-.')));
      for (final String question in [
        'B+ kis ko blood de sakta hai',
        'who can give to B+?',
        'B+ ko kaun blood de sakta hai?',
        'Who can I give blood to?',
        'Mera blood kis ko lag sakta hai?',
        'main kis ko khoon de sakta hoon',
        'B+',
      ]) {
        final String text = (await bot().answer(question)).text;
        expect(text, contains('B+, AB+'), reason: question);
        expect(text, contains('B+, O+, B-, O-'), reason: question);
      }
    });

    test('my own group', () async {
      for (final String question in [
        'mera blood group kya hai',
        'what is my blood group'
      ]) {
        expect((await bot().answer(question)).text, contains('B+'),
            reason: question);
        expect((await bot().answer(question)).text.length, lessThan(60));
      }
    });
  });

  group('my next donation', () {
    test('is 90 days after the last one', () async {
      source.last = DateTime(2026, 12, 1);
      for (final String question in [
        'When can I donate again?',
        'Meri agli donation kab hai?',
        'main dobara kab blood de sakta hoon',
        'mai kab donate kr skta hu',
      ]) {
        expect((await bot().answer(question)).text, contains('1 Mar 2027'),
            reason: question);
      }
      expect((await bot(isWoman: true).answer('when can i donate again')).text,
          contains('23 Mar 2027'));
    });

    test('is today when there is none', () async {
      expect((await bot().answer('when can i donate again')).text,
          contains('today'));
    });

    test('does not exist for a taker', () async {
      expect((await bot(isDonor: false).answer('when can i donate again')).text,
          contains('set to receive blood'));
    });
  });

  test('open requests', () async {
    for (final String question in [
      'Who needs blood now?',
      'Abhi kis ko blood chahiye?',
      'kitni requests hain',
      'open requests',
    ]) {
      final String text = (await bot().answer(question)).text;
      expect(text, contains('B+: 2'), reason: question);
      expect(text, contains('3 '), reason: question);
    }
  });

  test('questions in all kinds of words find their fact', () async {
    const Map<String, String> asked = {
      'thalassemia kya hai': 'thalassemia',
      'thalasemia minor blood de sakta hai?': 'thalassemia',
      'can a person with dengue donate blood': 'dengue',
      'dengue ka ilaj': 'dengue',
      'dengue me platelets kitne hone chahiye': 'platelets',
      'kya sugar ka mareez blood de sakta hai': 'diabetes',
      'can diabetics donate blood': 'diabetes',
      'hepatitis c wala khoon de sakta hai': 'hepatitis',
      'kala yarkan kia he': 'hepatitis',
      'what is jaundice': 'jaundice',
      'high bp me blood donate kar sakte hain': 'high_bp',
      'what is low bp': 'low_bp',
      'khoon ki kami ka ilaj': 'anemia',
      'low hemoglobin symptoms': 'anemia',
      'hemoglobin kaise barhaye': 'raise_hb',
      'how to increase hemoglobin': 'raise_hb',
      'normal hemoglobin kitna hona chahiye': 'hemoglobin',
      'blood cancer kya hota hai': 'leukemia',
      'hemophelia': 'hemophilia',
      'is hiv curable': 'hiv',
      'a positive test for hiv': 'hiv',
      'tb patient can donate?': 'tb',
      'heart patient blood donate': 'heart',
      'dil ka mareez blood de sakta hai': 'heart',
      'dialysis me khoon kyun lagta hai': 'kidney',
      'blood clot kya hai': 'clot',
      'is blood donation safe': 'side_effects',
      'khoon dene se kamzori hoti hai?': 'side_effects',
      'khoon dene ke faide': 'benefits',
      'benefits of donating blood': 'benefits',
      'kya khoon dene se dard hota hai': 'pain',
      'who can donate blood': 'who_can',
      'kya main blood donate kar sakta hoon': 'who_can',
      'can i donate blood': 'who_can',
      'blood donate karne ke liye umar': 'age',
      'minimum weight for donation': 'weight',
      'kitne din baad khoon de sakte hain': 'interval',
      'how often can i donate': 'interval',
      'how many times can I donate in a year': 'interval',
      'donation se pehle kya khana chahiye': 'before',
      'khoon dene ke baad kya karna chahiye': 'after',
      'can pregnant women donate': 'pregnancy',
      'can i donate blood during periods': 'period',
      'roze me khoon de sakte hain': 'fasting',
      'can i donate after tattoo': 'tattoo',
      'antibiotic le raha hoon blood de sakta hoon?': 'medicine',
      'cigarette peene wala khoon de sakta hai': 'smoking',
      'bukhar me khoon de sakte hain': 'flu',
      'universal donor kaun hai': 'universal',
      'which blood group is rare': 'rare',
      'what is rh factor': 'rh',
      'blood group kaise pata chalega': 'test_group',
      'insan me kitna khoon hota hai': 'amount',
      'how much blood is in the human body': 'amount',
      'blood kya hai': 'blood',
      'what are blood diseases': 'blood_diseases',
      'khoon ki bimariyan': 'blood_diseases',
      'khoon se kaunsi bemariyan phailti hain': 'blood_borne',
      'naak se khoon aa raha hai': 'nosebleed',
      'peshab me khoon aa raha hai': 'blood_outside',
      'bleeding nahi ruk rahi': 'bleeding',
      'mujhe foran blood chahiye': 'emergency',
      'how to request blood': 'app_request',
      'request kaise post karte hain': 'app_request',
      'nearest blood bank': 'app_banks',
      'donor ka number kaise milega': 'app_request',
      'biwi negative hai aur shohar positive': 'rh_pregnancy',
      'platelets kaise barhaye': 'platelets',
      'can i sell my blood': 'sell',
      'taker donor pe switch kaise kare': 'app_switch',
      'how to become a donor': 'app_switch',
      'main donor kaise ban sakta hoon': 'app_switch',
      'cousin marriage thalassemia': 'thalassemia',
      'kya thyroid wale blood donate kar sakte': 'thyroid',
      'mirgi ka mareez': 'epilepsy',
      'tattoo ke baad main kab blood de sakta hoon': 'tattoo',
      'delivery ke baad kab donate kar sakti hoon': 'pregnancy',
      'operation ke baad main kab donate kar sakta hoon': 'surgery',
      'kya mera bacha thalassemia ka shikar ho sakta hai': 'thalassemia',
      'mere bache ko dengue hai blood chahiye': 'dengue',
      'O+ father and O- mother baby blood group': 'inherit',
      'blood kitne din tak store ho sakta hai': 'storage',
      'mujhe chakkar aa rahe hain': 'side_effects',
      'sugar kitni honi chahiye': 'diabetes',
      'khoon patla karne ki dawai': 'thinners',
      'platelets donation kya hai': 'platelet_donation',
      'typhoid ke baad blood donate': 'typhoid',
      'main chota hoon 16 saal ka donate kar sakta hoon': 'age',
      'ڈینگی کیا ہے': 'dengue',
      'شوگر کے مریض خون دے سکتے ہیں': 'diabetes',
    };
    final List<String> wrong = [
      for (final MapEntry(:key, :value) in asked.entries)
        if (await factFor(key) case final String? got when got != value)
          '$key -> $got, not $value'
    ];
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  });

  test('every title leads to its own fact, in both languages', () async {
    final List<String> wrong = [
      for (final BloodFact fact in bloodFacts)
        for (final String title in [fact.title, fact.titleUr])
          if (await factFor(title) case final String? got when got != fact.id)
            '$title -> $got, not ${fact.id}'
    ];
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  });

  test('every suggested question has an answer', () async {
    final Set<String> asked = {}, open = {};
    for (final String start in [
      'hello', 'salam', 'active donors', 'active donors kaun hain', 'A+ donors', //
      'A+ donors kaun hain', 'who needs blood', 'kis ko blood chahiye', 'O-',
      'mera blood group kya hai', 'what is my blood group', 'dengue',
      'when can i donate again', 'can someone with dengue donate',
    ]) {
      open.addAll((await bot().answer(start)).suggestions);
    }
    while (open.isNotEmpty) {
      final String next = open.first;
      open.remove(next);
      if (!asked.add(next)) continue;
      final BotAnswer answer = await bot().answer(next);
      expect(answer.text, isNot(contains('I do not know')), reason: next);
      expect(answer.text, isNot(contains('nahi maloom.')), reason: next);
      open.addAll(answer.suggestions);
    }
    expect(asked.length, greaterThan(10));
  });

  test('answers in the language of the question', () async {
    expect((await bot().answer('what is dengue')).text, contains('mosquito'));
    expect((await bot().answer('dengue kya hai')).text, contains('machhar'));
    final Assistant it = bot();
    await it.answer('salam');
    expect((await it.answer('dengue')).text, contains('machhar'));
  });

  test('"can they donate" is about the illness before it', () async {
    final Assistant it = bot();
    await it.answer('what is malaria');
    expect((await it.answer('can they donate blood?')).text,
        startsWith('Giving blood: Wait 6 months'));
  });

  test('admits what it does not know', () async {
    for (final String question in [
      'who won the cricket match',
      'weather in lahore today',
      'asdfgh',
      'mobile kaise theek karein',
      '???',
    ]) {
      expect((await bot().answer(question)).text,
          anyOf(contains('I do not know'), contains('nahi maloom')),
          reason: question);
    }
  });

  test('texts are complete', () {
    expect({for (final fact in bloodFacts) fact.id}.length, bloodFacts.length);
    for (final BloodFact fact in bloodFacts) {
      expect(fact.giving == null, fact.givingUr == null, reason: fact.id);
      expect(fact.text.trim(), isNotEmpty);
      expect(fact.textUr.trim(), isNotEmpty);
    }
  });
}
