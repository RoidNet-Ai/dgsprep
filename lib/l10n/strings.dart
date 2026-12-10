/// EN/AR string table. `S.lang` is 'en' or 'ar'; widgets call S.t(key).
///
/// Practice questions stay in Turkish on purpose - the DGS is administered
/// in Turkish. UI chrome is EN+AR.
/// SharedPreferences key for the language the user picked in Settings.
const String uiLangKey = 'uiLang';

class S {
  S._();

  static String lang = 'en';

  /// Looks a key up and fills `{placeholders}`. In Arabic a numeric count
  /// takes one of four forms (واحد / اثنان / 3-10 / 11+), plus an oblique
  /// dual after a preposition, so counts go through [_arCountForms].
  static String t(String key, [Map<String, String> args = const {}]) {
    // A key that is missing from the table shows as its own name, not as blank
    // text: a blank line is a defect nobody reports, a key name shows up in a
    // screenshot.
    var out = _v[key]?[lang] ?? _v[key]?['en'] ?? key;
    args.forEach((k, v) {
      final perKey = _arCountForms[key];
      final forms = lang == 'ar' && perKey != null ? perKey[k] : null;
      final n = forms == null ? null : int.tryParse(v);
      if (forms == null || n == null) {
        out = out.replaceAll('{$k}', v);
        return;
      }
      var f = n == 1
          ? forms[0]
          : n == 2
              ? forms[1]
              : (n >= 3 && n <= 10)
                  ? forms[2]
                  : forms[3];
      if (n == 2 && forms.length > 4 && _arOblique(out, '{$k}')) {
        f = forms[4];
      }
      out = out.replaceAll('{$k}', f.replaceAll('N', '$n'));
    });
    return out;
  }

  /// Prepositions and verbs that put a following dual into the oblique form
  /// (في سؤالين / تم فتح سؤالين, not سؤالان).
  static const Set<String> _arPrepositions = {
    'في', 'من', 'إلى', 'على', 'عن', 'ب', 'ل', 'خلال', 'نحو', 'مع',
    'حتى', 'مذ', 'منذ', 'بعد', 'قبل', 'بين', 'لدى', 'ضمن', 'فتح',
  };

  static bool _arOblique(String value, String placeholder) {
    final i = value.indexOf(placeholder);
    if (i <= 0) return false;
    final before = value.substring(0, i).trimRight();
    final sp = before.lastIndexOf(' ');
    var word = sp < 0 ? before : before.substring(sp + 1);
    word = word.replaceAll(RegExp(r'[:،.!؟?;]+$'), '');
    return _arPrepositions.contains(word);
  }

  /// Arabic count phrases per key+arg: [one, two, few (3-10), many (11+),
  /// oblique two]. 'N' marks where the number goes.
  static const Map<String, Map<String, List<String>>> _arCountForms = {
    'unlockedCount': {'n': question},
    'lockedCount': {'n': question},
    'unlockDone': {'n': question},
  };
  static const List<String> question = [
    'سؤال واحد', 'سؤالان', 'N أسئلة', 'N سؤالًا', 'سؤالين',
  ];

  static const Map<String, Map<String, String>> _v = {
    'appTitle': {'en': 'DGS Hazırlık: Dikey Geçiş', 'ar': 'مراجعة امتحان DGS التركي'},
    'tabHome': {'en': 'Practice', 'ar': 'التدريب'},
    'tabSettings': {'en': 'Settings', 'ar': 'الإعدادات'},
    'subTurkceAnlam': {'en': 'Türkçe: Sözcükte ve Cümlede Anlam', 'ar': 'التركية: معنى الكلمة والجملة'},
    'subParagraf': {'en': 'Türkçe: Paragraf', 'ar': 'التركية: الفقرة'},
    'subSozelMantik': {'en': 'Sözel Mantık', 'ar': 'المنطق اللفظي'},
    'subMatTemel': {'en': 'Matematik: Temel Kavramlar', 'ar': 'الرياضيات: المفاهيم الأساسية'},
    'subMatProblemler': {'en': 'Matematik: Problemler', 'ar': 'الرياضيات: المسائل'},
    'subGeometri': {'en': 'Geometri', 'ar': 'الهندسة'},
    'questionsWithRationale': {'en': 'questions with rationale', 'ar': 'سؤالاً مع التعليل'},
    'freeTag': {'en': 'FREE', 'ar': 'مجاني'},
    'proTag': {'en': 'PRO', 'ar': 'PRO'},
    'explanation': {'en': 'Explanation', 'ar': 'الشرح'},
    'adLabel': {'en': 'Ad', 'ar': 'إعلان'},
    'yourProgress': {'en': 'Your progress', 'ar': 'تقدمك'},
    'quickStart': {'en': 'Quick 10 questions', 'ar': '10 أسئلة سريعة'},
    'quickTitle': {'en': 'Quick practice', 'ar': 'تدريب سريع'},
    'mockShort': {'en': 'Timed mock exam', 'ar': 'اختبار تجريبي مؤقت'},
    'mockUsed': {'en': 'Today\'s free mock is used. Pro has unlimited mocks.', 'ar': 'استخدمت اختبار اليوم المجاني. Pro يعطيك اختبارات غير محدودة.'},
    'banks': {'en': 'Question banks', 'ar': 'أقسام الأسئلة'},
    'freeNote': {'en': 'Free: 35% of every bank, up to 100 questions', 'ar': 'مجاناً: 35% من كل قسم، حتى 100 سؤال'},
    'gateTitle': {'en': 'You finished the free part', 'ar': 'أنهيت الجزء المجاني'},
    'gateBody': {'en': 'Pro opens the rest of this bank. Free questions:', 'ar': 'يفتح Pro بقية هذا القسم. الأسئلة المجانية:'},
    'unlockRest': {'en': 'See Pro plans', 'ar': 'عرض خطط Pro'},
    'limitTitle': {'en': 'Daily free limit reached', 'ar': 'وصلت إلى الحد المجاني اليومي'},
    'limitBody': {'en': 'Watch a short ad for 10 more answers today, or go Pro for unlimited practice.', 'ar': 'شاهد إعلاناً قصيراً لتحصل على 10 إجابات إضافية اليوم، أو اشترك في Pro للتدريب غير المحدود.'},
    'watchAdBonus': {'en': 'Watch ad for +10', 'ar': 'شاهد إعلاناً مقابل +10'},
    'homeBonusTitle': {'en': 'Unlock questions', 'ar': 'افتح أسئلة إضافية'},
    'homeBonusBody': {'en': 'Watch a short ad to unlock 10 locked questions today.', 'ar': 'شاهد إعلاناً قصيراً لفتح 10 أسئلة مقفلة اليوم.'},
    'adNotReady': {'en': 'Ad not ready yet, try again in a moment.', 'ar': 'الإعلان غير جاهز بعد، جرّب بعد قليل.'},
    'dailyBonusUsed': {'en': 'The daily bonus is used up in this bank. It comes back after midnight.', 'ar': 'مكافأة اليوم في هذا البنك انتهت. تعود بعد منتصف الليل.'},
    'bankFreeOf': {'en': 'Free: first {n}', 'ar': 'مجاناً: أول {n}'},
    'lockedCount': {'en': '{n} locked', 'ar': 'مقفلة: {n}'},
    'unlockedCount': {'en': '{n} unlocked today', 'ar': 'مفتوحة اليوم: {n}'},
    'unlockTen': {'en': 'Watch an ad to unlock 10 questions today', 'ar': 'شاهد إعلاناً لفتح 10 أسئلة اليوم'},
    'unlockDone': {'en': '+{n} questions unlocked in {bank} today', 'ar': 'تم فتح {n} في {bank} اليوم'},
    'allBanksUnlocked': {'en': 'Everything is already unlocked.', 'ar': 'كل الأسئلة مفتوحة بالفعل.'},
    'notNow': {'en': 'Not now', 'ar': 'ليس الآن'},
    'proRemoveAds': {'en': 'Remove all ads', 'ar': 'إزالة كل الإعلانات'},
    'tabExam': {'en': 'About the DGS exam', 'ar': 'عن امتحان DGS'},
    'question': {'en': 'Soru', 'ar': 'السؤال'},
    'ofWord': {'en': 'of', 'ar': 'من'},
    'next': {'en': 'Next', 'ar': 'التالي'},
    'finish': {'en': 'Finish', 'ar': 'إنهاء'},
    'results': {'en': 'Results', 'ar': 'النتائج'},
    'correct': {'en': 'Correct', 'ar': 'صحيحة'},
    'backHome': {'en': 'Back to practice', 'ar': 'عودة للتدريب'},
    'best': {'en': 'Best', 'ar': 'الأفضل'},
    'mockExam': {'en': 'Timed mock (50 / 60 min)', 'ar': 'اختبار مؤقت (50 / 60 دقيقة)'},
    'mockDesc': {'en': '50 mixed questions, 60 minutes', 'ar': '50 سؤالاً مختلطاً، 60 دقيقة'},
    'mockPro': {'en': 'You get one free timed mock per day. Pro has unlimited mocks.', 'ar': 'لك اختبار مؤقت مجاني كل يوم. Pro يعطيك اختبارات غير محدودة.'},
    'bankPro': {'en': 'The rest of this bank is part of Pro. 35% of it is free, up to 100 questions.', 'ar': 'بقية هذا القسم ضمن Pro. 35% منه مجاني، حتى 100 سؤال.'},
    'questionsEnglishNote': {'en': 'Questions are in Turkish; the DGS is administered in Turkish.', 'ar': 'الأسئلة بالتركية؛ يُجرى امتحان DGS بالتركية.'},
    'timeLeft': {'en': 'Time left', 'ar': 'الوقت المتبقي'},
    'scoreContext': {'en': 'Score = number correct. The real exam has 100 questions: 50 verbal and 50 quantitative.', 'ar': 'النتيجة = عدد الإجابات الصحيحة. الامتحان الحقيقي 100 سؤال: 50 لفظياً و 50 كمياً.'},
    'bandBelow': {'en': 'Keep drilling - review the rationale in your weak banks.', 'ar': 'واصل التدريب - راجع التعليل في أقسامك الضعيفة.'},
    'bandAverage': {'en': 'Solid base. Push consistency above 80%.', 'ar': 'قاعدة جيدة. استهدف ثباتاً فوق 80 بالمئة.'},
    'bandAbove': {'en': 'Strong performance. Keep practicing under time.', 'ar': 'أداء قوي. واصل التدريب مع المؤقت.'},
    'history': {'en': 'Recent mock scores', 'ar': 'نتائج الاختبارات الأخيرة'},
    'noHistory': {'en': 'No mocks yet. Your scores will appear here.', 'ar': 'لا اختبارات بعد. ستظهر نتائجك هنا.'},
    'proLocked': {'en': 'Pro feature', 'ar': 'ميزة Pro'},
    'pwHeroFirst': {'en': 'Unlock every question', 'ar': 'افتح كل الأسئلة'},
    'pwHeroFirstSub': {'en': 'Free includes 35% of each bank, up to 100 questions. Pro opens all of them.', 'ar': 'النسخة المجانية تتضمن 35% من كل قسم، حتى 100 سؤال. يفتح Pro جميع الأسئلة.'},
    'pwHeroGate': {'en': 'You finished the free questions', 'ar': 'أنهيت الأسئلة المجانية'},
    'pwHeroGateSub': {'en': 'Pro opens the rest of this bank and every other bank.', 'ar': 'يفتح Pro بقية هذا القسم وكل الأقسام الأخرى.'},
    'pwHeroMock': {'en': 'Today\'s free mock is used', 'ar': 'استخدمت اختبار اليوم المجاني'},
    'pwHeroMockSub': {'en': 'Pro gives unlimited timed mocks with score history.', 'ar': 'يمنحك Pro اختبارات مؤقتة غير محدودة مع سجل النتائج.'},
    'pwHeroResult': {'en': 'Ready for the next round?', 'ar': 'هل أنت جاهز للجولة التالية؟'},
    'pwHeroResultSub': {'en': 'Pro lifts the free limits so you can keep practicing.', 'ar': 'يزيل Pro حدود النسخة المجانية لتواصل التدريب.'},
    'pwColFree': {'en': 'Free', 'ar': 'مجاني'},
    'pwColPro': {'en': 'Pro', 'ar': 'Pro'},
    'pwRowQuestions': {'en': 'Questions per bank', 'ar': 'الأسئلة في كل قسم'},
    'pwQFree': {'en': '35% of every bank', 'ar': '35% من كل قسم'},
    'pwQPro': {'en': 'All', 'ar': 'الكل'},
    'pwRowMocks': {'en': 'Timed mock exam', 'ar': 'الاختبار التجريبي المؤقت'},
    'pwMFree': {'en': '1 per day', 'ar': 'واحد يومياً'},
    'pwMPro': {'en': 'Unlimited', 'ar': 'غير محدود'},
    'pwRowAds': {'en': 'Ads', 'ar': 'الإعلانات'},
    'pwAFree': {'en': 'Banner, interstitial, rewarded, app-open & native ads', 'ar': 'إعلانات بانر وبينية وبمكافأة وعند فتح التطبيق ومدمجة'},
    'pwAPro': {'en': 'All removed', 'ar': 'كلها مزالة'},
    'pwNotNow': {'en': 'Not now', 'ar': 'ليس الآن'},
    'pwRowDaily': {'en': 'Daily practice questions', 'ar': 'أسئلة التدريب اليومية'},
    'pwDFree': {'en': '{n}', 'ar': '{n}'},
    'pwDPro': {'en': 'Unlimited', 'ar': 'غير محدود'},
    'pwWelcomeChip': {'en': 'One-time welcome offer', 'ar': 'عرض ترحيب لمرة واحدة'},
    'pwHeroWelcome': {'en': 'A special one-time price for you', 'ar': 'سعر خاص لمرة واحدة لك'},
    'pwHeroWelcomeSub': {'en': 'This welcome discount is offered once. Prices come from the store.', 'ar': 'يُعرض خصم الترحيب مرة واحدة. الأسعار من المتجر.'},
    'ob1Title': {'en': 'Know your DGS level', 'ar': 'اعرف مستواك في DGS'},
    'ob1Body': {'en': 'Practice by bank and watch your progress ring fill as you answer.', 'ar': 'تدرب حسب القسم وراقب حلقة تقدمك تمتلئ مع كل إجابة.'},
    'ob2Title': {'en': 'Every question explained', 'ar': 'كل سؤال مع الشرح'},
    'ob2Body': {'en': 'Türkçe and Matematik practice with step-by-step rationale. Start free, open the full banks with Pro.', 'ar': 'تدريب على اللغة التركية والرياضيات مع تعليل خطوة بخطوة. ابدأ مجاناً وافتح كل الأقسام مع Pro.'},
    'ob3Title': {'en': 'Timed mock exams', 'ar': 'اختبارات تجريبية مؤقتة'},
    'ob3Body': {'en': 'One free 50-question mock a day, scored like the real exam.', 'ar': 'اختبار تجريبي مجاني من 50 سؤالاً يومياً، بتصحيح يحاكي الامتحان الحقيقي.'},
    'pressBackAgain': {'en': 'Press back again to exit', 'ar': 'اضغط رجوع مرة أخرى للخروج'},
    'obNext': {'en': 'Next', 'ar': 'التالي'},
    'obStart': {'en': 'Start', 'ar': 'ابدأ'},
    'proTitle': {'en': 'DGS Prep Pro', 'ar': 'DGS Pro'},
    'proSupport': {'en': 'Study without limits', 'ar': 'ادرس بلا حدود'},
    'proFeature1': {'en': 'Every question in all six banks', 'ar': 'كل الأسئلة في الأقسام الستة'},
    'proFeature2': {'en': 'Unlimited timed mocks with score history', 'ar': 'اختبارات مؤقتة غير محدودة مع سجل النتائج'},
    'plansUnavailable': {'en': 'Plans are unavailable right now. Check your connection and try again.', 'ar': 'الخطط غير متاحة حالياً. تحقق من الاتصال وحاول مرة أخرى.'},
    'getPro': {'en': 'Go Pro', 'ar': 'احصل على Pro'},
    'paywallRestore': {'en': 'Restore', 'ar': 'استعادة'},
    'pwRetry': {'en': 'Try again', 'ar': 'حاول مرة أخرى'},
    'pwRenewal': {
      'en': 'Payment is charged to your Google Play account when you confirm. '
          'The subscription renews automatically unless you cancel at least 24 '
          'hours before the end of the current period. Manage or cancel it any '
          'time in Google Play.',
      'ar': 'تُخصم قيمة الاشتراك من حساب Google Play عند التأكيد. يتجدد الاشتراك '
          'تلقائياً ما لم تُلغِه قبل 24 ساعة على الأقل من نهاية الفترة الحالية. '
          'يمكنك إدارته أو إلغاؤه في أي وقت من Google Play.'
    },
    'iapNote': {'en': 'Payment is processed by the app store. Manage or cancel in your store account settings.', 'ar': 'تتم معالجة الدفع عبر متجر التطبيقات. يمكنك الإدارة أو الإلغاء من إعدادات حسابك في المتجر.'},
    'purchaseSuccess': {'en': 'Pro unlocked. Thank you for supporting the app!', 'ar': 'تم فتح Pro. شكراً لدعمك التطبيق!'},
    'language': {'en': 'Language', 'ar': 'اللغة'},
    'currentLanguage': {'en': 'English', 'ar': 'العربية'},
    'switchLanguage': {'en': 'العربية', 'ar': 'English'},
    'settings': {'en': 'Settings', 'ar': 'الإعدادات'},
    'about': {'en': 'About', 'ar': 'حول'},
    'aboutBody': {'en': 'Review for Türkiye\'s Dikey Geçiş Sınavı (DGS, vertical transfer exam): 1,001 original questions across six banks (Türkçe meaning, paragraph, verbal logic, core math, word problems, geometry), each with a clear rationale. 35% of every bank, up to 100 questions, is free. Works offline.', 'ar': 'مراجعة لامتحان DGS التركي: 1001 سؤالاً أصلياً عبر ستة أقسام، لكل منها تعليل واضح. 35% من كل قسم، حتى 100 سؤال، مجانية. يعمل دون اتصال.'},
    'examInfo': {'en': 'The DGS is run by ÖSYM for graduates of two-year ön lisans programs transferring to four-year lisans programs. The exam is one 135-minute session with 100 questions: 50 verbal (Türkçe) and 50 quantitative (Matematik), measuring reasoning skills rather than program-specific knowledge. Check the current guide (kılavuz) at osym.gov.tr for the latest details.', 'ar': 'يُجري ÖSYM امتحان DGS لخريجي برامج Ön Lisans للانتقال إلى برامج Lisans. الامتحان جلسة واحدة مدتها 135 دقيقة بـ 100 سؤال: 50 لفظياً و 50 كمياً، ويقيس مهارات الاستدلال. راجع الدليل الحالي (kılavuz) على osym.gov.tr لآخر التفاصيل.'},
    'disclaimer': {'en': 'Not affiliated with ÖSYM or the Republic of Türkiye. Practice questions only.', 'ar': 'غير تابع لـ ÖSYM أو جمهورية تركيا. أسئلة تدريب فقط.'},
    'privacy': {'en': 'Your progress and settings stay on your device. No account, no sign-up. The free version shows ads (Google AdMob may use the device advertising ID); purchases are processed by Google Play via RevenueCat.', 'ar': 'تقدمك وإعداداتك تبقى على جهازك. لا حساب ولا تسجيل. النسخة المجانية تعرض إعلانات (قد يستخدم Google AdMob معرّف الإعلانات للجهاز)؛ تتم المشتريات عبر Google Play بواسطة RevenueCat.'},
    'sources': {'en': 'Sources', 'ar': 'المصادر'},
    'sourcesBody': {'en': 'Exam structure (100 questions - 50 verbal, 50 quantitative; one 135-minute session; reasoning-focused aptitude test) follows the 2026-DGS ÖSYM kılavuz (osym.gov.tr, section 1.3 and 3.1; checked Dec 4 2026) and the MEB DGS information sheet. All questions are original; none are real exam items. Topic lists reflect standard DGS coaching scope; check the current kılavuz at osym.gov.tr for the latest details.', 'ar': 'هيكل الامتحان (100 سؤال - 50 لفظياً و 50 كمياً، جلسة واحدة 135 دقيقة، اختبار قدرات يركز على الاستدلال) مبني على دليل ÖSYM لامتحان 2026-DGS (osym.gov.tr، القسمان 1.3 و 3.1؛ تمت المراجعة في 4 ديسمبر 2026) ونشرة MEB التعريفية. جميع الأسئلة أصلية وليست من الامتحان الحقيقي. تعكس قوائم المواضيع نطاق دورات DGS المعتادة؛ راجع الدليل الحالي على osym.gov.tr.'},
    'answered': {'en': 'Answered', 'ar': 'أُجيب'},
    'unansweredNote': {'en': 'Unanswered questions count as wrong.', 'ar': 'الأسئلة دون إجابة تُحسب خاطئة.'},
    'timeUp': {'en': 'Time is up!', 'ar': 'انتهى الوقت!'},
  };
}
