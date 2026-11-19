# Zera UI · Kullanım rehberi

[English](UserGUIDE.md) · [Addon tanıtımı](README.tr.md)

## Kurulum ve ilk açılış

**LibAddonMenu-2.0 (revizyon 40 veya üzeri)** kur ve `ZeraUI` klasörünü `Documents/Elder Scrolls Online/live/AddOns/` altına yerleştir. Bildirim dosyası iç içe iki klasörde değil, `AddOns/ZeraUI/ZeraUI.txt` konumunda olmalı. Karakter seçiminde iki eklentiyi etkinleştir. Klavye modunda **Ayarlar → Eklentiler → Zera UI** yolunu izle veya `/zeraset` yaz.

Savaş dışında `/zera preview` ile örnek çubukları göster; tekrar yazarak canlı değerlere dön. Düzenleme modunda bileşeni seç, sürükle veya koordinat gir; ardından **Kaydet** ya da **İptal** seç. Gri ayarlar bir üst anahtara bağlıdır. ESO Savaş ayarlarına bağlı buff/debuff seçenekleri oyunla iki yönlü eşitlenir.

## Sık kullanılan işlemler

- **Köşe sayaçları:** Yetenek çubuğu → Süreler ve yazılar → Köşe sayacı. X, Y veya yazı boyutunu değiştirirken kaydırıcının yanında iki örnek değer görünür. Pozitif X sağa, pozitif Y aşağı taşır.
- **Powerful Assault:** `/zera pa` örnek ikonu açar. Bir değeri sürükle veya iki değere art arda tıklayarak yerlerini değiştir. Seçili değere tekrar tıklarsan seçim iptal olur. **Auto** yazıyı konumuna sığdırır; önizleme düğmesi PA aktif ve pasif görünümleri arasında geçiş yapar.
- **Özel süreler:** `/zera track` ile Skill Tracking’i aç. Çubuk ve yeteneği seç, etki bulucuyla kayda al ve bulduğun kimliği merkeze ya da alt köşelerden birine ata. Kuralı dene ve kaydet. Bir yetenekte üç kayıt olabilir; otomatik takip edilen bazı yeteneklerde konum ayrılmıştır.

## İçindekiler

- [01  GENEL](#section-01)
- [02  SKİLL BARI](#section-02)
- [03  ANİMASYONLAR](#section-03)
- [04  HUD PARÇALARI](#section-04)
- [05  TAKİP](#section-05)
- [06  SETLER](#section-06)
- [07  BUFF VE DEBUFF'LAR](#section-07)
- [08  ARAÇLAR](#section-08)
- [Sohbet komutları](#commands)

<a id="section-01"></a>

## 01  GENEL

| Ayar | Ne işe yarar? |
| --- | --- |
| **Language / Dil** | Menü dilini seçip arayüzü yeniden yükle. **Seçenekler:** English, Türkçe. |
| **Zera UI'ı etkinleştir** | Zera UI savaş arayüzünü ve takipçilerini açar. Kapatınca Zera UI'ın kullandığı orijinal ESO kontrolleri geri bırakılır. |
| **ESO'nun orijinal yetenek çubuğunu gizle** | Orijinal tuş atamaları ve yetenek kullanımı çalışmaya devam eder. |
| **HUD önizlemesini aç/kapat** | Savaş dışında örnek değerlerle HUD'u incele. |
| **HUD kilidini aç / Düzenleme modu** | HUD'u veya bileşenleri görsel olarak taşı. |
| **HUD ölçeği** | Zera UI arayüzünün tamamını büyütür veya küçültür. Bileşenlerin ayrı ölçekleri de korunur. **Aralık:** 0.5–1.6. |
| **HUD'u birlikte taşı (bağlı)** | Açık: herhangi bir HUD öğesini sürükleyerek tümünü taşı. Kapalı: her öğeyi bağımsız taşı. |
| **Düzenleme ızgarası (piksel)** | Düzenleme modunda konumları bu piksel aralığına hizalar. Serbest konumlandırma için 0 seç. **Aralık:** 0–20. |
| **Yazı tipi** | ESO yazı tipleri kurulum gerektirmez. Rajdhani Bold ve SemiBold kendi .slug dosyalarını gerektirir; eksik yazı tipi yerine Univers 67 kullanılır. **Seçenekler:** Rajdhani Bold, Rajdhani SemiBold, Univers 67, Univers 57. |
| **ESO yazı tiplerini karşılaştır** | ESO ve Rajdhani yazı tiplerini aynı boyutta gösterir. Rajdhani eksikse Univers 67 kullanılır. |
| **Varsayılan görünüme dön** | HUD renklerini, boyutlarını, konumlarını ve animasyonlarını varsayılana döndürür. Özel takip kuralları korunur. |

<a id="section-02"></a>

## 02  SKİLL BARI

### YERLEŞİM

| Ayar | Ne işe yarar? |
| --- | --- |
| **Yetenek ikonu boyutu** | İki silah çubuğundaki yetenek ikonlarının boyutunu değiştirir. **Aralık:** 36–96. |
| **Yetenekler arası yatay boşluk** | Yan yana yetenek ikonları arasındaki yatay boşluğu değiştirir. **Aralık:** 0–20. |
| **Çubuklar arası dikey boşluk** | İki silah çubuğu arasındaki dikey boşluğu değiştirir. **Aralık:** 0–24. |
| **Aktif çubuk okunu göster** | Hangi silah çubuğunun aktif olduğunu gösteren oku açar. |
| **Tuş atamalarını göster** | Tuş atamalarını değiştirmeden Q, 1–5 ve R etiketlerini göster. |
| **Tuş etiketi yazı boyutu** | Tuş atamalarını değiştirmeden Q, 1–5 ve R etiketlerinin boyutunu değiştirir. **Aralık:** 8–26. |
| **Yetenek açıklamalarını göster** | İmleç modunda ön veya arka çubuktaki yeteneklerin ve ultilerin üzerine gelince oyun açıklamasını göster. |
| **Pasif ikonun renk doygunluğu kaybı** | Pasif çubuktaki ikonların grileşmesini ayarlar. Yüksek değer daha fazla renk azaltır. **Aralık:** 0–1. |
| **Pasif ikonun opaklığı** | Pasif silah çubuğundaki ikonların görünürlüğünü ayarlar. **Aralık:** 0.1–1. |

### SÜRELER VE YAZILAR

| Ayar | Ne işe yarar? |
| --- | --- |
| **Süre yazı boyutu** | İkonun ortasındaki büyük ana yetenek sayacının yazı boyutunu değiştirir. **Aralık:** 18–38. |
| **Süre yazısı konturu** | Kalın kontur küçük GCD başlığında ve sayacında incelir; diğer stiller değişmez. **Seçenekler:** Kalın kontur, Kontur, İnce kontur, Normal, Gölge, İnce yumuşak gölge, Kalın yumuşak gölge. |
| **Süre bitiminde turuncu/kırmızı sayaç** | Varsayılan olarak 3 saniye veya altında turuncu, 1 saniye veya altında kırmızı. |
| **Yaklaşan bitiş uyarısı (sn)** | Uyarı renkleri açıksa süre bu değere indiğinde yaklaşan bitiş rengi kullanılır. **Aralık:** 1–10. |
| **Son bitiş uyarısı (sn)** | Uyarı renkleri açıksa süre bu değere indiğinde son bitiş rengi kullanılır. **Aralık:** 0.1–3. |
| **Ondalık gösterim eşiği (sn)** | Normal yetenek sürelerinde bu eşikte ondalık gösterir. 0 normal sayaçların ondalığını kapatır. PA ve pasif rozetleri her zaman tam saniyedir. **Aralık:** 0–15. |
| **Varsayılan sayaç rengi** | Varsayılan sayaç rengi için renk ve varsa opaklığı seçer. |
| **Yaklaşan bitiş rengi** | Yaklaşan bitiş rengi için renk ve varsa opaklığı seçer. |
| **Son uyarı rengi** | Son uyarı rengi için renk ve varsa opaklığı seçer. |
| **İkinci efekt rengi** | İkinci efekt rengi için renk ve varsa opaklığı seçer. |
| **Üçüncü efekt rengi** | Üçüncü efekt rengi için renk ve varsa opaklığı seçer. |

### SÜRELER VE YAZILAR › KÖŞE SAYACI

| Ayar | Ne işe yarar? |
| --- | --- |
| **Sol alt sayaç yazı boyutu** | Uzun değerler ikonun kendi yarısına sığmak için otomatik küçülür. **Aralık:** 10–22. |
| **Sol alt sayaç X** | Pozitif değerler sayacı sağa, negatif değerler sola kaydırır. **Aralık:** -32–32. |
| **Sol alt sayaç Y** | Pozitif değerler sayacı aşağı kaydırır. 0, varsayılan dikey konuma döndürür. **Aralık:** -32–32. |
| **Sağ alt sayaç yazı boyutu** | Uzun değerler ikonun kendi yarısına sığmak için otomatik küçülür. **Aralık:** 10–22. |
| **Sağ alt sayaç X** | Pozitif değerler sayacı sağa, negatif değerler sola kaydırır. **Aralık:** -32–32. |
| **Sağ alt sayaç Y** | Pozitif değerler sayacı aşağı kaydırır. 0, varsayılan dikey konuma döndürür. **Aralık:** -32–32. |

### SÜRELER VE YAZILAR › BİRDEN FAZLA DÜŞMAN

| Ayar | Ne işe yarar? |
| --- | --- |
| **Debuff süreleri baktığın hedefi takip etsin** | DoT/debuff süren baktığın düşmandaki kalan süreyi gösterir: başka düşmana bakınca onunkini, debuff olmayan düşmanda boş, başka yere bakınca son hedefin süresini gösterir. Skill bazında takip penceresinden İlk / Son bitecek olana çevrilebilir. |
| **Başka yere bakınca son hedefin süresini koru** | Nişangahın altında düşman yokken (veya imleç açıkken) son hedefteki debuff süresini saymaya devam eder. |

### SAYAÇLAR VE ROZETLER

| Ayar | Ne işe yarar? |
| --- | --- |
| **Stack sayısını göster** | Desteklenen efektlerin stack sayılarını yetenek üzerinde gösterir. Kullanım hakları ayrı ayarlanır. |
| **Kullanım hakkı sayısını göster** | Yük, tuzak, cihaz ve çok aşamalı yetenekler için ayrı sayaçlar. Stack eşiği parlamasını tetiklemezler. |
| **Stack sayacı rozeti** | Camgöbeği rozet ekler; ayarlanan stack eşiğinde altın rengine döner. |
| **Stack yazı boyutu** | Yetenek üst köşesindeki stack ve kullanım hakkı sayısını büyütür. PA ve pasif sayaçları ayrıdır. **Aralık:** 10–28. |
| **Hedef sayısı yazı boyutu** | Uzun değerler ikonun kendi yarısına sığmak için otomatik küçülür. **Aralık:** 10–22. |
| **Dışarıdan gelen iyileştirme sayısı** | E: desteklenen Vigor ve Regeneration morph'ları için diğer oyunculardan aldığın farklı aktif efekt slotlarını sayar. Etkilediğin oyuncu sayısı veya kesin farklı uygulayıcı sayısı değildir. |
| **Pasif ve yardımcı rozet yazı boyutu** | Vampire, Arcanist, Landslide ve dış etki sayaçlarının boyutunu ayarlar. Büyük yazılar komşu göstergelerle çakışabilir. **Aralık:** 10–24. |

### SAYAÇLAR VE ROZETLER › RENKLER

| Ayar | Ne işe yarar? |
| --- | --- |
| **Stack sayacı rengi** | Stack sayacı rengi için renk ve varsa opaklığı seçer. |
| **Kullanım hakkı rengi** | Kullanım hakkı rengi için renk ve varsa opaklığı seçer. |

### DOLGU VE KULLANILABİLİRLİK

| Ayar | Ne işe yarar? |
| --- | --- |
| **Yeşil süre dolgusunu göster** | Takip edilen süre devam ederken yetenek ikonunda renkli dolgu gösterir. |
| **Süre dolgusu rengi / opaklığı** | Süre dolgusu rengi / opaklığı için renk ve varsa opaklığı seçer. |
| **Açık kalan yetenekleri parlat** | Yeşil dolgu yerine aktif kenar gösterir. Overload ultimate halkasına da uygulanır. |
| **Kullanılamayan yetenekleri karart** | Silah uyumluluğu, kaynak, ceset ve geçerli hedef kontrollerinin ana ayarı. |
| **Kaynak yetersizse karart** | Yalnız doğrulanan magicka, stamina veya can yetersizliğinde. |
| **Ceset gerektiren yetenekleri karart** | Ceset gerektiren yeteneklerin son doğrulanan durumunu kendi çubuğunda korur. |
| **Geçerli hedef yoksa yeteneği karart** | Yalnız doğrudan hedef gerektiren yetenekler; kendi üzerinde ve alan yeteneklerinde yanıltıcı hedef işaretleri yok sayılır. |

<a id="section-03"></a>

## 03  ANİMASYONLAR

### SKİLL ANİMASYONLARI

| Ayar | Ne işe yarar? |
| --- | --- |
| **Altın renkli cast / sinerji animasyonları** | Eklentinin altın cast, bitiş ve döngü efektleri için ana anahtardır. Kapatınca bu görsel uyarılar kaybolur. |
| **Yetenek kullanım parlaması** | Yetenek kullanıldığında altın renkli flaş gösterir. |
| **Basılan tuş efekti** | Bir skill'e bastığında ikon kısa süre çerçevesinin içine çöker ve kenarı açık renkte parlar; hangi tuşa bastığını görürsün. |
| **Silah çubuğu geçiş animasyonu** | Silah çubuğu değişirken ikonların görünürlüğünü geçişli değiştirir. |
| **Efekt bitince altın parlama** | Takip edilen yetenek süresi sıfırlandığında veya kaldırıldığında bir kez parlar. |
| **Parlama rengi** | Parlama rengi için renk ve varsa opaklığı seçer. |
| **Örnek parlamaları tekrar oynat** | Yetenek kullanmadan kullanım ve sinerji parlamalarını önizler. |

### ALTIN ÇERÇEVE

| Ayar | Ne işe yarar? |
| --- | --- |
| **Bitişe yakın dönen altın ışık** | Ana süre bitmeye yaklaşınca ikon çevresinde sürekli altın ışık gösterir. Aktifken mevcut çizim döngüsünde ek iş oluşturur. |
| **Altın ışık uyarısı (sn)** | Bir yeteneğin kalan süresi bu değere indiğinde tekrarlayan altın çerçeveyi başlatır. **Aralık:** 0.2–5. |
| **Stack eşiğinde dönen altın ışık** | Yetenek seçilen stack sayısına ulaştığında altın kenar animasyonu sürer. |
| **Altın ışık stack eşiği** | Yetenek için ayrı eşik yoksa altın stack uyarısını bu sayıda başlatır. **Aralık:** 2–10. |
| **Pasif çubukta altın ışık** | Tekrarlayan altın uyarıyı aktif çubukla birlikte pasif silah çubuğunda da gösterir. |

### TOGGLE VE PROC PARLAMASI

| Ayar | Ne işe yarar? |
| --- | --- |
| **Açık kalan yetenekleri parlat** | Yeşil dolgu yerine aktif kenar gösterir. Overload ultimate halkasına da uygulanır. |
| **Toggle açıkken tekrarlayan parlama** | Desteklenen toggle açıkken sürekli nabız parlaması gösterir. Görünürken mevcut çizim döngüsünde ek iş oluşturur. |
| **Proc vurgusunu etkinleştir** | Seçilen oyuncu proc'u aktifken sürekli parlar. |
| **Proc vurgusunu yanıp söndür** | Takip edilen proc aktifken parlamayı tekrarlar. Görünürken ek çizim işi oluşturur. |

### TOGGLE VE PROC PARLAMASI › RENKLER

| Ayar | Ne işe yarar? |
| --- | --- |
| **Toggle parlama rengi** | Toggle parlama rengi için renk ve varsa opaklığı seçer. |
| **Proc parlama rengi** | Proc parlama rengi için renk ve varsa opaklığı seçer. |

### DİĞER ANİMASYONLAR

| Ayar | Ne işe yarar? |
| --- | --- |
| **Ultimate hazırken yanıp sön** | Yeterli ultimate olduğunda sürekli metalik altın parlama. Aktif Overload kendi dönen elektrik halkasıyla önceliklidir. |
| **Metalik halka parlaması** | Ultimate veya iksir hazırken ya da ultimate efekti aktifken ek yumuşak parlama. Yük ve aktif efekt bağımsız kalır. |
| **Set proclanabilir olunca golden loop** | Combat'ta, setin iç bekleme süresi bitip tekrar proclanabilir olduğunda yetenek çubuğundaki golden loop'u gösterir. Bekleme süresi olmayan ya da 3 saniyenin altında olan setlerde loop yanmaz. |
| **Set proc olunca altın fade-out** | Set proc olduğunda, bekleme süresi olmayan bir set başladığında ya da resource/ultimate seti eşiğine ulaştığında yetenek çubuğundaki altın fade-out efektini oynatır. |
| **Whip Off Balance uyarı animasyonu** | Desteklenen Whip Off Balance algıladığında hareketli altın uyarı gösterir. |
| **Nothing Wasted bitiş uyarısı** | Pasif azalmadan önce altın döngü; diğer çubukta da çalışır. |
| **Sinerji geçiş animasyonunu etkinleştir** | Sinerjinin kaybolma şekli Solarak veya Flaş + solma seçiliyken kullanılır; Anında seçeneğinde kullanılmaz. |
| **Sinerji kullanım flaşı** | Anında gizleme kapalıyken doğrulanan sinerji kullanımından sonra flaş gösterir. |
| **Kendi buff bitiş flaşı** | Kendi buff bitiş flaşı seçeneğini açar veya kapatır. |
| **Kendi debuff bitiş flaşı** | Kendi debuff bitiş flaşı seçeneğini açar veya kapatır. |
| **Hedef buff bitiş flaşı** | Hedef buff bitiş flaşı seçeneğini açar veya kapatır. |
| **Hedef debuff bitiş flaşı** | Hedef debuff bitiş flaşı seçeneğini açar veya kapatır. |
| **Off Balance bitiş parlaması** | Aktif Off Balance süresi bitmeye yaklaşınca ikonu parlatır. |

<a id="section-04"></a>

## 04  HUD PARÇALARI

### KAYNAK BARLARI

| Ayar | Ne işe yarar? |
| --- | --- |
| **Orijinal kaynak çubuklarını bağla** | Kapalı: ESO'nun orijinal yerleşimi, görünümü ve dinamik genişliği geri gelir. |
| **Attribute barları (ESO ayarı)** | ESO'nun Ayarlar > Savaş > Attribute Barları ayarının aynısıdır. Gösterme seçilirse barlar her yerde gizlenir; Otomatik'te Zera onları Her Zaman Göster gibi görünür tutar. **Seçenekler:** Gösterme, Otomatik, Her zaman göster. |
| **Özel kaynak çubukları (Cast Classic)** | Kapalı: Piramit ve Orijinal düzenlerinde ESO dokuları. Açık: Üst üste düzeni dahil Cast Classic görünümü. |
| **Yerleşim** | Üst üste düzeni yalnız Cast Classic ile kullanılabilir. Düzen değişince konumlar sıfırlanır. **Seçenekler:** Piramit, Üst üste, Orijinal. |
| **Kaynak çubuklarını ayrı taşı** | Kapalı: kaynak çubukları tek grup. Açık: Zera UI düzenleme modunda her çubuk ayrı taşınabilir. |
| **Çubuk ölçeği** | Çubuk ölçeği değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 0.5–1.8. |
| **Çubuk genişliği** | Çubuk genişliği değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 100–300. |
| **Çubuklar arası boşluk** | Çubuklar arası boşluk değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 0–20. |
| **Orijinal kaynak parlamasını gizle** | Düşük can uyarısını ve kalkan bilgisini koruyarak kaynak değişimi, yenilenme ve kaynak uyarısı görsellerini gizler. |
| **Yazı boyutu** | Yazı boyutu çubuğun yüksekliği ve kalkan değerine ayrılan alan dahil kullanılabilir genişlikle sınırlıdır. Çubuk ölçeği çubuğu ve yazısını birlikte büyütür. **Aralık:** 10–28. |
| **Yazı dikey konumu** | Kaynak sayılarını çubuğun içinde yukarı (eksi) veya aşağı (artı) kaydırır. Rajdhani otomatik ortalanır; bunu yalnızca ince ayar için kullan. **Aralık:** -10–10. |
| **Kaynak yazı tipi** | Can, magicka ve stamina sayılarının yazı tipini seçer. **Seçenekler:** HUD yazı tipi, Rajdhani Bold, Rajdhani SemiBold, Univers 67, Univers 57. |
| **Kaynak yazı konturu** | Dolgu üzerinde okunabilmeleri için kaynak sayılarının kenar çizgisini ayarlar. **Seçenekler:** Kalın kontur, Kontur, İnce kontur, Normal, Gölge, İnce yumuşak gölge, Kalın yumuşak gölge. |
| **Değer biçimi** | Kısa biçim büyük değerleri kısaltır; Tam mevcut değeri, Tam / Maksimum ikisini birlikte gösterir. **Seçenekler:** Kısa, Tam, Tam / Maksimum. |
| **Değerin yanında yüzdeyi göster** | Değer ve yüzdeyi birlikte ortalar; ör. 19.7k 100%. |
| **Hasar kalkanı değerini göster** | Kalan kalkanı canın yanında mavi gösterir; ör. 19.7k (8.4k) 100%. |
| **%25 veya altında kırmızı yazı** | Temiz kaynak görselleri açıkken yalnız can kırmızı olur. Aksi halde üç kaynak için de uygulanır. |
| **Referans piramit düzenini kullan** | Eşit 237 birim çubuklar, ortalanmış can, 2 birim aralık, ortalanmış kısa değerler ve yüzdeler. Referans piramit konumunu geri yükler ve seçili yazı tipini korur. |
| **Kaynak konumlarını sıfırla** | Kaynak çubuklarını seçilen düzenin başlangıç konumuna döndürür. |

### ULTİMATE VE İKSİR

| Ayar | Ne işe yarar? |
| --- | --- |
| **Ultimate hazırken yanıp sön** | Yeterli ultimate olduğunda sürekli metalik altın parlama. Aktif Overload kendi dönen elektrik halkasıyla önceliklidir. |
| **Metalik halka parlaması** | Ultimate veya iksir hazırken ya da ultimate efekti aktifken ek yumuşak parlama. Yük ve aktif efekt bağımsız kalır. |
| **Ultimate aktif süresini göster** | Mevcut ultimate puanından ayrı olarak gerçek aktif efekt süresini gösterir. |
| **Pasif çubuğun ultimate'ini göster** | Aktif ultimate yanında diğer silah çubuğunun ultimate göstergesini de açar. |
| **Ultimate maliyetlerini göster** | Ultimate göstergelerinin yanında yetenek maliyetlerini gösterir. |
| **Ultimate boyutu** | Ultimate boyutu değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 0.5–1.8. |
| **Ultimate puanı yazı boyutu** | Ultimate puanı yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 12–36. |
| **Ultimate maliyeti yazı boyutu** | Ultimate maliyeti yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 10–32. |
| **Ultimate süre yazı boyutu** | Ultimate süre yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 10–32. |
| **Ultimate halka rengi** | Ultimate halka rengi için renk ve varsa opaklığı seçer. |
| **Aktif ultimate halka rengi** | Aktif ultimate halka rengi için renk ve varsa opaklığı seçer. |
| **Yeterli ultimate puanı rengi** | Yeterli ultimate puanı rengi için renk ve varsa opaklığı seçer. |
| **Yetersiz ultimate puanı rengi** | Yetersiz ultimate puanı rengi için renk ve varsa opaklığı seçer. |

### ULTİMATE VE İKSİR › İKSİR / HIZLI YUVA

| Ayar | Ne işe yarar? |
| --- | --- |
| **İksir / hızlı yuva göstergesini göster** | Hızlı yuvadaki eşyayı, miktarını ve bekleme süresi göstergesini açar. |
| **Hızlı yuva boyutu** | Hızlı yuva boyutu değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 0.5–1.8. |
| **Hızlı yuva sayaç yazı boyutu** | Hızlı yuva sayaç yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 12–36. |
| **İksir miktarı yazı boyutu** | Miktarın okunabilir kalması ve taşmaması için yazı boyutu sınırlandırılır. **Aralık:** 8–24. |
| **İksir miktarı konumu** | Bekleme süresini taşımadan hızlı yuvadaki eşya adedinin yerini değiştirir. **Seçenekler:** Alt, Üst, Sol, Sol üst, Sağ üst. |
| **Hızlı yuva halka rengi** | Hızlı yuva halka rengi için renk ve varsa opaklığı seçer. |

### CAST BARI

| Ayar | Ne işe yarar? |
| --- | --- |
| **Genel bekleme çubuğunu göster** | Cast, channel ve GCD bileşeninin ana ayarı. |
| **Anlık yeteneklerde genel beklemeyi göster** | Anlık yeteneklerin kısa global bekleme süresini cast çubuğunda gösterir. |
| **Channel yeteneklerini göster** | 1 saniyelik global cooldown yerine mevcut yeteneğin channel süresini kullanır. Meditate geçen süreyi gösterir. |
| **Cast süreli yetenekleri göster** | Anında kullanılmayan yeteneklerin cast süresini çubukta gösterir. |
| **GCD boyutu** | GCD boyutu değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 0.5–1.8. |
| **GCD yazı boyutu** | GCD yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 10–28. |
| **GCD sayaç yazı boyutu** | GCD sayaç yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 10–28. |

### CAST BARI › RENKLER

| Ayar | Ne işe yarar? |
| --- | --- |
| **GCD dolgu rengi** | GCD dolgu rengi için renk ve varsa opaklığı seçer. |
| **Channel dolgu rengi** | Channel dolgu rengi için renk ve varsa opaklığı seçer. |

### SİNERJİ

| Ayar | Ne işe yarar? |
| --- | --- |
| **Sinerji uyarısını göster** | ESO kullanılabilir bir sinerji bildirdiğinde sinerji göstergesini açar. |
| **Sinerjinin kaybolma şekli** | Flaş için desteklenen bir sinerji kullanımının doğrulanması gerekir. Ana animasyon anahtarı solma ve flaşı kapatır. **Seçenekler:** Anında, Solarak, Flaş + solma. |
| **Sinerji ismini göster** | Sinerji ismini göster seçeneğini açar veya kapatır. |
| **Sinerji tuşunu göster** | Sinerji tuşunu göster seçeneğini açar veya kapatır. |
| **Sinerji tuş etiketi** | Sinerji tuş etiketi için kullanılacak değeri gir. |
| **Sinerji boyutu** | Sinerji boyutu değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 0.5–1.8. |
| **Sinerji ismi yazı boyutu** | Sinerji ismi yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 10–28. |
| **Sinerji tuşu yazı boyutu** | Sinerji tuşu yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 10–26. |
| **Sinerji görünümünü önizle** | Mevcut görünüm ayarlarıyla örnek bir sinerji istemi gösterir. |

<a id="section-05"></a>

## 05  TAKİP

### GRUP BUFF'LARI VE HEDEF SAYISI

| Ayar | Ne işe yarar? |
| --- | --- |
| **Hedef sayısını göster** | Farklı düşmanları veya desteklenen heal, kalkan ve grup buff'larından etkilenen oyuncuları sayar. |
| **Tek hedefin sayısını göster** | Yüksek sayılarla birlikte 1'i de göster. |
| **Tek buff alan oyuncuyu göster** | Tek hedef sayacı gizliyken bile desteklenen grup buff'ları için 1 gösterilir. Kendin sayılmazsın. |
| **Yalnız grup üyeleri (dost hedefler)** | API tanıyabildiğinde grup dışındaki dost oyuncuları hariç tut. Düşman sayısı değişmez. |
| **Çoklu hedef zamanlayıcısı** | İlk veya son etkilenen oyuncunun efekt bitişini seç. Oyuncu sayısını veya gerçek stack'i değiştirmez. **Seçenekler:** Son biten, İlk biten. |
| **Hedef sayısı hariç tutulacak yetenek** | Alttaki hedef sayısı hariç listesinde ayarlanacak ön/arka çubuk yeteneğini veya ultiyi seç. **Seçenekler:** Ön 1, Ön 2, Ön 3, Ön 4, Ön 5, Ön Ultimate, Arka 1, Arka 2, Arka 3, Arka 4, Arka 5, Arka Ultimate. |
| **Seçili yeteneğin hedef sayısını gizle** | Slota değil yeteneğe (Scribing script'leri dahil) kaydedilir. Sayaçlar, stack ve yükler etkilenmez. |
| **Hedef sayısı yazı boyutu** | Uzun değerler ikonun kendi yarısına sığmak için otomatik küçülür. **Aralık:** 10–22. |
| **Hedef sayısı rengi** | Hedef sayısı rengi için renk ve varsa opaklığı seçer. |

### POWERFUL ASSAULT

| Ayar | Ne işe yarar? |
| --- | --- |
| **PA takipçisini etkinleştir** | Gerekli set parçaları kuşanıldığında Powerful Assault'ı desteklenen yeteneklerde takip eder. |
| **Vigor'da PA** | Vigor, Echoing Vigor ve Resolving Vigor. PA açık olan skillere takip penceresinden kendi süre verilemez. |
| **Caltrops'ta PA** | Caltrops, Razor Caltrops ve Anti-Cavalry Caltrops. |
| **Magicka Detonation'da PA** | Magicka, Inevitable ve Proximity Detonation. |
| **Trample'da PA** | Trample scribing skilli. |
| **PA görsel düzenleyicisini aç** | Yetenek süresi, PA süresi ve alıcı rozetini taşıyabileceğin önizlemeyi açar. |
| **PA sayacını göster** | Uygun yeteneklerde Powerful Assault buff'ının kalan süresini tam saniye gösterir. |
| **PA etkilenen oyuncu sayısını göster** | Gözlenen Powerful Assault buff'ının o anda kaç alıcıda olduğunu gösterir. |
| **PA grup oranını göster** | 9 yerine 9/12 göster. |
| **PA metalik rozetleri** | PA süresi ve alıcı sayısının arkasında mevcut metalik rozeti gösterir. |
| **PA sayacı yazı boyutu** | Powerful Assault kalan süre rozetini büyütür. 0 köşe veya merkez için otomatik boyutu kullanır; PA düzenleyicisinde taşınabilir. **Aralık:** 0–40. |
| **PA sayısı yazı boyutu** | Powerful Assault alıcı sayısı rozetini büyütür. 0 köşe veya merkez için otomatik boyutu kullanır. **Aralık:** 0–40. |
| **PA takipçisi ayarlarını sıfırla** | PA görünürlüğünü, rozetlerini, konumlarını ve boyutlarını varsayılana döndürür. Diğer takip kuralları silinmez. |

### POWERFUL ASSAULT › RENKLER

| Ayar | Ne işe yarar? |
| --- | --- |
| **PA sayaç rengi** | PA sayaç rengi için renk ve varsa opaklığı seçer. |
| **PA sayısı rengi** | PA sayısı rengi için renk ve varsa opaklığı seçer. |

### CLASS MEKANİKLERİ › VAMPİRE

| Ayar | Ne işe yarar? |
| --- | --- |
| **Strike from the Shadows sayacı** | Blood Frenzy ve iki morph'unda gözlenen pasif buff'ı göster. Sayaç yalnız buff aktifken görünür. |

### CLASS MEKANİKLERİ › ARCANİST

| Ayar | Ne işe yarar? |
| --- | --- |
| **Arcanist mastery sayaç konumu** | Seçilen yetenekte gözlenen Abyssal Emergence (A) ve Fate Realigned (F) buff sürelerini göster. Buff gözlenmediğinde süre tahmin edilmez. **Seçenekler:** Kapalı, Fatecarver, Tentacular Dread, İkisi. |

### CLASS MEKANİKLERİ › NECROMANCER

| Ayar | Ne işe yarar? |
| --- | --- |
| **Siphon'da Nothing Wasted göster** | Ayrı pasif stack ve 12 saniyelik azalma sayacı; temel yeteneği ve iki morph'u destekler. |
| **Nothing Wasted bitiş uyarısı** | Pasif azalmadan önce altın döngü; diğer çubukta da çalışır. |
| **Nothing Wasted uyarı süresi (sn)** | Nothing Wasted bitiş uyarısını gözlenen veya hesaplanan bitişten bu kadar saniye önce başlatır. **Aralık:** 0.5–5. |

### CLASS MEKANİKLERİ › DRAGONKNİGHT

| Ayar | Ne işe yarar? |
| --- | --- |
| **Whip üzerinde Landslide / Inexorable Descent** | L: Seething Fury ve Whip yükünden bağımsız gerçek oyuncu buff stack'ini gösterir. Aktif değilken gizlenir. |

### CLASS MEKANİKLERİ › TÜM CLASS'LAR

| Ayar | Ne işe yarar? |
| --- | --- |
| **Sınıf ultimate üretim bekleme süreleri** | Desteklenen sınıf ultimate üretimi pasifleri tetiklendikten sonra tahmini iç bekleme sürelerini yetenek çubuğunun üstünde gösterir. Yalnızca ilgili savaş olayları dinlenir. |

<a id="section-06"></a>

## 06  SETLER

### SET TAKİBİ

| Ayar | Ne işe yarar? |
| --- | --- |
| **Set takipçisini etkinleştir** | Desteklenen kuşanılmış set efektleri ve bekleme süreleri için ayrı göstergeyi açar. |
| **Set grubu konumunu kilitle** | Sohbet imleciyle grubu taşımak için kilidi aç. Düzenleme modunda her zaman taşınabilir. |
| **Savaş dışında göster** | Savaş dışında da set göstergesini görünür tutar. |
| **Hazır set ikonlarını göster** | Desteklenen kuşanılmış setlerin aktif süreleri yokken hazır ikonlarını da gösterir. |
| **Diğer çubuktaki setleri göster** | Yalnız pasif silah çubuğunda tamamlanan setlerin ikonlarını da gösterir. |
| **Aktif efekt sırasında bekleme süresini göster** | İkisi de mevcutsa setin aktif etkisiyle birlikte cooldown süresini gösterir. |
| **İkon dizilimi** | Set ikonlarını yatay sıra veya dikey sütun şeklinde dizer. **Seçenekler:** Dikey, Yatay. |
| **Set ikonu boyutu (piksel)** | Set ikonu boyutu (piksel) değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 24–128. |
| **Set grubu ölçeği** | Set grubu ölçeği değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 0.5–2. |
| **Set ikonları arası boşluk** | Set ikonları arası boşluk değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 0–40. |
| **Örnek ikonları aç/kapat** | Proc beklemeden göstergeyi incelemek için örnek set ikonlarını açar/kapatır. |
| **Set grubu konumunu sıfırla** | Set göstergesini varsayılan konumuna döndürür. |

### SET TAKİBİ › ÖZEL MEKANİKLER

| Ayar | Ne işe yarar? |
| --- | --- |
| **Z'en: tek boss'a odaklan** | Z'en için mümkün olduğunda tek bir belirlenmiş boss üzerindeki hasar-zamanla etkilerine odaklanır. |
| **Z'en: sayma yöntemi** | Cooldowns, kısa veya süresiz olanlar dahil seçili hedefte sana ait hasar türündeki bütün efektleri sayar. ExoY bir saniyeden uzun süre ve aktif Z'en işareti gerektirir. İki yöntem de sayılan her efektin kesin olarak DoT olduğunu garanti etmez. **Seçenekler:** Cooldowns, ExoY. |
| **Roaring Opportunist: tahmini süre** | Desteklenen bilgiler mevcutsa tahmini Roaring Opportunist buff süresini gösterir. |
| **Roaring Opportunist: etkilenen oyuncular** | Bilgi mevcutsa Roaring Opportunist'ten etkilenen gözlenen alıcı sayısını gösterir. |
| **Pearls / Esoteric: kaynak yüzdesi** | Desteklenen Pearls / Esoteric göstergelerinde ilgili kaynak yüzdesini gösterir. |
| **Pearls / Esoteric: proc sayısı** | Desteklenen Pearls / Esoteric göstergelerinde gözlenen proc sayısını gösterir. |

### SET GÖRÜNÜMÜ VE RENKLERİ

| Ayar | Ne işe yarar? |
| --- | --- |
| **Set süreleri için oyun yazı tipi (performans)** | Kapalıyken aşağıdaki yazı tipi kullanılır. ESO yazı tipi seçilirse set göstergesinde onun yerine geçer. Artık tüm yazı tipleri tek metin ve doğal kontur kullanır; bu seçim ek kontur kopyalarını azaltmaz. Buff/debuff ayarından bağımsızdır. **Seçenekler:** Kapalı, Univers 67, Univers 57. |
| **Set yazı tipi** | Set göstergesi yazı tipini seç veya HUD yazı tipini kullan. İsteğe bağlı performans yazı tipi önceliklidir. **Seçenekler:** HUD yazı tipi, Rajdhani Bold, Rajdhani SemiBold, Univers 67, Univers 57. |
| **Rajdhani set stilini uygula** | Set göstergelerinde paketle gelen Rajdhani Bold yazı tipini kullanır ve alt yazıyı okunabilir yapar. Diğer HUD yazı tipleri değişmez. |
| **Set yazı konturu** | Set göstergesi için yazı konturunu seç veya HUD konturunu kullan. **Seçenekler:** HUD konturu, Kalın kontur, Kontur, İnce kontur, Normal, Gölge, İnce yumuşak gölge, Kalın yumuşak gölge. |
| **Set sayaç yazı boyutu** | Set sayaç yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 10–60. |
| **Set ondalık sayaç eşiği** | 0 = tam saniyeler; belirlenen sürenin altında ondalık göster. **Aralık:** 0–10. |
| **Set stack ve sayıları göster** | Desteklenen set efektlerinde bildirilen stack veya sayıları gösterir. |
| **Set stack yazı boyutu** | Set stack yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 8–40. |
| **Set ikinci sayaç yazı boyutu** | Set ikinci sayaç yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 8–32. |
| **Set isimlerini göster** | Set adını ikonun yanında, üstünde veya altında gösterir. |
| **Set ismi konumu** | Set adının ikonun hangi yanında gösterileceğini seç. **Seçenekler:** Sağ, Sol, Üst, Alt. |
| **Set ismi arka planı** | Gösterilen set adının arkasına zemin ekler. |
| **Set ismi yazı boyutu** | Set ismi yazı boyutu için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 8–28. |
| **Set ilerleme dolgusu** | Desteklenen aktif set süreleri veya cooldown'ları için dolgu gösterir. |
| **Set parlama efektleri** | Desteklenen set gösterge durumlarının parlama efektlerini açar. |
| **Set proclanabilir olunca golden loop** | Combat'ta, setin iç bekleme süresi bitip tekrar proclanabilir olduğunda yetenek çubuğundaki golden loop'u gösterir. Bekleme süresi olmayan ya da 3 saniyenin altında olan setlerde loop yanmaz. |
| **Set proc olunca altın fade-out** | Set proc olduğunda, bekleme süresi olmayan bir set başladığında ya da resource/ultimate seti eşiğine ulaştığında yetenek çubuğundaki altın fade-out efektini oynatır. |
| **Resource eşiği parlaması** | Coral Riptide, Bahsei's Mania ve Martial Knowledge'ın resource etiketini tam bonusa doğru doldurur. Eşiğe gelince etiket altın bir kenar alır ve çevresinde bir ışık döner. |
| **Set ikon çerçevesi** | Set ikonlarının çevresine çerçeve çizer. |
| **Beklemedeki / diğer çubuktaki ikonları soluklaştır** | Set cooldown'dayken veya yalnız pasif silah çubuğunda kuşanılıyken ikon rengini azaltır. |

### SET GÖRÜNÜMÜ VE RENKLERİ › RENKLER

| Ayar | Ne işe yarar? |
| --- | --- |
| **Set sayacını duruma göre renklendir** | Set sayaç yazısında ayarlanan aktif, cooldown veya hazır durum rengini kullanır. |
| **Set çerçevesini duruma göre renklendir** | Set ikon çerçevesinde ayarlanan aktif, cooldown veya hazır durum rengini kullanır. |
| **Aktif set rengi** | Aktif set rengi için renk ve varsa opaklığı seçer. |
| **Set bekleme süresi rengi** | Set bekleme süresi rengi için renk ve varsa opaklığı seçer. |
| **Hazır set rengi** | Hazır set rengi için renk ve varsa opaklığı seçer. |
| **Set kaynak değeri rengi** | Set kaynak değeri rengi için renk ve varsa opaklığı seçer. |
| **Diğer çubuktaki set rengi** | Diğer çubuktaki set rengi için renk ve varsa opaklığı seçer. |
| **Set sabit sayaç rengi** | Set sabit sayaç rengi için renk ve varsa opaklığı seçer. |
| **Set stack rengi** | Set stack rengi için renk ve varsa opaklığı seçer. |
| **Set ikinci sayaç rengi** | Set ikinci sayaç rengi için renk ve varsa opaklığı seçer. |
| **Set ismi rengi** | Set ismi rengi için renk ve varsa opaklığı seçer. |

### SET FİLTRELERİ VE SESLERİ › SESLER

| Ayar | Ne işe yarar? |
| --- | --- |
| **Set proc sesi** | Takip edilen set tetiklendiğinde bu sesi çalar. None seçilirse proc sessiz kalır. **Seçenekler:** Yok, Sinerji hazır, Ultimate hazır, Yetenek kuşanıldı, Başarım kazanıldı, Şampiyon puanı kazanıldı, Düello başlangıcı, Duyuru. |
| **Set proc sesini test et** | Seçili tetiklenme sesini dinletir. |
| **Set hazır sesi** | Set tetiklendiğinde değil, tekrar kullanılabilir olduğunda bu sesi çalar. **Seçenekler:** Yok, Sinerji hazır, Ultimate hazır, Yetenek kuşanıldı, Başarım kazanıldı, Şampiyon puanı kazanıldı, Düello başlangıcı, Duyuru. |
| **Set hazır sesini test et** | Seçili hazır olma sesini dinletir. |

### SET FİLTRELERİ VE SESLERİ › TEK TEK SETLER

| Ayar | Ne işe yarar? |
| --- | --- |
| **Set filtre modu** | Tüm kuşanılmış setleri gösterme, seçilenleri gizleme veya yalnız seçilenleri gösterme arasında seçim yap. **Seçenekler:** Kuşanılan tüm setler, Seçilileri gizle, Yalnız seçililer. |
| **Set seç** | Aşağıdaki filtre, renk, boyut ve ses ayarlarında düzenlenecek seti seç. |
| **Seçili seti filtre listesine ekle** | Seçili seti, seçilen filtre modunun kullandığı listeye ekler veya listeden çıkarır. |
| **Seçili set ikonu boyutu** | 0 = genel ikon boyutu. 24'ün altındaki değerler 24 piksel olarak kullanılır. **Aralık:** 0–128. |
| **Seçili set aktif rengi** | Seçili set aktif rengi için renk ve varsa opaklığı seçer. |
| **Seçili set bekleme rengi** | Seçili set bekleme rengi için renk ve varsa opaklığı seçer. |
| **Seçili sette genel renkleri kullan** | Bu sete özel renkleri kaldırıp ortak set renklerine döner. |
| **Seçili set proc sesi** | Yalnızca seçili setin tetiklenme sesini değiştirir. **Seçenekler:** Genel, Yok, Sinerji hazır, Ultimate hazır, Yetenek kuşanıldı, Başarım kazanıldı, Şampiyon puanı kazanıldı, Düello başlangıcı, Duyuru. |
| **Seçili set hazır sesi** | Yalnızca seçili setin yeniden hazır olma sesini değiştirir. **Seçenekler:** Genel, Yok, Sinerji hazır, Ultimate hazır, Yetenek kuşanıldı, Başarım kazanıldı, Şampiyon puanı kazanıldı, Düello başlangıcı, Duyuru. |
| **Seçilebilir setleri yenile** | Set seçicisindeki listeyi yeniler. |
| **Set filtre listesini temizle** | Filtre listesindeki tüm setleri kaldırır. Setlere özel diğer ayarlar silinmez. |
| **Seçili set ayarlarını sıfırla** | Seçili setin boyut, konum, renk ve ses özel ayarlarını siler; genel ayarlar geri kullanılır. |

<a id="section-07"></a>

## 07  BUFF VE DEBUFF'LAR

### BUFF VE DEBUFF GENEL

| Ayar | Ne işe yarar? |
| --- | --- |
| **Buff ve debuff'lar (ESO ayarı)** | ESO'nun Ayarlar > Savaş > Buff ve Debuff'lar ayarının aynısıdır. Kapalı seçilirse Off Balance dahil tüm Zera efekt ızgaraları gizlenir. Otomatik ve Her Zaman Göster ikisi de açık tutar. **Seçenekler:** Kapalı, Otomatik, Her zaman göster. |
| **Uzun efektler** | Bir dakikadan uzun süren efektleri gösterir. ESO'nun Ayarlar > Savaş > Uzun Efektler ayarının aynısıdır. |
| **Savaş dışında efektleri göster** | Etkin özel buff ve debuff gruplarını savaş dışında da görünür tutar. |
| **İlgili orijinal efekt gruplarını gizle** | Yalnız etkin özel grup eşleşen orijinal grubu gizler. Orijinal HUD hâlâ tekrarlanıyorsa ESO savaş ayarlarında orijinal gösterimi kapat. |
| **Tüm buff/debuff grupları için oyun yazı tipi (performans)** | Kapalıyken her grup kendi yazı tipini kullanır. Seçilen ESO yazı tipi dört gruba ve Off Balance'a uygulanır. Artık tüm yazı tipleri tek metin ve doğal kontur kullanır; bu seçim ek kontur kopyalarını azaltmaz. **Seçenekler:** Kapalı, Univers 67, Univers 57. |
| **Aktif efekt gruplarını önizle** | Açık buff ve debuff alanlarını örnek ikonlarla gösterir. |

### EFEKT ALANLARI

| Ayar | Ne işe yarar? |
| --- | --- |
| **Düzenlenecek efekt alanı** | Düzenlenecek grubu seç. Her grubun ayarları birbirinden bağımsızdır. **Seçenekler:** Kendi buff'ların, Kendi debuff'ların, Hedef buff'ları, Hedef debuff'ları. |
| **Efekt alanı — etkinleştir** | ESO'nun Ayarlar > Savaş > Buff ve Debuff'lar bölümündeki karşılık gelen ayara bağlıdır. Hedef buff'larının ESO'da ayarı yoktur, sadece Kapalı seçeneğini izler. |
| **Efekt alanı — konumu kilitle** | Sohbet imleciyle taşımak için kilidi aç. Düzenleme modunda her zaman taşınabilir. |
| **Efekt alanı — kalıcı efektler** | Sayacı olmayan efektleri de gösterir. Çok sayıda ikon ekleyebilir. ESO'nun Kalıcı Efektler ayarına bağlıdır, bu yüzden dört ızgaranın hepsine uygulanır. |
| **Efekt alanı — satır başına ikon** | 1 = dikey, 6 = satırda altı, 8 = satırda sekiz. Tek Satır açıkken ikonlar alt satıra geçmez. **Aralık:** 1–16. |
| **Efekt alanı — büyüme yönü** | Seçili alanda ikonların sağdan, soldan veya merkezin iki yanına doğru dizilmesini seçer. **Seçenekler:** Sağdan sola, Soldan sağa, Merkezden iki yana. |
| **Efekt alanı — tek satır** | İkinci satır oluşturma. Gerektiğinde sütun sayısını aşarak tüm görünen efektleri yatay diz. |
| **Efekt alanı — sıralama** | Bitişi yakın etkileri öne alır veya ESO’nun sırasını korur. **Seçenekler:** En kısa süre önce, Oyun sırası. |
| **Efekt alanı — dolgu rengi** | Efekt alanı — dolgu rengi için renk ve varsa opaklığı seçer. |
| **Efekt alanı — ikon boyutu (piksel)** | Efekt alanı — ikon boyutu (piksel) değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 20–100. |
| **Efekt alanı — ikon aralığı** | Efekt alanı — ikon aralığı değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 0–20. |
| **Efekt alanı — yazı tipi** | Seçili alandaki sürelerin ve yüklerin yazı tipini belirler. **Seçenekler:** HUD yazı tipi, Rajdhani Bold, Rajdhani SemiBold, Univers 67, Univers 57. |
| **Efekt alanı — yazı konturu** | Seçili alanda yazıların çevresindeki konturu belirler. **Seçenekler:** HUD konturu, Kalın kontur, Kontur, İnce kontur, Normal, Gölge, İnce yumuşak gölge, Kalın yumuşak gölge. |
| **Efekt alanı — sayaç yazı ölçeği** | Yetenek çubuğu yazı tipi ve konturunu ikon boyutuna göre ölçekler. **Aralık:** 12–48. |
| **Efekt alanı — stack yazı ölçeği** | Efekt alanı — stack yazı ölçeği için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 10–30. |
| **Efekt alanı — stack sayısını göster** | Efekt alanı — stack sayısını göster seçeneğini açar veya kapatır. |
| **Efekt alanı — sayaç dolgusu** | Etki ikonunun içinde kalan süreyi dolgu olarak gösterir. |
| **Efekt alanı — bitiş parlaması** | Seçili alandaki ikonları etki süresi bitmeye yakın parlatır. |
| **Efekt alanı — parlama eşiği (sn)** | Etkinin bu kadar saniyesi kaldığında bitiş uyarısını başlatır. **Aralık:** 1–10. |
| **Seçili debuff'ları vurgula** | Debuff alanlarında kullanılabilir. Debuff'ları seçilen renkle vurgular. |
| **Yalnız kendi hedef efektlerim** | Hedef alanlarında kullanılabilir. Diğer oyuncuların uyguladığı efektleri gizler. |

### GİZLE VE BEYAZ LİSTE

| Ayar | Ne işe yarar? |
| --- | --- |
| **Fare ipuçları ve sağ tık menüsü** | İkonlar yalnızca imleç açıkken ve grup kilitliyken fareye tepki verir. HUD üzerinde imleç hiç kullanmıyorsan kapatabilirsin. |
| **Kendi buff'ların: sadece beyaz liste** | Kendi beyaz listeni kullanır. |
| **Kendi debuff'ların: sadece beyaz liste** | Kendi beyaz listeni kullanır. |
| **Hedef buff'ları: sadece beyaz liste** | Hedef beyaz listesini kullanır. |
| **Hedef debuff'ları: sadece beyaz liste** | Hedef beyaz listesini kullanır. |
| **Düzenlenecek liste** | Kayıt eklemeden veya çıkarmadan önce ortak gizleme listesini ya da iki beyaz listeden birini seç. **Seçenekler:** Gizlenen efektler (kara liste), Kendi beyaz listem, Hedef beyaz listesi. |
| **ID veya isimle ekle** | Bir yetenek ID'si (ör. 61665) veya tam efekt adı (ör. Major Brutality). İsim yazarsan o isimdeki tüm efektler eşleşir. |
| **Listeye ekle** | Girilen etkiyi seçili listeye ekler. |
| **Kayıtlar** | Bir kayıt seç, sonra Seçileni sil'e bas. |
| **Seçileni sil** | İşaretlenen kaydı geçerli listeden çıkarır. |
| **Bu listeyi temizle** | Seçili listenin bütün kayıtlarını siler; diğer listeleri korur. |

### OFF BALANCE TAKİPÇİSİ

| Ayar | Ne işe yarar? |
| --- | --- |
| **Off Balance ikonunu etkinleştir** | Mevcut düşman hedef için bağımsız Off Balance göstergesini açar. |
| **Off Balance konumunu kilitle** | Sohbet imleciyle taşımak için kilidi aç. Düzenleme modunda her zaman taşınabilir. |
| **Off Balance'ı hedef efekt grubundan çıkar** | Off Balance'ı hedef efekt grubunda tekrarlamak yerine ayrı göstergede tutar. |
| **Off Balance hazırken göster** | Off Balance veya bağışıklık sayacı aktif değilken de hazır durumunu gösterir. |
| **Eksik Off Balance bağışıklığını tahmin et** | Aynı hedefte doğal bitiş gözlendiğinde gerçek bağışıklık gelene kadar işaretli 15 saniyelik tahmin göster. Hedefler arasında aktarılmaz. |
| **Off Balance ikon boyutu (piksel)** | Off Balance ikon boyutu (piksel) değerini ayarlar. Değişiklik ilgili görünüme uygulanır. **Aralık:** 20–100. |
| **Off Balance sayaç yazı ölçeği** | Off Balance sayaç yazı ölçeği için yazı boyutunu değiştirir; gerçek süreleri değiştirmez. **Aralık:** 12–48. |
| **Off Balance yazı tipi** | Ayrı Off Balance göstergesinin yazı tipini seçer. **Seçenekler:** HUD yazı tipi, Rajdhani Bold, Rajdhani SemiBold, Univers 67, Univers 57. |
| **Off Balance yazı konturu** | Ayrı Off Balance sayacının yazı konturunu seçer. **Seçenekler:** HUD konturu, Kalın kontur, Kontur, İnce kontur, Normal, Gölge, İnce yumuşak gölge, Kalın yumuşak gölge. |
| **Off Balance sayaç dolgusu** | Off Balance sayaç dolgusu seçeneğini açar veya kapatır. |
| **Off Balance bitiş parlaması** | Aktif Off Balance süresi bitmeye yaklaşınca ikonu parlatır. |
| **Off Balance parlama eşiği (sn)** | İsteğe bağlı Off Balance bitiş parlamasını bu kalan sürede başlatır. **Aralık:** 1–10. |

### OFF BALANCE TAKİPÇİSİ › RENKLER

| Ayar | Ne işe yarar? |
| --- | --- |
| **Off Balance aktif rengi** | Off Balance aktif rengi için renk ve varsa opaklığı seçer. |
| **Off Balance bağışıklık rengi** | Off Balance bağışıklık rengi için renk ve varsa opaklığı seçer. |
| **Off Balance hazır rengi** | Off Balance hazır rengi için renk ve varsa opaklığı seçer. |

<a id="section-08"></a>

## 08  ARAÇLAR

### YETENEK BAZLI ANİMASYON VE STACK EŞİKLERİ

| Ayar | Ne işe yarar? |
| --- | --- |
| **Animasyonu ayarlanacak yetenek** | Slottaki yeteneği seç. Kaydedilen özel ayarlar slota değil yeteneğe ve Scribing kombinasyonuna bağlıdır. **Seçenekler:** Ön 1, Ön 2, Ön 3, Ön 4, Ön 5, Arka 1, Arka 2, Arka 3, Arka 4, Arka 5. |
| **Yetenek kullanım parlaması** | Seçili yeteneğin kullanım parlamasında genel ayarı kullanmasını, açık veya kapalı olmasını seç. **Seçenekler:** Genel, Açık, Kapalı. |
| **Yetenek bitiş parlaması** | Seçili yeteneğin bitiş parlamasında genel ayarı kullanmasını, açık veya kapalı olmasını seç. **Seçenekler:** Genel, Açık, Kapalı. |
| **Yetenek bitişinde altın ışık** | Seçili yeteneğin tekrarlayan altın bitiş uyarısını seç. Genel ana animasyon ayarlarını izler. **Seçenekler:** Genel, Açık, Kapalı. |
| **Stack için altın ışık** | Seçili yeteneğin tekrarlayan altın stack uyarısını seç. Genel ana animasyon ayarlarını izler. **Seçenekler:** Genel, Açık, Kapalı. |
| **Pasif çubukta yetenek ışığı** | Seçili yeteneğin altın döngüsünün pasif silah çubuğunda görünüp görünmeyeceğini seç. **Seçenekler:** Genel, Açık, Kapalı. |
| **Yetenek stack eşiği (0 = Genel)** | Bu sayıda rozet altın olur ve stack döngüsü başlar. Genel eşiği kullanmak için 0 seç. **Aralık:** 0–30. |
| **Yetenek bitiş uyarısı (0 = Genel)** | Altın kenar başlamadan önce kalan saniye. Genel süre uyarısı için 0 seç. **Aralık:** 0–10. |
| **Yetenek animasyonlarını kaydet** | Düzenlenen animasyon tercihlerini seçilen yetenek için kaydeder. |
| **Yetenek animasyonlarını sıfırla** | Seçilen yeteneğin özel animasyonlarını kaldırır; ortak ayarlar yeniden uygulanır. |
| **Seçili yeteneği yenile** | Çubuk değiştikten sonra seçili yuvadaki yeteneği yeniden okur. |

### SKİLL TAKİBİ VE EFEKT ID'LERİ

| Ayar | Ne işe yarar? |
| --- | --- |
| **Skill takip penceresini aç** | Yetenek seçiciyi, etki bulucuyu ve özel süre düzenleyicisini açar. |
| **Tüm takip kurallarımı sil** | Yalnızca seçili yuvadaki değil, yetenekler için kaydettiğin tüm özel takip kurallarını kaldırır. |

| Ayar | Ne işe yarar? |
| --- | --- |
| **Arayüzü yeniden yükle** | Menü dili gibi bekleyen değişiklikleri uygulamak için ESO arayüzünü yeniden yükler. |

<a id="commands"></a>

## Sohbet komutları

`/zeraui`, `/zera` ile aynı komutları kabul eder. Takip komutlarında `<bar>` için `front`, `back`, `active` (veya `f`, `b`, `a`), `<slot>` için 1–5 kullan. Açılı parantezleri yazma. `auto` gözlemlenen etkiyi izler ve gerektiğinde yedek süre kullanır; `cast` kullanımda sabit süre başlatır; `effect` yalnızca gözlemlenen etkiyi izler. `auto` ve `cast` için süre 0’dan büyük, en fazla 3600 saniyedir. Yedek süre istemeyen örnek: `/zera track front 2 217353 0 effect`.

| Komut | Sonuç |
| --- | --- |
| `/zeraset` | Addonun ayar panelini açar. |
| `/zera` | Komut özetini sohbete yazar. |
| `/zera on` | HUD’u ve takipçileri açar. |
| `/zera off` | HUD’u kapatır ve önizlemeden çıkar. |
| `/zera replace` | ESO’nun orijinal yetenek çubuğunu gizleme/gösterme arasında geçiş yapar; tuşlar ve yetenekler çalışmaya devam eder. |
| `/zera preview` | Örnek değerlerle HUD önizlemesini açar/kapatır. Önizlemeyi açmak Zera UI’ı etkinleştirir. |
| `/zera animations` | HUD animasyonlarının ana anahtarını açar/kapatır. |
| `/zera scale <number>` | HUD ölçeğini ayarlar (0.5–1.6). Örnek: `/zera scale 0.9`. |
| `/zera y <number>` | Ana HUD’un alt kenara göre dikey konumunu ayarlar; negatif değer yukarı taşır. |
| `/zera pa` | Savaş ve HUD düzenleme modu dışındayken Powerful Assault yerleşim penceresini açar. |
| `/zera track` | Skill Tracking penceresini açar. |
| `/zera tracking` · `/zera finder` | Etki bulucuyu da içeren Skill Tracking penceresini açan iki alternatif. |
| `/zera ids` | İki çubuktaki yetenekleri, kimliklerini ve varsa ana takip kuralını listeler. |
| `/zera track <bar> <slot> martial` | Martial hazır kuralını uygular: etki 217353, yedek süre 5 saniye. |
| `/zera track <bar> <slot> status` | Status hazır kuralını uygular: etki 217358, yedek süre 10 saniye. |
| `/zera track <bar> <slot> <effectID> <seconds> [mode]` | Yeteneğin ana takip kuralını kaydeder. Örnek: `/zera track front 2 217353 5 auto`. |
| `/zera untrack <bar> <slot>` | Yeteneğin özel süre kurallarını kaldırıp varsayılan takibe döner. |
| `/zera sets` | Takılan desteklenen setleri ve set takibinin durumunu bildirir. |
| `/zera sets on` · `/zera sets off` | Kuşanılan set göstergesini açar veya kapatır; kapatmak için `/zera sets off` yaz. |
| `/zera sets preview` | Örnek set ikonlarını açar/kapatır. Demo başlatılırken set takibi de etkinleşir. |
| `/zera sets refresh` | Kuşanılan setleri yeniden tarar ve sonucu bildirir. |
| `/zera sets gear` | Silah çubuklarındaki ekipman ve set parça sayılarını döker. |
| `/zera sets zen` | Taranan hedefi, Z’en işaretini ve iki sayım yönteminin hangi etkileri saydığını bildirir. |
| `/zera sets probe` | Merciless Charge veya Corpseburster kimliklerini teşhis etmek için 30 saniyelik savaş olayı kaydını başlatır. |
| `/zera sets probe stop` | Olay kaydını süre dolmadan durdurur. |
| `/zera attributes` | Kaynak çubuklarının entegrasyon durumunu yazar. |
| `/zera passives` | Karakterin pasiflerini yeniden kontrol edip ilgili takiplerin kullanılabilirliğini bildirir. |
| `/zera channels` | ESO’nun çubuktaki yetenekler için bildirdiği kullanım ve kanal sürelerini listeler. |
| `/zera fonttest` | Oyunun yazı ölçümleriyle rozet ve sayaç metinlerinin sığmasını kontrol eder. |
| `/zera fonttest bars` | Kaynak çubuğu yazı testi örneklerinde bir adım ilerler; sonraki örnek için tekrar yaz. |
| `/zera fonttest bars stop` | Kaynak çubuğu yazı testini bitirir. |
| `/zera swapdebug` | Silah çubuğu değişimindeki kullanılabilirlik tanısını açar/kapatır; sonucu görmek için çubuk değiştir. |
| `/zera usabledebug` | Yetenek kullanılabilirlik tanısını açar/kapatır: maliyet, silah, hedef ve menzil. |
| `/zera nwdebug` | Nothing Wasted sayısı ve olay kaynağı tanısını açar/kapatır. |
| `/zera bannerdebug` | Çubuktaki yeteneklerin tetik grubu, yükü ve bastırılma durumunu sohbete yazar. |
