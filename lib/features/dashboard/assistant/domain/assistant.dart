import 'dart:math' as math;

import 'package:blood_donor/common/ui/widgets.dart' show bloodGroups;
import 'package:blood_donor/core/utils/donation_cooldown.dart';
import 'package:blood_donor/features/dashboard/assistant/data/blood_facts.dart';
import 'package:blood_donor/features/dashboard/assistant/domain/question.dart';
import 'package:intl/intl.dart';

/// A donor as the assistant may show them: no surname, number or address.
class BotDonor {
  final String name;
  final String group;
  final String? city;

  /// Has the app open at this moment.
  final bool online;
  const BotDonor(
      {required this.name,
      required this.group,
      this.city,
      this.online = false});
}

/// The person asking.
class BotUser {
  final String group;
  final String? city;
  final bool isDonor;
  final bool isWoman;
  const BotUser(
      {required this.group,
      this.city,
      this.isDonor = false,
      this.isWoman = false});
}

/// What the assistant looks up in the app, always fresh.
abstract class AssistantSource {
  /// Everybody else who may donate today.
  Future<List<BotDonor>> readyDonors();

  /// The blood group of every open request of somebody else.
  Future<List<String>> openRequests();

  Future<DateTime?> myLastDonation();
}

class BotAnswer {
  final String text;
  final List<BotDonor> donors;

  /// Questions to tap next.
  final List<String> suggestions;
  const BotAnswer(this.text,
      {this.donors = const [], this.suggestions = const []});
}

/// Whether red cells of [from] can be given to somebody with [to].
bool canGiveTo(String from, String to) {
  bool has(String group, String marker) => group.contains(marker);
  return (!has(from, 'A') || has(to, 'A')) &&
      (!has(from, 'B') || has(to, 'B')) &&
      (!has(from, '+') || has(to, '+'));
}

enum _Topic { donors, groups, fact }

/// Answers questions about blood and about what is going on in the app. It
/// works on the phone itself, so it only knows what is written here, in
/// [bloodFacts] and in the database, and says so when it does not know.
class Assistant {
  final AssistantSource source;
  final BotUser user;
  final DateTime Function() now;
  Assistant({required this.source, required this.user, DateTime Function()? now})
      : now = now ?? DateTime.now;

  BotLanguage language = BotLanguage.english;

  // What the last question was about, for "and O+?" or "can they donate?"
  _Topic? _last;
  BloodFact? _lastFact;

  String _say(String english, String urdu) =>
      language == BotLanguage.english ? english : urdu;

  BotAnswer get welcome => BotAnswer(
      _say(
          'Hello! Ask me about blood, an illness, or who can donate right now. You can write in English or Roman Urdu.',
          'Salam! Blood, kisi bemari, ya abhi available donors ke bare mein poochein. English ya Roman Urdu, dono mein likh sakte hain.'),
      suggestions: _starters);

  List<String> get _starters => language == BotLanguage.english
      ? [
          'Who are the active donors?',
          'Who can I give blood to?',
          'Who can donate blood?',
          'What is dengue?',
        ]
      : [
          'Active donors kaun hain?',
          'Mera blood kis ko lag sakta hai?',
          'Blood kaun donate kar sakta hai?',
          'Dengue kya hai?',
        ];

  Future<BotAnswer> answer(String typed) async {
    final Question q = Question(typed);
    language = q.language ?? language;
    if (q.words.isEmpty) return _unknown;

    if (q.isOnlyGroupOrCity) {
      return _last == _Topic.donors || q.groups.isEmpty
          ? await _donors(q)
          : _groups(q.groups);
    }
    if (_asksForDonors(q)) return _donors(q);
    if (_asksForRequests(q)) return _requests();
    if (_asksWhenIMayDonate(q)) return _nextDonation();

    final List<BloodFact> facts = _find(q);
    final BloodFact? fact = facts.firstOrNull;
    if (fact == null || !fact.isIllness) {
      final bool mine = q.hasAny(_me);
      if (q.groups.length > 1 && !q.hasAny(_family)) return _groups(q.groups);
      if (q.groups.isNotEmpty && (fact == null || q.hasAny(_giveOrTake))) {
        return _groups(q.groups);
      }
      if (mine && q.hasAny(_giveOrTake) && q.hasAny(_toWhom)) {
        return _groups([user.group]);
      }
      if (mine && q.has('mera blood group') ||
          q.has('my blood group') && !q.hasAny(const ['find out', 'check'])) {
        return _myGroup();
      }
    }
    if (_lastFact case final BloodFact last
        when last.isIllness &&
            (fact == null || !fact.isIllness) &&
            q.hasAny(_giveOrTake) &&
            q.hasAny(_thatOne)) {
      return _fact(q, [last]);
    }
    if (fact != null) return _fact(q, facts);
    return _smallTalk(q) ?? _unknown;
  }

  // ---- what is being asked

  // "Main" (I) and "mein" (in) are typed alike, so alone they say nothing
  static const _me = ['mera', 'mujhe', 'my', 'i', 'mine', 'mein kis ko'];
  static const _family = [
    'bacha', 'father', 'mother', 'parents', 'husband', 'wife', 'walid', //
    'walida', 'maa', 'baap', 'shohar', 'biwi', 'son', 'daughter', 'marriage',
    'shaadi'
  ];
  static const _giveOrTake = [
    'donate', 'dena', 'give', 'receive', 'lena', 'take', 'get', 'lagna', //
    'match', 'compatible', 'accept', 'chahiye', 'need'
  ];
  static const _toWhom = [
    'whom', 'who', 'which', 'kis', 'kaun', 'kin', 'match', 'compatible'
  ];
  static const _thatOne = [
    'it', 'they', 'he', 'she', 'them', 'wo', 'woh', 'ye', 'yeh', 'is', 'us', //
    'iska', 'uska', 'ismein', 'inka', 'patient', 'mareez'
  ];
  static const _now = [
    'active', 'available', 'online', 'abhi', 'right now', 'is waqt', 'today', //
    'aaj', 'ready', 'currently', 'now', 'mojood', 'maujood'
  ];

  bool _asksForDonors(Question q) {
    if (q.hasAny(const [
      'universal', 'ban', 'banna', 'banein', 'become', 'switch', 'request', 'number', 'contact', //
      'rabta', 'eligible', 'should', 'bacha', 'pay', 'paise', 'faida',
    ])) {
      return false;
    }
    final bool aboutDonors = q.has('donor') ||
        q.has('who') && q.has('donate') ||
        q.has('kaun') && q.hasAny(const ['donate', 'dena']);
    if (aboutDonors && q.hasAny(_now)) return true;
    if (q.has('donor') &&
        (q.words.length <= 2 ||
            q.groups.isNotEmpty ||
            q.city != null ||
            q.hasAny([
              for (final String phrase in const [
                'kaun', 'who are', 'how many donor', 'kitna donor', //
                'donor kitna', 'donor list', 'list of donor', 'all donor',
                'sab donor', 'koi donor', 'any donor', 'find', 'search',
                'show', 'dikhao', 'donor batao', 'donor chahiye',
                'need donor', 'need a donor', 'donor hai', 'donor hain',
                'near', 'nearby', 'qareeb', 'kareeb', 'donor ka naam',
                'donor mil', 'donor ka blood group', 'donor ka group',
              ])
                Question.phrase(phrase)
            ]))) {
      return true;
    }
    // "Mujhe O- blood chahiye"
    return q.hasAny(const ['chahiye', 'need', 'zaroorat']) &&
        !q.hasAny(const ['donate', 'kis', 'kaun', 'who', 'patients', 'why']) &&
        !q.hasAny(const ['urgent', 'urgently', 'emergency', 'foran', 'jaldi']) &&
        (q.groups.isNotEmpty ||
            q.hasAny(const ['mujhe blood', 'i need blood', 'need blood'])) &&
        !_find(q).any((fact) => fact.isIllness);
  }

  bool _asksForRequests(Question q) =>
      q.has('request') &&
          !q.hasAny(const ['how', 'kaise', 'post', 'karna', 'banana', 'make']) &&
          q.hasAny([
            ..._now, 'open', 'who', 'kaun', 'kitna', 'how many', 'kis', 'any', //
            'show', 'dikhao', 'koi', 'batao', 'list'
          ]) ||
      q.hasAny(const ['kis', 'kaun', 'who', 'patients', 'mareez', 'logon']) &&
          q.hasAny(const ['chahiye', 'need', 'needs', 'zaroorat']) &&
          q.has('blood') &&
          q.groups.isEmpty &&
          !_find(q).any((fact) => fact.isIllness);

  bool _asksWhenIMayDonate(Question q) =>
      q.hasAny(const ['donate', 'dena', 'give', 'donated']) &&
          q.hasAny(const ['mera', 'mein', 'i', 'my', 'mujhe']) &&
          q.hasAny(const [
            'when', 'kab', 'again', 'dobara', 'next', 'agli', 'agla', 'last', //
            'akhri', 'aakhri', 'pichli'
          ]) &&
          // "When can I donate after a tattoo" is about the tattoo
          const {null, 'who_can', 'interval'}
              .contains(_find(q).firstOrNull?.id) ||
      q.has('next donate');

  // ---- facts

  static final Map<BloodFact, List<String>> _keys = {
    for (final BloodFact fact in bloodFacts)
      fact: [
        for (final String key in [fact.title, fact.titleUr, ...fact.keys])
          Question.phrase(key)
      ]
  };

  /// Their words are in many questions that are about something else.
  static const Map<String, double> _weight = {
    'who_can': .2,
    'blood': .4,
    'hemoglobin': .5,
    // More exact than "platelets", which counts as an illness
    'platelet_donation': 3,
  };

  /// The facts that fit, best first.
  List<BloodFact> _find(Question q) {
    List<BloodFact> ranked(double Function(String key) score) {
      final Map<BloodFact, double> scores = {
        for (final MapEntry(key: fact, value: keys) in _keys.entries)
          fact: keys.map(score).reduce(math.max) *
              // "Can someone with dengue donate" is about dengue
              (fact.isIllness ? 2.5 : _weight[fact.id] ?? 1)
      }..removeWhere((_, score) => score == 0);
      return scores.keys.toList()
        ..sort((a, b) => scores[b]!.compareTo(scores[a]!));
    }

    final List<BloodFact> exact =
        ranked((key) => q.has(key) ? key.length.toDouble() : 0);
    if (exact.isNotEmpty) return exact;
    // Typing mistakes, only in words long enough to be sure
    return ranked((key) => !key.contains(' ') &&
            key.length >= 6 &&
            q.words.any((word) => _isTypo(word, key))
        ? key.length.toDouble()
        : 0);
  }

  static bool _isTypo(String word, String key) {
    final int allowed = key.length >= 8 ? 2 : 1;
    if (word.length < 5 || (word.length - key.length).abs() > allowed) {
      return false;
    }
    List<int> row = List.generate(key.length + 1, (i) => i);
    for (int i = 1; i <= word.length; i++) {
      final List<int> next = [i];
      for (int j = 1; j <= key.length; j++) {
        next.add(math.min(math.min(next[j - 1], row[j]) + 1,
            row[j - 1] + (word[i - 1] == key[j - 1] ? 0 : 1)));
      }
      row = next;
    }
    return row.last <= allowed;
  }

  String _titleOf(BloodFact fact) => _say(fact.title, fact.titleUr);

  BotAnswer _fact(Question q, List<BloodFact> facts) {
    final BloodFact fact = facts.first;
    _last = _Topic.fact;
    _lastFact = fact;
    final String text = _say(fact.text, fact.textUr);
    final List<String> more = [
      for (final BloodFact other in facts.skip(1).take(2)) _titleOf(other)
    ];
    if (!fact.isIllness) {
      return BotAnswer(text, suggestions: more.isEmpty ? _starters : more);
    }
    final String giving =
        '${_say('Giving blood', 'Blood dena')}: ${_say(fact.giving!, fact.givingUr!)}';
    final bool onlyGiving =
        q.hasAny(const ['donate', 'dena', 'give', 'donor']) &&
            q.text.trim() != Question.phrase(fact.title) &&
            q.text.trim() != Question.phrase(fact.titleUr);
    return BotAnswer(onlyGiving ? giving : '$text\n\n$giving', suggestions: [
      if (onlyGiving) _titleOf(fact),
      ...more,
      _say('Who can donate blood?', 'Blood kaun donate kar sakta hai?'),
    ]);
  }

  // ---- blood groups

  BotAnswer _groups(List<String> groups) {
    _last = _Topic.groups;
    if (groups.length > 1) {
      final String a = groups[0], b = groups[1];
      String line(String from, String to) => canGiveTo(from, to)
          ? _say('$from can give to $to.', '$from ka blood $to ko lag sakta hai.')
          : _say('$from cannot give to $to.',
              '$from ka blood $to ko nahi lag sakta.');
      return BotAnswer(
          '${line(a, b)}\n${line(b, a)}\n\n${_say('The hospital always does a cross-match first.', 'Hospital pehle cross-match zaroor karta hai.')}',
          suggestions: _donorQuestions(groups));
    }
    final String group = groups.first;
    if (!bloodGroups.contains(group)) return _myGroup();
    final String gives =
        bloodGroups.where((to) => canGiveTo(group, to)).join(', ');
    final String takes =
        bloodGroups.where((from) => canGiveTo(from, group)).join(', ');
    return BotAnswer(
        _say(
            '$group can give red cells to: $gives\n$group can receive from: $takes\n\nIn this app a request goes to donors with exactly the same group.',
            '$group in ko de sakta hai: $gives\n$group in se le sakta hai: $takes\n\nIs app mein request sirf bilkul usi group ke donors ko jati hai.'),
        suggestions: _donorQuestions([group]));
  }

  List<String> _donorQuestions(List<String> groups) => [
        for (final String group in groups.take(2))
          _say('Active $group donors', 'Active $group donors kaun hain?')
      ];

  BotAnswer _myGroup() {
    _last = _Topic.groups;
    final String group = user.group;
    if (!bloodGroups.contains(group)) {
      return BotAnswer(
          _say('No blood group is saved in your account. Add it under Account, with Edit.',
              'Aap ke account mein blood group nahi likha. Account mein Edit daba kar likhein.'),
          suggestions: [
            _say('How do I find out my blood group?',
                'Blood group kaise pata chalega?')
          ]);
    }
    return BotAnswer(
        _say('Your blood group in the app is $group.',
            'App mein aap ka blood group $group hai.'),
        suggestions: [
          _say('Who can I give blood to?', 'Mera blood kis ko lag sakta hai?'),
          ..._donorQuestions([group]),
        ]);
  }

  // ---- from the database

  static const int _shown = 12;

  Future<BotAnswer> _donors(Question q) async {
    _last = _Topic.donors;
    final bool nearMe = q.hasAny(const [
      'near me', 'near mein', 'near', 'nearby', 'qareeb', 'kareeb', 'paas', //
      'my city', 'mera city', 'mera shehar'
    ]);
    final String? city = q.city ?? (nearMe ? user.city : null);
    final bool onlyOnline = q.has('online');

    final List<BotDonor> all = await source.readyDonors();
    final List<BotDonor> found = all
        .where((donor) =>
            (q.groups.isEmpty || q.groups.contains(donor.group)) &&
            (city == null || donor.city == city) &&
            (!onlyOnline || donor.online))
        .toList()
      ..sort((a, b) => a.online == b.online
          ? bloodGroups.indexOf(a.group) - bloodGroups.indexOf(b.group)
          : a.online
              ? -1
              : 1);

    final String group = q.groups.isEmpty ? '' : '${q.groups.join(' / ')} ';
    final String place = city == null ? '' : _say(' in $city', ' $city mein');
    if (found.isEmpty) {
      return BotAnswer(
          _say(
              'No ${group}donor$place is ${onlyOnline ? 'online' : 'free to donate'} right now.${_otherGroups(q, all, city)}\n\nPost a request anyway: donors get a notification. For an emergency also call a blood bank, or 1122.',
              'Is waqt$place koi ${group}donor ${onlyOnline ? 'online' : 'available'} nahi hai.${_otherGroups(q, all, city)}\n\nPhir bhi request post karein, donors ko notification jati hai. Emergency ho to blood bank ya 1122 par bhi call karein.'),
          suggestions: [
            _say('How do I request blood in the app?',
                'App mein blood request kaise karein?'),
            _say('Who are the active donors?', 'Active donors kaun hain?'),
          ]);
    }

    final int online = found.where((donor) => donor.online).length;
    final String count = found.length == 1
        ? _say('1 ${group}donor$place is', 'Is waqt$place 1 ${group}donor')
        : _say('${found.length} ${group}donors$place are',
            'Is waqt$place ${found.length} ${group}donors');
    final StringBuffer text = StringBuffer(onlyOnline
        ? _say('$count online now.', '$count online hain.')
        : _say('$count free to donate right now, $online online.',
            '$count blood de sakte hain, $online online hain.'));
    if (q.groups.length != 1) {
      final String perGroup = [
        for (final String it in bloodGroups)
          if (found.where((donor) => donor.group == it).length case final int n
              when n > 0)
            '$it: $n'
      ].join('   ');
      text.write('\n\n$perGroup');
    }
    if (nearMe && city == null) {
      text.write(_say(
          '\n\nI could not find a city in your address, so these are from everywhere.',
          '\n\nAap ke pate mein shehar nahi mila, is liye yeh har jagah ke donors hain.'));
    }
    if (found.length > _shown) {
      text.write(_say('\n\nThe first $_shown are below. Add a group or a city to see fewer.',
          '\n\nPehle $_shown neeche hain. Kam karne ke liye group ya shehar likhein.'));
    }
    return BotAnswer(text.toString(),
        donors: found.take(_shown).toList(),
        suggestions: [
          _say('How do I request blood in the app?',
              'App mein blood request kaise karein?'),
          if (q.groups.length == 1) ...[
            _say('Who can give to ${q.groups.first}?',
                '${q.groups.first} ko kaun blood de sakta hai?'),
          ],
        ]);
  }

  /// Other groups that would fit when nobody has the one asked for.
  String _otherGroups(Question q, List<BotDonor> all, String? city) {
    if (q.groups.length != 1) return '';
    final Map<String, int> fitting = {
      for (final String group in bloodGroups)
        if (group != q.groups.first && canGiveTo(group, q.groups.first))
          group: all
              .where((donor) =>
                  donor.group == group && (city == null || donor.city == city))
              .length
    }..removeWhere((_, count) => count == 0);
    if (fitting.isEmpty) return '';
    final String list =
        fitting.entries.map((it) => '${it.key} (${it.value})').join(', ');
    return _say(' Free donors whose blood also fits: $list.',
        ' Yeh group bhi lag sakte hain aur available hain: $list.');
  }

  Future<BotAnswer> _requests() async {
    final List<String> open = await source.openRequests();
    if (open.isEmpty) {
      return BotAnswer(
          _say('Nobody has an open blood request right now.',
              'Is waqt kisi ki blood request khuli nahi hai.'),
          suggestions: _starters);
    }
    final String perGroup = [
      for (final String group in bloodGroups)
        if (open.where((it) => it == group).length case final int n when n > 0)
          '$group: $n'
    ].join('   ');
    final int mine = open.where((group) => group == user.group).length;
    return BotAnswer(
        [
          open.length == 1
              ? _say('1 person needs blood right now.',
                  'Is waqt 1 shakhs ko blood chahiye.')
              : _say('${open.length} people need blood right now.',
                  'Is waqt ${open.length} logon ko blood chahiye.'),
          if (perGroup.isNotEmpty) '\n\n$perGroup',
          if (mine > 0)
            _say('\n\n$mine of them need your group, ${user.group}.',
                '\n\nIn mein se $mine ko aap ka group ${user.group} chahiye.'),
          _say('\n\nThe details are in the Feed tab.',
              '\n\nTafseel Feed tab mein hai.'),
        ].join(),
        suggestions: [
          _say('When can I donate again?', 'Meri agli donation kab hai?')
        ]);
  }

  Future<BotAnswer> _nextDonation() async {
    if (!user.isDonor) {
      return BotAnswer(
          _say(
              'Your account is set to receive blood, so no donation is planned for it. This is who can donate:\n\n',
              'Aap ka account abhi blood lene wala hai, is liye donation ki tareekh nahi hai. Yeh log donate kar sakte hain:\n\n') +
              _say(_who.text, _who.textUr),
          suggestions: _starters);
    }
    final DateTime? last = await source.myLastDonation();
    final List<String> more = [
      _say('What should I do before donating?',
          'Donate karne se pehle kya karein?'),
      _say('Who needs blood now?', 'Abhi kis ko blood chahiye?'),
    ];
    final DateTime? next = last?.add(donationCooldown);
    if (last == null || !now().isBefore(next!)) {
      return BotAnswer(
          _say('You can donate today, if you feel well.',
                  'Tabiyat theek ho to aap aaj donate kar sakte hain.') +
              (last == null
                  ? _say(' The app has no earlier donation from you.',
                      ' App mein aap ki koi pichli donation nahi hai.')
                  : _say(' Your last donation was on ${_date(last)}.',
                      ' Aap ki pichli donation ${_date(last)} ko thi.')) +
              _womenNote(last),
          suggestions: more);
    }
    final int days = (next.difference(now()).inHours / 24).ceil();
    return BotAnswer(
        _say(
                'Your last donation was on ${_date(last)}. You can donate again from ${_date(next)}, in $days ${days == 1 ? 'day' : 'days'}.',
                'Aap ki pichli donation ${_date(last)} ko thi. Aap ${_date(next)} se dobara donate kar sakte hain, yani $days din baad.') +
            _womenNote(last),
        suggestions: more);
  }

  static final BloodFact _who =
      bloodFacts.firstWhere((fact) => fact.id == 'who_can');

  static String _date(DateTime day) => DateFormat('d MMM yyyy').format(day);

  /// The app waits 90 days for everybody, WHO asks women to wait 16 weeks.
  String _womenNote(DateTime? last) {
    if (!user.isWoman || last == null) return '';
    final DateTime safer = last.add(const Duration(days: 16 * 7));
    if (!now().isBefore(safer)) return '';
    return _say(
        ' WHO advises women to wait 16 weeks, which would be ${_date(safer)}.',
        ' WHO khawateen ko 16 hafte intezar ka mashwara deta hai, yani ${_date(safer)}.');
  }

  // ---- the rest

  BotAnswer? _smallTalk(Question q) {
    if (q.hasAny(const ['thanks', 'thank', 'thank you', 'shukriya', 'thx'])) {
      return BotAnswer(
          _say('You are welcome. Anything else about blood?',
              'Koi baat nahi. Blood ke bare mein kuch aur?'),
          suggestions: _starters);
    }
    if (q.hasAny(const [
      'hi', 'hello', 'hey', 'salam', 'assalam', 'aoa', 'help', 'madad', //
      'who are you', 'what can you do', 'aap kaun', 'tum kaun'
    ])) {
      return welcome;
    }
    return null;
  }

  BotAnswer get _unknown => BotAnswer(
      _say(
          'I do not know that one. I can answer questions about blood, blood groups, donating, common illnesses, and the donors and requests in this app. Try the name of an illness or a blood group. For your own health, ask a doctor.',
          'Is ka jawab mujhe nahi maloom. Main blood, blood group, donation, aam bemariyon, aur is app ke donors aur requests ke bare mein bata sakta hoon. Kisi bemari ya blood group ka naam likh kar dekhein. Apni sehat ke liye doctor se poochein.'),
      suggestions: _starters);
}
