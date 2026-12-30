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
  /// takes one of four forms (واحد / اثنان / ٣-١٠ / ١١+), plus an oblique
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
      if (n == 0) {
        out = out.replaceAll('{$k}', _zeroPhrase(forms));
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
  /// A count of nothing is a sentence, not a numeral with a noun.
  ///
  /// Zero is not in the three-to-ten bucket and not in the eleven-plus bucket,
  /// so the picker used to hand it the many form, which is the accusative
  /// singular a count above ten takes. Arabic says "لا توجد أسئلة بعد" instead,
  /// and the plural comes from the table's own few form so the wording stays
  /// inside the table rather than being written again here.
  static String _zeroPhrase(List<String> forms) {
    final few = forms.length > 2 ? forms[2] : '';
    final noun = few.replaceFirst(RegExp(r'^N\s*'), '');
    return noun.isEmpty ? 'لا شيء بعد' : 'لا توجد $noun بعد';
  }

  static const Map<String, Map<String, List<String>>> _arCountForms = {
    'unlockedCount': {'n': question},
    'lockedCount': {'n': question},
    'unlockDone': {'n': question},
  };
  static const List<String> question = [
    'سؤال واحد', 'سؤالان', 'N أسئلة', 'N سؤالًا', 'سؤالين',
  ];

  /// The whole table, for the shared locale-completeness guard.
  /// Test-facing only; nothing in the app reads it.
  static Map<String, Map<String, String>> get debugTables => _v;

  static const Map<String, Map<String, String>> _v = {
    'appTitle': {'en': 'DGS Hazırlık: Dikey Geçiş', 'ar': 'مراجعة امتحان DGS التركي', 'tr': 'DGS Hazırlık: Dikey Geçiş'},
    'tabHome': {'en': 'Practice', 'ar': 'التدريب', 'tr': 'Alıştırma'},
    'tabSettings': {'en': 'Settings', 'ar': 'الإعدادات', 'tr': 'Ayarlar'},
    'subTurkceAnlam': {'en': 'Türkçe: Sözcükte ve Cümlede Anlam', 'ar': 'التركية: معنى الكلمة والجملة', 'tr': 'Türkçe: Sözcükte ve Cümlede Anlam'},
    'subParagraf': {'en': 'Türkçe: Paragraf', 'ar': 'التركية: الفقرة', 'tr': 'Türkçe: Paragraf'},
    'subSozelMantik': {'en': 'Sözel Mantık', 'ar': 'المنطق اللفظي', 'tr': 'Sözel Mantık'},
    'subMatTemel': {'en': 'Matematik: Temel Kavramlar', 'ar': 'الرياضيات: المفاهيم الأساسية', 'tr': 'Matematik: Temel Kavramlar'},
    'subMatProblemler': {'en': 'Matematik: Problemler', 'ar': 'الرياضيات: المسائل', 'tr': 'Matematik: Problemler'},
    'subGeometri': {'en': 'Geometri', 'ar': 'الهندسة', 'tr': 'Geometri'},
    'questionsWithRationale': {'en': 'questions with rationale', 'ar': 'سؤالاً مع التعليل', 'tr': 'açıklamalı soru'},
    'freeTag': {'en': 'FREE', 'ar': 'مجاني', 'tr': 'ÜCRETSİZ'},
    'proTag': {'en': 'PRO', 'ar': 'PRO', 'tr': 'PRO'},
    'explanation': {'en': 'Explanation', 'ar': 'الشرح', 'tr': 'Açıklama'},
    'adLabel': {'en': 'Ad', 'ar': 'إعلان', 'tr': 'Reklam'},
    'yourProgress': {'en': 'Your progress', 'ar': 'تقدمك', 'tr': 'İlerlemen'},
    'quickStart': {'en': 'Quick 10 questions', 'ar': '10 أسئلة سريعة', 'tr': 'Hızlı 10 soru'},
    'quickTitle': {'en': 'Quick practice', 'ar': 'تدريب سريع', 'tr': 'Hızlı alıştırma'},
    'mockShort': {'en': 'Timed mock exam', 'ar': 'اختبار تجريبي موقوت', 'tr': 'Süreli deneme'},
    'mockUsed': {'en': 'Today\'s free mock is used. Pro has unlimited mocks.', 'ar': 'استخدمت اختبار اليوم المجاني. Pro يعطيك اختبارات غير محدودة.', 'tr': 'Bugünün ücretsiz denemesi kullanıldı. Pro sınırsız deneme verir.'},
    'banks': {'en': 'Question banks', 'ar': 'أقسام الأسئلة', 'tr': 'Soru bölümleri'},
    'freeNote': {'en': 'Free: 35% of every bank, up to 100 questions', 'ar': 'مجاناً: 35% من كل قسم، حتى 100 سؤال', 'tr': 'Ücretsiz: her bölümün %35\'i, en fazla 100 soru'},
    'gateTitle': {'en': 'You finished the free part', 'ar': 'أنهيت الجزء المجاني', 'tr': 'Ücretsiz bölümü bitirdin'},
    'gateBody': {'en': 'Pro opens the rest of this bank. Free questions:', 'ar': 'يفتح Pro بقية هذا القسم. الأسئلة المجانية:', 'tr': 'Pro bu bölümün kalanını açar. Ücretsiz sorular:'},
    'unlockRest': {'en': 'See Pro plans', 'ar': 'عرض خطط Pro', 'tr': 'Pro planlarını gör'},
    'limitTitle': {'en': 'Daily free limit reached', 'ar': 'وصلت إلى الحد المجاني اليومي', 'tr': 'Günlük ücretsiz sınır doldu'},
    'limitBody': {'en': 'Watch a short ad for 10 more answers today, or go Pro for unlimited practice.', 'ar': 'شاهد إعلاناً قصيراً لتحصل على 10 إجابات إضافية اليوم، أو اشترك في Pro للتدريب غير المحدود.', 'tr': 'Bugün 10 cevap daha için kısa bir reklam izle ya da sınırsız alıştırma için Pro\'ya geç.'},
    'watchAdBonus': {'en': 'Watch ad for +10', 'ar': 'شاهد إعلاناً مقابل +10', 'tr': '+10 için reklam izle'},
    'homeBonusTitle': {'en': 'Unlock questions', 'ar': 'افتح أسئلة إضافية', 'tr': 'Soru aç'},
    'homeBonusBody': {'en': 'Watch a short ad to unlock 10 locked questions today.', 'ar': 'شاهد إعلاناً قصيراً لفتح 10 أسئلة مقفلة اليوم.', 'tr': 'Bugün 10 kilitli soru açmak için kısa bir reklam izle.'},
    'adNotReady': {'en': 'Ad not ready yet, try again in a moment.', 'ar': 'الإعلان غير جاهز بعد، جرّب بعد قليل.', 'tr': 'Reklam henüz hazır değil, birazdan tekrar dene.'},
    'dailyBonusUsed': {'en': 'The daily bonus is used up in this bank. It comes back after midnight.', 'ar': 'مكافأة اليوم في هذا البنك انتهت. تعود بعد منتصف الليل.', 'tr': 'Bu bölümde günlük bonus bitti. Gece yarısından sonra yenilenir.'},
    'bankFreeOf': {'en': 'Free: first {n}', 'ar': 'مجاناً: أول {n}', 'tr': 'Ücretsiz: ilk {n}'},
    'lockedCount': {'en': '{n} locked', 'ar': 'مقفلة: {n}', 'tr': '{n} kilitli'},
    'unlockedCount': {'en': '{n} unlocked today', 'ar': 'مفتوحة اليوم: {n}', 'tr': 'bugün {n} açıldı'},
    'unlockTen': {'en': 'Watch an ad to unlock 10 questions today', 'ar': 'شاهد إعلاناً لفتح 10 أسئلة اليوم', 'tr': 'Bugün 10 soru açmak için reklam izle'},
    'unlockDone': {'en': '+{n} questions unlocked in {bank} today', 'ar': 'تم فتح {n} في {bank} اليوم', 'tr': 'bugün {bank} bölümünde +{n} soru açıldı'},
    'allBanksUnlocked': {'en': 'Everything is already unlocked.', 'ar': 'كل الأسئلة مفتوحة بالفعل.', 'tr': 'Her şey zaten açık.'},
    'notNow': {'en': 'Not now', 'ar': 'ليس الآن', 'tr': 'Şimdi değil'},
    'proRemoveAds': {'en': 'Remove all ads', 'ar': 'إزالة كل الإعلانات', 'tr': 'Tüm reklamları kaldır'},
    'tabExam': {'en': 'About the DGS exam', 'ar': 'عن امتحان DGS', 'tr': 'DGS sınavı hakkında'},
    'question': {'en': 'Soru', 'ar': 'السؤال', 'tr': 'Soru'},
    'ofWord': {'en': 'of', 'ar': 'من', 'tr': '/'},
    'next': {'en': 'Next', 'ar': 'التالي', 'tr': 'Sonraki'},
    'finish': {'en': 'Finish', 'ar': 'إنهاء', 'tr': 'Bitir'},
    'results': {'en': 'Results', 'ar': 'النتائج', 'tr': 'Sonuçlar'},
    'correct': {'en': 'Correct', 'ar': 'صحيحة', 'tr': 'Doğru'},
    'backHome': {'en': 'Back to practice', 'ar': 'عودة للتدريب', 'tr': 'Alıştırmaya dön'},
    'best': {'en': 'Best', 'ar': 'الأفضل', 'tr': 'En iyi'},
    'mockExam': {'en': 'Timed mock (50 / 60 min)', 'ar': 'اختبار موقوت (\u206650 / 60\u2069 دقيقة)', 'tr': 'Süreli deneme (50 / 60 dk)'},
    'mockDesc': {'en': '50 mixed questions, 60 minutes', 'ar': '50 سؤالاً مختلطاً، 60 دقيقة', 'tr': '50 karışık soru, 60 dakika'},
    'mockPro': {'en': 'You get one free timed mock per day. Pro has unlimited mocks.', 'ar': 'لك اختبار موقوت مجاني كل يوم. Pro يعطيك اختبارات غير محدودة.', 'tr': 'Günde bir ücretsiz süreli denemen var. Pro sınırsız deneme verir.'},
    'bankPro': {'en': 'The rest of this bank is part of Pro. 35% of it is free, up to 100 questions.', 'ar': 'بقية هذا القسم ضمن Pro. 35% منه مجاني، حتى 100 سؤال.', 'tr': 'Bu bölümün kalanı Pro\'ya dahil. %35\'i ücretsiz, en fazla 100 soru.'},
    'questionsEnglishNote': {'en': 'Questions are in Turkish; the DGS is administered in Turkish.', 'ar': 'الأسئلة بالتركية؛ يُجرى امتحان DGS بالتركية.', 'tr': 'Sorular Türkçe; DGS Türkçe yapılır.'},
    'timeLeft': {'en': 'Time left', 'ar': 'الوقت المتبقي', 'tr': 'Kalan süre'},
    'scoreContext': {'en': 'Score = number correct. The real exam has 100 questions: 50 verbal and 50 quantitative.', 'ar': 'النتيجة = عدد الإجابات الصحيحة. الامتحان الحقيقي 100 سؤال: 50 لفظياً و 50 كمياً.', 'tr': 'Puan = doğru sayısı. Gerçek sınav 100 sorudur: 50 sözel, 50 sayısal.'},
    'bandBelow': {'en': 'Keep drilling - review the rationale in your weak banks.', 'ar': 'واصل التدريب - راجع التعليل في أقسامك الضعيفة.', 'tr': 'Çalışmayı sürdür - zayıf bölümlerindeki açıklamaları gözden geçir.'},
    'bandAverage': {'en': 'Solid base. Push consistency above 80%.', 'ar': 'قاعدة جيدة. استهدف ثباتاً فوق 80 بالمئة.', 'tr': 'Sağlam bir temel. Sürekliliği %80\'in üstüne çıkar.'},
    'bandAbove': {'en': 'Strong performance. Keep practicing under time.', 'ar': 'أداء قوي. واصل التدريب مع المؤقت.', 'tr': 'Güçlü bir performans. Süreli çalışmayı bırakma.'},
    'history': {'en': 'Recent mock scores', 'ar': 'نتائج الاختبارات الأخيرة', 'tr': 'Son deneme puanları'},
    'noHistory': {'en': 'No mocks yet. Your scores will appear here.', 'ar': 'لا اختبارات بعد. ستظهر نتائجك هنا.', 'tr': 'Henüz deneme yok. Puanların burada görünecek.'},
    'proLocked': {'en': 'Pro feature', 'ar': 'ميزة Pro', 'tr': 'Pro özelliği'},
    'pwHeroFirst': {'en': 'Unlock every question', 'ar': 'افتح كل الأسئلة', 'tr': 'Tüm soruların kilidini aç'},
    'pwHeroFirstSub': {'en': 'Free includes 35% of each bank, up to 100 questions. Pro opens all of them.', 'ar': 'النسخة المجانية تتضمن 35% من كل قسم، حتى 100 سؤال. يفتح Pro جميع الأسئلة.', 'tr': 'Ücretsiz sürümde her bölümün %35\'i, en fazla 100 soru var. Pro hepsini açar.'},
    'pwHeroGate': {'en': 'You finished the free questions', 'ar': 'أنهيت الأسئلة المجانية', 'tr': 'Ücretsiz soruları bitirdin'},
    'pwHeroGateSub': {'en': 'Pro opens the rest of this bank and every other bank.', 'ar': 'يفتح Pro بقية هذا القسم وكل الأقسام الأخرى.', 'tr': 'Pro bu bölümün kalanını ve diğer bölümlerin hepsini açar.'},
    'pwHeroMock': {'en': 'Today\'s free mock is used', 'ar': 'استخدمت اختبار اليوم المجاني', 'tr': 'Bugünün ücretsiz denemesi kullanıldı'},
    'pwHeroMockSub': {'en': 'Pro gives unlimited timed mocks with score history.', 'ar': 'يمنحك Pro اختبارات موقوتة غير محدودة مع سجل النتائج.', 'tr': 'Pro, puan geçmişiyle sınırsız süreli deneme verir.'},
    'pwHeroResult': {'en': 'Ready for the next round?', 'ar': 'هل أنت جاهز للجولة التالية؟', 'tr': 'Sıradaki tura hazır mısın?'},
    'pwHeroResultSub': {'en': 'Pro lifts the free limits so you can keep practicing.', 'ar': 'يزيل Pro حدود النسخة المجانية لتواصل التدريب.', 'tr': 'Pro ücretsiz sınırları kaldırır, çalışmaya devam edersin.'},
    'pwColFree': {'en': 'Free', 'ar': 'مجاني', 'tr': 'Ücretsiz'},
    'pwColPro': {'en': 'Pro', 'ar': 'Pro', 'tr': 'Pro'},
    'pwRowQuestions': {'en': 'Questions per bank', 'ar': 'الأسئلة في كل قسم', 'tr': 'Bölüm başına soru'},
    'pwQFree': {'en': '35% of every bank', 'ar': '35% من كل قسم', 'tr': 'Her bölümün %35\'i'},
    'pwQPro': {'en': 'All', 'ar': 'الكل', 'tr': 'Tümü'},
    'pwRowMocks': {'en': 'Timed mock exam', 'ar': 'الاختبار التجريبي الموقوت', 'tr': 'Süreli deneme sınavı'},
    'pwMFree': {'en': '1 per day', 'ar': 'واحد يومياً', 'tr': 'Günde 1'},
    'pwMPro': {'en': 'Unlimited', 'ar': 'غير محدود', 'tr': 'Sınırsız'},
    'pwRowAds': {'en': 'Ads', 'ar': 'الإعلانات', 'tr': 'Reklamlar'},
    'pwAFree': {'en': 'Banner, interstitial, rewarded, app-open & native ads', 'ar': 'إعلانات بانر وبينية وبمكافأة وعند فتح التطبيق ومدمجة', 'tr': 'Banner, geçiş, ödüllü, uygulama açılışı ve yerel reklamlar'},
    'pwAPro': {'en': 'All removed', 'ar': 'كلها مزالة', 'tr': 'Tümü kaldırılır'},
    'pwNotNow': {'en': 'Not now', 'ar': 'ليس الآن', 'tr': 'Şimdi değil'},
    'pwRowDaily': {'en': 'Daily practice questions', 'ar': 'أسئلة التدريب اليومية', 'tr': 'Günlük alıştırma soruları'},
    'pwDFree': {'en': '{n}', 'ar': '{n}', 'tr': '{n}'},
    'pwDPro': {'en': 'Unlimited', 'ar': 'غير محدود', 'tr': 'Sınırsız'},
    'pwWelcomeChip': {'en': 'One-time welcome offer', 'ar': 'عرض ترحيب لمرة واحدة', 'tr': 'Tek seferlik karşılama teklifi'},
    'pwHeroWelcome': {'en': 'A special one-time price for you', 'ar': 'سعر خاص لمرة واحدة لك', 'tr': 'Sana özel tek seferlik fiyat'},
    'pwHeroWelcomeSub': {'en': 'This welcome discount is offered once. Prices come from the store.', 'ar': 'يُعرض خصم الترحيب مرة واحدة. الأسعار من المتجر.', 'tr': 'Bu karşılama indirimi bir kez sunulur. Fiyatlar mağazadan alınır.'},
    'ob1Title': {'en': 'Know your DGS level', 'ar': 'اعرف مستواك في DGS', 'tr': 'DGS seviyeni bil'},
    'ob1Body': {'en': 'Practice by bank and watch your progress ring fill as you answer.', 'ar': 'تدرب حسب القسم وراقب حلقة تقدمك تمتلئ مع كل إجابة.', 'tr': 'Bölüm bölüm çalış, cevapladıkça ilerleme halkanın dolduğunu gör.'},
    'ob2Title': {'en': 'Every question explained', 'ar': 'كل سؤال مع الشرح', 'tr': 'Her sorunun açıklaması var'},
    'ob2Body': {'en': 'Türkçe and Matematik practice with step-by-step rationale. Start free, open the full banks with Pro.', 'ar': 'تدريب على اللغة التركية والرياضيات مع تعليل خطوة بخطوة. ابدأ مجاناً وافتح كل الأقسام مع Pro.', 'tr': 'Türkçe ve Matematik alıştırmaları adım adım açıklamalarla. Ücretsiz başla, tüm bölümleri Pro ile aç.'},
    'ob3Title': {'en': 'Timed mock exams', 'ar': 'اختبارات تجريبية موقوتة', 'tr': 'Süreli deneme sınavları'},
    'ob3Body': {'en': 'One free 50-question mock a day, scored like the real exam.', 'ar': 'اختبار تجريبي مجاني من 50 سؤالاً يومياً، بتصحيح يحاكي الامتحان الحقيقي.', 'tr': 'Günde bir ücretsiz 50 soruluk deneme, gerçek sınav gibi puanlanır.'},
    'pressBackAgain': {'en': 'Press back again to exit', 'ar': 'اضغط رجوع مرة أخرى للخروج', 'tr': 'Çıkmak için tekrar geri bas'},
    'obNext': {'en': 'Next', 'ar': 'التالي', 'tr': 'Sonraki'},
    'obStart': {'en': 'Start', 'ar': 'ابدأ', 'tr': 'Başla'},
    'proTitle': {'en': 'DGS Prep Pro', 'ar': 'DGS Pro', 'tr': 'DGS Hazırlık Pro'},
    'proSupport': {'en': 'Study without limits', 'ar': 'ادرس بلا حدود', 'tr': 'Sınırsız çalış'},
    'proFeature1': {'en': 'Every question in all six banks', 'ar': 'كل الأسئلة في الأقسام الستة', 'tr': 'Altı bölümün tamamındaki her soru'},
    'proFeature2': {'en': 'Unlimited timed mocks with score history', 'ar': 'اختبارات موقوتة غير محدودة مع سجل النتائج', 'tr': 'Puan geçmişiyle sınırsız süreli deneme'},
    'plansUnavailable': {'en': 'Plans are unavailable right now. Check your connection and try again.', 'ar': 'الخطط غير متاحة حالياً. تحقق من الاتصال وحاول مرة أخرى.', 'tr': 'Planlar şu an yüklenemiyor. Bağlantını kontrol edip tekrar dene.'},
    'getPro': {'en': 'Go Pro', 'ar': 'احصل على Pro', 'tr': 'Pro\'ya geç'},
    'paywallRestore': {'en': 'Restore', 'ar': 'استعادة', 'tr': 'Geri yükle'},
    'pwRetry': {'en': 'Try again', 'ar': 'حاول مرة أخرى', 'tr': 'Tekrar dene'},
    'pwRenewal': {
      'en': 'Payment is charged to your Google Play account when you confirm. '
          'The subscription renews automatically unless you cancel at least 24 '
          'hours before the end of the current period. Manage or cancel it any '
          'time in Google Play.',
      'ar': 'تُخصم قيمة الاشتراك من حساب Google Play عند التأكيد. يتجدد الاشتراك '
          'تلقائياً ما لم تُلغِه قبل ٢٤ ساعة على الأقل من نهاية الفترة الحالية. '
          'يمكنك إدارته أو إلغاؤه في أي وقت من Google Play.'
    },
    'iapNote': {'en': 'Payment is processed by the app store. Manage or cancel in your store account settings.', 'ar': 'تتم معالجة الدفع عبر متجر التطبيقات. يمكنك الإدارة أو الإلغاء من إعدادات حسابك في المتجر.', 'tr': 'Ödeme uygulama mağazası tarafından işlenir. Mağaza hesap ayarlarından yönetebilir veya iptal edebilirsin.'},
    'purchaseSuccess': {'en': 'Pro unlocked. Thank you for supporting the app!', 'ar': 'تم فتح Pro. شكراً لدعمك التطبيق!', 'tr': 'Pro açıldı. Uygulamaya destek olduğun için teşekkürler!'},
    'language': {'en': 'Language', 'ar': 'اللغة', 'tr': 'Dil'},
    'currentLanguage': {'en': 'English', 'ar': 'العربية', 'tr': 'Türkçe'},
    'switchLanguage': {'en': 'العربية', 'ar': 'Türkçe', 'tr': 'English'},
    'settings': {'en': 'Settings', 'ar': 'الإعدادات', 'tr': 'Ayarlar'},
    'contact': {'en': 'Contact us', 'ar': 'تواصل معنا', 'tr': 'Bize ulaşın'},
    'contactEmail': {'en': 'Email support', 'ar': 'الدعم عبر البريد', 'tr': 'E-posta ile destek'},
    'contactWhatsapp': {'en': 'WhatsApp', 'ar': 'واتساب', 'tr': 'WhatsApp ile ulaşın'},
    'contactWhatsappSub': {'en': 'Chat with us for help with the app', 'ar': 'راسلنا عبر واتساب', 'tr': 'Uygulama yardımı için bize yazın'},
    'developer': {'en': 'Developed by RoidNet', 'ar': 'تطوير RoidNet', 'tr': 'Geliştirici: RoidNet'},
    'developerWebsite': {'en': 'Visit our website', 'ar': 'زوروا موقعنا', 'tr': 'Web sitemizi ziyaret edin'},
    'about': {'en': 'About', 'ar': 'حول', 'tr': 'Hakkında'},
    'aboutBody': {'en': 'Review for Türkiye\'s Dikey Geçiş Sınavı (DGS, vertical transfer exam): 1,001 original questions across six banks (Türkçe meaning, paragraph, verbal logic, core math, word problems, geometry), each with a clear rationale. 35% of every bank, up to 100 questions, is free. Works offline.', 'ar': 'مراجعة لامتحان DGS التركي: 1001 سؤالاً أصلياً عبر ستة أقسام (معنى الكلمة والجملة، والفقرة، والمنطق اللفظي، والمفاهيم الأساسية، والمسائل، والهندسة)، لكل منها تعليل واضح. 35% من كل قسم، حتى 100 سؤال، مجانية. يعمل دون اتصال.', 'tr': 'Türkiye\'nin Dikey Geçiş Sınavı (DGS) için hazırlık: altı bölümde 1.001 özgün soru (Türkçe anlam, paragraf, sözel mantık, temel matematik, problemler, geometri), her biri açıklamalı. Her bölümün %35\'i, en fazla 100 soru ücretsiz. Çevrimdışı çalışır.'},
    'examInfo': {'en': 'The DGS is run by ÖSYM for graduates of two-year ön lisans programs transferring to four-year lisans programs. The exam is one 135-minute session with 100 questions: 50 verbal (Türkçe) and 50 quantitative (Matematik), measuring reasoning skills rather than program-specific knowledge. Check the current guide (kılavuz) at osym.gov.tr for the latest details.', 'ar': 'يُجري ÖSYM امتحان DGS لخريجي برامج Ön Lisans للانتقال إلى برامج Lisans. الامتحان جلسة واحدة مدتها 135 دقيقة بـ 100 سؤال: 50 لفظياً و 50 كمياً، ويقيس مهارات الاستدلال. راجع الدليل الحالي (kılavuz) على osym.gov.tr لآخر التفاصيل.', 'tr': 'DGS, iki yıllık ön lisans programlarından dört yıllık lisans programlarına geçmek isteyenler için ÖSYM tarafından yapılır. Sınav tek oturumda 135 dakikadır ve 100 sorudan oluşur: 50 sözel (Türkçe) ve 50 sayısal (Matematik); program bilgisini değil akıl yürütmeyi ölçer. Güncel bilgi için osym.gov.tr adresindeki kılavuzu kontrol et.'},
    'disclaimer': {'en': 'Not affiliated with ÖSYM or the Republic of Türkiye. Practice questions only.', 'ar': 'غير تابع لـ ÖSYM أو جمهورية تركيا. أسئلة تدريب فقط.', 'tr': 'ÖSYM veya Türkiye Cumhuriyeti ile bağlantılı değildir. Yalnızca alıştırma soruları.'},
    'privacy': {'en': 'Your progress and settings stay on your device. No account, no sign-up. The free version shows ads (Google AdMob may use the device advertising ID); purchases are processed by Google Play via RevenueCat.', 'ar': 'تقدمك وإعداداتك تبقى على جهازك. لا حساب ولا تسجيل. النسخة المجانية تعرض إعلانات (قد يستخدم Google AdMob معرّف الإعلانات للجهاز)؛ تتم المشتريات عبر Google Play بواسطة RevenueCat.', 'tr': 'İlerlemen ve ayarların cihazında kalır. Hesap yok, kayıt yok. Ücretsiz sürüm reklam gösterir (Google AdMob cihazın reklam kimliğini kullanabilir); satın alımlar RevenueCat üzerinden Google Play tarafından işlenir.'},
    'sources': {'en': 'Sources', 'ar': 'المصادر', 'tr': 'Kaynaklar'},
    'sourcesBody': {'en': 'Exam structure (100 questions - 50 verbal, 50 quantitative; one 135-minute session; reasoning-focused aptitude test) follows the 2026-DGS ÖSYM kılavuz (osym.gov.tr, section 1.3 and 3.1; checked Dec 4 2026) and the MEB DGS information sheet. All questions are original; none are real exam items. Topic lists reflect standard DGS coaching scope; check the current kılavuz at osym.gov.tr for the latest details.', 'ar': 'هيكل الامتحان (100 سؤال - 50 لفظياً و 50 كمياً، جلسة واحدة 135 دقيقة، اختبار قدرات يركز على الاستدلال) مبني على دليل ÖSYM لامتحان 2026-DGS (osym.gov.tr، القسمان 1.3 و 3.1؛ تمت المراجعة في 4 ديسمبر 2026) ونشرة MEB التعريفية. جميع الأسئلة أصلية وليست من الامتحان الحقيقي. تعكس قوائم المواضيع نطاق دورات DGS المعتادة؛ راجع الدليل الحالي على osym.gov.tr.', 'tr': 'Sınav yapısı (100 soru - 50 sözel, 50 sayısal; tek oturum 135 dakika; akıl yürütmeye dayalı yetenek testi) 2026-DGS ÖSYM kılavuzuna (osym.gov.tr, bölüm 1.3 ve 3.1; 4 Aralık 2026\'da kontrol edildi) ve MEB DGS bilgi sayfasına dayanır. Tüm sorular özgündür; hiçbiri gerçek sınav sorusu değildir. Konu listeleri standart DGS hazırlık kapsamını yansıtır; güncel bilgi için osym.gov.tr adresindeki kılavuzu kontrol et.'},
    'answered': {'en': 'Answered', 'ar': 'أُجيب', 'tr': 'Cevaplanan'},
    'unansweredNote': {'en': 'Unanswered questions count as wrong.', 'ar': 'الأسئلة دون إجابة تُحسب خاطئة.', 'tr': 'Cevaplanmayan sorular yanlış sayılır.'},
    'timeUp': {'en': 'Time is up!', 'ar': 'انتهى الوقت!', 'tr': 'Süre doldu!'},
  };
}
