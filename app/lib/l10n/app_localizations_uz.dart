// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class L10nUz extends L10n {
  L10nUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Al-Madaniyyah';

  @override
  String get stepListen => 'Tingla';

  @override
  String get stepFindIt => 'Top';

  @override
  String get stepTraceIt => 'Yoz';

  @override
  String get stepSayIt => 'Ayt';

  @override
  String get micHint => 'Bosib turib ayt';

  @override
  String get feedbackRight => 'Toʻgʻri!';

  @override
  String get feedbackTryAgain =>
      'Oz qoldi! Qayta tingla va yana bir bor urinib koʻr.';

  @override
  String get feedbackCouldntHear => 'Seni eshitmadim. Telefonni yaqinroq tut.';

  @override
  String get actionContinue => 'Davom etish';

  @override
  String get actionListenAgain => 'Qayta tinglash';

  @override
  String starsEarned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ta yulduz',
      one: '1 ta yulduz',
      zero: 'Hozircha yulduz yoʻq',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ketma-ket $count kun',
      one: 'Ketma-ket 1 kun',
    );
    return '$_temp0';
  }

  @override
  String get parentGateHint => 'Kattalar uchun: bosib, 3 soniya ushlab turing';

  @override
  String worldTitle(String number) {
    return '$number-dars';
  }

  @override
  String get sampleContent => 'Namuna matn';

  @override
  String levelLabel(String number) {
    return '$number-bosqich';
  }

  @override
  String levelLockedLabel(String number) {
    return '$number-bosqich, qulflangan';
  }

  @override
  String levelDoneLabel(String number, String stars, String total) {
    return '$number-bosqich, $total yulduzdan $stars tasi olindi';
  }

  @override
  String get mapLocked => 'Avval porlab turganini tugat';

  @override
  String get stopLevelQuestion => 'Bu bosqichni toʻxtatasanmi?';

  @override
  String get actionKeepGoing => 'Davom etish';

  @override
  String get actionStop => 'Toʻxtatish';

  @override
  String get actionClose => 'Yopish';

  @override
  String get levelDone => 'Barakalla, tugatding!';

  @override
  String traceLabel(String name) {
    return '$name harfini yoz';
  }

  @override
  String get openBook => 'Kitob sahifalarini koʻrish';

  @override
  String pageLabel(String number) {
    return '$number-sahifa';
  }

  @override
  String get companionLabel => 'Sening xurmo daraxting';

  @override
  String badgeNotYet(String title) {
    return '$title, hali olinmagan';
  }

  @override
  String get streakShieldReady => 'Ketma-ket kunlar qalqoni tayyor';

  @override
  String get languageNote =>
      'Darslar doim arab tilida. Bu faqat ilovaning soʻzlari va ovozini oʻzgartiradi.';

  @override
  String get languageFollowPhone => 'Telefon tilidek';

  @override
  String numberWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '2': 'ikki',
      '3': 'uch',
      '4': 'toʻrt',
      '5': 'besh',
      '6': 'olti',
      '7': 'yetti',
      '8': 'sakkiz',
      '9': 'toʻqqiz',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String gateQuestion(String a, String b) {
    return 'Kattalar uchun: $a qoʻshuv $b nechaga teng?';
  }

  @override
  String get actionOk => 'Boʻldi';

  @override
  String get actionDelete => 'Oʻchirish';

  @override
  String get weekTitle => 'Shu hafta';

  @override
  String get tagMastered => 'Oʻzlashtirildi';

  @override
  String get tagPractise => 'Mashq kerak';

  @override
  String get tagNew => 'Yangi';

  @override
  String mixedWith(String letter) {
    return '$letter bilan adashtiradi';
  }

  @override
  String get noRecordingsNote =>
      'Hech qanday yozuv saqlanmaydi, shuning uchun qayta eshitadigan narsa yoʻq.';

  @override
  String get chooseLanguage => 'Tilni tanlang';

  @override
  String get actionStart => 'Boshlash';

  @override
  String get parentAreaButton => 'Kattalar uchun';

  @override
  String get stickerBook => 'Stikerlar daftari';

  @override
  String get stickerNew => 'Yangi stiker!';

  @override
  String get actionPutInBook => 'Daftarimga qoʻyish';

  @override
  String stickerCount(String earned, String total) {
    return '$earned / $total';
  }

  @override
  String get restTitle => 'Dam olish vaqti';

  @override
  String get restBody => 'Xurmo daraxting oʻsishi uchun ertaga yana kel.';

  @override
  String get actionAskGrownUp => 'Kattalarni chaqir';

  @override
  String get reviewTime => 'Keling, takrorlaymiz';

  @override
  String streakDayPlayed(String day) {
    return '$day: oʻqidi';
  }

  @override
  String streakDayShielded(String day) {
    return '$day: qalqon saqlab qoldi';
  }

  @override
  String streakDayNotPlayed(String day) {
    return '$day: oʻqimadi';
  }

  @override
  String streakDayToday(String day) {
    return '$day: bugun';
  }

  @override
  String get streakShieldUsed => 'Shu haftaning qalqoni ishlatildi';

  @override
  String streakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ketma-ket $count kun',
      one: 'Ketma-ket 1 kun',
      zero: 'Ketma-ket kunlar hali yoʻq',
    );
    return '$_temp0';
  }

  @override
  String get badgeFirstLevel => 'Birinchi bosqich';

  @override
  String get badgeFirstWorld => 'Butun bir dars';

  @override
  String get badgeAllLetters => 'Barcha harflar';

  @override
  String get badgeThreeStarsTen => 'Yulduz yigʻuvchi';

  @override
  String get badgeWholeBook => 'Butun kitob';

  @override
  String get badgeFirstWord => 'Birinchi soʻz';

  @override
  String get badgeMastered10 => 'Tovush izlovchi';

  @override
  String get badgeMastered50 => 'Tovush ustasi';

  @override
  String get badgeMixupFixed => 'Adashish tuzatildi';

  @override
  String get badgeTraced10 => 'Chaqqon qoʻl';

  @override
  String get badgeStreak3 => 'Uch kun';

  @override
  String get badgeStreak7 => 'Butun hafta';

  @override
  String get badgeStreak30 => 'Butun oy';

  @override
  String get badgeShieldSaved => 'Qalqon saqlab qoldi';

  @override
  String get badgeDays10 => 'Oʻn kun mashq';

  @override
  String get parentTitle => 'Ota-onalar boʻlimi';

  @override
  String get childrenTitle => 'Bolalar';

  @override
  String get addChild => 'Bola qoʻshish';

  @override
  String editChild(String name) {
    return '$name: oʻzgartirish';
  }

  @override
  String get nicknameLabel => 'Laqabi';

  @override
  String get nicknameHint => 'Haqiqiy ismini emas, laqabini yozing';

  @override
  String get avatarLabel => 'Rasm';

  @override
  String avatarName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '0': 'Yulduz',
      '1': 'Oy',
      '2': 'Barg',
      '3': 'Tomchi',
      '4': 'Quyosh',
      '5': 'Kitob',
      '6': 'Gul',
      '7': 'Togʻ',
      'other': 'Rasm',
    });
    return '$_temp0';
  }

  @override
  String unnamedChild(String n) {
    return '$n-bola';
  }

  @override
  String get playingNow => 'Hozir oʻqiyapti';

  @override
  String actionPlayAs(String name) {
    return '$name boʻlib boshlash';
  }

  @override
  String get actionSave => 'Saqlash';

  @override
  String get actionCancel => 'Bekor qilish';

  @override
  String deleteChildQuestion(String name) {
    return '$name va uning barcha natijalari oʻchirilsinmi?';
  }

  @override
  String get progressTitle => 'Natijalar';

  @override
  String progressSummary(String levels, String stars) {
    return 'Tugatilgan bosqichlar: $levels · Yulduzlar: $stars';
  }

  @override
  String get keepsMissing => 'Koʻp adashadi';

  @override
  String get nothingMissed => 'Hozircha xato yoʻq.';

  @override
  String get practiseTogether => 'Birga mashq qilish';

  @override
  String get practiseAlone => 'Mashq qilish';

  @override
  String get settingsTitle => 'Sozlamalar';

  @override
  String get dailyLimit => 'Kunlik vaqt chegarasi';

  @override
  String get limitOff => 'Cheksiz';

  @override
  String limitMinutes(String n) {
    return '$n daq';
  }

  @override
  String get soundEffects => 'Tovush effektlari';

  @override
  String get soundEffectsNote => 'Qorining ovozi hech qachon oʻchirilmaydi.';

  @override
  String get speakingChecks => 'Talaffuzni tekshirish';

  @override
  String get speakingNote =>
      'Oʻchirilgan boʻlsa, bola faqat tinglaydi va bosadi.';

  @override
  String get speakingNotReady =>
      'Talaffuzni tekshirish hali sinovda. Tayyor boʻlgach, yangilanish bilan ishga tushadi.';

  @override
  String get languageTitle => 'Til';

  @override
  String get micConsentTitle =>
      'Farzandingizning ovozidan foydalanishga ruxsat berasizmi?';

  @override
  String get micConsentBody =>
      'Nima yuboriladi: farzandingiz harf oʻqigan qisqa yozuv.\nNima uchun: faqat taʼlim maqsadida, oʻqishini tekshirish uchun.\nQayerga: oʻzimizning serverimizga, boshqa hech bir kompaniyaga emas.\nHech narsa saqlanmaydi: yozuv tekshirilishi bilan oʻchiriladi.\nBuni ota-onalar boʻlimida istalgan vaqtda oʻchirib qoʻyishingiz mumkin.\nBu hali boshlanmagan, tayyor boʻlguncha mikrofon oʻchiq turadi.';

  @override
  String get actionAgree => 'Roziman';

  @override
  String get actionNotNow => 'Hozir emas';

  @override
  String get micConsentGiven => 'Mikrofonga ruxsat berilgan';

  @override
  String get withdrawConsent => 'Rozilikni qaytarib olish';

  @override
  String get privacyTitle => 'Maxfiylik';

  @override
  String get privacyNote =>
      'Reklama ham, xarid ham, kuzatuv ham yoʻq. Natijalar shu telefonda saqlanadi va bizga yuborilmaydi; telefoningizning zaxira nusxasi ularni koʻchirishi mumkin.';

  @override
  String get gateTitle => 'Kattalar uchun';

  @override
  String progressRowMixed(String name, String letter) {
    return '$name · $letter bilan adashtiradi';
  }

  @override
  String starsOfThree(String earned, String total) {
    return '$earned / $total yulduz';
  }

  @override
  String openingWelcome(String name) {
    return 'Xush kelibsan, $name!';
  }

  @override
  String get openingAskName => 'Isming nima?';

  @override
  String get openingNameLabel => 'Ismi yoki laqabi';

  @override
  String get openGate => 'Darvozani och';

  @override
  String get enterWithoutName => 'Ismsiz kirish';

  @override
  String get gateSoon => 'Tez orada';

  @override
  String get gateSoonNote => 'Bu darvoza tez orada ochiladi, inshaalloh.';

  @override
  String get lessonSoonNote => 'Bu dars tez orada ochiladi, inshaalloh.';

  @override
  String nextLetter(String name) {
    return 'Keyingisi: $name';
  }

  @override
  String whereIsLetter(String name) {
    return '$name qayerda?';
  }

  @override
  String drawLetter(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'yoz'});
    return '$name harfini $_temp0';
  }

  @override
  String drawLetterFor(String who, String name, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'yoz'});
    return '$child, $name harfini $_temp0';
  }

  @override
  String praiseDraw(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Barakalla!'});
    return 'Alloh senga baraka bersin. $_temp0';
  }

  @override
  String praiseDrawFor(String who, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Barakalla!'});
    return '$child, Alloh senga baraka bersin. $_temp0';
  }

  @override
  String get childBoy => 'Oʻgʻil';

  @override
  String get childGirl => 'Qiz';

  @override
  String get familySession => 'Oilaviy dars';

  @override
  String get reviewRow => 'Takrorlash';

  @override
  String get familyYes => 'Ha';

  @override
  String get familyNo => 'Yoʻq';

  @override
  String get familyAgain => 'Qayta ayt';

  @override
  String familySays(String line, String letter) {
    String _temp0 = intl.Intl.selectLogic(line, {
      'fam_hello': 'Assalomu alaykum. Men «Madaniya» alifbosini oʻrgatadigan sunʼiy intellekt ustozman. Yoningda oilangdan katta odam bormi?',
      'fam_next': 'Hozir yoningda oilangdan katta odam bormi?',
      'fam_call': 'Oilangdan katta odamni chaqir. Keldimi?',
      'fam_later':
          'Hechqisi yoʻq. Yoningda oilangdan kimdir boʻlganda yigʻilamiz.',
      'fam_welcome': 'Hammangizga xush kelibsiz.',
      'fam_grown':
          'Katta odamning navbati. Bu harfning nomini oʻqing: $letter. Keyin birga takrorlang. Toʻgʻri oʻqildimi?',
      'fam_child':
          'Endi sening navbating. Bu harfning nomini oʻqi: $letter. Oilang tinglab turadi. Toʻgʻri oʻqildimi?',
      'fam_again':
          'Hechqisi yoʻq. Bu harfni tinglang, keyin birga ayting: $letter. Endi toʻgʻri oʻqildimi?',
      'fam_well_done': 'Alloh hammangizga baraka bersin.',
      'fam_thank': 'Yoningda oʻtirgan odamga rahmat ayt.',
      'fam_wait': 'Shoshilmang. Tugatdingizmi?',
      'fam_teach': 'Endi sen ustozsan. Harflarni birin-ketin koʻrsat, oilang oʻqisin. Tugatdingizmi?',
      'fam_point': 'Katta odam harfning nomini aytadi, sen uni barmogʻing bilan koʻrsatasan. Keyin oʻrin almashing. Tugatdingizmi?',
      'fam_palm': 'Yoningdagi odamning kaftiga barmogʻing bilan harf yoz, u qaysi harfligini topsin. Keyin oʻrin almashing. Tugatdingizmi?',
      'fam_draw':
          'Endi qogʻoz olib, bu harfni birga yozing: $letter. Tugatdingizmi?',
      'fam_shapes':
          'Qogʻoz oling, har biringiz bu harfning bir shaklini yozing: $letter. Tugatdingizmi?',
      'fam_search':
          'Kitobni oching va sahifadan bu harfni birga qidiring: $letter. Tugatdingizmi?',
      'fam_show':
          'Yoningdagi odamga bu harf qanday yozilishini oʻrgat: $letter. Keyin uni birga yozing. Tugatdingizmi?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get familyStop => 'Darsni tugatish';

  @override
  String get familyGrownUp => 'Kattalardan biri javob beradi';

  @override
  String get askTutor => 'Ustozdan soʻrash';

  @override
  String get askTutorNote =>
      'Ota-onalar uchun: «Madaniya» alifbosi boʻyicha farzandingizni qanday oʻqitishni soʻrang. Javoblar kitobning oʻz soʻzlaridan olinadi, kerakli sahifani esa sunʼiy intellekt tanlaydi.';

  @override
  String get askTutorHint => 'Savolingizni yozing';

  @override
  String get actionSend => 'Yuborish';

  @override
  String get askTutorPrivacy =>
      'Sunʼiy intellekt xizmatiga faqat savolingiz yuboriladi. Farzandingizning ismini yozmang.';

  @override
  String askTutorPage(String page) {
    return 'Kitobdan, $page-sahifa';
  }

  @override
  String get askTutorOutside =>
      'Bu men oʻrgatadigan mavzudan tashqarida. Men faqat «Madaniya» alifbosining birinchi bobi boʻyicha javob beraman.';

  @override
  String get askTutorUnclear =>
      'Tushunmadim. Boshqacha soʻrab koʻring yoki yuqoridagi savollardan birini tanlang.';

  @override
  String get askTutorAway =>
      'Hozir ustoz bilan aloqa yoʻq. Yuqoridagi tayyor savollar internetsiz ishlaydi.';

  @override
  String get askTutorWaiting => 'Kitobdan qidiryapman…';

  @override
  String get askTutorOpen =>
      'Farzandingizni oʻqitish haqida savollar, javoblari kitobdan';

  @override
  String sameLetterName(String letter) {
    return 'Shakli yangi, nomi oʻsha: $letter';
  }

  @override
  String get allLessonsOpen => 'Barcha darslarni ochish';

  @override
  String get allLessonsOpenNote =>
      'Istalgan darsni yoki oilaviy darsni kutmasdan boshlash va yozishni oʻtkazib yuborish mumkin.';

  @override
  String babDone(String bab) {
    return 'Tugatding: $bab!';
  }

  @override
  String get farmTitle => 'Mening xurmozorim';

  @override
  String farmCount(String done, String total) {
    return 'Ekilgan xurmo daraxtlari: $done / $total';
  }

  @override
  String get farmEmpty =>
      'Birinchi xurmo daraxtini ekish uchun bitta harfni tugat';

  @override
  String farmPalm(String name) {
    return 'Xurmo daraxti: $name';
  }

  @override
  String farmPlace(String name) {
    return 'Xurmo daraxtining oʻrni: $name';
  }

  @override
  String palmPlanted(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'ekding'});
    return 'Xurmo daraxtini $_temp0: $name';
  }

  @override
  String familyMember(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'mother': 'Onam',
      'father': 'Otam',
      'grandmother': 'Buvim',
      'grandfather': 'Bobom',
      'sibling': 'Aka-uka yoki opa-singlim',
      'other': 'Boshqa katta odam',
    });
    return '$_temp0';
  }

  @override
  String get familyStart => 'Boshladik';

  @override
  String get familyNobody => 'Hozir hech kim yoʻq';

  @override
  String get familyTutor => 'SI ustoz';

  @override
  String familyChild(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Oʻquvchi'});
    return '$_temp0';
  }

  @override
  String get familyElder => 'Katta odam';

  @override
  String familyTurnOf(String name) {
    return 'Navbat: $name';
  }

  @override
  String get familyTogether => 'Hammamiz birga';

  @override
  String get familyHear => 'Eshitish uchun harfni bosing';

  @override
  String familyInvite(String name) {
    return '$name: oʻquvchi, ota-ona va ustoz';
  }

  @override
  String get familyHeld => 'Oila birga oʻtirdi';

  @override
  String get gateWho => 'Bugun kim oʻqiydi?';

  @override
  String get gateSomeoneElse => 'Boshqa bola';

  @override
  String familyCount(String done, String total) {
    return 'Oilaviy darslar: $done / $total';
  }

  @override
  String get welcomeOverline => 'Ota-onalar uchun';

  @override
  String get welcomeTitle => 'Al-Madaniyyah ilovasiga xush kelibsiz';

  @override
  String get welcomeLearn =>
      'Farzandingiz harflarni «Madaniya» alifbosidan oʻrganadi: tinglaydi, topadi, yozadi, keyin oilasi bilan birga oʻtiradi.';

  @override
  String get welcomeFollow =>
      'Farzandlaringizni qoʻshasiz (4 nafargacha) va har biri nimani oʻrganganini kuzatib borasiz.';

  @override
  String get welcomeGifts =>
      'Har uch harfdan keyin farzandingizga beradigan bir meva va birga bajaradigan foydali odat taklif qilamiz.';

  @override
  String get welcomeKept =>
      'Ismlar va natijalar shu telefonda saqlanadi va bizga yuborilmaydi. Telefoningizning zaxira nusxasi ularni koʻchirishi mumkin.';

  @override
  String get welcomeNoVoice =>
      'Ilova farzandingizning ovozini yozib olmaydi. Reklama ham, xarid ham, kuzatuv ham yoʻq.';

  @override
  String get welcomeWithdraw =>
      'Rozilikni ota-onalar boʻlimida istalgan vaqtda qaytarib olishingiz mumkin.';

  @override
  String get welcomeAgree => 'Men ota-onasiman va roziman';

  @override
  String get whoLearnsTitle => 'Kim oʻqiydi?';

  @override
  String get whoLearnsBody =>
      'Farzandlaringizni hozir qoʻshing yoki bola darvoza oldida ismini oʻzi yozsin.';

  @override
  String get consentCardTitle => 'Ota-ona roziligi';

  @override
  String consentGivenOn(String date) {
    return 'Berilgan sana: $date';
  }

  @override
  String get consentWithdrawQuestion =>
      'Rozilikni qaytarib olasizmi? Qayta rozi boʻlguningizcha ilova farzandlaringiz uchun yopiladi. Ularning natijalari shu telefonda qoladi; ularni oʻchirish uchun bolani roʻyxatdan oʻchiring.';

  @override
  String childProgressOf(String done, String total) {
    return '$done / $total qadam';
  }

  @override
  String get childLetters => 'Tugatilgan qadamlar';

  @override
  String get childStars => 'Yulduzlar';

  @override
  String get childDays => 'Shu haftadagi kunlar';

  @override
  String get lessonsProgress => 'Darslar boʻyicha';

  @override
  String get fruitTitle => 'Mevalar';

  @override
  String fruitNext(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Keyingi mevagacha $n qadam qoldi',
      one: 'Keyingi mevagacha bir qadam qoldi',
    );
    return '$_temp0';
  }

  @override
  String fruitWaitingFor(String name) {
    return 'Meva: $name';
  }

  @override
  String fruitEarnedBy(String who, String fruit) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Farzandingiz'});
    return '$_temp0 uchta yangi qadamni tugatdi. Taklifimiz: $fruit.';
  }

  @override
  String get fruitAnother => 'Boshqa meva';

  @override
  String get fruitGive => 'Berdik';

  @override
  String fruitGivenOn(String date) {
    return 'Berilgan sana: $date';
  }

  @override
  String get fruitWaits => 'Hali berilmagan';

  @override
  String get fruitCare =>
      'Uydagi istalgan meva boʻladi. Farzandingizga toʻgʻri keladiganini tanlang, kichkintoylarga mayda toʻgʻrab bering.';

  @override
  String get fruitSwitch => 'Har uch harfdan keyin meva taklif qilish';

  @override
  String get fruitSwitchNote =>
      'Bu sizga taklif, xolos. Ilova hech narsa sotmaydi.';

  @override
  String fruitName(String f) {
    String _temp0 = intl.Intl.selectLogic(f, {
      'dates': 'xurmo',
      'banana': 'banan',
      'apple': 'olma',
      'orange': 'apelsin',
      'grapes': 'uzum',
      'pomegranate': 'anor',
      'figs': 'anjir',
      'watermelon': 'tarvuz',
      'other': 'meva',
    });
    return '$_temp0';
  }

  @override
  String get giftKidTitle => 'Uchta yangi qadam tugadi!';

  @override
  String get giftKidCall => 'Onangni yoki otangni chaqir';

  @override
  String get giftTogether => 'Biz birgamiz';

  @override
  String get giftLater => 'Keyinroq';

  @override
  String giftParentTitle(String name) {
    return 'Quvonch uchun meva: $name';
  }

  @override
  String get giftParentTitlePlain => 'Birga quvonish uchun meva';

  @override
  String giftParentBody(String fruit) {
    return 'Birga yeyish uchun sotib olishni tavsiya qilamiz: $fruit.';
  }

  @override
  String get giftHabitTitle => 'Birga boshlaydigan foydali odat';

  @override
  String get giftKeep => 'Ota-onalar boʻlimida eslatish';

  @override
  String get habitsTitle => 'Mening foydali odatlarim';

  @override
  String get habitsAsk => 'Bugun nima qilding?';

  @override
  String get habitsMore => 'Har bir meva bilan yangi odat qoʻshiladi';

  @override
  String get habitsWeek => 'Shu haftadagi odatlar';

  @override
  String habitDoneToday(String habit) {
    return '$habit: bugun bajarildi';
  }

  @override
  String habitDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kun',
      one: '1 kun',
      zero: 'Hozircha yoʻq',
    );
    return '$_temp0';
  }

  @override
  String get habitWashHands => 'Ovqatdan oldin qoʻlimni yuvaman';

  @override
  String get habitWater => 'Suv ichaman';

  @override
  String get habitTeeth => 'Tishimni yuvaman';

  @override
  String get habitSleep => 'Erta uxlayman';

  @override
  String get habitFruit => 'Har kuni meva yeyman';

  @override
  String get habitMove => 'Oʻynayman va harakat qilaman';

  @override
  String get habitRightHand => '«Bismilloh» deb, oʻng qoʻlim bilan yeyman';

  @override
  String get habitChew => 'Ovqatni yaxshilab chaynayman';

  @override
  String get familySessions => 'Oilaviy darslar';

  @override
  String get familyLocked => 'Avval harfni yoz, keyin oilaviy dars ochiladi';

  @override
  String familyAfterDrawing(String name) {
    return 'Bu harf yozilgandan keyin ochiladi: $name';
  }

  @override
  String letterStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'listen': 'Tinglash',
      'find': 'Topish',
      'draw': 'Yozish',
      'other': 'Oilaviy dars',
    });
    return '$_temp0';
  }
}
