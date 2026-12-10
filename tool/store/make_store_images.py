import sys,os
_HERE=os.path.dirname(os.path.abspath(__file__))
R=os.path.dirname(os.path.dirname(_HERE))
sys.path.insert(0,_HERE)
from frame_lib import *
pal=dict(bg1=(120,28,8),bg2=(214,84,24),accent=(255,196,64),fg=(255,255,255),fg2=(255,226,206))
LAT=f'{R}/assets/fonts/poppins/Poppins-Bold.ttf'; LATR=f'{R}/assets/fonts/poppins/Poppins-Regular.ttf'
ARB=f'{R}/assets/fonts/almarai/Almarai-ExtraBold.ttf'; ARR=f'{R}/assets/fonts/almarai/Almarai-Regular.ttf'
order=[1,3,4,5,6,7,8,2]
caps={
'en-US':[('Practice 1,001 DGS questions','Six banks, from verbal logic to geometry'),('Every answer explained','See why the right option is right'),('Verbal logic, solved step by step','Clues turned into a clear order'),('Paragraph questions with reasoning','Read, answer, then check the logic'),('Geometry and math problems','Short questions with worked results'),('Timed 50-question mock','A full run under exam time'),('Set it up your way','Language, exam info and sources in one place'),('Real exam-style questions','Original questions in the DGS format')],
'tr-TR':[('1.001 DGS sorusuyla çalış','Sözel mantıktan geometriye altı bölüm'),('Her sorunun açıklaması var','Doğru seçeneğin neden doğru olduğunu gör'),('Sözel mantık adım adım çözümlü','İpuçları net bir sıraya dönüşür'),('Paragraf soruları gerekçesiyle','Oku, cevapla, mantığı kontrol et'),('Geometri ve matematik problemleri','Kısa sorular, çözümlü sonuçlar'),('50 soruluk süreli deneme','Sınav süresiyle tam bir tur'),('Kendine göre ayarla','Dil, sınav bilgisi ve kaynaklar tek yerde'),('DGS formatında özgün sorular','Sınav tarzında hazırlanmış sorular')],
'ar':[('1001 سؤال لاختبار DGS','ستة أقسام من المنطق اللفظي إلى الهندسة'),('شرح لكل إجابة','اعرف لماذا الخيار الصحيح صحيح'),('المنطق اللفظي خطوة بخطوة','تتحول المعطيات إلى ترتيب واضح'),('أسئلة الفقرة مع التعليل','اقرأ وأجب ثم راجع المنطق'),('الهندسة ومسائل الرياضيات','أسئلة قصيرة بنتائج محلولة'),('اختبار تجريبي مؤقت من 50 سؤالاً','جولة كاملة بوقت الامتحان'),('اضبطه كما تحب','اللغة ومعلومات الامتحان والمصادر في مكان واحد'),('أسئلة أصلية بنمط الامتحان','أسئلة مكتوبة بصيغة DGS')]}
for loc,rawlang in (('en-US','en'),('tr-TR','tr'),('ar','ar')):
    rtl=loc=='ar'; od=f'{R}/fastlane/metadata/android/{loc}/images'; os.makedirs(od+'/phoneScreenshots',exist_ok=True)
    for i,(n,(t,s)) in enumerate(zip(order,caps[loc]),1):
        frame(f'{R}/build/store_shots/{rawlang}/{n}.png',t,s,f'{od}/phoneScreenshots/{i:02d}.png',pal,ARB if rtl else LAT,ARR if rtl else LATR,rtl=rtl,lang='ar' if rtl else None,crop_top=0)
    ft={'en-US':('DGS Prep: Dikey Geçiş','1,001 explained questions and timed mocks'),'tr-TR':('DGS Hazırlık: Dikey Geçiş','1.001 açıklamalı soru ve süreli deneme'),'ar':('مراجعة امتحان DGS التركي','1001 سؤال بالشرح واختبارات موقوتة')}[loc]
    feature(f'{R}/assets/icon/icon.png',ft[0],ft[1],[f'{R}/build/store_shots/{rawlang}/1.png',f'{R}/build/store_shots/{rawlang}/3.png'],f'{od}/featureGraphic.png',pal,ARB if rtl else LAT,ARR if rtl else LATR,rtl=rtl,lang='ar' if rtl else None)
print('done')
