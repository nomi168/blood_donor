/// One thing the assistant can explain.
///
/// [title] and [titleUr] are also shown as buttons, so asking them has to lead
/// back to the same fact. `Ur` texts are Roman Urdu.
class BloodFact {
  final String id;
  final String title;
  final String titleUr;

  /// Words or phrases that point to this fact. Spelling variants of common
  /// words are handled in `question.dart`.
  final List<String> keys;
  final String text;
  final String textUr;

  /// For illnesses: whether somebody who has or had it can give blood.
  final String? giving;
  final String? givingUr;

  const BloodFact(this.id,
      {required this.title,
      required this.titleUr,
      required this.keys,
      required this.text,
      required this.textUr,
      this.giving,
      this.givingUr});

  bool get isIllness => giving != null;
}

/// Who may donate, and the waiting times, follow the WHO guide "Blood donor
/// selection: guidelines on assessing donor suitability for blood donation"
/// (2012). The blood bank always has the last word, and the texts say so.
const List<BloodFact> bloodFacts = [
  // ---- blood
  BloodFact('blood',
      title: 'What is blood?',
      titleUr: 'Blood kya hai?',
      keys: ['what is blood', 'blood kya hai', 'blood kya hota hai', 'parts of blood', 'components of blood', 'blood components', 'blood made of', 'blood kis cheez se', 'function of blood', 'blood ka kaam'],
      text:
          'Blood carries oxygen and food to the whole body and takes waste away. It has four parts:\n• Red cells carry oxygen\n• White cells fight infection\n• Platelets stop bleeding\n• Plasma is the liquid that carries everything',
      textUr:
          'Blood poore jism ko oxygen aur ghiza pohanchata hai aur fazla nikalta hai. Is ke chaar hisse hain:\n• Red cells oxygen le jate hain\n• White cells infection se larte hain\n• Platelets blood ka behna rokte hain\n• Plasma woh pani jaisa hissa hai jis mein sab kuch chalta hai'),
  BloodFact('amount',
      title: 'How much blood is in the body?',
      titleUr: 'Jism mein kitna blood hota hai?',
      keys: ['how much blood is in', 'how much blood in', 'how many liters', 'how many litres', 'liter blood', 'jism mein kitna blood', 'body mein kitna blood', 'insan mein kitna blood', 'kitna liter', 'kitna blood hota'],
      text:
          'An adult has about 5 liters of blood, roughly 70 ml for every kg of weight. One donation takes only 350 to 450 ml of it.',
      textUr:
          'Baray insan mein taqreeban 5 liter blood hota hai, yani har kilo wazan par lagbhag 70 ml. Ek donation mein is mein se sirf 350 se 450 ml liya jata hai.'),
  BloodFact('groups',
      title: 'What are the blood groups?',
      titleUr: 'Blood group kaun kaun se hain?',
      keys: ['what are the blood group', 'what is blood group', 'types of blood', 'blood types', 'blood group kya hota', 'blood group kya hai', 'blood group kaun kaun', 'kitna blood group', 'how many blood group', 'blood group kitna'],
      text:
          'There are eight main groups: A+, A-, B+, B-, AB+, AB-, O+ and O-. The letter says which markers (A or B) sit on the red cells. Plus or minus says whether the Rh factor is there. The wrong group can cause a dangerous reaction, so it is always checked before blood is given.',
      textUr:
          'Aath bunyadi group hain: A+, A-, B+, B-, AB+, AB-, O+ aur O-. Harf batata hai ke red cells par A ya B nishan hai. Plus ya minus batata hai ke Rh factor hai ya nahi. Ghalat group lagne se khatarnak reaction ho sakta hai, is liye blood lagane se pehle group hamesha check hota hai.'),
  BloodFact('rh',
      title: 'What is the Rh factor?',
      titleUr: 'Rh factor kya hai?',
      keys: ['rh', 'rh factor', 'rhesus', 'positive and negative', 'positive aur negative', 'difference between positive', 'positive negative ka farq'],
      text:
          'Rh is a protein on the red cells. If you have it, your group is positive; if not, it is negative. People with a negative group should get negative blood. It also matters in pregnancy.',
      textUr:
          'Rh red cells par ek protein hai. Agar hai to group positive, nahi hai to negative. Negative group walon ko negative blood hi lagna chahiye. Hamal mein bhi is ki ahmiyat hai.'),
  BloodFact('universal',
      title: 'Who is the universal donor?',
      titleUr: 'Universal donor kaun hai?',
      keys: ['universal', 'universal donor', 'universal recipient', 'universal receiver', 'sab ko blood', 'sab ko dena', 'give to everyone', 'donate to everyone', 'har kisi ko'],
      text:
          'O- is the universal donor: its red cells can be given to every group. AB+ is the universal recipient: it can take red cells from every group. Hospitals still match the blood first.',
      textUr:
          'O- universal donor hai: is ke red cells har group ko lag sakte hain. AB+ universal recipient hai: woh har group ke red cells le sakta hai. Phir bhi hospital pehle blood match karta hai.'),
  BloodFact('rare',
      title: 'Which blood group is rare?',
      titleUr: 'Sab se kam blood group kaun sa hai?',
      keys: ['rare', 'rarest', 'rare blood', 'rare group', 'most common', 'common blood group', 'common group', 'sab se kam', 'sab se zyada group', 'nayab', 'kam milne wala'],
      text:
          'AB- is the rarest of the main groups, and all negative groups are hard to find. In Pakistan B+ and O+ are the most common. If your group is negative, your donation is especially needed.',
      textUr:
          'Bunyadi groups mein AB- sab se kam milta hai, aur saare negative group mushkil se milte hain. Pakistan mein B+ aur O+ sab se aam hain. Agar aap ka group negative hai to aap ki donation ki khaas zaroorat hai.'),
  BloodFact('inherit',
      title: 'Can parents and children have different groups?',
      titleUr: 'Maa baap aur bachay ka group alag ho sakta hai?',
      keys: ['inherit', 'inherited', 'parents', 'father', 'mother', 'child group', 'baby group', 'maa baap', 'walid', 'walida', 'bacha ka blood group', 'bacha ka group', 'baap'],
      text:
          'Yes. A child gets one part of the group from each parent, so it can differ from both. Two examples: parents with A and B can have a child of any group, and two O parents have only O children. A blood group alone cannot prove who the parents are.',
      textUr:
          'Ji haan. Bachay ko group ka ek hissa maa se aur ek baap se milta hai, is liye dono se alag ho sakta hai. Misal: A aur B walay maa baap ka bacha kisi bhi group ka ho sakta hai, aur dono O hon to bacha sirf O hota hai. Sirf blood group se rishta sabit nahi hota.'),
  BloodFact('test_group',
      title: 'How do I find out my blood group?',
      titleUr: 'Blood group kaise pata chalega?',
      keys: ['find out my blood group', 'find my blood group', 'check blood group', 'know my blood group', 'blood group test', 'blood group kaise pata', 'blood group kaise maloom', 'blood group kaise check', 'group kaise pata', 'blood group change', 'group badal'],
      text:
          'Any laboratory can tell you with a small, cheap blood test that takes a few minutes. A blood bank also tells you when you donate. Your group stays the same for life; a bone marrow transplant is the rare exception.',
      textUr:
          'Kisi bhi laboratory se chhota aur sasta test karwa lein, chand minute lagte hain. Blood bank bhi donation ke waqt bata deta hai. Group saari zindagi wahi rehta hai, sirf bone marrow transplant ke baad badal sakta hai.'),
  BloodFact('hemoglobin',
      title: 'What is a normal hemoglobin?',
      titleUr: 'Normal hemoglobin kitna hota hai?',
      keys: ['hemoglobin', 'haemoglobin', 'hb', 'hb level', 'normal hemoglobin', 'hemoglobin kitna'],
      text:
          'Hemoglobin is the part of red cells that carries oxygen. Usual values for adults:\n• Men: 13 to 17 g/dl\n• Women: 12 to 15 g/dl\n• In pregnancy: 11 or more\nTo donate you need at least 13 (men) or 12 (women). Below 7 is severe: see a doctor the same day.',
      textUr:
          'Hemoglobin red cells ka woh hissa hai jo oxygen le jata hai. Baron mein aam miqdar:\n• Mard: 13 se 17 g/dl\n• Khawateen: 12 se 15 g/dl\n• Hamal mein: 11 ya zyada\nDonation ke liye mard ka kam az kam 13 aur khatoon ka 12 hona chahiye. 7 se kam ho to usi din doctor ko dikhayein.'),
  BloodFact('raise_hb',
      title: 'How can I raise my hemoglobin?',
      titleUr: 'Hemoglobin kaise barhayein?',
      keys: ['increase hemoglobin', 'raise hemoglobin', 'raise my hemoglobin', 'hemoglobin barhana', 'hemoglobin kaise barh', 'hb barhana', 'increase hb', 'increase blood', 'blood barhana', 'blood kaise barh', 'blood kaise banta', 'blood banana', 'make more blood', 'iron food', 'iron rich', 'food for blood', 'blood ke liye kya khana', 'iron wali'],
      text:
          'Eat food with iron: red meat, liver, chicken, fish, lentils, chickpeas, spinach, dates. Add vitamin C such as lemon or orange, because it helps the body take up iron. Avoid tea and coffee with meals. Take iron tablets only after a test and on a doctor\'s advice. Pregnant women should not eat much liver.',
      textUr:
          'Iron wali ghiza khayein: gosht, kaleji, chicken, machli, daal, chanay, palak, khajoor. Saath vitamin C lein jaise lemon ya malta, is se iron behtar jazb hota hai. Khane ke saath chai aur coffee na piyein. Iron ki goli sirf test ke baad aur doctor ke mashwaray se lein. Hamla khawateen kaleji zyada na khayein.'),
  BloodFact('platelets',
      title: 'What is a normal platelet count?',
      titleUr: 'Normal platelets kitne hote hain?',
      keys: ['platelet', 'platelets', 'platelet count', 'low platelets', 'platelets kam', 'platelets barhana', 'increase platelets', 'thrombocytopenia', 'itp'],
      text:
          'Platelets stop bleeding. Normal is 150,000 to 450,000. They can fall with dengue, some medicines, liver disease or an immune problem called ITP. Below 50,000 bleeding gets easier, and below 10,000 to 20,000 it can be dangerous. No food is proven to raise them quickly; the cause has to be treated. Go to hospital for bleeding gums, small red spots or black stool.',
      textUr:
          'Platelets blood ka behna rokte hain. Normal 150,000 se 450,000 hain. Dengue, kuch dawaiyon, jigar ki bemari ya ITP mein kam ho sakte hain. 50,000 se kam par blood jaldi behta hai, aur 10,000 se 20,000 se kam khatarnak ho sakta hai. Koi ghiza foran barhane ke liye sabit nahi, asal wajah ka ilaj zaroori hai. Masooron se blood, chhotay laal daane ya kaala pakhana ho to hospital jayein.',
      giving:
          'Not while the count is low. With a long-lasting or unexplained low count, not at all.',
      givingUr:
          'Jab tak platelets kam hain, nahi. Agar kami purani ho ya wajah maloom na ho to bilkul nahi.'),
  BloodFact('platelet_donation',
      title: 'What is platelet donation?',
      titleUr: 'Platelets donate kaise hote hain?',
      keys: ['platelet donation', 'platelets donate', 'donate platelets', 'mega unit', 'apheresis', 'plasma donate', 'donate plasma', 'plasma donation', 'platelets dena'],
      text:
          'A machine takes only the platelets and gives the rest of the blood back. It takes 1 to 2 hours. Do not take aspirin for 5 days before. Platelets keep for only about 5 days, so they are always needed, especially for dengue and cancer patients.',
      textUr:
          'Machine sirf platelets leti hai aur baqi blood wapas kar deti hai. 1 se 2 ghante lagte hain. 5 din pehle se aspirin na lein. Platelets sirf taqreeban 5 din rakhe ja sakte hain, is liye hamesha zaroorat rehti hai, khaas kar dengue aur cancer ke mareezon ko.'),
  BloodFact('white_cells',
      title: 'What do white blood cells tell?',
      titleUr: 'White blood cells kya batate hain?',
      keys: ['white blood cells', 'white cells', 'wbc', 'tlc', 'safaid cells', 'low white', 'high white'],
      text:
          'White cells fight infection. Normal is about 4,000 to 11,000. A high count is mostly an infection, but very high counts need more tests. A low count means the body can fight less well. A fever with a very low count is an emergency.',
      textUr:
          'White cells infection se larte hain. Normal taqreeban 4,000 se 11,000 hain. Zyada hon to aksar infection hota hai, lekin bohat zyada hon to mazeed test chahiye. Kam hon to jism kam lar sakta hai. Bohat kam hon aur bukhar ho to foran hospital jayein.'),
  BloodFact('cbc',
      title: 'What does a CBC test show?',
      titleUr: 'CBC test kya batata hai?',
      keys: ['cbc', 'blood test', 'cp test', 'blood cp', 'blood report', 'complete blood count', 'esr'],
      text:
          'A CBC counts the red cells, white cells and platelets and measures hemoglobin. It helps to find anemia, infection, dengue and blood cancer. ESR shows inflammation, but not where it is. Let a doctor read the report together with how you feel.',
      textUr:
          'CBC mein red cells, white cells, platelets aur hemoglobin dekha jata hai. Is se anemia, infection, dengue aur blood cancer pakarne mein madad milti hai. ESR sirf sozish batata hai, jagah nahi. Report doctor ko dikhayein, woh aap ki tabiyat ke saath mila kar dekhte hain.'),

  // ---- giving blood
  BloodFact('who_can',
      title: 'Who can donate blood?',
      titleUr: 'Blood kaun donate kar sakta hai?',
      keys: ['who can donate', 'who can give blood', 'can i donate', 'can i give blood', 'eligible', 'eligibility', 'requirements', 'kaun donate', 'kaun blood dena', 'blood kaun dena', 'blood kaun donate', 'donate kar sakta', 'blood dena sakta', 'who can be a donor', 'donor kaun ban', 'sharait', 'shart'],
      text:
          'You can usually donate if you:\n• are 18 to 65 years old\n• weigh 50 kg or more\n• feel healthy today\n• have a hemoglobin of 13 (men) or 12 (women)\n• gave blood last more than 90 days ago\nThe blood bank checks this before every donation. Ask me about an illness to know its rule.',
      textUr:
          'Aap aam tor par donate kar sakte hain agar:\n• umar 18 se 65 saal hai\n• wazan 50 kilo ya zyada hai\n• aaj tabiyat theek hai\n• hemoglobin 13 (mard) ya 12 (khatoon) hai\n• pichli donation ko 90 din ho chuke hain\nBlood bank har donation se pehle yeh check karta hai. Kisi bemari ka usool jan-na ho to us ka naam likhein.'),
  BloodFact('age',
      title: 'What age can donate blood?',
      titleUr: 'Kis umar mein blood de sakte hain?',
      keys: ['age', 'umar', 'umer', 'how old', 'years old', 'saal ka', 'minimum age', 'old age', 'under 18', 'boorha'],
      text:
          'From 18 to 65 years. Some blood banks take healthy regular donors who are older, if their doctor agrees.',
      textUr:
          '18 se 65 saal tak. Kuch blood bank sehatmand aur baqaida donors ko is ke baad bhi lete hain, agar doctor ijazat de.'),
  BloodFact('weight',
      title: 'What weight do I need to donate?',
      titleUr: 'Donate ke liye wazan kitna hona chahiye?',
      keys: ['weight', 'wazan', 'kg', 'kilo', 'underweight', 'thin', 'patla', 'does donating make you fat', 'mota'],
      text:
          'At least 50 kg for a full 450 ml bag. From 45 kg some blood banks take a smaller 350 ml bag. Donating does not make you gain weight.',
      textUr:
          '450 ml ke poore bag ke liye kam az kam 50 kilo. 45 kilo se kuch blood bank 350 ml ka chhota bag lete hain. Donate karne se wazan nahi barhta.'),
  BloodFact('interval',
      title: 'How often can I donate blood?',
      titleUr: 'Kitne din baad blood de sakte hain?',
      keys: ['how often', 'how many times', 'times a year', 'days between', 'months between', 'interval', 'gap', 'kitna din baad', 'kitna month baad', 'kitna mahina', 'saal mein kitna', 'kitna baar', 'din baad donate'],
      text:
          'This app asks every donor to wait 90 days. WHO advises 12 weeks for men and 16 weeks for women, because women lose iron more easily. The body replaces the liquid in about a day, the red cells in some weeks, and the iron in a few months.',
      textUr:
          'Yeh app har donor ko 90 din intezar karwati hai. WHO mardon ko 12 hafte aur khawateen ko 16 hafte ka mashwara deta hai, kyun ke khawateen mein iron jaldi kam hota hai. Jism pani lagbhag ek din mein, red cells chand hafton mein aur iron kuch mahinon mein poora karta hai.'),
  BloodFact('how_long',
      title: 'How long does a donation take?',
      titleUr: 'Donation mein kitna waqt lagta hai?',
      keys: ['how long does', 'how long', 'how much time', 'kitna waqt', 'kitna time', 'kitna der', 'process', 'procedure', 'tareeqa', 'how much blood is taken', 'how much blood is donated', 'kitna blood lena', 'kitna blood liya', 'kitna ml', 'one bag', 'ek bag', 'one unit', 'ek bottle'],
      text:
          'Taking the blood needs only 8 to 10 minutes. With the form, the check-up and the rest afterwards, plan about 45 minutes. One bag is 350 to 450 ml.',
      textUr:
          'Blood lene mein sirf 8 se 10 minute lagte hain. Form, check-up aur baad ka aaram mila kar 45 minute rakhein. Ek bag 350 se 450 ml ka hota hai.'),
  BloodFact('before',
      title: 'What should I do before donating?',
      titleUr: 'Donate karne se pehle kya karein?',
      keys: ['before donating', 'before donation', 'before donate', 'before giving blood', 'prepare', 'donate karne se pehle', 'donate se pehle', 'blood dena se pehle', 'empty stomach', 'khali pet'],
      text:
          '• Sleep well the night before\n• Eat a normal meal, not a greasy one, 2 to 3 hours before\n• Drink two extra glasses of water\n• Bring your CNIC and tell them about your medicines\nNever donate on an empty stomach.',
      textUr:
          '• Raat ko achi neend lein\n• 2 se 3 ghante pehle aam khana khayein, zyada chiknai wala nahi\n• Do glass pani zyada piyein\n• CNIC saath layein aur apni dawaiyan batayein\nKhali pet kabhi donate na karein.'),
  BloodFact('after',
      title: 'What should I do after donating?',
      titleUr: 'Donate karne ke baad kya karein?',
      keys: ['after donating', 'after donation', 'after donate', 'after giving blood', 'donate karne ke baad', 'donate ke baad', 'blood dena ke baad', 'donor ko kya khana', 'rest after', 'gym', 'exercise', 'kaam kar sakta'],
      text:
          '• Sit for 10 to 15 minutes and have juice and a snack\n• Drink plenty of water today\n• Keep the bandage on for a few hours\n• No heavy lifting, sport or gym for 24 hours\n• If you feel dizzy, lie down with your feet up\nCall the blood bank if you get a fever or the arm swells.',
      textUr:
          '• 10 se 15 minute baithein, juice aur halka khana lein\n• Aaj pani zyada piyein\n• Patti chand ghante lagi rehne dein\n• 24 ghante bhaari wazan, khel ya gym nahi\n• Chakkar aaye to lait kar paon oonchay kar lein\nBukhar ho ya baazu sooj jaye to blood bank ko batayein.'),
  BloodFact('pain',
      title: 'Does donating blood hurt?',
      titleUr: 'Kya blood dene se dard hota hai?',
      keys: ['hurt', 'pain', 'painful', 'dard', 'needle', 'sui', 'scared', 'afraid', 'dar lagta', 'darr'],
      text:
          'You feel a short pinch when the needle goes in, and after that very little. Look away and breathe slowly if needles worry you, and tell the staff: they help first-time donors every day.',
      textUr:
          'Sui lagte waqt halki si chubhan hoti hai, us ke baad taqreeban kuch nahi. Sui se dar lagta ho to doosri taraf dekhein, aahista saans lein aur staff ko bata dein, woh roz naye donors ki madad karte hain.'),
  BloodFact('side_effects',
      title: 'Is donating blood safe?',
      titleUr: 'Kya blood dena mehfooz hai?',
      keys: ['side effect', 'side effects', 'is donating blood safe', 'is it safe', 'is blood donation safe', 'safe to donate', 'nuqsan', 'nuksan', 'mehfooz', 'weakness after', 'kamzori', 'risk of donating', 'harm', 'dizzy', 'chakkar', 'faint', 'behosh'],
      text:
          'Yes, for a healthy adult. Every needle is new and used once, so you cannot catch an infection by giving blood. Some people feel dizzy or tired or get a small bruise; that passes in a day or two. Lasting weakness is not normal: then have your hemoglobin checked.',
      textUr:
          'Ji haan, sehatmand baray insan ke liye. Har sui nayi hoti hai aur ek hi dafa istemal hoti hai, is liye blood dene se koi bemari nahi lagti. Kuch logon ko halka chakkar, thakan ya neel par jata hai jo ek do din mein theek ho jata hai. Kamzori lambi chale to hemoglobin check karwayein.'),
  BloodFact('benefits',
      title: 'What are the benefits of donating?',
      titleUr: 'Blood dene ke kya faide hain?',
      keys: ['benefit', 'benefits', 'advantage', 'faida', 'faide', 'fayda', 'fawaid', 'why donate', 'why should i donate', 'kyun donate', 'kyun dena'],
      text:
          'One donation can be split into red cells, platelets and plasma, so it can help up to three people. You also get a free check of your blood pressure, your hemoglobin and some infections. It is not a treatment for any illness, but it is one of the simplest ways to save a life.',
      textUr:
          'Ek donation red cells, platelets aur plasma mein baant kar teen logon tak ke kaam aa sakti hai. Aap ka BP, hemoglobin aur kuch infections bhi muft check ho jate hain. Yeh kisi bemari ka ilaj nahi, lekin kisi ki jaan bachane ka aasan tareen tareeqa hai.'),
  BloodFact('period',
      title: 'Can I donate during my period?',
      titleUr: 'Kya periods mein blood de sakte hain?',
      keys: ['period', 'periods', 'menstruation', 'menstrual', 'haiz', 'mahwari', 'menses', 'heavy period'],
      text:
          'Yes, if you feel well and your hemoglobin is 12 or more. If the bleeding is heavy or you feel weak, wait until it is over. Periods that are heavy every month can cause anemia, so talk to a doctor.',
      textUr:
          'Ji haan, agar tabiyat theek ho aur hemoglobin 12 ya zyada ho. Agar blood zyada aa raha ho ya kamzori ho to khatam hone tak intezar karein. Har mahine zyada blood aaye to anemia ho sakta hai, doctor se mashwara karein.'),
  BloodFact('pregnancy',
      title: 'Can pregnant women donate blood?',
      titleUr: 'Kya hamal mein blood de sakte hain?',
      keys: ['pregnant', 'pregnancy', 'hamal', 'hamla', 'breastfeeding', 'breast feeding', 'doodh pilane', 'delivery', 'after birth', 'miscarriage'],
      text:
          'No. Not during pregnancy, not while breastfeeding, and not until 6 months after the birth. The mother needs her iron herself. If you are pregnant and need blood, your hospital will arrange matched blood.',
      textUr:
          'Nahi. Hamal mein, doodh pilane ke dauran aur paidaish ke 6 mahine baad tak nahi. Maa ko apne iron ki khud zaroorat hoti hai. Agar hamal mein aap ko blood chahiye to hospital match kar ke lagayega.'),
  BloodFact('rh_pregnancy',
      title: 'Why does Rh matter in pregnancy?',
      titleUr: 'Hamal mein negative group ka kya masla hai?',
      keys: ['rh in pregnancy', 'rh matter in pregnancy', 'negative mother', 'wife negative', 'biwi negative', 'husband positive', 'shohar positive', 'anti d', 'hamal mein negative', 'negative group hamal', 'pregnant negative'],
      text:
          'If the mother is Rh negative and the baby is positive, her body can make antibodies that harm this or the next baby. An anti-D injection prevents it, usually around week 28 and within 72 hours after birth. Tell your doctor early that your group is negative.',
      textUr:
          'Agar maa ka group negative aur bachay ka positive ho to maa ka jism aisi antibodies bana sakta hai jo is ya aglay bachay ko nuqsan dein. Anti-D injection is se bachata hai, aam tor par 28vein hafte aur paidaish ke 72 ghante ke andar. Doctor ko shuru mein hi bata dein ke group negative hai.'),
  BloodFact('medicine',
      title: 'Can I donate while taking medicine?',
      titleUr: 'Kya dawai lete hue blood de sakte hain?',
      keys: ['medicine', 'medicines', 'medication', 'antibiotic', 'antibiotics', 'aspirin', 'painkiller', 'panadol', 'paracetamol', 'dawai', 'dawa', 'dawaiyan', 'tablet', 'goli'],
      text:
          'It depends on the medicine:\n• Antibiotics: wait 14 days after the last dose\n• Aspirin: fine for whole blood, but wait 5 days for platelets\n• Paracetamol: usually fine if you feel well\n• Blood thinners: do not donate\nNever stop a medicine just to donate. Show the blood bank what you take.',
      textUr:
          'Dawai par munhasir hai:\n• Antibiotic: aakhri khuraak ke 14 din baad\n• Aspirin: poore blood ke liye theek, platelets ke liye 5 din intezar\n• Paracetamol: tabiyat theek ho to aam tor par theek\n• Blood patla karne wali dawai: donate na karein\nSirf donate karne ke liye dawai kabhi band na karein. Blood bank ko apni dawaiyan dikhayein.'),
  BloodFact('vaccine',
      title: 'Can I donate after a vaccine?',
      titleUr: 'Vaccine ke baad blood de sakte hain?',
      keys: ['vaccine', 'vaccination', 'vaccinated', 'injection lagwaya', 'teeka'],
      text:
          'After most vaccines, such as flu, tetanus or hepatitis B, wait 48 hours. After live vaccines, such as measles, wait 28 days. After a rabies vaccine because of a bite, wait 12 months. Tell the blood bank which one you had.',
      textUr:
          'Zyada tar vaccines jaise flu, tetanus ya hepatitis B ke baad 48 ghante intezar karein. Live vaccine jaise khasra ke baad 28 din. Janwar ke kaatne par rabies vaccine lagi ho to 12 mahine. Blood bank ko batayein kaun si vaccine lagi hai.'),
  BloodFact('tattoo',
      title: 'Can I donate after a tattoo or piercing?',
      titleUr: 'Tattoo ya piercing ke baad blood de sakte hain?',
      keys: ['tattoo', 'tatoo', 'piercing', 'ear piercing', 'kaan chhidwana', 'hijama', 'cupping', 'acupuncture'],
      text:
          'Wait 12 months after a tattoo, piercing, acupuncture or hijama, because an unclean needle can pass on hepatitis or HIV. Some blood banks accept you earlier if it was done in a licensed place.',
      textUr:
          'Tattoo, piercing, acupuncture ya hijama ke baad 12 mahine intezar karein, kyun ke gandi sui se hepatitis ya HIV lag sakta hai. Agar licensed jagah se hua ho to kuch blood bank pehle bhi le lete hain.'),
  BloodFact('surgery',
      title: 'Can I donate after surgery?',
      titleUr: 'Operation ke baad blood de sakte hain?',
      keys: ['surgery', 'operation', 'dental', 'tooth', 'dentist', 'daant', 'c section', 'stitches', 'endoscopy', 'received blood', 'after transfusion', 'blood lagwaya'],
      text:
          '• Major surgery: wait 12 months\n• Minor surgery: until it has healed and you are active again\n• Tooth cleaning or filling: 24 hours\n• Tooth pulled or root canal: 7 days\n• If you were given blood: 12 months',
      textUr:
          '• Bara operation: 12 mahine\n• Chhota operation: jab tak zakhm bhar na jaye aur aap mamool par na aa jayein\n• Daant ki safai ya filling: 24 ghante\n• Daant nikalwana ya root canal: 7 din\n• Aap ko blood laga ho: 12 mahine'),
  BloodFact('smoking',
      title: 'Can smokers donate blood?',
      titleUr: 'Kya cigarette peene wala blood de sakta hai?',
      keys: ['smoke', 'smoking', 'smoker', 'smokers', 'cigarette', 'cigrate', 'naswar', 'vape', 'shisha', 'alcohol', 'sharab', 'drugs', 'nasha', 'drunk'],
      text:
          'Smokers can donate. Do not smoke for about 2 hours before and after, or you may feel dizzy. Nobody who is drunk or under the influence of drugs can donate that day. Anyone who has ever injected drugs cannot donate.',
      textUr:
          'Cigarette peene walay donate kar sakte hain. Taqreeban 2 ghante pehle aur baad mein na piyein, warna chakkar aa sakta hai. Nashay ki halat mein us din donate nahi kar sakte. Jis ne kabhi nashay ka injection lagaya ho woh donate nahi kar sakta.'),
  BloodFact('fasting',
      title: 'Can I donate while fasting?',
      titleUr: 'Kya rozay mein blood de sakte hain?',
      keys: ['fasting', 'fast', 'ramzan', 'ramadan', 'roza', 'rozay', 'roze', 'iftar', 'sehri'],
      text:
          'It is better to donate after iftar, when you have eaten and had water. On an empty stomach you can get dizzy or faint. For the religious side, ask a scholar you trust.',
      textUr:
          'Behtar hai ke iftar ke baad donate karein, jab khana aur pani le chuke hon. Khali pet chakkar aa sakta hai ya behoshi ho sakti hai. Deeni maslay ke liye kisi mustanad alim se poochein.'),
  BloodFact('tests_on_blood',
      title: 'Is donated blood tested?',
      titleUr: 'Kya donate kiya blood check hota hai?',
      keys: ['donated blood tested', 'is donated blood', 'blood screening', 'screening', 'is blood tested', 'donate kiya blood check', 'blood check hota', 'blood safe to receive', 'safe to receive'],
      text:
          'Yes. Every bag has to be tested for HIV, hepatitis B, hepatitis C, syphilis and malaria, and its group is checked. Always take blood from a registered blood bank or hospital, and ask whether it has been screened.',
      textUr:
          'Ji haan. Har bag ka HIV, hepatitis B, hepatitis C, syphilis aur malaria ka test zaroori hai, aur group bhi check hota hai. Blood hamesha registered blood bank ya hospital se lein aur poochein ke screening hui hai ya nahi.'),
  BloodFact('storage',
      title: 'How long can blood be stored?',
      titleUr: 'Blood kitne din rakha ja sakta hai?',
      keys: ['stored', 'store', 'store blood', 'storage', 'shelf life', 'expire', 'expiry', 'kitna din rakha', 'blood kharab', 'blood kab tak', 'fridge'],
      text:
          'Red cells keep for 35 to 42 days in a special fridge, platelets for about 5 days, and frozen plasma for about a year. That is why new donors are needed all the time.',
      textUr:
          'Red cells khaas fridge mein 35 se 42 din, platelets taqreeban 5 din, aur jama hua plasma lagbhag ek saal rehta hai. Isi liye naye donors ki hamesha zaroorat hoti hai.'),
  BloodFact('transfusion',
      title: 'What happens in a blood transfusion?',
      titleUr: 'Blood lagte waqt kya hota hai?',
      keys: ['transfusion', 'blood transfusion', 'blood lagte', 'blood lagana', 'blood charhana', 'blood chadhana', 'cross match', 'crossmatch', 'wrong blood', 'ghalat blood', 'galat blood', 'transfusion reaction', 'reaction'],
      text:
          'The hospital checks the group and does a cross-match, then gives the blood through a drip over 2 to 4 hours. Call the nurse at once if the patient gets fever, shivering, itching, back or chest pain or trouble breathing. The drip must then be stopped immediately.',
      textUr:
          'Hospital pehle group check aur cross-match karta hai, phir drip se 2 se 4 ghante mein blood lagta hai. Agar mareez ko bukhar, kapkapi, kharish, kamar ya seenay mein dard ya saans mein takleef ho to foran nurse ko bulayein. Drip usi waqt band honi chahiye.'),
  BloodFact('sell',
      title: 'Can blood be bought or sold?',
      titleUr: 'Kya blood bechna theek hai?',
      keys: ['sell', 'sold', 'buy blood', 'bought', 'price', 'pay', 'paid', 'money', 'paise', 'paisay', 'bechna', 'khareedna', 'qeemat', 'free of cost', 'muft'],
      text:
          'Blood is a gift. Do not pay a donor and do not sell blood: paid donors may hide an illness, which makes it less safe. A blood bank may charge for the tests and the bag. If someone in the app asks you for money, do not pay, and write to the Help center.',
      textUr:
          'Blood ek tohfa hai. Donor ko paise na dein aur blood na bechein: paise ke liye dene wala bemari chhupa sakta hai, jis se khatra barhta hai. Blood bank test aur bag ki fees le sakta hai. App mein koi paise maange to na dein aur Help center ko likhein.'),

  // ---- emergencies
  BloodFact('bleeding',
      title: 'How do I stop heavy bleeding?',
      titleUr: 'Zyada blood beh raha ho to kya karein?',
      keys: ['heavy bleeding', 'stop bleeding', 'bleeding', 'blood beh', 'blood behna', 'blood nahi ruk', 'blood rokna', 'accident', 'wound', 'zakhm', 'chot', 'cut'],
      text:
          'Call 1122 now if it is heavy.\n1. Press hard on the wound with a clean cloth and do not let go\n2. If it soaks through, put more cloth on top; do not remove the first one\n3. Lay the person down and keep them warm\n4. Do not pull out anything stuck in the wound\n5. Give nothing to eat or drink',
      textUr:
          'Blood zyada ho to abhi 1122 par call karein.\n1. Saaf kapre se zakhm ko zor se dabayein aur chhorein nahi\n2. Kapra bhar jaye to upar aur kapra rakhein, pehla na hatayein\n3. Mareez ko litayein aur garam rakhein\n4. Zakhm mein kuch phansa ho to na nikalein\n5. Khane peene ko kuch na dein'),
  BloodFact('nosebleed',
      title: 'What helps against a nosebleed?',
      titleUr: 'Naak se blood aaye to kya karein?',
      keys: ['nosebleed', 'nose bleed', 'nose bleeding', 'nakseer', 'naak se blood', 'naak'],
      text:
          'Sit up, lean forward and pinch the soft part of the nose for 10 to 15 minutes without letting go. Do not tilt the head back. Go to a hospital if it lasts more than 30 minutes, follows a head injury, or you take blood thinners.',
      textUr:
          'Seedha baith kar aage jhukein aur naak ka naram hissa 10 se 15 minute lagataar dabayein. Sar peeche na karein. 30 minute se zyada chale, sar par chot ke baad ho, ya aap blood patla karne wali dawai lete hon to hospital jayein.'),
  BloodFact('blood_outside',
      title: 'Blood in urine, stool, cough or vomit?',
      titleUr: 'Peshab, pakhana, khansi ya ulti mein blood?',
      keys: ['blood in urine', 'blood in stool', 'blood in vomit', 'blood in cough', 'coughing blood', 'vomiting blood', 'peshab mein blood', 'pakhana mein blood', 'ulti mein blood', 'khansi mein blood', 'potty mein blood', 'black stool', 'blood ki ulti', 'piles', 'bawaseer'],
      text:
          'This always needs a doctor, even if it happens once. Causes range from piles, stones or an infection to serious illness. Go to the emergency department now if there is a lot of blood, the vomit or stool is black, or the person is dizzy or weak.',
      textUr:
          'Is mein doctor ko dikhana zaroori hai, chahe ek hi dafa ho. Wajah bawaseer, pathri ya infection se le kar serious bemari tak ho sakti hai. Blood zyada ho, ulti ya pakhana kaala ho, ya chakkar aur kamzori ho to abhi emergency jayein.'),
  BloodFact('emergency',
      title: 'I need blood urgently. What do I do?',
      titleUr: 'Foran blood chahiye, kya karein?',
      keys: ['need blood urgently', 'urgent', 'urgently', 'emergency', 'foran', 'fori', 'jaldi blood', 'ambulance', '1122'],
      text:
          'If a life is in danger, call 1122 and tell the hospital: it can give O- blood while the group is being checked. In the app, open Home and tap Emergency, or choose the group and tap Request blood. Also ask the nearest blood bank under "Blood banks" on Home.',
      textUr:
          'Jaan ko khatra ho to 1122 par call karein aur hospital ko batayein: group check hone tak woh O- blood laga sakte hain. App mein Home par Emergency dabayein, ya group chun kar Request blood dabayein. Home par "Blood banks" se qareebi blood bank se bhi poochein.'),

  // ---- illnesses of the blood
  BloodFact('blood_diseases',
      title: 'Which diseases affect the blood?',
      titleUr: 'Blood ki kaun kaun si bemariyan hain?',
      keys: ['blood disease', 'blood diseases', 'disease of blood', 'diseases of blood', 'diseases affect the blood', 'disease affect the blood', 'blood disorder', 'blood ki disease', 'blood ki kaun kaun', 'blood problem'],
      text:
          'The most common ones:\n• Anemia: too little hemoglobin\n• Thalassemia and sickle cell: inherited\n• Hemophilia: blood does not clot\n• Low platelets\n• Leukemia: blood cancer\n• Blood clots\nWrite the name of one to read more.',
      textUr:
          'Sab se aam:\n• Anemia: hemoglobin kam\n• Thalassemia aur sickle cell: khandani\n• Hemophilia: blood jamta nahi\n• Platelets ki kami\n• Leukemia: blood cancer\n• Blood clot\nTafseel ke liye kisi ek ka naam likhein.'),
  BloodFact('blood_borne',
      title: 'Which diseases spread through blood?',
      titleUr: 'Blood se kaun si bemariyan phailti hain?',
      keys: ['spread through blood', 'spread by blood', 'transmitted', 'blood borne', 'blood se phailna', 'blood se kaun si', 'blood se lagne', 'catch disease', 'phailti'],
      text:
          'Mainly hepatitis B, hepatitis C, HIV, syphilis and malaria. They pass through used needles, unscreened blood, unprotected sex, and from mother to baby. Insist on a new syringe and screened blood. Shaking hands or eating together does not spread hepatitis B, C or HIV.',
      textUr:
          'Zyada tar hepatitis B, hepatitis C, HIV, syphilis aur malaria. Yeh istemal shuda sui, baghair test ka blood, ghair mehfooz jinsi taluq aur maa se bachay ko lagti hain. Hamesha nayi syringe aur screening wala blood maangein. Haath milane ya saath khane se hepatitis B, C ya HIV nahi phailta.'),
  BloodFact('anemia',
      title: 'What is anemia?',
      titleUr: 'Anemia (blood ki kami) kya hai?',
      keys: ['anemia', 'anaemia', 'anemic', 'blood ki kami', 'blood kam', 'low hemoglobin', 'hemoglobin kam', 'hb kam', 'low hb', 'low blood count', 'iron deficiency', 'iron ki kami', 'low iron', 'iron kam', 'b12', 'pale'],
      text:
          'Anemia means too little hemoglobin, so the body gets less oxygen. Signs are tiredness, pale skin, dizziness, a fast heartbeat and breathlessness. The usual cause is too little iron, but also heavy periods, worms, lack of B12 or thalassemia. A CBC and an iron test find the cause, and the treatment depends on it.',
      textUr:
          'Anemia ka matlab hai hemoglobin kam hona, is se jism ko oxygen kam milti hai. Nishaniyan: thakan, rang peela, chakkar, dil ki tez dharkan, saans phoolna. Aam wajah iron ki kami hai, lekin zyada periods, pait ke keeray, B12 ki kami ya thalassemia bhi ho sakti hai. CBC aur iron test se wajah pata chalti hai, ilaj usi par hota hai.',
      giving:
          'Not while your hemoglobin is below 13 (men) or 12 (women). After treatment and full recovery you can.',
      givingUr:
          'Jab tak hemoglobin 13 (mard) ya 12 (khatoon) se kam hai, nahi. Ilaj aur mukammal sehat ke baad de sakte hain.'),
  BloodFact('thalassemia',
      title: 'What is thalassemia?',
      titleUr: 'Thalassemia kya hai?',
      keys: ['thalassemia', 'thalassaemia', 'thalasemia', 'thalesemia', 'thalassemia minor', 'thalassemia major', 'cousin marriage'],
      text:
          'Thalassemia is inherited: the body cannot make enough healthy hemoglobin.\n• Minor (carrier): usually healthy, perhaps slightly anemic\n• Major: needs blood every 2 to 4 weeks for life, and medicine to remove extra iron. A bone marrow transplant can cure some patients.\nIf both parents are carriers, each child has a 1 in 4 chance of the major form. A test (Hb electrophoresis) before marriage can prevent this.',
      textUr:
          'Thalassemia khandani bemari hai: jism theek hemoglobin poora nahi bana pata.\n• Minor (carrier): aam tor par sehatmand, thori si blood ki kami\n• Major: saari zindagi har 2 se 4 hafte baad blood lagta hai, aur zyada iron nikalne ki dawai. Kuch mareez bone marrow transplant se theek ho jate hain.\nAgar maa baap dono minor hon to har bachay mein major ka 4 mein se 1 imkan hai. Shaadi se pehle Hb electrophoresis test se is se bacha ja sakta hai.',
      giving:
          'With thalassemia minor yes, if you feel well and your hemoglobin is high enough. With thalassemia major no.',
      givingUr:
          'Thalassemia minor walay de sakte hain agar tabiyat theek ho aur hemoglobin poora ho. Thalassemia major walay nahi.'),
  BloodFact('sickle',
      title: 'What is sickle cell disease?',
      titleUr: 'Sickle cell kya hai?',
      keys: ['sickle', 'sickle cell', 'sickle cell disease'],
      text:
          'In this inherited disease the red cells become hard and curved like a sickle. They block small vessels, which causes strong pain, anemia and infections. Treatment includes plenty of water, medicine such as hydroxyurea and sometimes blood. Sudden chest pain, fever or weakness on one side needs a hospital at once.',
      textUr:
          'Is khandani bemari mein red cells sakht aur daranti jaise teray ho jate hain. Yeh chhoti ragon ko band karte hain, jis se shadeed dard, anemia aur infection hota hai. Ilaj mein zyada pani, hydroxyurea jaisi dawai aur kabhi blood lagana shamil hai. Achanak seenay ka dard, bukhar ya jism ke ek taraf kamzori ho to foran hospital jayein.',
      giving: 'Carriers (sickle trait) can, with enough hemoglobin. People with the disease cannot.',
      givingUr:
          'Carrier (sickle trait) hemoglobin poora ho to de sakte hain. Jinhein bemari hai woh nahi.'),
  BloodFact('hemophilia',
      title: 'What is hemophilia?',
      titleUr: 'Hemophilia kya hai?',
      keys: ['hemophilia', 'haemophilia', 'hemofilia', 'clotting', 'blood nahi jamta', 'blood jamta nahi', 'factor 8', 'factor viii'],
      text:
          'Hemophilia is inherited, mostly in boys: the blood lacks a clotting factor, so bleeding lasts long and joints can swell. It is treated by injecting the missing factor. Avoid aspirin and ibuprofen. A blow to the head is an emergency even without a wound.',
      textUr:
          'Hemophilia khandani hai aur zyada tar larkon mein hoti hai: blood jamane wala factor kam hota hai, is liye blood der tak behta hai aur jor sooj sakte hain. Ilaj mein wahi factor injection se diya jata hai. Aspirin aur ibuprofen se bachein. Sar par chot lage to zakhm na ho tab bhi emergency hai.',
      giving: 'No. Carriers with normal clotting may be accepted.',
      givingUr: 'Nahi. Carrier jin ka blood normal jamta ho, unhein liya ja sakta hai.'),
  BloodFact('leukemia',
      title: 'What is leukemia (blood cancer)?',
      titleUr: 'Blood cancer (leukemia) kya hai?',
      keys: ['leukemia', 'leukaemia', 'lukemia', 'blood cancer', 'lymphoma', 'myeloma'],
      text:
          'In leukemia the bone marrow makes abnormal white cells that crowd out the healthy ones. Signs are tiredness, fever that keeps coming back, easy bruising, bleeding, weight loss and swollen glands. These can also have harmless causes, so a CBC is the first step. Treatment is chemotherapy, targeted medicine or a transplant, and many patients recover, children especially.',
      textUr:
          'Leukemia mein bone marrow kharab white cells banane lagta hai jo sehatmand cells ki jagah le lete hain. Nishaniyan: thakan, baar baar bukhar, asani se neel parna, blood behna, wazan kam hona, gilti soojna. In ki wajah mamooli bhi ho sakti hai, is liye pehla qadam CBC hai. Ilaj chemotherapy, khaas dawaiyan ya transplant hai, aur bohat se mareez theek ho jate hain, khaas kar bachay.',
      giving: 'No, also not after recovery.',
      givingUr: 'Nahi, theek hone ke baad bhi nahi.'),
  BloodFact('aplastic',
      title: 'What is aplastic anemia?',
      titleUr: 'Aplastic anemia kya hai?',
      keys: ['aplastic', 'aplastic anemia', 'bone marrow', 'bone marrow failure', 'transplant'],
      text:
          'The bone marrow, where blood is made, stops making enough red cells, white cells and platelets. It leads to tiredness, infections and bleeding. A specialist treats it with blood, medicine for the immune system or a bone marrow transplant, best from a brother or sister.',
      textUr:
          'Bone marrow, jahan blood banta hai, red cells, white cells aur platelets poore nahi banata. Is se thakan, infection aur bleeding hoti hai. Specialist blood, immune system ki dawai ya bone marrow transplant se ilaj karta hai, behtar hai ke behan ya bhai se ho.',
      giving: 'No.',
      givingUr: 'Nahi.'),
  BloodFact('g6pd',
      title: 'What is G6PD deficiency?',
      titleUr: 'G6PD ki kami kya hai?',
      keys: ['g6pd', 'favism'],
      text:
          'An inherited lack of an enzyme that protects red cells. Most people feel fine, but some medicines, fava beans or infections can break the red cells down and cause jaundice and dark urine. Tell every doctor about it before taking a new medicine.',
      textUr:
          'Khandani taur par us enzyme ki kami jo red cells ko bachata hai. Zyada tar log theek rehte hain, lekin kuch dawaiyan, fava beans (baqla) ya infection red cells tor sakte hain, jis se yarqan aur gehra peshab hota hai. Nayi dawai se pehle har doctor ko batayein.',
      giving: 'Yes, if your red cells have never broken down because of it.',
      givingUr: 'Ji haan, agar is ki wajah se red cells kabhi na toote hon.'),
  BloodFact('clot',
      title: 'What is a blood clot?',
      titleUr: 'Blood clot kya hai?',
      keys: ['clot', 'blood clot', 'dvt', 'thrombosis', 'embolism', 'blood jam', 'blood jamna', 'blood gaarha', 'thick blood', 'polycythemia', 'high hemoglobin', 'hemoglobin zyada'],
      text:
          'A clot can block a vessel, often in the leg: one leg swells, hurts and feels warm. If it moves to the lungs, it causes sudden breathlessness and chest pain: call 1122. Long sitting, surgery, pregnancy, smoking and very thick blood raise the risk. Doctors treat it with blood thinners.',
      textUr:
          'Clot rag ko band kar sakta hai, aksar taang mein: ek taang sooj jati hai, dard hota hai aur garam lagti hai. Phephron mein chala jaye to achanak saans phoolti hai aur seenay mein dard hota hai: 1122 par call karein. Zyada baithna, operation, hamal, cigarette aur gaarha blood khatra barhate hain. Doctor blood patla karne ki dawai dete hain.',
      giving: 'Not while you take blood thinners. After that, ask the blood bank.',
      givingUr:
          'Jab tak blood patla karne wali dawai chal rahi hai, nahi. Us ke baad blood bank se poochein.'),
  BloodFact('thinners',
      title: 'What do blood thinners do?',
      titleUr: 'Blood patla karne wali dawai kya karti hai?',
      keys: ['blood thinner', 'blood thinners', 'warfarin', 'heparin', 'blood patla', 'loprin', 'rivaroxaban', 'clopidogrel'],
      text:
          'They stop clots, which protects against stroke and heart attack, but you bleed more easily. Take them at the same time every day and never stop on your own. Get help for a blow to the head, black stool or bleeding that does not stop.',
      textUr:
          'Yeh blood ko jamne se rokti hain aur stroke aur heart attack se bachati hain, lekin blood asani se behta hai. Roz ek hi waqt par lein aur khud se band na karein. Sar par chot, kaala pakhana ya na rukne wala blood ho to foran dikhayein.',
      giving: 'No, not while you take them.',
      givingUr: 'Nahi, jab tak yeh dawai chal rahi hai.'),

  // ---- infections
  BloodFact('dengue',
      title: 'What is dengue?',
      titleUr: 'Dengue kya hai?',
      keys: ['dengue', 'dengu', 'dangue', 'denge', 'chikungunya'],
      text:
          'Dengue comes from a mosquito bite. Signs are high fever, strong headache, pain behind the eyes, body pain and a rash, and platelets can fall. Rest, drink a lot and take only paracetamol. Do not take aspirin or ibuprofen: they increase bleeding.\nGo to hospital at once for strong belly pain, constant vomiting, bleeding gums or nose, fast breathing or restlessness, even if the fever has gone.',
      textUr:
          'Dengue machhar ke kaatne se hota hai. Nishaniyan: tez bukhar, shadeed sar dard, aankhon ke peeche dard, jism dard aur daane, aur platelets gir sakte hain. Aaram karein, pani zyada piyein aur sirf paracetamol lein. Aspirin ya ibuprofen na lein, in se bleeding barhti hai.\nPait mein shadeed dard, baar baar ulti, masooron ya naak se blood, tez saans ya bechaini ho to foran hospital jayein, chahe bukhar utar gaya ho.',
      giving: 'Wait 6 months after full recovery.',
      givingUr: 'Mukammal sehat ke 6 mahine baad.'),
  BloodFact('malaria',
      title: 'What is malaria?',
      titleUr: 'Malaria kya hai?',
      keys: ['malaria', 'maleria', 'plasmodium'],
      text:
          'Malaria comes from a mosquito bite and attacks the red cells. Fever comes with shivering and sweating, often again and again, and it can cause anemia. A blood test shows it, and medicine cures it when it starts early. Confusion, yellow eyes or trouble breathing is an emergency.',
      textUr:
          'Malaria machhar ke kaatne se hota hai aur red cells par hamla karta hai. Bukhar kapkapi aur paseenay ke saath baar baar aata hai, aur blood ki kami ho sakti hai. Blood test se pata chalta hai aur waqt par dawai se theek ho jata hai. Behki baatein, peeli aankhein ya saans ki takleef ho to emergency hai.',
      giving: 'Wait 6 months after treatment and full recovery.',
      givingUr: 'Ilaj aur mukammal sehat ke 6 mahine baad.'),
  BloodFact('typhoid',
      title: 'What is typhoid?',
      titleUr: 'Typhoid kya hai?',
      keys: ['typhoid', 'tifoid', 'typhoid fever', 'salmonella'],
      text:
          'Typhoid spreads through dirty food and water. The fever rises over days, with weakness, belly pain and a poor appetite. A blood culture is the best test. It needs the right antibiotic for the full time, because resistant typhoid is common in Pakistan. Drink clean water; there is also a vaccine.',
      textUr:
          'Typhoid gande khane aur pani se phailta hai. Bukhar kai din mein barhta hai, saath kamzori, pait dard aur bhook ki kami. Sab se acha test blood culture hai. Sahi antibiotic poori muddat lena zaroori hai, kyun ke Pakistan mein aisa typhoid aam hai jis par kai dawaiyan asar nahi karti. Saaf pani piyein, vaccine bhi maujood hai.',
      giving: 'Wait 28 days after you have fully recovered and finished the medicine.',
      givingUr: 'Mukammal sehat aur dawai khatam hone ke 28 din baad.'),
  BloodFact('hepatitis',
      title: 'What is hepatitis?',
      titleUr: 'Hepatitis (kaala yarqan) kya hai?',
      keys: ['hepatitis', 'hepatitus', 'hepatits', 'hepatitis b', 'hepatitis c', 'hepatitis a', 'kaala yarqan', 'kala yarkan', 'kala yarqan', 'hbv', 'hcv', 'hbsag'],
      text:
          'Hepatitis is an inflammation of the liver.\n• A and E come from dirty food or water and mostly heal alone\n• B and C pass through blood and used needles and can damage the liver for years without signs\nC can now be cured with tablets in about 3 months. B can be controlled, and a vaccine prevents it. A simple blood test shows both.',
      textUr:
          'Hepatitis jigar ki sozish hai.\n• A aur E gande khane ya pani se hota hai aur zyada tar khud theek ho jata hai\n• B aur C blood aur istemal shuda sui se lagta hai aur saalon tak baghair nishani jigar kharab kar sakta hai\nC ab goliyon se taqreeban 3 mahine mein theek ho jata hai. B control ho jata hai aur us ki vaccine maujood hai. Dono ka pata aam blood test se chalta hai.',
      giving:
          'Hepatitis C, now or in the past: never. Hepatitis B: not while you have it; afterwards only if special tests are clear. Hepatitis A or E: 12 months after full recovery.',
      givingUr:
          'Hepatitis C, abhi ho ya pehle hua ho: kabhi nahi. Hepatitis B: jab tak hai nahi, baad mein sirf khaas test saaf hon to. Hepatitis A ya E: mukammal sehat ke 12 mahine baad.'),
  BloodFact('jaundice',
      title: 'What is jaundice?',
      titleUr: 'Yarqan (jaundice) kya hai?',
      keys: ['jaundice', 'yarqan', 'yarkan', 'yarqaan', 'peelia', 'yellow eyes', 'peeli aankh', 'bilirubin', 'newborn jaundice'],
      text:
          'Jaundice is a sign, not an illness: the eyes and skin turn yellow because bilirubin builds up. Causes are hepatitis, gallstones, or red cells breaking down. An adult needs blood tests to find the cause. Many newborns have it mildly, but on the first day, or if the baby does not drink, see a doctor at once.',
      textUr:
          'Yarqan khud bemari nahi, nishani hai: bilirubin barhne se aankhein aur jild peeli ho jati hai. Wajah hepatitis, pittay ki pathri ya red cells ka tootna ho sakti hai. Baron mein wajah jan-ne ke liye blood test zaroori hai. Naye bachon mein halka yarqan aam hai, lekin pehle din ho ya bacha doodh na piye to foran doctor ko dikhayein.',
      giving:
          'It depends on the cause. After jaundice from hepatitis A or E, or if the cause is not known, wait 12 months.',
      givingUr:
          'Wajah par munhasir hai. Hepatitis A ya E se hua ho, ya wajah maloom na ho, to 12 mahine intezar karein.'),
  BloodFact('hiv',
      title: 'What is HIV?',
      titleUr: 'HIV (AIDS) kya hai?',
      keys: ['hiv', 'aids', 'hiv aids', 'hiv positive', 'positive test for hiv'],
      text:
          'HIV weakens the body\'s defenses. It passes through unprotected sex, used needles, unscreened blood, and from mother to baby, but not by touching, eating together or mosquito bites. Daily tablets keep people healthy for decades. In Pakistan testing and treatment are free at government HIV centers. After a needle injury, go within 72 hours for preventive medicine.',
      textUr:
          'HIV jism ki quwwat-e-mudafiat kam karta hai. Ghair mehfooz jinsi taluq, istemal shuda sui, baghair test ka blood aur maa se bachay ko lagta hai. Chhoone, saath khane ya machhar se nahi lagta. Roz ki dawai se log saalon sehatmand rehte hain. Pakistan mein sarkari HIV centers par test aur ilaj muft hai. Istemal shuda sui chubh jaye to 72 ghante ke andar bachao ki dawai lein.',
      giving:
          'No, never. If you think you may have been exposed, do not donate to get tested: go to a testing center.',
      givingUr:
          'Nahi, kabhi nahi. Agar shak ho to test ki khatir donate na karein, testing center jayein.'),
  BloodFact('syphilis',
      title: 'What is syphilis?',
      titleUr: 'Syphilis kya hai?',
      keys: ['syphilis', 'vdrl', 'aatshak', 'gonorrhea', 'gonorrhoea', 'std'],
      text:
          'Syphilis is an infection passed on by sex, and from mother to baby. It starts with a painless sore, then a rash, and untreated it can harm the heart and brain years later. A blood test finds it and penicillin cures it. The partner needs treatment too.',
      textUr:
          'Syphilis jinsi taluq se aur maa se bachay ko lagne wala infection hai. Pehle baghair dard ka zakhm, phir daane hote hain, aur ilaj na ho to saalon baad dil aur dimagh ko nuqsan de sakta hai. Blood test se pata chalta hai aur penicillin se theek ho jata hai. Saathi ka ilaj bhi zaroori hai.',
      giving: 'No, not even after treatment.',
      givingUr: 'Nahi, ilaj ke baad bhi nahi.'),
  BloodFact('tb',
      title: 'What is tuberculosis (TB)?',
      titleUr: 'TB kya hai?',
      keys: ['tb', 'tuberculosis', 't b', 'tibi'],
      text:
          'TB mostly affects the lungs: a cough for more than 2 weeks, fever in the evening, night sweats and weight loss. It spreads through the air. It is curable with 6 months of medicine, free at government centers. Stopping early makes it resistant.',
      textUr:
          'TB zyada tar phephron mein hoti hai: 2 hafte se zyada khansi, shaam ko bukhar, raat ko paseena aur wazan kam hona. Hawa se phailti hai. 6 mahine ki dawai se theek ho jati hai, jo sarkari centers par muft hai. Dawai beech mein chhorne se bemari sakht ho jati hai.',
      giving: 'Wait 2 years after a doctor has confirmed that you are cured.',
      givingUr: 'Doctor ke mukammal theek qarar dene ke 2 saal baad.'),
  BloodFact('sepsis',
      title: 'What is a blood infection (sepsis)?',
      titleUr: 'Blood infection (sepsis) kya hai?',
      keys: ['sepsis', 'blood infection', 'infection in blood', 'blood mein infection', 'septicemia', 'blood poisoning'],
      text:
          'In sepsis the body reacts so strongly to an infection that its own organs are harmed. Signs are fever or a very low temperature, fast breathing, a fast heartbeat, confusion and cold skin. This is an emergency: every hour counts. Call 1122 or go to a hospital now.',
      textUr:
          'Sepsis mein infection ke khilaf jism itna sakht radd-e-amal deta hai ke apne aaza ko nuqsan hota hai. Nishaniyan: bukhar ya bohat thanda jism, tez saans, tez dharkan, behki baatein, thandi jild. Yeh emergency hai, har ghanta qeemti hai. 1122 par call karein ya abhi hospital jayein.',
      giving: 'Not until you have fully recovered; then ask the blood bank how long to wait.',
      givingUr:
          'Mukammal sehat tak nahi. Us ke baad blood bank se poochein ke kitna intezar karna hai.'),
  BloodFact('flu',
      title: 'Can I donate with a fever or cold?',
      titleUr: 'Bukhar ya zukam mein blood de sakte hain?',
      keys: ['fever', 'flu', 'cold', 'cough', 'sore throat', 'bukhar', 'zukam', 'nazla', 'khansi', 'gala kharab', 'diarrhea', 'diarrhoea', 'dast', 'loose motion', 'infection'],
      text:
          'A cold or flu usually passes with rest, fluids and paracetamol. See a doctor if a fever lasts more than 3 days, is very high, or comes with a rash, breathlessness or a stiff neck.',
      textUr:
          'Zukam ya flu aam tor par aaram, pani aur paracetamol se theek ho jata hai. Bukhar 3 din se zyada rahe, bohat tez ho, ya saath daane, saans ki takleef ya gardan akarna ho to doctor ko dikhayein.',
      giving:
          'Wait 14 days after you are fully well again and have finished any medicine.',
      givingUr: 'Mukammal theek hone aur dawai khatam hone ke 14 din baad.'),
  BloodFact('covid',
      title: 'Can I donate after COVID-19?',
      titleUr: 'COVID ke baad blood de sakte hain?',
      keys: ['covid', 'corona', 'coronavirus', 'covid 19', 'karona'],
      text:
          'COVID-19 mostly feels like flu: fever, cough, tiredness, loss of smell. Older people and those with other illnesses should see a doctor early. Trouble breathing is an emergency.',
      textUr:
          'COVID-19 zyada tar flu jaisa hota hai: bukhar, khansi, thakan, khushboo na aana. Buzurg aur doosri bemariyon walay jaldi doctor ko dikhayein. Saans mein takleef ho to emergency hai.',
      giving:
          'This app asks whether you had it in the last 28 days. Wait 28 days after you are fully well.',
      givingUr:
          'Yeh app poochti hai ke pichle 28 din mein COVID to nahi hua. Mukammal theek hone ke 28 din baad donate karein.'),

  // ---- other illnesses people ask about
  BloodFact('diabetes',
      title: 'What is diabetes (sugar)?',
      titleUr: 'Sugar (diabetes) kya hai?',
      keys: ['diabetes', 'diabetic', 'sugar', 'shugar', 'blood sugar', 'insulin', 'glucose', 'hba1c', 'zyabetes', 'normal sugar', 'low sugar', 'high sugar'],
      text:
          'In diabetes there is too much sugar in the blood. Usual values:\n• Fasting: 70 to 99 normal, 126 or more is diabetes\n• 2 hours after eating: below 140 normal\n• HbA1c: below 5.7 normal, 6.5 or more is diabetes\nThirst, passing a lot of urine, tiredness and slow healing are signs. Below 70 with sweating and shaking: take sugar or juice at once.',
      textUr:
          'Sugar mein blood ke andar glucose zyada ho jata hai. Aam miqdar:\n• Khali pet: 70 se 99 normal, 126 ya zyada sugar hai\n• Khane ke 2 ghante baad: 140 se kam normal\n• HbA1c: 5.7 se kam normal, 6.5 ya zyada sugar hai\nZyada pyaas, baar baar peshab, thakan aur zakhm der se bharna nishaniyan hain. 70 se kam ho aur paseena ya kapkapi ho to foran cheeni ya juice lein.',
      giving:
          'WHO allows it if sugar is controlled by diet or tablets and nothing else is wrong, but not with insulin. In this app, people who answer yes to diabetes get an account that can only receive blood.',
      givingUr:
          'WHO ke mutabiq agar sugar parhez ya goliyon se control ho aur koi aur masla na ho to de sakte hain, insulin lene walay nahi. Is app mein diabetes par "Yes" likhne walon ka account sirf blood lene wala banta hai.'),
  BloodFact('high_bp',
      title: 'What is high blood pressure?',
      titleUr: 'High blood pressure kya hai?',
      keys: ['blood pressure', 'high blood pressure', 'bp', 'b p', 'high bp', 'hypertension', 'normal bp', 'bp high', 'bp zyada', 'bp kitna'],
      text:
          'Normal is around 120/80. Again and again 140/90 or more is high. It often has no signs but harms the heart, brain and kidneys. Eat less salt, walk every day, do not smoke, and take your tablets daily. Above 180/120 with chest pain, a strong headache or weakness: call 1122.',
      textUr:
          'Normal taqreeban 120/80 hai. Baar baar 140/90 ya zyada ho to high hai. Aksar koi nishani nahi hoti lekin dil, dimagh aur gurday ko nuqsan hota hai. Namak kam karein, roz chalein, cigarette na piyein aur dawai roz lein. 180/120 se upar ho aur seenay mein dard, shadeed sar dard ya kamzori ho to 1122 par call karein.',
      giving:
          'Yes, if it is stable and controlled. Wait 28 days after starting or changing a tablet. Not if it has damaged the heart or kidneys.',
      givingUr:
          'Ji haan, agar control mein ho. Nayi dawai shuru ya tabdeel ki ho to BP theek hone ke 28 din baad. Dil ya gurday par asar ho chuka ho to nahi.'),
  BloodFact('low_bp',
      title: 'What is low blood pressure?',
      titleUr: 'Low blood pressure kya hai?',
      keys: ['low blood pressure', 'low bp', 'bp low', 'bp kam', 'hypotension', 'blood pressure low', 'blood pressure kam'],
      text:
          'Below about 90/60 is low. Many healthy people have it without trouble. If you feel dizzy, lie down with your feet up, drink water and stand up slowly. If it comes with bleeding, fever, chest pain or fainting, go to a hospital.',
      textUr:
          'Taqreeban 90/60 se kam low hota hai. Bohat se sehatmand log is ke saath theek rehte hain. Chakkar aaye to lait kar paon oonchay karein, pani piyein aur aahista uthein. Saath blood beh raha ho, bukhar, seenay mein dard ya behoshi ho to hospital jayein.',
      giving: 'Not on a day when it is low or you feel dizzy, because it drops further.',
      givingUr: 'Jis din BP kam ho ya chakkar aa rahe hon us din nahi, kyun ke BP aur girta hai.'),
  BloodFact('heart',
      title: 'Heart disease and donating blood',
      titleUr: 'Dil ki bemari aur blood dena',
      keys: ['heart', 'heart disease', 'heart attack', 'heart patient', 'dil', 'dil ki disease', 'dil ka mareez', 'chest pain', 'seenay mein dard', 'stroke', 'falij', 'cholesterol'],
      text:
          'Chest pressure or pain that spreads to the arm or jaw, sweating and breathlessness can be a heart attack. A drooping face, a weak arm or unclear speech can be a stroke. Call 1122 at once for either. Less salt and fat, daily walking, no smoking and good blood pressure protect the heart.',
      textUr:
          'Seenay mein dabao ya dard jo baazu ya jabray tak jaye, paseena aur saans phoolna heart attack ho sakta hai. Chehra tera hona, baazu ki kamzori ya zaban larkharana falij (stroke) ho sakta hai. Dono mein foran 1122 par call karein. Kam namak aur chiknai, roz chalna, cigarette na peena aur theek BP dil ko bachate hain.',
      giving: 'No. In this app, people with heart or lung problems can only receive blood.',
      givingUr: 'Nahi. Is app mein dil ya phephron ke maslay walay sirf blood le sakte hain.'),
  BloodFact('cancer',
      title: 'Cancer and donating blood',
      titleUr: 'Cancer aur blood dena',
      keys: ['cancer', 'tumor', 'tumour', 'chemotherapy', 'kansar'],
      text:
          'Many cancer patients need red cells and platelets during chemotherapy, so donors matter a lot to them. See a doctor for a lump that grows, bleeding without a reason, weight loss or a sore that does not heal. Found early, many cancers can be cured.',
      textUr:
          'Cancer ke bohat se mareezon ko chemotherapy mein red cells aur platelets chahiye hote hain, is liye donors un ke liye bohat ahem hain. Barhti hui gilti, bila wajah blood, wazan kam hona ya na bharne wala zakhm ho to doctor ko dikhayein. Shuru mein pakra jaye to bohat se cancer theek ho jate hain.',
      giving:
          'Not with cancer now or in the 5 years after treatment, and never after a blood cancer. In this app, people who have had cancer can only receive blood.',
      givingUr:
          'Cancer ho ya ilaj ko 5 saal na hue hon to nahi, aur blood cancer ke baad kabhi nahi. Is app mein jinhein cancer hua ho woh sirf blood le sakte hain.'),
  BloodFact('kidney',
      title: 'Kidney disease and blood',
      titleUr: 'Gurday ki bemari aur blood',
      keys: ['kidney', 'kidneys', 'dialysis', 'gurda', 'gurday', 'gurdon', 'creatinine', 'kidney failure', 'uric acid'],
      text:
          'Healthy kidneys make a hormone that tells the body to make blood, so kidney patients often have anemia and some need blood or injections. Swollen feet, less urine and tiredness are signs. Creatinine and a urine test show how the kidneys work.',
      textUr:
          'Sehatmand gurday woh hormone banate hain jo jism ko blood banane ka kehta hai, is liye gurday ke mareezon mein aksar blood ki kami hoti hai aur kuch ko blood ya injection lagta hai. Paon soojna, peshab kam hona aur thakan nishaniyan hain. Creatinine aur peshab ke test se gurdon ka haal pata chalta hai.',
      giving:
          'Not with long-lasting kidney disease or dialysis. After a short illness that has fully healed, yes.',
      givingUr:
          'Purani gurday ki bemari ya dialysis mein nahi. Chhoti bemari jo mukammal theek ho chuki ho, us ke baad de sakte hain.'),
  BloodFact('asthma',
      title: 'Asthma and donating blood',
      titleUr: 'Dama (asthma) aur blood dena',
      keys: ['asthma', 'dama', 'inhaler', 'breathing problem', 'saans ki disease', 'copd'],
      text:
          'In asthma the airways get narrow, with wheezing, coughing and breathlessness. Inhalers control it well. If the blue inhaler does not help or you cannot finish a sentence, call 1122.',
      textUr:
          'Dama mein saans ki naliyan tang ho jati hain: seeti ki awaaz, khansi aur saans phoolna. Inhaler se achi tarah control hota hai. Inhaler se faraq na pare ya baat poori na ho sake to 1122 par call karein.',
      giving:
          'WHO allows it if you have no symptoms on your usual inhaler. Wait 14 days after an attack. This app asks about lung problems when you sign up.',
      givingUr:
          'WHO ke mutabiq agar rozana ke inhaler se koi takleef na ho to de sakte hain. Attack ke 14 din baad tak intezar karein. Yeh app account banate waqt phephron ke maslay poochti hai.'),
  BloodFact('thyroid',
      title: 'Thyroid and donating blood',
      titleUr: 'Thyroid aur blood dena',
      keys: ['thyroid', 'thyroxine', 'tsh', 'hypothyroid', 'hyperthyroid', 'goiter'],
      text:
          'The thyroid controls how fast the body works. Too little makes you tired, cold and heavier; too much makes you nervous, sweaty and thinner. A TSH blood test shows it, and tablets treat it.',
      textUr:
          'Thyroid jism ki raftaar control karta hai. Kam ho to thakan, sardi lagna aur wazan barhna; zyada ho to ghabrahat, paseena aur wazan kam hona. TSH blood test se pata chalta hai aur goliyon se ilaj hota hai.',
      giving:
          'Yes, if your level is normal, with or without tablets. Not while it is too high or too low, and not after Graves\' disease.',
      givingUr:
          'Ji haan, agar level normal ho, chahe dawai chal rahi ho. Level zyada ya kam ho to nahi, aur Graves disease ke baad bhi nahi.'),
  BloodFact('epilepsy',
      title: 'Epilepsy and donating blood',
      titleUr: 'Mirgi (epilepsy) aur blood dena',
      keys: ['epilepsy', 'epileptic', 'mirgi', 'seizure', 'seizures', 'fits', 'daura', 'doray'],
      text:
          'During a seizure, turn the person on their side, move hard things away, and put nothing in the mouth. Call 1122 if it lasts more than 5 minutes or it is the first one.',
      textUr:
          'Dauray ke waqt mareez ko karwat par litayein, sakht cheezein hatayein aur munh mein kuch na daalein. 5 minute se zyada chale ya pehli dafa ho to 1122 par call karein.',
      giving: 'Only if you have had no seizure and no medicine for it for 3 years.',
      givingUr: 'Sirf agar 3 saal se na daura para ho aur na dawai chal rahi ho.'),

  // ---- this app
  BloodFact('app_request',
      title: 'How do I request blood in the app?',
      titleUr: 'App mein blood request kaise karein?',
      keys: ['request blood in', 'request blood', 'request kaise', 'how to request', 'post request', 'request banana', 'request post', 'request karna', 'app kaise', 'how to use', 'how does the app', 'use this app', 'how do i get blood', 'blood kaise milna', 'contact donor', 'donor se rabta', 'donor se contact', 'donor ka number', 'donor number'],
      text:
          '1. Open Home and choose the blood group\n2. Tap Request blood and fill in the hospital and the time\n3. Donors with this group near the hospital get a notification\n4. When one accepts, you can chat and follow the journey on the map\nPhone numbers stay hidden until a donor accepts. With a donor account, use Switch first.',
      textUr:
          '1. Home kholein aur blood group chunein\n2. Request blood dabayein, hospital aur waqt likhein\n3. Hospital ke qareeb is group ke donors ko notification jati hai\n4. Koi accept kare to aap chat kar sakte hain aur map par us ka safar dekh sakte hain\nDonor ke accept karne tak number nahi dikhaya jata. Donor account ho to pehle Switch karein.'),
  BloodFact('app_switch',
      title: 'How do I switch between taker and donor?',
      titleUr: 'Taker se donor kaise banein?',
      keys: ['switch', 'switch to donor', 'become a donor', 'taker to donor', 'taker se donor', 'donor se taker', 'donor banna', 'donor banein', 'donor kaise ban'],
      text:
          'Tap Switch at the bottom, choose Donor or Taker, and confirm. If you were never a donor, you answer 6 health questions first. With diabetes, heart or lung problems, HIV or cancer you stay a taker, because giving blood would not be safe.',
      textUr:
          'Neeche Switch dabayein, Donor ya Taker chunein aur confirm karein. Agar aap pehle kabhi donor nahi thay to pehle sehat ke 6 sawal aate hain. Sugar, dil ya phephron ka masla, HIV ya cancer ho to account taker hi rehta hai, kyun ke blood dena mehfooz nahi.'),
  BloodFact('app_banks',
      title: 'Where is a blood bank?',
      titleUr: 'Blood bank kahan hai?',
      keys: ['blood bank', 'blood banks', 'bloodbank', 'nearest blood bank', 'where can i donate', 'where to donate', 'kahan donate', 'blood kahan', 'camp'],
      text:
          'Open Home and tap "Blood banks". You see the blood banks with address, phone number and the way there. You can also donate at the blood bank of any large hospital.',
      textUr:
          'Home kholein aur "Blood banks" dabayein. Wahan blood banks ka pata, phone number aur rasta milta hai. Kisi bhi baray hospital ke blood bank mein bhi donate kar sakte hain.'),
];
