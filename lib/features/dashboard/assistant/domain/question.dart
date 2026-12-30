import 'package:blood_donor/common/ui/widgets.dart' show bloodGroups;

enum BotLanguage { english, romanUrdu }

/// What somebody typed, in a form the assistant can compare: lower case, one
/// spelling per word, and Urdu script written in Roman letters.
class Question {
  /// The words with a space on both sides, so whole phrases can be found.
  final String text;
  final List<String> words;

  /// Blood groups in the order they were named.
  final List<String> groups;
  final String? city;

  /// Null when the words exist in both languages, such as just "O+".
  final BotLanguage? language;

  const Question._(
      this.text, this.words, this.groups, this.city, this.language);

  factory Question(String typed) {
    final String plain = _romanized(typed.toLowerCase())
        .replaceAll(RegExp("['’`]"), '')
        .replaceAll(RegExp('[–—−]'), '-');
    final List<String> groups = _findGroups(plain);
    final List<String> raw = _split(plain);
    final List<String> words = raw.map(_oneSpelling).toList();
    final String text = ' ${words.join(' ')} ';
    final BotLanguage? language =
        _urduScript.hasMatch(typed) ? BotLanguage.romanUrdu : _language(raw);
    return Question._(text, words, groups, _findCity(text), language);
  }

  bool has(String phrase) => text.contains(' $phrase ');
  bool hasAny(Iterable<String> phrases) => phrases.any(has);

  /// Words that are neither a blood group, a city nor filler: nothing left
  /// means the question only makes sense after the one before it.
  bool get isOnlyGroupOrCity =>
      (groups.isNotEmpty || city != null) &&
      words.every((word) =>
          _filler.contains(word) ||
          _groupWords.contains(word) ||
          (city != null && _cityOf(word) == city));

  /// The same treatment for the phrases the question is compared with.
  static String phrase(String key) =>
      _split(key.toLowerCase()).map(_oneSpelling).join(' ');
}

List<String> _split(String text) => text
    .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
    .trim()
    .split(' ')
    .where((word) => word.isNotEmpty)
    .toList();

// ---- blood groups

final RegExp _group = RegExp(
    r'(?<![a-z0-9])(ab|a|b|o|0)\s*'
    r'(?:(\+|pos[sit]*ive|pos(?![a-z])|plus)'
    r'|-(?=\s*ve(?![a-z]))|-(?![a-z0-9])|n[ea]g[ait]*ive|neg(?![a-z])|minus)'
    r'(?:\s*ve(?![a-z]))?(?![a-z])');

List<String> _findGroups(String text) {
  final List<String> found = [];
  for (final RegExpMatch match in _group.allMatches(text)) {
    // "a positive test" is about a test, not about a blood group
    if (match[1] == 'a' &&
        RegExp(r'^\s*(test|result|report|hiv)')
            .hasMatch(text.substring(match.end))) {
      continue;
    }
    final String letters = match[1] == '0' ? 'O' : match[1]!.toUpperCase();
    final String group = '$letters${match[2] != null ? '+' : '-'}';
    if (bloodGroups.contains(group) && !found.contains(group)) {
      found.add(group);
    }
  }
  return found;
}

const Set<String> _groupWords = {
  'a', 'b', 'o', 'ab', '0', 'positive', 'negative', 'pos', 'neg', 'plus', //
  'minus', 've', 'blood', 'group'
};

const Set<String> _filler = {
  'aur', 'and', 'or', 'what', 'about', 'how', 'the', 'in', 'of', 'for', //
  'mein', 'ka', 'ko', 'wala', 'hai', 'hain', 'bhi', 'phir', 'acha', 'ok',
  'from', 'se', 'ya', 'please'
};

// ---- cities

/// Spelling in an address or a question, and the name to show.
const Map<String, String> _cities = {
  'lahore': 'Lahore', 'lhr': 'Lahore', 'lahor': 'Lahore', //
  'karachi': 'Karachi', 'khi': 'Karachi', 'krachi': 'Karachi',
  'islamabad': 'Islamabad', 'isb': 'Islamabad', 'islamabaad': 'Islamabad',
  'rawalpindi': 'Rawalpindi', 'pindi': 'Rawalpindi',
  'faisalabad': 'Faisalabad', 'fsd': 'Faisalabad', 'faislabad': 'Faisalabad',
  'multan': 'Multan', 'peshawar': 'Peshawar', 'pishawar': 'Peshawar',
  'quetta': 'Quetta', 'sialkot': 'Sialkot', 'gujranwala': 'Gujranwala',
  'gujrat': 'Gujrat', 'hyderabad': 'Hyderabad', 'sargodha': 'Sargodha',
  'bahawalpur': 'Bahawalpur', 'sukkur': 'Sukkur', 'larkana': 'Larkana',
  'sheikhupura': 'Sheikhupura', 'jhang': 'Jhang', 'okara': 'Okara',
  'sahiwal': 'Sahiwal', 'kasur': 'Kasur', 'mardan': 'Mardan',
  'mingora': 'Mingora', 'swat': 'Swat', 'abbottabad': 'Abbottabad',
  'mansehra': 'Mansehra', 'haripur': 'Haripur', 'kohat': 'Kohat',
  'bannu': 'Bannu', 'nowshera': 'Nowshera', 'charsadda': 'Charsadda',
  'swabi': 'Swabi', 'chiniot': 'Chiniot', 'jhelum': 'Jhelum',
  'chakwal': 'Chakwal', 'attock': 'Attock', 'taxila': 'Taxila',
  'mianwali': 'Mianwali', 'khushab': 'Khushab', 'bhakkar': 'Bhakkar',
  'layyah': 'Layyah', 'vehari': 'Vehari', 'khanewal': 'Khanewal',
  'lodhran': 'Lodhran', 'burewala': 'Burewala', 'pakpattan': 'Pakpattan',
  'bahawalnagar': 'Bahawalnagar', 'muzaffargarh': 'Muzaffargarh',
  'sadiqabad': 'Sadiqabad', 'hafizabad': 'Hafizabad', 'narowal': 'Narowal',
  'kharian': 'Kharian', 'kamoke': 'Kamoke', 'muridke': 'Muridke',
  'daska': 'Daska', 'wazirabad': 'Wazirabad', 'nawabshah': 'Nawabshah',
  'mirpur': 'Mirpur', 'jacobabad': 'Jacobabad', 'shikarpur': 'Shikarpur',
  'khairpur': 'Khairpur', 'dadu': 'Dadu', 'thatta': 'Thatta',
  'badin': 'Badin', 'gwadar': 'Gwadar', 'turbat': 'Turbat',
  'khuzdar': 'Khuzdar', 'muzaffarabad': 'Muzaffarabad', 'gilgit': 'Gilgit',
  'skardu': 'Skardu', 'chitral': 'Chitral', 'murree': 'Murree',
};

const Map<String, String> _longCities = {
  'rahim yar khan': 'Rahim Yar Khan', //
  'dera ghazi khan': 'Dera Ghazi Khan', 'dg khan': 'Dera Ghazi Khan',
  'd g khan': 'Dera Ghazi Khan', 'dera ismail khan': 'Dera Ismail Khan',
  'di khan': 'Dera Ismail Khan', 'd i khan': 'Dera Ismail Khan',
  'toba tek singh': 'Toba Tek Singh', 'mandi bahauddin': 'Mandi Bahauddin',
  'wah cantt': 'Wah Cantt', 'nankana sahib': 'Nankana Sahib',
};

String? _cityOf(String word) =>
    _cities[word] ??
    _longCities.entries
        .where((city) => ' ${city.key} '.contains(' $word '))
        .firstOrNull
        ?.value;

String? _findCity(String text) {
  for (final MapEntry(:key, :value) in _longCities.entries) {
    if (text.contains(' $key ')) return value;
  }
  // The last one: an address goes from the street to the city
  for (final String word in text.trim().split(' ').reversed) {
    if (_cities[word] case final String city) return city;
  }
  return null;
}

/// The city in an address, so nothing more exact has to be shown.
String? cityIn(String address) =>
    _findCity(' ${_split(_romanized(address.toLowerCase())).join(' ')} ');

// ---- language and spelling

/// Common words that only exist in Roman Urdu.
const Set<String> _urduWords = {
  'kya', 'kia', 'hai', 'hain', 'hy', 'hota', 'hoti', 'hote', 'ka', //
  'ki', 'ko', 'mein', 'mai', 'mujhe', 'mujhy', 'mera', 'meri', 'mere', 'kaun',
  'kon', 'konsa', 'kaise', 'kaisay', 'kitna', 'kitne', 'kitni', 'kab', 'kahan',
  'kyun', 'kyu', 'khoon', 'khun', 'sakta', 'sakti', 'sakte', 'chahiye',
  'chahie', 'chaiye', 'chiey', 'aur', 'nahi', 'nai', 'se', 'wala', 'wale',
  'karna', 'karne', 'karein', 'kare', 'batao', 'bata', 'bemari', 'bimari',
  'ilaj', 'salam', 'assalam', 'shukriya', 'abhi', 'waqt', 'dena', 'lena',
  'raha', 'rahi', 'rahe', 'hun', 'hoon', 'hu', 'yarqan', 'umar', 'wazan',
  'dikhao', 'koi', 'liye', 'liey', 'baad', 'pehle', 'aap', 'ap', 'yar',
};

BotLanguage? _language(List<String> words) {
  if (words.any(_urduWords.contains)) return BotLanguage.romanUrdu;
  final bool english = words.any((word) =>
      word.length > 2 &&
      !_groupWords.contains(word) &&
      !_cities.containsKey(word) &&
      !const {'donor', 'donors', 'active', 'hemoglobin', 'dengue'}
          .contains(word));
  return english ? BotLanguage.english : null;
}

String _oneSpelling(String word) => _spelling[word] ?? word;

/// Every way people write a word, by the one spelling used from there on.
final Map<String, String> _spelling = {
  for (final MapEntry(:key, :value) in const {
    'blood': 'khoon khon khun khoun khoin lahu blod bloods blud',
    'donor': 'donors doner doners donar donars donner donators donator',
    'donate':
        'donating donated donates donation donations donat dontae atiya atya',
    'group': 'groups grup groop gruop grop',
    'type': 'types',
    'request': 'requests reqest requst',
    'disease':
        'diseases disese decise desease dieses illness bemari bimari beemari '
            'bemariyan bimariyan beemariyan bemariyon bimariyon marz',
    'positive': 'positve possitive postive',
    'negative': 'negitive nagative negtive',
    'kaun': 'kon koun kn konsa kaunsa konsay konse kaunse konsi kaunsi',
    'kya': 'kia kiya kaya',
    'kitna': 'kitne kitni kitny kitnay ktna ktne ktni',
    'kaise': 'kaisay kese kesy kaisy kasy kase',
    'mera': 'meri mere mra mri mery',
    'mujhe': 'mujhy muje mujy mujhay',
    'hai': 'he hy hay ha',
    'hain': 'hein hen han',
    'hoon': 'hun hu hon hou ho',
    'mein': 'mai main may me men',
    'sakta': 'sakti sakte sakty saktay skta skti skte skty',
    'chahiye':
        'chahie chaiye chahye chiey chaye chahiay chaheye chahiyay chayie '
            'chaiyay chahyie chahiya',
    'zaroorat': 'zarurat zaruorat zrurat zarorat zroorat',
    'wala': 'wale wali waly walay walon',
    'dena': 'de dene deny dey dein denay dy',
    'lena': 'le lene leny lay lein lenay ly',
    'lagna': 'lag lage lagta lagti lagwa lagwana',
    'nahi': 'nai nahin nhi nahe',
    'bacha': 'bache bachay bachy bachon baby child children kids',
    'waqt': 'wqt wakt time',
    'month': 'mahina mahine mahinay mahiny',
    'umar': 'umer umr',
    'wazan': 'wazn wajan',
    'daant': 'dant',
    'khana': 'khane khanay khany',
    'batao': 'bataen batayein btao btana batana btaen',
    'dikhao': 'dikhaen dikha dikhayein dekhao',
    'how': 'hw',
    'what': 'wht wat whats',
    'can': 'cn',
    'medicine': 'medicines madicine',
    'hemoglobin': 'haemoglobin hemoglobine hemoglobn hemoglobins',
    'hamal': 'haml',
    'yarqan': 'yarkan yarqaan yarkaan',
    'thalassemia': 'thalassaemia thalasemia thalesemia thalassimia thelesemia',
    'barhana':
        'barhaye barhayein barhayen barhao barhane barhaen badhana badhaye '
            'badhayein barhaya barh',
    'liter': 'litre liters litres',
    'day': 'days',
  }.entries)
    for (final String variant in value.split(' '))
      if (variant != key) variant: key,
};

final RegExp _urduScript = RegExp('[\u0600-\u06FF]');

/// Urdu script, word by word. What is not here is left out.
String _romanized(String text) {
  if (!_urduScript.hasMatch(text)) return text;
  return text
      .replaceAll(RegExp('[؟،۔!]'), ' ')
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .split(RegExp(r'\s+'))
      .map((word) => _script[word] ?? word)
      .join(' ');
}

const Map<String, String> _script = {
  'خون': 'blood', 'بلڈ': 'blood', 'گروپ': 'group', 'گروپس': 'group', //
  'ڈونر': 'donor', 'ڈونرز': 'donor', 'عطیہ': 'donate', 'ڈونیٹ': 'donate',
  'کیا': 'kya', 'ہے': 'hai', 'ہیں': 'hain', 'میں': 'mein', 'میرا': 'mera',
  'میری': 'mera', 'میرے': 'mera', 'مجھے': 'mujhe', 'کون': 'kaun',
  'کونسا': 'kaun', 'کتنا': 'kitna', 'کتنے': 'kitna', 'کتنی': 'kitna',
  'کیسے': 'kaise', 'کب': 'kab', 'کہاں': 'kahan', 'کیوں': 'kyun', 'کا': 'ka',
  'کی': 'ki', 'کے': 'ke', 'کو': 'ko', 'سے': 'se', 'اور': 'aur',
  'سکتا': 'sakta', 'سکتی': 'sakta', 'سکتے': 'sakta', 'دے': 'dena',
  'دینا': 'dena', 'دینے': 'dena', 'لے': 'lena', 'لینا': 'lena',
  'کر': 'kar', 'کرنا': 'karna', 'کرنے': 'karne', 'چاہیے': 'chahiye',
  'چاہئے': 'chahiye', 'چاہیئے': 'chahiye', 'ضرورت': 'zaroorat',
  'بیماری': 'disease', 'بیماریاں': 'disease', 'بیماریوں': 'disease',
  'ابھی': 'abhi', 'وقت': 'waqt', 'اس': 'is', 'ایکٹو': 'active',
  'دستیاب': 'available', 'بعد': 'baad', 'پہلے': 'pehle', 'دن': 'din',
  'مہینے': 'month', 'عمر': 'umar', 'وزن': 'wazan', 'کمی': 'kami',
  'کم': 'kam', 'بڑھانا': 'barhana', 'بڑھائیں': 'barhana', 'نہیں': 'nahi',
  'پازیٹو': 'positive', 'پوزیٹو': 'positive', 'مثبت': 'positive',
  'نیگیٹو': 'negative', 'منفی': 'negative', 'اے': 'a', 'بی': 'b',
  'او': 'o', 'اےبی': 'ab', 'ہیموگلوبن': 'hemoglobin', 'پلیٹلیٹس': 'platelets',
  'شوگر': 'sugar', 'ذیابیطس': 'sugar', 'یرقان': 'yarqan', 'کالا': 'kaala',
  'ہیپاٹائٹس': 'hepatitis', 'ڈینگی': 'dengue', 'ملیریا': 'malaria',
  'ٹائیفائیڈ': 'typhoid', 'تھیلیسیمیا': 'thalassemia', 'ایڈز': 'aids',
  'کینسر': 'cancer', 'سرطان': 'cancer', 'دل': 'dil', 'گردے': 'gurday',
  'گردہ': 'gurda', 'حمل': 'hamal', 'حاملہ': 'hamla', 'دوائی': 'dawai',
  'دوا': 'dawai', 'بخار': 'bukhar', 'نزلہ': 'nazla', 'زکام': 'zukam',
  'روزہ': 'roza', 'روزے': 'roza', 'رمضان': 'ramzan', 'فائدہ': 'faida',
  'فائدے': 'faida', 'نقصان': 'nuqsan', 'درد': 'dard', 'علاج': 'ilaj',
  'ٹیکہ': 'teeka', 'ویکسین': 'vaccine', 'دمہ': 'dama', 'مرگی': 'mirgi',
  'اینیمیا': 'anemia', 'سلام': 'salam', 'السلام': 'salam',
  'شکریہ': 'shukriya', 'لاہور': 'lahore', 'کراچی': 'karachi',
  'اسلام': 'islamabad', 'راولپنڈی': 'rawalpindi', 'ملتان': 'multan',
  'پشاور': 'peshawar', 'کوئٹہ': 'quetta', 'فیصل': 'faisalabad',
};
