#!/usr/bin/env python3
from bank_guard import guard  # refuses a build that would lose a shipped question
"""Generate DGS question banks. All questions are original, written for this app."""
import json, os, collections

def a5(bank, i, q, choices, ans, exp):
    assert len(choices) == 4 and 0 <= ans < 4
    return dict(id=f'{bank}-{i+1:03d}', q=q, choices=choices, answer=ans, explanation=exp)

BANKS = collections.OrderedDict()

ta = []  # turkce-anlam
ta.append(a5('turkce-anlam', len(ta), '"Bu karar, şirketin geleceği açısından bir dönüm noktası oldu." cümlesinde "dönüm noktası" sözüyle anlatılmak istenen nedir?',
    ["Yeni bir başlangıcın habercisi olan önemli değişim","Küçük ve önemsiz bir değişiklik","Uzun süredir beklenen sıradan bir olay","Geçici bir duraklama dönemi"], 0,
    'Dönüm noktası, bir gelişmede gidişatı değiştiren önemli evre anlamında mecazdır.'))
ta.append(a5('turkce-anlam', len(ta), 'Aşağıdaki cümlelerin hangisinde "ağır" sözcüğü mecaz anlamıyla kullanılmıştır?',
    ["Yük ağır olduğu için arabayı iki kişi itti.","Toplantıda ağır bir hava vardı, kimse konuşmadı.","Bu çanta içindeki kitaplar yüzünden çok ağır.","Ağır eşyaları alt kata merdivenle indirdik."], 1,
    'İkinci cümlede "ağır" sözcüğü ortamın kasvetli olması anlamında mecazdır.'))
ta.append(a5('turkce-anlam', len(ta), '"gül" sözcüğü aşağıdaki cümlelerin hangisinde eş sesli (sesteş) anlamıyla kullanılmıştır?',
    ["Vazodaki güller bir hafta dayandı.","Anneme bir demet gül aldım.","Bahçedeki gül sabah açmıştı.","Onun hâline bakınca gül geldi içimden."], 3,
    'Son cümledeki "gül" gülmek eyleminden türemiş sesteştir; ilk üçündeki "gül" çiçek adıdır.'))
ta.append(a5('turkce-anlam', len(ta), '"sıcak" sözcüğü aşağıdaki cümlelerin hangisinde gerçek anlamının dışında kullanılmıştır?',
    ["Çorba sıcak olduğu için bekletip içti.","Sıcak hava öğleden sonra bunaltıcıydı.","İki ülke arasında sıcak ilişkiler kuruldu.","Kışın sıcak bir odada oturmayı sever."], 2,
    'Üçüncü cümlede "sıcak" samimi, içten anlamıyla mecazdır.'))
ta.append(a5('turkce-anlam', len(ta), '"el" sözcüğü aşağıdaki cümlelerin hangisinde "yabancı" anlamında kullanılmıştır?',
    ["Elindeki kitabı masaya bıraktı.","Köye el geldiği pek görülmemişti.","Eline sağlık, yemek çok güzel olmuş.","El emeği göz nuru bir halıydı bu."], 1,
    'İkinci cümlede "el" yabancı kişi anlamındadır.'))
ta.append(a5('turkce-anlam', len(ta), 'Aşağıdaki cümlelerin hangisinde altı çizili sözcük soyut bir anlam taşımaktadır?',
    ["Bahçedeki güller sabah açmıştı.","Güzellik göreceli bir kavramdır aslında.","Masadaki güzel tabağı annesine verdi.","Güzel bir manzara karşısında oturduk."], 1,
    '"Güzellik" duyularla algılanamayan soyut bir kavramdır.'))
ta.append(a5('turkce-anlam', len(ta), '"derin" sözcüğü aşağıdakilerin hangisinde mecaz anlamıyla kullanılmıştır?',
    ["Kuyu derin olduğu için kova dibe ulaşmadı.","Gölün derin yerlerinde balık azdı.","Konuşması derin düşüncelere sevk etti bizi.","Derin bir çukur kazıp temeli attılar."], 2,
    'Üçüncü cümlede "derin" anlam bakımından yoğun, düşündürücü anlamındadır.'))
ta.append(a5('turkce-anlam', len(ta), '"boş" sözcüğü aşağıdaki cümlelerin hangisinde gerçek anlamıyla kullanılmıştır?',
    ["Boş konuşup durma, işine bak.","Oda boş olduğu için hemen yerleştik.","Boş vaatlerle kimseyi kandıramazsın.","Boş hayaller kurmak zaman kaybıdır."], 1,
    'İkinci cümlede "boş" içi dolu olmayan anlamında gerçek anlamındadır.'))
ta.append(a5('turkce-anlam', len(ta), 'Aşağıdaki altı çizili sözcüklerden hangisi cümleye "pek çok, çok sayıda" anlamı katmaktadır?',
    ["Sınavda kırk öğrenci başarılı oldu.","Kırk yıllık dostum, hatırımı kırmaz.","Saat tam kırkta toplantı başladı.","Kırkıncı sayfada önemli bir bilgi var."], 1,
    'İkinci cümlede "kırk" çokluk bildiren mecaz bir kullanımdır.'))
ta.append(a5('turkce-anlam', len(ta), '"düşmek" sözcüğü aşağıdaki cümlelerin hangisinde "hatırlamak, akla gelmek" anlamında kullanılmıştır?',
    ["Merdivenden düşüp ayağını incitti.","Eski günler aklıma düştü birden.","Yapraklar sonbaharda yere düşer.","Fiyatlar bu ay belirgin şekilde düştü."], 1,
    'İkinci cümlede "düşmek" akla gelmek anlamında mecazdır.'))
ta.append(a5('turkce-anlam', len(ta), 'Aşağıdaki cümlelerin hangisinde terim anlamlı bir sözcük kullanılmıştır?',
    ["Bu hikâyenin konusu savaş yıllarında geçiyor.","Romanın konusu herkesi derinden etkiledi.","Fizikte ivme, hızın zamana göre değişimidir.","Konuşmasında konuyu fazla uzattı."], 2,
    'Üçüncü cümledeki "ivme" fiziğe özgü terim anlamlı bir sözcüktür.'))
ta.append(a5('turkce-anlam', len(ta), '"yüz" sözcüğü aşağıdaki cümlelerin hangisinde deyim içinde kullanılmıştır?',
    ["Yüzünü soğuk suyla yıkayıp uyandı.","Yüz metre mesafe kalınca hızlandı.","Bu olaydan sonra yüzüme bakamaz oldu.","Yüzündeki tebessüm herkesi rahatlattı."], 2,
    '"Yüzüne bakamamak" utanç bildiren bir deyimdir.'))
ta.append(a5('turkce-anlam', len(ta), '"tatlı" sözcüğü aşağıdakilerin hangisinde mecaz anlamıyla kullanılmıştır?',
    ["Tatlı olarak kadayıf ikram edildi.","Bu elma beklediğimden daha tatlı çıktı.","Tatlı diliyle herkesi ikna edebilirdi.","Çaya iki kaşık şeker attı, tatlı oldu."], 2,
    'Üçüncü cümlede "tatlı dil" güler yüzlü, yumuşak konuşma anlamındadır.'))
ta.append(a5('turkce-anlam', len(ta), 'Aşağıdaki cümlelerin hangisinde "ekmek" sözcüğü "geçim, kazanç" anlamında kullanılmıştır?',
    ["Fırından taze ekmek alıp eve döndü.","Bu iş onun ekmek teknesi sayılır.","Ekmeği ikiye bölüp arkadaşıyla paylaştı.","Kahvaltıda ekmek üstüne peynir koydu."], 1,
    '"Ekmek teknesi" geçim kaynağı anlamında mecazdır.'))
ta.append(a5('turkce-anlam', len(ta), '"göz" sözcüğü aşağıdaki cümlelerin hangisinde "pınar, kaynak" anlamında kullanılmıştır?',
    ["Gözü yaşlı bir şekilde anlatıyordu.","Dağın eteğinde berrak bir göze vardı.","Gözünü kitaptan ayırmadan okudu.","Herkesin gözü onun üzerindeydi."], 1,
    'İkinci cümlede "göze" su kaynağı anlamındadır.'))
ta.append(a5('turkce-anlam', len(ta), 'Aşağıdaki cümlelerin hangisinde nitel anlamlı bir sözcük kullanılmıştır?',
    ["Toplantı iki saat sürdü.","Bahçede üç elma ağacı var.","Yorgun bir ifadeyle içeri girdi.","Sınavdan yetmiş puan aldı."], 2,
    '"Yorgun" bir nitelik bildirir; nicel anlam sayılabilen ölçüde olmayı gerektirir.'))
ta.append(a5('turkce-anlam', len(ta), '"uzun" sözcüğü aşağıdakilerin hangisinde mecaz anlamıyla kullanılmıştır?',
    ["Uzun bir yolculuğun ardından eve vardı.","Masada uzun bir tahta parçası duruyordu.","Uzun boyuyla hemen fark ediliyordu.","Uzun sözün kısası, projeyi erteledik."], 3,
    '"Uzun sözün kısası" kalıplaşmış bir sözdür; "uzun" burada mecazdır.'))
ta.append(a5('turkce-anlam', len(ta), '"kalem" sözcüğü aşağıdaki cümlelerin hangisinde "yazarlık, yazı işi" anlamında kullanılmıştır?',
    ["Kalemini masanın üstünde unutmuş.","Kurşun kalemi kalemtraşla açtı.","Kalemi kuvvetli bir yazardı o.","Bu kalem artık yazmıyor, değiştir."], 2,
    'Üçüncü cümlede "kalem" yazma yeteneği, üslup gücü anlamındadır.'))
ta.append(a5('turkce-anlam', len(ta), 'Aşağıdaki cümlelerin hangisinde eş anlamlı sözcükler birlikte kullanılmıştır?',
    ["Çocuk bahçede koşup oynuyordu.","Yalan dolanla bir yere varılmaz.","Akşam olunca eve döndüler.","Kitabı dikkatle okuyup not aldı."], 1,
    '"Yalan" ve "dolan" yakın anlamlı sözcüklerin birlikte kullanılmasıdır.'))
ta.append(a5('turkce-anlam', len(ta), '"Beklenen misafir nihayet teşrif etti." cümlesindeki "teşrif etmek" sözünün anlamı nedir?',
    ["Gelip bir yeri şereflendirmek, gelmek","Geç kalmak, oyalanmak","Daveti geri çevirmek","Sessizce ayrılmak"], 0,
    'Teşrif etmek, gelmek anlamında kullanılan kibar bir sözdür.'))
ta.append(a5('turkce-anlam', len(ta), 'Aşağıdaki cümlelerin hangisinde karşıt anlamlı sözcükler bir arada kullanılmıştır?',
    ["Sabah erkenden yola çıktılar.","Gece gündüz demeden çalıştı.","Kapıyı yavaşça açıp içeri girdi.","Bahçedeki çiçekler açmaya başladı."], 1,
    '"Gece" ile "gündüz" karşıt anlamlı sözcüklerdir.'))
ta.append(a5('turkce-anlam', len(ta), '"açık" sözcüğü aşağıdaki cümlelerin hangisinde "dürüst, içten" anlamında kullanılmıştır?',
    ["Pencere açık kaldığı için oda serinledi.","Açık renk duvarlar odayı ferah gösteriyor.","Konuşmasında açık bir dille anlattı her şeyi.","Açık alanda piknik yapmaya karar verdik."], 2,
    'Üçüncü cümlede "açık" içten, net, dürüst anlamındadır.'))
ta.append(a5('turkce-anlam', len(ta), '"yaprak" sözcüğü aşağıdaki cümlelerin hangisinde gerçek anlamının dışında kullanılmıştır?',
    ["Ağacın yaprakları sararmaya başladı.","Defterden bir yaprak koparıp not aldı.","Gülün yaprakları yere dökülmüştü.","Rüzgâr yaprakları sokağa savurdu."], 1,
    'İkinci cümlede "yaprak" kağıt, sayfa anlamındadır.'))
ta.append(a5('turkce-anlam', len(ta), '"Bu olay bardağı taşıran son damla oldu." cümlesindeki deyimin anlamı nedir?',
    ["Sabır sınırını aşan son davranış","Beklenmedik bir iyi haber","Küçük ama sevindirici bir gelişme","Herkesi şaşırtan bir başarı"], 0,
    '"Bardağı taşıran son damla" sabrın tükendiği son olayı anlatır.'))
ta.append(a5('turkce-anlam', len(ta), 'Aşağıdaki cümlelerin hangisinde "güneş" sözcüğü mecaz anlamıyla kullanılmıştır?',
    ["Güneş öğle vakti tepede parlıyordu.","Bulutlar güneşi tamamen kapladı.","Annemiz evin güneşiydi, her yeri aydınlatırdı.","Güneş batınca hava serinledi."], 2,
    'Üçüncü cümlede "güneş" sevilen, merkez kişi anlamında mecazdır.'))
ta.append(a5('turkce-anlam', len(ta), '"ekmek parası" sözüyle anlatılmak istenen nedir?',
    ["Geçimi sağlayacak kazanç","Sadece ekmek almaya yeten para","Günlük harçlık miktarı","Birikmiş büyük servet"], 0,
    '"Ekmek parası" temel geçimi sağlayan kazanç demektir.'))
ta.append(a5('turkce-anlam', len(ta), 'Aşağıdaki cümlelerin hangisinde somut anlamlı bir sözcük kullanılmıştır?',
    ["Mutluluk parayla satın alınmaz.","Dürüstlük her kapıyı açar.","Masadaki elmayı alıp ısırdı.","Özgürlük insanın doğal hakkıdır."], 2,
    '"Elma" duyularla algılanabilen somut bir varlıktır.'))
ta.append(a5('turkce-anlam', len(ta), '"kol" sözcüğü aşağıdaki cümlelerin hangisinde "bölüm, branş" anlamında kullanılmıştır?',
    ["Kolunu kapıya çarpıp incitti.","Sendikanın eğitim kolu toplandı.","Kollarını sıvayıp işe koyuldu.","Çocuk annesinin koluna girdi."], 1,
    'İkinci cümlede "kol" bir kuruluşun bölümü anlamındadır.'))
ta.append(a5('turkce-anlam', len(ta), '"baş" sözcüğü aşağıdaki cümlelerin hangisinde "önder, yönetici" anlamında kullanılmıştır?',
    ["Başı ağrıdığı için erken yattı.","Kervanın başını deneyimli bir rehber çekiyordu.","Başını çevirip pencereden baktı.","Suyun başı kalabalık olunca bekledi."], 1,
    'İkinci cümlede "baş" öncü, yönetici kişi anlamındadır.'))
ta.append(a5('turkce-anlam', len(ta), 'Aşağıdaki cümlelerin hangisinde "acı" sözcüğü mecaz anlamıyla kullanılmıştır?',
    ["Acı biber yemekleri yakıcı yaptı.","Dişi acıyınca hekime başvurdu.","Kaybettiği arkadaşının acısı hâlâ taze.","Acı ilacı düzenli içmesi gerekiyordu."], 2,
    'Üçüncü cümlede "acı" ruhsal üzüntü, elem anlamındadır.'))
BANKS['turkce-anlam'] = ta


par = []  # paragraf
par.append(a5('paragraf', len(par), 'Teknoloji, iletişimi hızlandırdı; ancak derinliği de azalttı. Kısa mesajlar, emojiler ve anlık bildirimler, uzun ve düşünceli konuşmaların yerini almaya başladı. İnsanlar artık birbirlerini dinlemek yerine, bir sonraki mesajı bekliyor.\nBu parçada asıl anlatılmak istenen nedir?',
    ["Teknolojinin iletişimi hızlandırırken niteliğini düşürdüğü","Teknolojinin hayatı her yönden kolaylaştırdığı","Kısa mesajların mektuptan daha yararlı olduğu","İnsanların teknolojiyi hiç kullanmaması gerektiği"], 0,
    'Parça, hız kazancına karşılık iletişim derinliğinin kaybolduğu eleştirisini taşıyor.'))
par.append(a5('paragraf', len(par), 'Okuma alışkanlığı, çocuklarda empati gelişimini destekler. Roman kahramanlarının duygularını takip eden çocuk, gerçek hayatta da başkalarının bakış açısını anlamada daha başarılı olur. Bu nedenle edebiyat, yalnızca bir ders değil, bir yaşam becerisidir.\nBu parçaya göre edebiyatın çocuk gelişimindeki rolü nedir?',
    ["Empati becerisini güçlendiren bir yaşam becerisi kazandırması","Çocukların ders notlarını yükseltmesi","Çocukları sosyal ortamlardan uzaklaştırması","Yalnızca okul başarısını artırması"], 0,
    'Parçada edebiyatın empati yoluyla yaşam becerisi kazandırdığı vurgulanıyor.'))
par.append(a5('paragraf', len(par), 'Şehirlerde yeşil alanların azalması, yalnızca estetik bir kayıp değildir. Araştırmalar, parklara ve ağaçlara erişimi olan insanların stres düzeylerinin daha düşük olduğunu gösteriyor. Yeşil alan, kentlinin ruhsal sağlığı için altyapı kadar gereklidir.\nParçanın ana düşüncesi nedir?',
    ["Yeşil alanların kent sakinlerinin ruhsal sağlığı için zorunlu bir ihtiyaç olduğu","Şehirlerin estetik açıdan daha güzel tasarlanması gerektiği","Stresin yalnızca yeşil alanla azaltılabileceği","Araştırmaların şehirleşmeyi desteklediği"], 0,
    'Parça, yeşil alanın estetik değerinin ötesinde ruhsal sağlık için gerekliliğini savunur.'))
par.append(a5('paragraf', len(par), 'Başarılı insanların ortak özelliği, yetenekten çok sürekliliktir. Küçük ama düzenli adımlar, aralıklı büyük çabalardan daha kalıcı sonuç verir. Bir günde on saat çalışıp bir hafta bırakmaktansa, her gün bir saat çalışmak daha verimlidir.\nBu parçada vurgulanan düşünce nedir?',
    ["Düzenli çabanın aralıklı yoğun çabalardan daha etkili olduğu","Yeteneğin başarı için yeterli olduğu","Günde on saat çalışmanın gerekliliği","Başarının şansa bağlı olduğu"], 0,
    'Parça, süreklilik ve düzenli çalışmanın önemini vurguluyor.'))
par.append(a5('paragraf', len(par), 'Dijital çağda bilgiye ulaşmak kolaylaştı; ama doğru bilgiye ulaşmak zorlaştı. Herkes içerik üretebildiği için güvenilir kaynağı ayırt etmek, okuryazarlığın yeni biçimi hâline geldi. Eleştirel düşünme, bu yüzden okulların en temel kazanımı olmalıdır.\nBu parçadan çıkarılabilecek sonuç nedir?',
    ["Günümüzde eleştirel düşünme becerisinin önemi artmıştır","İnternetteki bilgilerin tamamı yanlıştır","Okullar artık gereksiz hâle gelmiştir","İçerik üretmek tamamen yasaklanmalıdır"], 0,
    'Parça, bilgi bolluğunda güvenilirliği ayırt etme becerisinin gerekliliğini sonuç olarak sunuyor.'))
par.append(a5('paragraf', len(par), 'Bir dili öğrenmenin en etkili yolu, o dili günlük yaşamın parçası hâline getirmektir. Dilbilgisi kurallarını ezberlemek tek başına yeterli değildir; dili duymak, konuşmak ve hata yapmaktan korkmamak gerekir. Hata, öğrenmenin doğal bir basamağıdır.\nParçaya göre dil öğreniminde belirleyici olan nedir?',
    ["Dilin günlük yaşamda aktif olarak kullanılması","Dilbilgisi kurallarının eksiksiz ezberlenmesi","Hata yapmaktan tamamen kaçınılması","Yalnızca yazılı kaynaklarla çalışılması"], 0,
    'Parça, aktif kullanımın ve hata korkusunun aşılmasının önemini belirtiyor.'))
par.append(a5('paragraf', len(par), 'Uyku, öğrenmenin görünmez ortağıdır. Gün içinde edinilen bilgiler, derin uyku sırasında belleğe yerleşir. Bu nedenle sınavdan önce sabahlamak, bilgiyi korumak yerine onu riske atmak demektir.\nBu parçada uykunun öğrenmeyle ilişkisi nasıl açıklanmaktadır?',
    ["Uykunun öğrenilen bilgilerin kalıcılaşmasında rol oynadığı","Uykunun sınav kaygısını artırdığı","Uykunun öğrenmeyi yavaşlattığı","Az uyumanın hafızayı güçlendirdiği"], 0,
    'Parça, derin uykunun bilgileri belleğe yerleştirdiğini söylüyor.'))
par.append(a5('paragraf', len(par), 'Kütüphaneler yalnızca kitap deposu değildir; sessiz çalışma alanları, atölyeler ve topluluk buluşmalarıyla kentin sosyal dokusunun parçasıdır. İnternet çağında bile kütüphane, erişimi olmayanlar için bilgiye açılan ücretsiz kapıdır.\nParçada kütüphanelerin hangi işlevi özellikle vurgulanmaktadır?',
    ["Toplumsal yaşama katkı sağlayan çok işlevli alanlar olmaları","Yalnızca eski kitapları saklamaları","İnternetin yerini tamamen almaları","Sadece öğrencilere hizmet vermeleri"], 0,
    'Parça, kütüphanelerin kitap ötesindeki sosyal işlevlerini öne çıkarıyor.'))
par.append(a5('paragraf', len(par), 'Reklamlar, ihtiyacımız olmayan ürünleri bile arzulanır kılar. Bunu, ürünü değil duyguyu satarak yaparlar: mutluluk, statü, ait olma hissi. Bilinçli tüketici, satın aldığı şeyin ürün mü yoksa bir duygu vaadi mi olduğunu sorgular.\nParçanın yazarına göre reklamların temel stratejisi nedir?',
    ["Ürün yerine duyguları pazarlamak","Fiyatları düşük göstermek","Sadece kaliteli ürünleri tanıtmak","Tüketiciye doğru bilgi vermek"], 0,
    'Yazar, reklamların duygu satışı üzerine kurulu olduğunu savunuyor.'))
par.append(a5('paragraf', len(par), 'İklim değişikliği, gelecek kuşakların sorunu değil; bugünün gerçeğidir. Kuraklık, sel ve aşırı hava olayları artık haberlerin sıradan başlıkları hâline geldi. Çözüm, bireysel küçük adımların yanında sistemli ve kararlı politikalar gerektirir.\nBu parçada altı çizilen düşünce nedir?',
    ["İklim değişikliğiyle mücadelede hem bireysel hem kurumsal çaba gerektiği","İklim değişikliğinin yalnızca geleceği ilgilendirdiği","Bireysel çabaların tek başına yeterli olduğu","Haberlerin iklim konusunu abarttığı"], 0,
    'Parça, çözümün iki düzeyde (birey ve politika) gerektiğini belirtiyor.'))
par.append(a5('paragraf', len(par), 'Sporun çocuklara kazandırdığı en değerli şey kupa değil, yenilgiyle baş etme becerisidir. Kaybetmeyi öğrenen çocuk, hayatın diğer alanlarında da pes etmek yerine yeniden denemeyi bilir.\nBu parçaya göre sporun çocuk gelişimine asıl katkısı nedir?',
    ["Yenilgiyi kabullenip tekrar deneme alışkanlığı kazandırması","Çocukları profesyonel sporcu yapması","Ders başarısını doğrudan yükseltmesi","Rekabet duygusunu tamamen yok etmesi"], 0,
    'Parçada asıl kazanımın yenilgiyle baş etme olduğu söyleniyor.'))
par.append(a5('paragraf', len(par), 'Bir fikri savunmanın en sağlam yolu, karşı görüşü iyi bilmekten geçer. Kendi tezine güvenen kişi, karşı kanıtları incelemekten çekinmez; çünkü sağlam düşünce, sorgulamadan güçlenerek çıkar.\nParçaya göre karşı görüşü incelemenin yararı nedir?',
    ["Kendi düşüncesinin sağlamlığını sınamayı sağlaması","Karşı tarafı ikna etmeyi garantilemesi","Tartışmadan kaçınmayı öğretmesi","Kendi tezinden vazgeçilmesine yol açması"], 0,
    'Parça, karşı görüşü bilmenin kendi tezini güçlendirdiğini savunuyor.'))
par.append(a5('paragraf', len(par), 'Şehir yaşamının hızı, insanları birbirine yabancılaştırıyor. Apartmanda yıllarca yan yana yaşayıp birbirini tanımayan komşular, modern kentin sıradan manzarası oldu. Oysa dayanışma, kenti yaşanır kılan görünmez altyapıdır.\nParçada "görünmez altyapı" sözüyle ne anlatılmak istenmiştir?',
    ["Komşuluk ilişkilerinin kent yaşamının temel bir öğesi olduğu","Kentin yol ve su şebekesinin yenilenmesi gerektiği","Apartmanlarda güvenlik önlemlerinin yetersizliği","Kentin betonlaşmasının hız kazanması"], 0,
    'Mecaz, dayanışmanın kent yaşamını ayakta tutan temel olduğunu anlatıyor.'))
par.append(a5('paragraf', len(par), 'Bazı insanlar kitapları bir kez okur, bazıları defalarca. İkinci okumada metin değişmez; değişen okurdur. Hayat tecrübesi arttıkça aynı satırlar yeni anlamlar kazanır.\nBu parçadan çıkarılabilecek yargı nedir?',
    ["Aynı kitabın farklı dönemlerde farklı anlamlar taşıyabileceği","Kitapların bir kez okunmasının yeterli olduğu","Okumanın yaşla birlikte azaldığı","Eski kitapların yenilerinden üstün olduğu"], 0,
    'Parça, okurun değişimiyle metnin anlamının da değiştiğini anlatıyor.'))
par.append(a5('paragraf', len(par), 'Gönüllülük, yalnızca yardım edilene değil, yardım edene de kazandırır. Araştırmalar, düzenli gönüllülük yapanların yaşam doyumlarının daha yüksek olduğunu ortaya koyuyor. Vermek, görünüşte kaybettirir; gerçekte çoğaltır.\nParçanın son cümlesinde anlatılmak istenen nedir?',
    ["Yardım etmenin kişiye ruhsal kazanç sağladığı","Gönüllülüğün maddi kayıplara yol açtığı","Araştırmaların gönüllülüğü desteklemediği","Vermenin kişiyi yoksullaştırdığı"], 0,
    'Son cümle, vermenin kişiye doyum ve mutluluk olarak döndüğünü mecazla anlatıyor.'))
par.append(a5('paragraf', len(par), 'Bilim insanı, kesinlikten çok şüpheyle beslenir. Bir kuram, onu çürütmeye adanmış sayısız sınavdan sağ çıktıkça güven kazanır. Bilimde "kesin doğru" yoktur; bugüne dek çürütülememiş açıklamalar vardır.\nParçada bilimsel bilginin hangi özelliği vurgulanmaktadır?',
    ["Sürekli sınanabilir ve değişebilir olması","Tartışmaya kapalı ve kesin olması","Yalnızca uzmanların anlayabileceği olması","Deneye ihtiyaç duymaması"], 0,
    'Parça, bilimsel bilginin sınanabilirliğini ve geçiciliğini vurguluyor.'))
par.append(a5('paragraf', len(par), 'Sosyal medyada beğeni sayısı, çoğu zaman içeriğin niteliğini değil, duygusal etkisini ölçer. Öfke ve şaşkınlık uyandıran paylaşımlar daha hızlı yayılır. Bu yüzden "çok konuşulan" ile "değerli olan" çoğu kez aynı şey değildir.\nParçaya göre beğeni sayıları neyi gösterir?',
    ["İçeriğin duygusal etki gücünü, mutlaka niteliğini değil","İçeriğin bilimsel doğruluğunu","Yazarın uzmanlık düzeyini","Paylaşımın kalıcı değerini"], 0,
    'Parça, beğeninin nitelikten çok duygusal etkiyi yansıttığını söylüyor.'))
par.append(a5('paragraf', len(par), 'Tarım, yalnızca toprağı işlemek değildir; suyu, iklimi ve pazarı birlikte okumaktır. Bilgiyle tarım yapan çiftçi, gelenekle yetinen çiftçiden her koşulda bir adım öndedir.\nBu parçada çiftçiliğin hangi yönü öne çıkarılmaktadır?',
    ["Çok yönlü bilgi gerektiren bir uğraş olması","Yalnızca fiziksel güç istemesi","Pazardan tamamen bağımsız olması","Geleneksel yöntemlerin üstünlüğü"], 0,
    'Parça, tarımın su-iklim-pazar bilgisini birlikte gerektirdiğini söylüyor.'))
par.append(a5('paragraf', len(par), 'Erken kalkmak başarının garantisi değildir; önemli olan uyanık saatlerin nasıl kullanıldığıdır. Kimi insan sabah verimlidir, kimi gece. Kendi biyolojik ritmini tanıyan, gününü ona göre planlar.\nParçanın ana düşüncesi nedir?',
    ["Verimliliğin kişinin kendi ritmine uygun planlamayla sağlandığı","Erken kalkanın her zaman başarılı olduğu","Gece çalışmanın zararlı olduğu","Uyku düzeninin başarıyla ilgisiz olduğu"], 0,
    'Parça, kişisel ritmi tanıyıp planlamanın önemini savunuyor.'))
par.append(a5('paragraf', len(par), 'Müzeler, tarihin sessiz tanıklarını bugüne taşır. Bir toplum, geçmişini müzelerinde sakladıkça kimliğini geleceğe aktarır. Müzeyi korumak, hafızayı korumaktır.\nParçada müzelerin toplum için önemi nasıl açıklanmaktadır?',
    ["Kültürel kimliğin kuşaktan kuşağa aktarılmasını sağlamaları","Turizm gelirini artırmaları","Yalnızca araştırmacılara hizmet vermeleri","Eski eşyaları depolamaları"], 0,
    'Parça, müzelerin kimlik ve hafıza aktarımındaki rolünü vurguluyor.'))
par.append(a5('paragraf', len(par), 'Dinleme, iletişimin yarısıdır; ama en ihmal edilen yarısı. İyi bir dinleyici, cevap hazırlamak için değil, anlamak için dinler. Bu fark, ilişkilerin kalitesini belirler.\nParçaya göre iyi dinlemeyi kötü dinlemeden ayıran nedir?',
    ["Cevap vermek yerine anlamaya odaklanması","Hiç konuşmamak","Karşıdakini onaylamak","Konuyu çabuk değiştirmek"], 0,
    'Parça, anlamak için dinlemenin ayırt edici özellik olduğunu söylüyor.'))
par.append(a5('paragraf', len(par), 'Trafik kazalarının büyük bölümü insan hatasından kaynaklanır. Hız tutkusu, dikkatsizlik ve kurallara saygısızlık, her yıl binlerce yaşamı karartır. En gelişmiş güvenlik sistemi bile sorumlu sürücünün yerini tutamaz.\nParçanın ana düşüncesi nedir?',
    ["Kazaların önlenmesinde sürücü sorumluluğunun belirleyici olduğu","Güvenlik sistemlerinin gereksiz olduğu","Kazaların kaçınılmaz olduğu","Hız limitlerinin kaldırılması gerektiği"], 0,
    'Parça, insan hatasının ve sorumluluğun altını çiziyor.'))
par.append(a5('paragraf', len(par), 'Bir ülkenin kalkınması, ürettiği bilgiyle ölçülür. Hammadde satan ekonomiler kırılgan; bilgi üreten ekonomiler dirençlidir. Bu yüzden eğitime yapılan yatırım, geleceğe yapılan en kârlı yatırımdır.\nParçadan çıkarılabilecek sonuç nedir?',
    ["Eğitim yatırımının ekonomik direnç için temel olduğu","Hammadde satışının en kârlı yol olduğu","Bilginin ekonomiyle ilgisiz olduğu","Kalkınmanın yalnızca sanayiye bağlı olduğu"], 0,
    'Parça, bilgi üretimini eğitim yatırımına bağlıyor.'))
par.append(a5('paragraf', len(par), 'Sanat, insana kendini tanıma aynasıdır. Bir tablo, bir şiir ya da bir melodi; insanın söze dökemediği duyguları görünür kılar. Sanatsız kalan toplum, iç sesinden yoksun kalır.\nParçada sanatın işlevi nasıl tanımlanmaktadır?',
    ["İnsanın duygularını dışavurmasına aracılık etmesi","Toplumu eğlendirmesi","Maddi kazanç sağlaması","Günlük sorunları unutturması"], 0,
    'Parça, sanatın içsel duyguları görünür kıldığını söylüyor.'))
par.append(a5('paragraf', len(par), 'Başarıya giden yolda yetenek bir bilet, çalışma ise yolculuğun kendisidir. Bileti olup trene binmeyen, istasyonda kalır.\nBu parçadaki benzetmeyle ne anlatılmak istenmiştir?',
    ["Yeteneğin tek başına yeterli olmadığı, çalışmanın asıl belirleyici olduğu","Yeteneğin gereksiz olduğu","Çalışmanın yetenek olmadan anlamsız olduğu","Başarının tamamen şansa bağlı olduğu"], 0,
    'Benzetme, yeteneğin potansiyel, çalışmanın ise gerçekleştirici olduğunu anlatıyor.'))
par.append(a5('paragraf', len(par), 'Yerel yönetimlerin en görünmez ama en hayati hizmeti altyapıdır. Kimsenin fark etmediği kanalizasyon, arızalandığı gün kentin gündemine oturur. İyi yönetim, sorun çıkmadan önce bakım yapan yönetimdir.\nParçada vurgulanan yönetim anlayışı nedir?',
    ["Sorunlar ortaya çıkmadan önleyici bakım yapılması","Yalnızca görünür yatırımlara öncelik verilmesi","Arıza sonrası hızlı müdahale edilmesi","Altyapının özel sektöre devredilmesi"], 0,
    'Parça, önleyici yönetim anlayışını övüyor.'))
par.append(a5('paragraf', len(par), 'Bilgi çağında öğretmenin rolü, bilgiyi aktaran değil, öğrenmeyi öğreten kişiye dönüşmektedir. Ezberlenen bilgi unutulur; öğrenme becerisi kazanan öğrenci ise hayat boyu kendi öğretmenidir.\nParçaya göre çağdaş öğretmenin asıl görevi nedir?',
    ["Öğrenciye öğrenme becerisi kazandırmak","Müfredatı eksiksiz bitirmek","Sınav başarısını yükseltmek","Disiplini sağlamak"], 0,
    'Parça, öğretmenin bilgi aktarıcıdan öğrenme rehberine dönüşümünü anlatıyor.'))
par.append(a5('paragraf', len(par), 'Geri dönüşüm, bireysel bir tercih değil, toplumsal bir sorumluluktur. Her atık, doğaya ya bir yük ya bir kaynak olarak döner. Seçimi yapan, çöpü atarken birkaç saniye ayıran herkestir.\nParçada geri dönüşümün kimin sorumluluğu olduğu söylenmektedir?',
    ["Her bireyin günlük seçimleriyle katıldığı toplumsal bir sorumluluk","Yalnızca belediyelerin sorumluluğu","Sadece sanayinin görevi","Gönüllü kuruluşların işi"], 0,
    'Parça, sorumluluğun her bireye ait olduğunu vurguluyor.'))
par.append(a5('paragraf', len(par), 'Tarih, ezberlenecek tarihler listesi değil; neden-sonuç ilişkilerinin bütünüdür. Olayları bağlamlarıyla kavrayan kişi, bugünü de daha sağlıklı okur.\nParçaya göre tarih öğrenmenin yararı nedir?',
    ["Günümüz olaylarını daha doğru yorumlama becerisi kazandırması","Ezber yeteneğini geliştirmesi","Geçmişe özlem duyurması","Meslek seçiminde yardımcı olması"], 0,
    'Parça, tarihsel düşünmenin bugünü anlamayı kolaylaştırdığını söylüyor.'))
par.append(a5('paragraf', len(par), 'Bütçe yapmak, parayı kısmak değil, öncelikleri netleştirmektir. Nereye harcadığını bilen kişi, aynı gelirle daha çok biriktirir; çünkü savurganlık çoğu zaman fark edilmez bir alışkanlıktır.\nParçada savurganlığın özelliği olarak ne vurgulanmaktadır?',
    ["Çoğu zaman farkında olunmadan sürdürülen bir alışkanlık olması","Yalnızca yüksek gelirlilerde görülmesi","Tamamen engellenemez bir durum olması","Yalnızca lüks harcamalardan kaynaklanması"], 0,
    'Parça, savurganlığın fark edilmeyen alışkanlık olduğunu belirtiyor.'))
par.append(a5('paragraf', len(par), 'Ekip çalışmasında en zor sınav, başarının paylaşılmasıdır. Başarısızlıkta suçlu aramak kolay, başarıda "biz" demek erdemdir. Gerçek lider, övgüyü ekibe dağıtan kişidir.\nParçada liderliğin hangi özelliği övülmektedir?',
    ["Başarının övgüsünü ekiple paylaşması","Hataları hızla düzeltmesi","Kararları tek başına alması","Çalışanları yakından denetlemesi"], 0,
    'Parça, övgüyü paylaşan lideri erdemli sayıyor.'))
BANKS['paragraf'] = par

sm = []  # sozel-mantik
sm.append(a5('sozel-mantik', len(sm), 'Ali, Bekir ve Cem bir yarışta ilk üç sırayı almıştır. Ali, Bekir\'den önce bitirmiştir. Cem, Ali\'den sonra bitirmiştir. Buna göre birinci kimdir?',
    ["Ali","Bekir","Cem","Belirlenemez"], 0,
    'Ali, Bekir\'den önce; Cem de Ali\'den sonra. Sıralama Ali-Cem-Bekir veya Ali-Bekir-Cem olabilir ama birinci kesinlikle Ali\'dir.'))
sm.append(a5('sozel-mantik', len(sm), 'Bir grupta Ayşe, Fatma, Zeynep ve Elif vardır. Ayşe, Fatma\'dan uzundur. Zeynep, Ayşe\'den kısadır ama Elif\'ten uzundur. Buna göre en kısa kimdir?',
    ["Elif","Fatma","Zeynep","Ayşe"], 0,
    'Ayşe > Zeynep > Elif. Fatma\'nın yeri Ayşe\'den kısa olarak biliniyor ama Elif\'le ilişkisi belirsiz. Kesin bilinen: Elif, Zeynep\'ten kısa; Ayşe ve Zeynep\'ten kısa. En kısa olabilecek tek kesin aday Elif\'tir.'))
sm.append(a5('sozel-mantik', len(sm), '"Bütün doktorlar mezundur. Bazı mezunlar öğretmendir." Bu iki önerme doğruysa aşağıdakilerden hangisi kesinlikle doğrudur?',
    ["Bazı doktorlar öğretmen olabilir","Bütün öğretmenler doktordur","Hiçbir doktor öğretmen değildir","Bütün mezunlar doktordur"], 0,
    'Önermeler doktor-öğretmen kesişimini kesinleştirmez ama olabilirliğini dışlamaz; kesin olan tek seçenek olasılık ifade edendir.'))
sm.append(a5('sozel-mantik', len(sm), 'Beş kişilik bir sırada Merve baştan 2., Kerem sondan 2. sıradadır. Merve ile Kerem arasında kaç kişi vardır?',
    ["1","2","3","0"], 0,
    'Sıra: ?, Merve, ?, Kerem, ? şeklindedir; arada 1 kişi vardır.'))
sm.append(a5('sozel-mantik', len(sm), '"Hiçbir kedi köpek değildir. Bazı evcil hayvanlar kedidir." Buna göre hangisi kesin doğrudur?',
    ["Bazı evcil hayvanlar köpek değildir","Bütün evcil hayvanlar kedidir","Bazı köpekler evcil hayvandır","Hiçbir evcil hayvan köpek değildir"], 0,
    'Kedi olan evcil hayvanlar köpek olamayacağından bazı evcil hayvanlar kesinlikle köpek değildir.'))
sm.append(a5('sozel-mantik', len(sm), 'Ahmet\'in yaşı, kardeşi Selin\'in yaşının iki katıdır. Selin 12 yaşındaysa Ahmet kaç yaşındadır?',
    ["24","18","20","26"], 0,
    '2 x 12 = 24.'))
sm.append(a5('sozel-mantik', len(sm), 'Bir kutuda yalnızca kırmızı ve mavi bilyeler vardır. Kırmızı bilye sayısı maviden fazladır. Kutudan rastgele bir bilye çekilirse hangisi daha olasıdır?',
    ["Kırmızı çekmek","Mavi çekmek","İkisi eşit olasıdır","Belirlenemez"], 0,
    'Sayısı fazla olan rengin çekilme olasılığı daha yüksektir.'))
sm.append(a5('sozel-mantik', len(sm), '"Eğer yağmur yağarsa piknik iptal olur." Yağmur yağmadığına göre hangisi kesindir?',
    ["Piknik hakkında kesin bir sonuç çıkarılamaz","Piknik kesinlikle iptal olur","Piknik kesinlikle yapılır","Yağmur öğleden sonra yağar"], 0,
    'Koşullu önermede koşul gerçekleşmeyince sonuç hakkında kesin yargıya varılamaz.'))
sm.append(a5('sozel-mantik', len(sm), 'Dört takım (A, B, C, D) bir turnuvada her biri diğeriyle bir kez maç yapıyor. Toplam kaç maç oynanır?',
    ["6","8","4","12"], 0,
    'C(4,2) = 6 maç oynanır.'))
sm.append(a5('sozel-mantik', len(sm), 'Bir sınıfta herkes en az bir dil bilmektedir: 15 kişi İngilizce, 10 kişi Almanca biliyor; 4 kişi ikisini de biliyor. Sınıfta kaç kişi vardır?',
    ["21","25","29","19"], 0,
    '15 + 10 - 4 = 21 (içerme-dışarma ilkesi).'))
sm.append(a5('sozel-mantik', len(sm), '"Bütün A\'lar B\'dir. Bütün B\'ler C\'dir." Buna göre hangisi kesin doğrudur?',
    ["Bütün A\'lar C\'dir","Bütün C\'ler A\'dır","Bazı C\'ler A değildir","Hiçbir A, C değildir"], 0,
    'Geçişli ilişki: A ⊂ B ⊂ C ise A ⊂ C kesindir.'))
sm.append(a5('sozel-mantik', len(sm), 'Ayşe pazartesi, çarşamba ve cuma günleri kursa gitmektedir. Üç haftada toplam kaç kez kursa gider?',
    ["9","6","12","8"], 0,
    'Haftada 3 kez x 3 hafta = 9.'))
sm.append(a5('sozel-mantik', len(sm), 'Bir şifre 2 farklı rakamdan oluşuyor. İlk rakam 5\'ten büyük, ikinci rakam 3\'ten küçüktür. Kaç farklı şifre yazılabilir?',
    ["12","9","15","10"], 0,
    'İlk rakam {6,7,8,9}: 4 seçenek. İkinci rakam {0,1,2}: 3 seçenek. 4 x 3 = 12.'))
sm.append(a5('sozel-mantik', len(sm), '"Bazı çiçekler kırmızıdır. Bütün kırmızı çiçekler güzeldir." Hangisi kesin doğrudur?',
    ["Bazı çiçekler güzeldir","Bütün çiçekler güzeldir","Hiçbir çiçek güzel değildir","Bütün güzel çiçekler kırmızıdır"], 0,
    'Kırmızı olan çiçekler güzel olduğundan en az bazı çiçekler kesin güzeldir.'))
sm.append(a5('sozel-mantik', len(sm), 'Bir otobüste 30 yolcu vardır. İlk durakta 7 yolcu inip 5 yolcu biniyor. Otobüste kaç yolcu kalır?',
    ["28","32","26","30"], 0,
    '30 - 7 + 5 = 28.'))
sm.append(a5('sozel-mantik', len(sm), 'Üç kutu var: biri elma, biri armut, biri karışık meyve içeriyor. Etiketlerin tamamı yanlış yapıştırılmış. "Karışık" yazan kutudan bir meyve çekiliyor ve elma çıkıyor. Bu kutu gerçekte nedir?',
    ["Yalnızca elma içerir","Yalnızca armut içerir","Karışık meyve içerir","Belirlenemez"], 0,
    'Etiket yanlış olduğundan kutu karışık olamaz; elma çıktığına göre yalnız elma kutusudur.'))
sm.append(a5('sozel-mantik', len(sm), 'Ali\'nin 3 pantolonu ve 4 gömleği vardır. Kaç farklı pantolon-gömlek kombinasyonu yapabilir?',
    ["12","7","9","16"], 0,
    '3 x 4 = 12 kombinasyon.'))
sm.append(a5('sozel-mantik', len(sm), '"Yağmur yağarsa yollar ıslanır. Yollar ıslak." Buna göre hangisi çıkar?',
    ["Kesin bir sonuç çıkmaz; başka neden de olabilir","Kesinlikle yağmur yağmıştır","Yağmur kesinlikle yağmamıştır","Yollar kurudur"], 0,
    'Sonucun doğruluğu koşulun doğruluğunu gerektirmez; yollar başka nedenle de ıslak olabilir.'))
sm.append(a5('sozel-mantik', len(sm), 'Bir saat 3\'ü gösterdiğinde akrep ile yelkovan arasındaki açı kaç derecedir?',
    ["90","60","120","45"], 0,
    'Saat 3\'te akrep 3\'te, yelkovan 12\'dedir; aradaki açı 90 derecedir.'))
sm.append(a5('sozel-mantik', len(sm), 'Beş arkadaş yan yana fotoğraf çektiriyor. Deniz ortada durmak istiyor. Diğerleri kaç farklı şekilde sıralanabilir?',
    ["24","120","20","48"], 0,
    'Kalan 4 kişi 4! = 24 farklı şekilde sıralanır.'))
sm.append(a5('sozel-mantik', len(sm), '"Her matematikçi mantık bilir. Cem mantık biliyor." Buna göre Cem hakkında hangisi söylenebilir?',
    ["Matematikçi olup olmadığı kesin bilinemez","Cem kesinlikle matematikçidir","Cem kesinlikle matematikçi değildir","Cem mantığı matematikçiden öğrenmiştir"], 0,
    'Mantık bilmek matematikçi olmayı gerektirmez; başka yollarla da mantık bilinebilir.'))
sm.append(a5('sozel-mantik', len(sm), 'Bir tren 60 km/saat hızla gidiyor. 180 km yolu kaç saatte alır?',
    ["3","2","4","6"], 0,
    '180 / 60 = 3 saat.'))
sm.append(a5('sozel-mantik', len(sm), 'Kümeler: A = {1,2,3,4}, B = {3,4,5}. A ∩ B kümesinin eleman sayısı kaçtır?',
    ["2","3","5","7"], 0,
    'Ortak elemanlar 3 ve 4; kesişim 2 elemanlıdır.'))
sm.append(a5('sozel-mantik', len(sm), 'Zeynep\'in 3 kardeşi var. Her kardeşin de 3 kardeşi varsa ailede toplam kaç çocuk vardır? (Kardeşler ortaktır.)',
    ["4","6","9","12"], 0,
    'Zeynep + 3 kardeşi = 4 çocuk; her kardeş için de diğer 3 kişi kardeştir, aynı 4 kişidir.'))
sm.append(a5('sozel-mantik', len(sm), '"Bütün kuşlar uçar" önermesi yanlışsa hangisi kesin doğrudur?',
    ["En az bir kuş uçmaz","Hiçbir kuş uçmaz","Bütün kuşlar yüzer","Bazı kuşlar uçar"], 0,
    'Genel önermenin yanlış olması, en az bir karşı örnek olduğu anlamına gelir.'))
sm.append(a5('sozel-mantik', len(sm), 'Bir çiftlikte tavuk ve inek toplam 20 baş, ayak sayısı toplam 56\'dır. Kaç tavuk vardır?',
    ["12","8","10","14"], 0,
    '2t + 4i = 56, t + i = 20 ise i = 8, t = 12.'))
sm.append(a5('sozel-mantik', len(sm), 'A takımı B\'yi, B takımı C\'yi yenmiştir. Buna göre hangisi kesin doğrudur?',
    ["A ile C arasındaki maç sonucu bilinemez","A kesinlikle C\'yi yener","C kesinlikle A\'yı yener","Üç takım da eşit güçtedir"], 0,
    'Spor sonuçları geçişli değildir; A-C maçı hakkında kesin yargıya varılamaz.'))
sm.append(a5('sozel-mantik', len(sm), 'Bir takvimde 15 Mart çarşamba gününe denk geliyorsa 22 Mart hangi gündür?',
    ["Çarşamba","Perşembe","Salı","Cuma"], 0,
    '7 gün sonra aynı gündür: çarşamba.'))
sm.append(a5('sozel-mantik', len(sm), 'Bir markette 3 elma + 1 armut = 27 TL, 1 elma + 1 armut = 13 TL. Bir elma kaç TL\'dir?',
    ["7","6","8","5"], 0,
    'İki denklemi çıkarırsak 2 elma = 14 TL, elma = 7 TL.'))
sm.append(a5('sozel-mantik', len(sm), '"Hiçbir öğrenci geç kalmadı" önermesi doğruysa hangisi kesinlikle doğrudur?',
    ["Bütün öğrenciler zamanında gelmiştir","Bazı öğrenciler geç kalmıştır","Öğretmen geç kalmıştır","Ders iptal edilmiştir"], 0,
    'Hiçbir öğrenci geç kalmadıysa tümü zamanında gelmiştir.'))
sm.append(a5('sozel-mantik', len(sm), 'Bir annenin yaşı kızının yaşının 3 katıdır. İkisinin yaşları toplamı 48 ise kız kaç yaşındadır?',
    ["12","16","14","10"], 0,
    '3x + x = 48 ise x = 12.'))
BANKS['sozel-mantik'] = sm

mt = []  # mat-temel
mt.append(a5('mat-temel', len(mt), 'Aşağıdaki sayılardan hangisi asal sayıdır?',
    ["29","27","33","35"], 0,
    '29 yalnızca 1 ve kendisine bölünür; 27=3^3, 33=3x11, 35=5x7 asal değildir.'))
mt.append(a5('mat-temel', len(mt), '12 ve 18 sayılarının EBOB\'u kaçtır?',
    ["6","3","12","36"], 0,
    'Ortak bölenler 1,2,3,6; en büyüğü 6\'dır.'))
mt.append(a5('mat-temel', len(mt), '4 ve 6 sayılarının EKOK\'u kaçtır?',
    ["12","24","8","6"], 0,
    '4\'ün katları 4,8,12...; 6\'nın katları 6,12...; en küçük ortak kat 12.'))
mt.append(a5('mat-temel', len(mt), '2^5 işleminin sonucu kaçtır?',
    ["32","25","16","64"], 0,
    '2^5 = 2x2x2x2x2 = 32.'))
mt.append(a5('mat-temel', len(mt), '√144 işleminin sonucu kaçtır?',
    ["12","14","16","24"], 0,
    '12 x 12 = 144 olduğundan √144 = 12.'))
mt.append(a5('mat-temel', len(mt), '5! (5 faktöriyel) kaçtır?',
    ["120","60","24","25"], 0,
    '5! = 5x4x3x2x1 = 120.'))
mt.append(a5('mat-temel', len(mt), '3/4 + 1/4 işleminin sonucu kaçtır?',
    ["1","1/2","3/8","4/8"], 0,
    'Paydalar eşit: 3/4 + 1/4 = 4/4 = 1.'))
mt.append(a5('mat-temel', len(mt), '0,75 ondalık sayısının kesir olarak yazılışı hangisidir?',
    ["3/4","2/3","7/5","4/7"], 0,
    '0,75 = 75/100 = 3/4.'))
mt.append(a5('mat-temel', len(mt), '%20\'si 40 olan sayı kaçtır?',
    ["200","80","160","400"], 0,
    '0,20 x X = 40 ise X = 200.'))
mt.append(a5('mat-temel', len(mt), '|−8| + |3| işleminin sonucu kaçtır?',
    ["11","5","−5","24"], 0,
    'Mutlak değerler 8 ve 3; toplam 11.'))
mt.append(a5('mat-temel', len(mt), '2x + 6 = 14 denkleminde x kaçtır?',
    ["4","3","5","10"], 0,
    '2x = 8 ise x = 4.'))
mt.append(a5('mat-temel', len(mt), 'Ardışık üç tek sayının toplamı 33\'tür. En küçük sayı kaçtır?',
    ["9","7","11","13"], 0,
    'x + (x+2) + (x+4) = 33 ise 3x = 27, x = 9. Sayılar: 9, 11, 13.'))
mt.append(a5('mat-temel', len(mt), 'Bir sayının 3 katının 5 eksiği 16\'dır. Bu sayı kaçtır?',
    ["7","6","8","21"], 0,
    '3x - 5 = 16 ise 3x = 21, x = 7.'))
mt.append(a5('mat-temel', len(mt), '2,5 x 4 işleminin sonucu kaçtır?',
    ["10","8","100","6,5"], 0,
    '2,5 x 4 = 10.'))
mt.append(a5('mat-temel', len(mt), '18 sayısının pozitif tam bölenlerinin sayısı kaçtır?',
    ["6","4","5","8"], 0,
    'Bölenler: 1,2,3,6,9,18; toplam 6 tanedir.'))
mt.append(a5('mat-temel', len(mt), 'a = 3 ve b = −2 için a² + b² işleminin değeri kaçtır?',
    ["13","5","9","25"], 0,
    '9 + 4 = 13.'))
mt.append(a5('mat-temel', len(mt), '1/2 + 1/3 işleminin sonucu kaçtır?',
    ["5/6","2/5","1/6","3/5"], 0,
    'Ortak payda 6: 3/6 + 2/6 = 5/6.'))
mt.append(a5('mat-temel', len(mt), '72 sayısının %25\'i kaçtır?',
    ["18","24","16","20"], 0,
    '72 x 0,25 = 18.'))
mt.append(a5('mat-temel', len(mt), '3(x − 2) = 2x + 1 denkleminde x kaçtır?',
    ["7","5","−7","3"], 0,
    '3x − 6 = 2x + 1 ise x = 7.'))
mt.append(a5('mat-temel', len(mt), 'İki basamaklı en küçük asal sayı kaçtır?',
    ["11","10","13","12"], 0,
    '10 asal değildir; iki basamaklı ilk asal 11\'dir.'))
mt.append(a5('mat-temel', len(mt), '5² − 4² işleminin sonucu kaçtır?',
    ["9","1","41","25"], 0,
    '25 − 16 = 9 (iki kare farkı).'))
mt.append(a5('mat-temel', len(mt), '0,2 + 0,03 + 0,004 toplamı kaçtır?',
    ["0,234","0,27","0,54","0,243"], 0,
    '0,200 + 0,030 + 0,004 = 0,234.'))
mt.append(a5('mat-temel', len(mt), 'x/3 = 12 ise x kaçtır?',
    ["36","4","15","9"], 0,
    'x = 3 x 12 = 36.'))
mt.append(a5('mat-temel', len(mt), '−3 + 7 − 10 işleminin sonucu kaçtır?',
    ["−6","6","−4","4"], 0,
    '−3 + 7 = 4; 4 − 10 = −6.'))
mt.append(a5('mat-temel', len(mt), 'Bir sayının yarısı ile çeyreğinin toplamı 24\'tür. Bu sayı kaçtır?',
    ["32","24","48","16"], 0,
    'x/2 + x/4 = 3x/4 = 24 ise x = 32.'))
mt.append(a5('mat-temel', len(mt), '2⁻³ işleminin değeri kaçtır?',
    ["1/8","−8","−1/8","8"], 0,
    '2⁻³ = 1/2³ = 1/8.'))
mt.append(a5('mat-temel', len(mt), '√81 + √16 işleminin sonucu kaçtır?',
    ["13","25","97","7"], 0,
    '9 + 4 = 13.'))
mt.append(a5('mat-temel', len(mt), '7 ile 13 arasındaki asal sayılar hangileridir?',
    ["11","9","10","12"], 0,
    '7 ile 13 arasında 8,9,10,11,12 var; bunlardan yalnız 11 asaldır.'))
mt.append(a5('mat-temel', len(mt), 'Bir üçgende iç açılar 50°, 60° ve x° ise x kaçtır?',
    ["70","80","90","60"], 0,
    'İç açılar toplamı 180°: 50 + 60 + x = 180, x = 70.'))
mt.append(a5('mat-temel', len(mt), '4,8 ÷ 0,4 işleminin sonucu kaçtır?',
    ["12","1,2","120","2"], 0,
    '4,8 ÷ 0,4 = 48 ÷ 4 = 12.'))
BANKS['mat-temel'] = mt

mp = []  # mat-problemler
mp.append(a5('mat-problemler', len(mp), 'Bir otobüs 240 km yolu 4 saatte alıyor. Aynı hızla 360 km yolu kaç saatte alır?',
    ["6","5","8","7"], 0,
    'Hız 240/4 = 60 km/saat; 360/60 = 6 saat.'))
mp.append(a5('mat-problemler', len(mp), 'Ali 12 yaşındadır, babası Ali\'nin yaşının 3 katı yaşındadır. 6 yıl sonra babası kaç yaşında olur?',
    ["42","36","40","48"], 0,
    'Baba 36 yaşında; 6 yıl sonra 42.'))
mp.append(a5('mat-problemler', len(mp), 'Bir işi 4 işçi 12 günde bitiriyor. Aynı işi 6 işçi kaç günde bitirir?',
    ["8","18","10","6"], 0,
    'Ters orantı: 4 x 12 = 6 x g ise g = 8 gün.'))
mp.append(a5('mat-problemler', len(mp), 'Bir ürün 200 TL\'ye alınıp %25 kârla satılıyor. Satış fiyatı kaç TL\'dir?',
    ["250","225","240","275"], 0,
    '200 x 1,25 = 250 TL.'))
mp.append(a5('mat-problemler', len(mp), 'Bir sınıfta 18 kız, 12 erkek öğrenci vardır. Kız öğrencilerin tüm sınıfa oranı nedir?',
    ["3/5","2/5","3/2","2/3"], 0,
    'Toplam 30 öğrenci; 18/30 = 3/5.'))
mp.append(a5('mat-problemler', len(mp), 'Bir havuzu bir musluk 6 saatte, diğeri 3 saatte dolduruyor. İkisi birlikte havuzu kaç saatte doldurur?',
    ["2","4","9","3"], 0,
    '1/6 + 1/3 = 1/2; havuz 2 saatte dolar.'))
mp.append(a5('mat-problemler', len(mp), '%30 indirimle 140 TL\'ye satılan ürünün indirimsiz fiyatı kaç TL\'dir?',
    ["200","180","182","210"], 0,
    'Fiyatın %70\'i 140 ise tam fiyat 140/0,7 = 200 TL.'))
mp.append(a5('mat-problemler', len(mp), 'Bir aracın deposu 50 litre benzin alıyor. Araç 100 km\'de 8 litre tüketiyor. Tam depoyla kaç km yol gider?',
    ["625","400","580","800"], 0,
    '50/8 x 100 = 625 km.'))
mp.append(a5('mat-problemler', len(mp), 'Kümesteki tavuk ve koyunların toplam sayısı 30, ayak sayısı 84\'tür. Koyun sayısı kaçtır?',
    ["12","18","10","15"], 0,
    '2t + 4k = 84, t + k = 30 ise k = 12, t = 18.'))
mp.append(a5('mat-problemler', len(mp), 'Bir işçi saatte 12 TL kazanıyor. Günde 8 saat çalışırsa 5 iş gününde kaç TL kazanır?',
    ["480","400","520","96"], 0,
    '12 x 8 x 5 = 480 TL.'))
mp.append(a5('mat-problemler', len(mp), 'Ayşe parasının 2/5\'ini kitaba, kalanın 1/3\'ünü kaleme harcıyor. Kaleme ayırdığı para toplam parasının kaçta kaçıdır?',
    ["1/5","2/15","3/5","1/3"], 0,
    'Kalan 3/5; bunun 1/3\'ü 3/5 x 1/3 = 1/5.'))
mp.append(a5('mat-problemler', len(mp), 'İki şehir arası 450 km\'dir. Aynı anda birbirlerine doğru 70 ve 80 km/saat hızla hareket eden iki araç kaç saat sonra karşılaşır?',
    ["3","4","2,5","3,5"], 0,
    'Yaklaşma hızı 150 km/saat; 450/150 = 3 saat.'))
mp.append(a5('mat-problemler', len(mp), 'Bir annenin yaşı 40, kızının yaşı 10\'dur. Kaç yıl önce annenin yaşı kızının yaşının 4 katıydı?',
    ["0","2","4","5"], 0,
    'x yıl önce: 40 − x = 4(10 − x) ise 40 − x = 40 − 4x, 3x = 0, x = 0; yani şu an 4 katıdır.'))
mp.append(a5('mat-problemler', len(mp), 'Bir çiftçi 120 kg elmanın 3/8\'ini sattı. Geriye kaç kg elması kaldı?',
    ["75","45","80","60"], 0,
    'Sattığı 120 x 3/8 = 45 kg; kalan 120 − 45 = 75 kg.'))
mp.append(a5('mat-problemler', len(mp), 'Bir ürünün fiyatı önce %20 artırılıp sonra %20 azaltılıyor. Son fiyat, ilk fiyatın yüzde kaçıdır?',
    ["96","100","104","98"], 0,
    '1,20 x 0,80 = 0,96; yani %96\'sıdır.'))
mp.append(a5('mat-problemler', len(mp), 'Bir sınıftaki öğrencilerin %40\'ı gözlüklüdür. Sınıfta 12 gözlüklü öğrenci varsa sınıf mevcudu kaçtır?',
    ["30","28","24","36"], 0,
    '0,40 x X = 12 ise X = 30.'))
mp.append(a5('mat-problemler', len(mp), 'Bir musluk dakikada 4 litre su akıtıyor. 240 litrelik depoyu kaç dakikada doldurur?',
    ["60","40","80","55"], 0,
    '240 / 4 = 60 dakika.'))
mp.append(a5('mat-problemler', len(mp), 'Saatte 90 km hızla giden tren, 270 km\'lik yolda 15 dakikalık bir mola veriyor. Yolculuk toplam kaç saat sürer?',
    ["3,25","3","3,5","4"], 0,
    'Sürüş 270/90 = 3 saat; mola 0,25 saat; toplam 3,25 saat.'))
mp.append(a5('mat-problemler', len(mp), 'Bir mağaza 60 TL\'ye aldığı ürünü 75 TL\'ye satıyor. Kâr oranı yüzde kaçtır?',
    ["25","20","15","30"], 0,
    'Kâr 15 TL; 15/60 = %25.'))
mp.append(a5('mat-problemler', len(mp), 'Ardışık iki çift sayının toplamı 54\'tür. Büyük sayı kaçtır?',
    ["28","26","30","24"], 0,
    'x + (x+2) = 54 ise x = 26; büyük sayı 28.'))
mp.append(a5('mat-problemler', len(mp), 'Bir kitabın 2/7\'si okunmuştur. Geriye 150 sayfa kaldığına göre kitap kaç sayfadır?',
    ["210","175","250","200"], 0,
    'Kalan 5/7 = 150 ise tamamı 150 x 7/5 = 210 sayfa.'))
mp.append(a5('mat-problemler', len(mp), 'Bir işi Ali tek başına 10 günde, Veli tek başına 15 günde bitiriyor. İkisi birlikte kaç günde bitirir?',
    ["6","8","12,5","5"], 0,
    '1/10 + 1/15 = 5/30 = 1/6; iş 6 günde biter.'))
mp.append(a5('mat-problemler', len(mp), 'Bir sayının %15\'i 45\'tir. Bu sayının %60\'ı kaçtır?',
    ["180","150","135","300"], 0,
    'Sayı 45/0,15 = 300; %60\'ı 180.'))
mp.append(a5('mat-problemler', len(mp), 'Bir taksinin açılış ücreti 10 TL, km başına 5 TL\'dir. 8 km\'lik yolculuk kaç TL tutar?',
    ["50","40","45","80"], 0,
    '10 + 8 x 5 = 50 TL.'))
mp.append(a5('mat-problemler', len(mp), 'Bir bahçenin 1/3\'üne domates, kalan kısmın 1/2\'sine biber ekiliyor. Bibere ayrılan kısım bahçenin kaçta kaçıdır?',
    ["1/3","1/2","1/6","2/3"], 0,
    'Kalan 2/3; bunun yarısı 2/3 x 1/2 = 1/3.'))
mp.append(a5('mat-problemler', len(mp), 'Bir öğrenci ilk sınavdan 70, ikinci sınavdan 80 almıştır. Ortalamasının 85 olması için üçüncü sınavdan kaç almalıdır?',
    ["105","95","90","100"], 0,
    '(70 + 80 + x)/3 = 85 ise 150 + x = 255, x = 105.'))
mp.append(a5('mat-problemler', len(mp), 'Bir depodaki suyun 2/5\'i kullanılıyor. Depoda 90 litre su kaldığına göre deponun kapasitesi kaç litredir?',
    ["150","135","120","225"], 0,
    'Kalan 3/5 = 90 litre; tamamı 90 x 5/3 = 150 litre.'))
mp.append(a5('mat-problemler', len(mp), 'Bir tiyatroda 25 sıra, her sırada 18 koltuk vardır. 300 bilet satıldığına göre kaç koltuk boş kalır?',
    ["150","120","200","100"], 0,
    'Toplam 25 x 18 = 450 koltuk; 450 − 300 = 150 boş koltuk.'))
mp.append(a5('mat-problemler', len(mp), 'Bir yatırımcı 1000 TL\'sini yıllık %10 basit faizle 2 yıl değerlendiriyor. Toplam kaç TL faiz kazanır?',
    ["200","100","210","300"], 0,
    '1000 x 0,10 x 2 = 200 TL faiz.'))
mp.append(a5('mat-problemler', len(mp), 'Bir markette 5 kg pirinç 180 TL\'dir. 8 kg pirinç kaç TL\'dir?',
    ["288","270","300","240"], 0,
    'kg fiyatı 36 TL; 8 x 36 = 288 TL.'))
mp.append(a5('mat-problemler', len(mp), 'Bir otobüsteki yolcuların 3/4\'ü ilk durakta iniyor, 9 yolcu kalıyor. Başlangıçta kaç yolcu vardı?',
    ["36","27","30","45"], 0,
    'Kalan 1/4 = 9 ise başlangıç 9 x 4 = 36 yolcu.'))
BANKS['mat-problemler'] = mp

geo = []  # geometri
geo.append(a5('geometri', len(geo), 'Kenar uzunluğu 5 cm olan karenin alanı kaç cm²\'dir?',
    ["25","20","10","50"], 0,
    'Karenin alanı = kenar² = 25 cm².'))
geo.append(a5('geometri', len(geo), 'Uzun kenarı 8 cm, kısa kenarı 3 cm olan dikdörtgenin çevresi kaç cm\'dir?',
    ["22","24","11","48"], 0,
    'Çevre = 2(8+3) = 22 cm.'))
geo.append(a5('geometri', len(geo), 'Tabanı 10 cm, yüksekliği 6 cm olan üçgenin alanı kaç cm²\'dir?',
    ["30","60","16","36"], 0,
    'Üçgenin alanı = (taban x yükseklik)/2 = 30 cm².'))
geo.append(a5('geometri', len(geo), 'Yarıçapı 7 cm olan çemberin çevresi kaç cm\'dir? (π = 22/7 alınız)',
    ["44","22","14","154"], 0,
    'Çevre = 2πr = 2 x 22/7 x 7 = 44 cm.'))
geo.append(a5('geometri', len(geo), 'Yarıçapı 3 cm olan dairenin alanı kaç cm²\'dir? (π = 3 alınız)',
    ["27","18","9","36"], 0,
    'Alan = πr² = 3 x 9 = 27 cm².'))
geo.append(a5('geometri', len(geo), 'Bir dik üçgenin dik kenarları 3 cm ve 4 cm\'dir. Hipotenüs kaç cm\'dir?',
    ["5","6","7","12"], 0,
    'Pisagor: √(9+16) = 5 cm (3-4-5 üçgeni).'))
geo.append(a5('geometri', len(geo), 'Bir küpün ayrıtı 2 cm\'dir. Hacmi kaç cm³\'tür?',
    ["8","6","4","12"], 0,
    'Küpün hacmi = a³ = 8 cm³.'))
geo.append(a5('geometri', len(geo), 'İç açıları 90°, 45° ve x° olan üçgende x kaçtır?',
    ["45","90","60","30"], 0,
    '180 − 90 − 45 = 45°.'))
geo.append(a5('geometri', len(geo), 'Düzgün altıgenin bir iç açısı kaç derecedir?',
    ["120","108","135","90"], 0,
    'İç açı = (n−2)x180/n = 4x180/6 = 120°.'))
geo.append(a5('geometri', len(geo), 'Bir çemberin merkez açısının gördüğü yay, aynı yayı gören çevre açının kaç katıdır?',
    ["2 katı","Yarısı","Eşit","3 katı"], 0,
    'Merkez açı, aynı yayı gören çevre açının iki katıdır.'))
geo.append(a5('geometri', len(geo), 'Paralelkenarın tabanı 12 cm, bu tabana ait yüksekliği 5 cm\'dir. Alanı kaç cm²\'dir?',
    ["60","30","17","120"], 0,
    'Paralelkenarın alanı = taban x yükseklik = 60 cm².'))
geo.append(a5('geometri', len(geo), 'Bir dikdörtgenler prizmasının ayrıtları 2, 3 ve 4 cm\'dir. Hacmi kaç cm³\'tür?',
    ["24","9","18","12"], 0,
    'Hacim = 2 x 3 x 4 = 24 cm³.'))
geo.append(a5('geometri', len(geo), 'Eşkenar üçgenin bir iç açısı kaç derecedir?',
    ["60","90","45","120"], 0,
    'Eşkenar üçgende her iç açı 60°\'dir.'))
geo.append(a5('geometri', len(geo), 'Çapı 10 cm olan çemberin yarıçapı kaç cm\'dir?',
    ["5","10","20","2,5"], 0,
    'Yarıçap = çap/2 = 5 cm.'))
geo.append(a5('geometri', len(geo), 'İkizkenar üçgende tepe açısı 40° ise taban açılarından biri kaç derecedir?',
    ["70","40","80","50"], 0,
    '(180 − 40)/2 = 70°.'))
geo.append(a5('geometri', len(geo), 'Bir karenin köşegeni 6√2 cm ise bir kenarı kaç cm\'dir?',
    ["6","3","12","6√2"], 0,
    'Köşegen = kenar x √2 ise kenar = 6 cm.'))
geo.append(a5('geometri', len(geo), 'Bir üçgende iki kenar 5 cm ve 8 cm\'dir. Üçüncü kenar aşağıdakilerden hangisi OLAMAZ?',
    ["2","4","7","12"], 0,
    'Üçgen eşitsizliği: üçüncü kenar |8−5|=3 ile 13 arasında olmalı; 2 olamaz.'))
geo.append(a5('geometri', len(geo), 'Yamukta alt taban 10 cm, üst taban 6 cm, yükseklik 4 cm\'dir. Alanı kaç cm²\'dir?',
    ["32","40","24","64"], 0,
    'Alan = (alt taban + üst taban)/2 x yükseklik = 8 x 4 = 32 cm².'))
geo.append(a5('geometri', len(geo), 'Bir dik silindirin taban yarıçapı 2 cm, yüksekliği 5 cm\'dir. Hacmi kaç cm³\'tür? (π = 3 alınız)',
    ["60","30","20","45"], 0,
    'Hacim = πr²h = 3 x 4 x 5 = 60 cm³.'))
geo.append(a5('geometri', len(geo), 'Bir doğru üzerindeki komşu bütünler iki açıdan biri 65° ise diğeri kaç derecedir?',
    ["115","25","90","125"], 0,
    'Bütünler açılar 180°\'ye tamamlanır: 180 − 65 = 115°.'))
geo.append(a5('geometri', len(geo), 'Kenarları 5 cm, 12 cm ve 13 cm olan üçgenin çeşidi nedir?',
    ["Dik üçgen","İkizkenar üçgen","Eşkenar üçgen","Geniş açılı üçgen"], 0,
    '5² + 12² = 169 = 13²; Pisagor sağlandığından dik üçgendir.'))
geo.append(a5('geometri', len(geo), 'Bir daire diliminin merkez açısı 90° ise bu dilim dairenin kaçta kaçıdır?',
    ["1/4","1/2","1/3","1/6"], 0,
    '90/360 = 1/4.'))
geo.append(a5('geometri', len(geo), 'Bir paralelkenarın bir açısı 70° ise ardışık (komşu) açısı kaç derecedir?',
    ["110","70","20","90"], 0,
    'Paralelkenarda komşu açılar 180°\'ye tamamlanır: 110°.'))
geo.append(a5('geometri', len(geo), 'Bir kürenin yarıçapı 2 katına çıkarılırsa hacmi kaç kat artar?',
    ["8","2","4","6"], 0,
    'Hacim r³ ile orantılıdır; 2³ = 8 kat artar.'))
geo.append(a5('geometri', len(geo), 'Bir dik üçgende hipotenüs 10 cm, bir dik kenar 6 cm ise diğer dik kenar kaç cm\'dir?',
    ["8","4","16","7"], 0,
    '√(100 − 36) = √64 = 8 cm (6-8-10 üçgeni).'))
geo.append(a5('geometri', len(geo), 'Beşgenin iç açılarının toplamı kaç derecedir?',
    ["540","360","720","450"], 0,
    '(n−2) x 180 = 3 x 180 = 540°.'))
geo.append(a5('geometri', len(geo), 'Bir dikdörtgenin alanı 48 cm², uzun kenarı 8 cm\'dir. Kısa kenarı kaç cm\'dir?',
    ["6","8","4","12"], 0,
    '48 / 8 = 6 cm.'))
geo.append(a5('geometri', len(geo), 'Ters açılarla ilgili olarak hangisi doğrudur?',
    ["Ters açılar birbirine eşittir","Ters açıların toplamı 90°\'dir","Ters açıların toplamı 180°\'dir","Ters açılar daima diktir"], 0,
    'Kesişen iki doğruda ters açılar birbirine eşittir.'))
geo.append(a5('geometri', len(geo), 'Bir üçgenin çevresi 24 cm, iki kenarı 9 cm ve 7 cm\'dir. Üçüncü kenar kaç cm\'dir?',
    ["8","7","10","6"], 0,
    '24 − 9 − 7 = 8 cm.'))
geo.append(a5('geometri', len(geo), 'Bir dairenin alanı 36π cm² ise yarıçapı kaç cm\'dir?',
    ["6","18","36","12"], 0,
    'πr² = 36π ise r² = 36, r = 6 cm.'))
BANKS['geometri'] = geo

ICONS = {
  'turkce-anlam': 'text_fields',
  'paragraf': 'article',
  'sozel-mantik': 'psychology',
  'mat-temel': 'calculate',
  'mat-problemler': 'functions',
  'geometri': 'architecture',
}

TITLE_KEYS = {
  'turkce-anlam': 'subTurkceAnlam',
  'paragraf': 'subParagraf',
  'sozel-mantik': 'subSozelMantik',
  'mat-temel': 'subMatTemel',
  'mat-problemler': 'subMatProblemler',
  'geometri': 'subGeometri',
}

# ---- balance answer positions deterministically ----
import random
for name, qs in BANKS.items():
    for it in qs:
        rng = random.Random(it['id'])
        order = [0,1,2,3]
        rng.shuffle(order)
        it['choices'] = [it['choices'][i] for i in order]
        it['answer'] = order.index(it['answer'])

# ---- write files ----
os.makedirs('assets/questions', exist_ok=True)
manifest = []
total = 0
for name, qs in BANKS.items():
    guard(f'assets/questions/{name}.json', qs)
    with open(f'assets/questions/{name}.json', 'w', encoding='utf-8') as f:
        json.dump(dict(questions=qs), f, ensure_ascii=False, indent=1)
    manifest.append(dict(id=name, count=len(qs), titleKey=TITLE_KEYS[name], icon=ICONS[name]))
    total += len(qs)
with open('assets/questions/manifest.json', 'w', encoding='utf-8') as f:
    json.dump(dict(categories=manifest), f, ensure_ascii=False, indent=1)
bias = 0
pos = [0,0,0,0]
for qs in BANKS.values():
    for it in qs:
        lens = [len(c) for c in it['choices']]
        mx = max(lens)
        if lens.count(mx) == 1 and lens[it['answer']] == mx:
            bias += 1
        pos[it['answer']] += 1
print(f'unique-longest-correct: {bias} / {total} ({100*bias//total}%)')
print('answer positions 0/1/2/3:', pos)
print('written:', {k: len(v) for k, v in BANKS.items()})
