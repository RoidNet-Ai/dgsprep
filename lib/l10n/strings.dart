/// EN/AR string table. `S.lang` is 'en' or 'ar'; widgets call S.t(key).
///
/// Practice questions stay in Turkish on purpose - the DGS is administered
/// in Turkish. UI chrome is EN+AR.
class S {
  S._();

  static String lang = 'en';

  static String t(String key) => _v[key]?[lang] ?? _v[key]?['en'] ?? '';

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
    'question': {'en': 'Soru', 'ar': 'السؤال'},
    'ofWord': {'en': 'of', 'ar': 'من'},
    'next': {'en': 'Next', 'ar': 'التالي'},
    'finish': {'en': 'Finish', 'ar': 'إنهاء'},
    'results': {'en': 'Results', 'ar': 'النتائج'},
    'correct': {'en': 'Correct', 'ar': 'صحيحة'},
    'backHome': {'en': 'Back to practice', 'ar': 'عودة للتدريب'},
    'best': {'en': 'Best', 'ar': 'الأفضل'},
    'mockExam': {'en': 'Timed mock (50 / 60 min)', 'ar': 'اختبار مؤقت (50 / 60 دقيقة)'},
    'mockDesc': {'en': 'Mixed questions across all six banks', 'ar': 'أسئلة مختلطة من الأقسام الستة'},
    'mockPro': {'en': 'Timed mocks and Pro banks are a Pro feature.', 'ar': 'الاختبارات المؤقتة وأقسام Pro ميزة Pro.'},
    'bankPro': {'en': 'This bank is part of Pro. The Türkçe word/sentence meaning bank is free.', 'ar': 'هذا القسم ضمن Pro. قسم المعنى في التركية مجاني.'},
    'questionsEnglishNote': {'en': 'Questions are in Turkish; the DGS is administered in Turkish.', 'ar': 'الأسئلة بالتركية؛ يُجرى امتحان DGS بالتركية.'},
    'timeLeft': {'en': 'Time left', 'ar': 'الوقت المتبقي'},
    'scoreContext': {'en': 'Score = number correct. The real exam has 100 questions: 50 verbal and 50 quantitative.', 'ar': 'النتيجة = عدد الإجابات الصحيحة. الامتحان الحقيقي 100 سؤال: 50 لفظياً و 50 كمياً.'},
    'bandBelow': {'en': 'Keep drilling - review the rationale in your weak banks.', 'ar': 'واصل التدريب - راجع التعليل في أقسامك الضعيفة.'},
    'bandAverage': {'en': 'Solid base. Push consistency above 80%.', 'ar': 'قاعدة جيدة. استهدف ثباتاً فوق 80 بالمئة.'},
    'bandAbove': {'en': 'Strong performance. Keep practicing under time.', 'ar': 'أداء قوي. واصل التدريب مع المؤقت.'},
    'history': {'en': 'Recent mock scores', 'ar': 'نتائج الاختبارات الأخيرة'},
    'noHistory': {'en': 'No mocks yet. Your scores will appear here.', 'ar': 'لا اختبارات بعد. ستظهر نتائجك هنا.'},
    'proLocked': {'en': 'Pro feature', 'ar': 'ميزة Pro'},
    'proTitle': {'en': 'DGS Hazırlık Pro', 'ar': 'DGS Hazırlık Pro'},
    'proSupport': {'en': 'Supports ongoing development', 'ar': 'يدعم التطوير المستمر'},
    'proFeature1': {'en': 'Five more banks (153 more questions)', 'ar': 'خمسة أقسام أخرى (153 سؤالاً إضافياً)'},
    'proFeature2': {'en': 'Unlimited timed mocks with score history', 'ar': 'اختبارات مؤقتة غير محدودة مع سجل النتائج'},
    'plansUnavailable': {'en': 'Plans are unavailable right now. Check your connection and try again.', 'ar': 'الخطط غير متاحة حاليا. تحقق من الاتصال وحاول مرة أخرى.'},
    'getPro': {'en': 'Go Pro', 'ar': 'احصل على Pro'},
    'paywallRestore': {'en': 'Restore', 'ar': 'استعادة'},
    'iapNote': {'en': 'Payment is processed by the app store. Manage or cancel in your store account settings.', 'ar': 'تتم معالجة الدفع عبر متجر التطبيقات. يمكنك الإدارة أو الإلغاء من إعدادات حسابك في المتجر.'},
    'purchaseSuccess': {'en': 'Pro unlocked. Thank you for supporting the app!', 'ar': 'تم فتح Pro. شكراً لدعمك التطبيق!'},
    'language': {'en': 'Language', 'ar': 'اللغة'},
    'currentLanguage': {'en': 'English', 'ar': 'العربية'},
    'switchLanguage': {'en': 'العربية', 'ar': 'English'},
    'settings': {'en': 'Settings', 'ar': 'الإعدادات'},
    'about': {'en': 'About', 'ar': 'حول'},
    'aboutBody': {'en': 'Review for Türkiye\'s Dikey Geçiş Sınavı (DGS, vertical transfer exam): 1,001 original questions across six banks (Türkçe meaning, paragraph, verbal logic, core math, word problems, geometry), each with a clear rationale. The Türkçe meaning bank is free. Works offline.', 'ar': 'مراجعة لامتحان DGS التركي: 1001 سؤالاً أصلياً عبر ستة أقسام، لكل منها تعليل واضح. قسم المعنى في التركية مجاني. يعمل دون اتصال.'},
    'examInfo': {'en': 'The DGS is run by ÖSYM for graduates of two-year ön lisans programs transferring to four-year lisans programs. The exam is one 135-minute session with 100 questions: 50 verbal (Türkçe) and 50 quantitative (Matematik), measuring reasoning skills rather than program-specific knowledge. Verify the current guide (kılavuz) at osym.gov.tr before each release.', 'ar': 'يُجري ÖSYM امتحان DGS لخريجي برامج Ön Lisans للانتقال إلى برامج Lisans. الامتحان جلسة واحدة مدتها 135 دقيقة بـ 100 سؤال: 50 لفظياً و 50 كمياً، ويقيس مهارات الاستدلال. تحقق من الدليل الحالي على osym.gov.tr قبل كل إصدار.'},
    'disclaimer': {'en': 'Not affiliated with ÖSYM or the Republic of Türkiye. Practice questions only.', 'ar': 'غير تابع لـ ÖSYM أو جمهورية تركيا. أسئلة تدريب فقط.'},
    'privacy': {'en': 'All data stays on your device. No account, no sign-up, no tracking.', 'ar': 'كل البيانات تبقى على جهازك. لا حساب ولا تسجيل ولا تتبع.'},
    'sources': {'en': 'Sources', 'ar': 'المصادر'},
    'sourcesBody': {'en': 'Exam structure (100 questions - 50 verbal, 50 quantitative; one 135-minute session; reasoning-focused aptitude test) follows the 2026-DGS ÖSYM kılavuz (osym.gov.tr, section 1.3 and 3.1; checked Dec 4 2026) and the MEB DGS information sheet. All questions are original; none are real exam items. Topic lists reflect standard DGS coaching scope; verify the current kılavuz before each release.', 'ar': 'هيكل الامتحان (100 سؤال - 50 لفظياً و 50 كمياً، جلسة واحدة 135 دقيقة، اختبار قدرات) مبني على دليل ÖSYM لامتحان DGS على osym.gov.tr ونشرة MEB التعريفية (تم الجلب في 30 نوفمبر 2026). جميع الأسئلة أصلية وليست من الامتحان الحقيقي. تحقق من الدليل الحالي قبل كل إصدار.'},
    'answered': {'en': 'Answered', 'ar': 'أُجيب'},
    'unansweredNote': {'en': 'Unanswered questions count as wrong.', 'ar': 'الأسئلة دون إجابة تُحسب خاطئة.'},
    'timeUp': {'en': 'Time is up!', 'ar': 'انتهى الوقت!'},
  };
}
