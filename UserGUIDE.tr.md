<a id="top"></a>

# Zera UI · Kullanım rehberi

[English](UserGUIDE.md) · [Eklenti tanıtımı](README.tr.md) · [Sürüm notları](CHANGELOG.tr.md) · [v1.2.16 İndir](https://github.com/selmanvural/ZeraUI/releases/latest)

## İçindekiler

- [Kurulum ve ilk açılış](#kurulum-ve-ilk-açılış)
- [Sık kullanılan işlemler](#sık-kullanılan-işlemler)
- [Etkileşimli HUD Düzenleyici](#etkileşimli-hud-düzenleyici)
- [01 GENEL](#01-genel)
- [02 YETENEK ÇUBUĞU VE ANİMASYONLAR](#02-yetenek-çubuğu-ve-animasyonlar)
- [03 HUD BİLEŞENLERİ VE PERFORMANS](#03-hud-bileşenleri-ve-performans)
- [04 TAKİP VE SINIF MEKANİKLERİ](#04-takip-ve-sınıf-mekanikleri)
- [05 SETLER](#05-setler)
- [06 BUFF, DEBUFF VE ARAÇLAR](#06-buff-debuff-ve-araçlar)
- [Sohbet komutları](#sohbet-komutları)

<a id="kurulum-ve-ilk-açılış"></a>

## Kurulum ve ilk açılış

**[LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu-2.0.html) (revizyon 43 veya üzeri)** eklentisini kur ve `ZeraUI` klasörünü `Documents/Elder Scrolls Online/live/AddOns/` altına kopyala. Bildirim dosyası `AddOns/ZeraUI/ZeraUI.txt` konumunda olmalı; iç içe ikinci bir `ZeraUI` klasörü olmamalıdır. Karakter seçim ekranında her iki eklentiyi etkinleştir. Zera UI hem **PC Klavye** hem **PC-Gamepad** modlarında (Otomatik geçiş, canlı kumanda tuş simgeleri, Varsayılan/Özel/Kavisli kaynak çubukları ve fareyle Etkileşimli HUD Düzenleyici dahil) kesintisiz çalışır. **Ayarlar → Eklentiler → Zera UI** yolunu aç veya sohbete `/zeraset` yaz.

**v1.1.0** itibarıyla Zera UI yapılandırması aynı SavedVariables verisini paylaşan iki temiz çalışma alanına ayrılmıştır:

- **Etkileşimli HUD Düzenleyici (`HUD Düzenle`):** tüm HUD bileşenlerini sürükle, köşeden boyutlandır, ızgaraya hizala ve yazı tipi, boyut, boşluk, düzen ve renklerini tam **Kaydet / İptal** güvencesiyle canlı özelleştir.
- **Ayarlar paneli (`/zeraset`):** modül anahtarları, savaş/takip kuralları, filtreler, sesler, performans ve araçlara odaklanan sadeleştirilmiş 6 bölüm.

Savaş dışında `/zera preview` ile örnek süre, stack, buff, set ve göstergeleri görebilirsin; tekrar çalıştırınca canlı değerlere döner. Gri görünen seçenekler bir üst anahtara bağlıdır. Buff ve debuff ızgaraları kendi anahtarlarını izler ve ESO'nun Savaş ayarlarını değiştirmez.

<a id="sık-kullanılan-işlemler"></a>

## Sık kullanılan işlemler

- **Bileşenleri canlı taşı ve stillendir:** **Ayarlar → Eklentiler → Zera UI → HUD Düzenle (Etkileşimli Düzenleyici)** düğmesine bas. Ekrandan bir bileşene tıkla veya soldaki **HUD Elemanları** listesinden seç; sağdaki **Denetçi (Inspector)** üzerinden boyut, yazı tipi, kontur ve renklerini anında değiştir. **Kaydet** tüm değişiklikleri uygular, **İptal** hem konum hem görünüm değişikliklerini geri alır.
- **Köşe sayaçları ve aktif çubuk oku:** **HUD Düzenle** içinde **Yetenek çubuğu**'nu seçerek sol/sağ alt sayaç boyutlarını ve X/Y konumlarını veya **Aktif çubuk oku stili**ni (*Klasik*, *Büyük*, *Sol*, *Çift*) anlık önizlemeyle ayarla.
- **Kaynak çubuğu modu ve düzenleri:** **Kaynak çubukları** modunu (*Kapalı*, *Varsayılan kaynak çubuğu*, *Özel kaynak çubuğu*) ve düzenlerini doğrudan **HUD Düzenle** içinden (**HUD Genel Bakış**, Denetçi veya sağ tık menüsü) ya da **03 HUD bileşenleri ve performans → Kaynak çubukları** altından değiştir.
- **Özel yetenek süreleri:** `/zera track` ile **Skill Tracking** (Studio) penceresini aç. Çubuk ve yeteneği seç, efekt bulucu ile kaydı başlat, kimliği orta veya alt köşe sayaçlarına ata, test et ve kaydet.

<a id="etkileşimli-hud-düzenleyici"></a>

## Etkileşimli HUD Düzenleyici

Savaş dışında **01 Genel → HUD Düzenle (Etkileşimli Düzenleyici)** düğmesiyle açılır. Düzenleme Modu kontrolleri yalnızca ilk açılışta oluşturulur ve çıkışta gizlenir; normal oyunda sıfır çalışma maliyeti oluşturur.

<p align="center">
  <img src="images/25-edit-mode-overview.jpg" alt="Zera UI Etkileşimli HUD Düzenleyici genel görünümü" width="100%">
</p>

<table>
<tr>
<td align="center" width="33%">
  <img src="images/26-edit-mode-panel.png" width="100%" alt="ZERA UI — EDIT MODE paneli"><br>
  <sub><b>Düzenleme Modu paneli</b> — X/Y koordinatları, ızgara, Kaydet/İptal ve daraltılabilir HUD Elemanları listesi.</sub>
</td>
<td align="center" width="33%">
  <img src="images/27-edit-inspector.png" width="100%" alt="Canlı bileşen Denetçisi"><br>
  <sub><b>Canlı Denetçi (Inspector)</b> — seçili bileşenin düzen, yazı tipi, görsel ve renklerini anında ayarla.</sub>
</td>
<td align="center" width="33%">
  <img src="images/28-edit-context-menu.png" width="100%" alt="Hızlı kaydırma çubuğu ve sağ tık menüsü"><br>
  <sub><b>Hızlı kaydırma ve sağ tık menüsü</b> — 1 px kaydırma, ortalama, ızgaraya hizalama ve hızlı sıfırlama.</sub>
</td>
</tr>
</table>

<a id="duzenleme-modu-kontrolleri"></a>

### Düzenleme Modu paneli ve etkileşimler

| Kontrol / İşlem | Ne yapar? |
| --- | --- |
| **HUD Elemanları listesi** | O an aktif tüm HUD bileşenlerini (ve **HUD Genel Bakış**'ı) tek sütunda gösteren kaydırılabilir liste. Sol tık bileşeni seçer ve Denetçi'yi açar; sağ tık bağlam menüsünü açar. Ekrandan bir bileşen seçildiğinde listedeki vurgu da senkronize olur. **Elemanlar (N)** ile daraltılıp açılabilir. |
| **X / Y ve Uygula** | Seçili bileşenin ekran merkezine göre piksel konumunu gösterir. Kesin sayı yazıp **Enter** veya **Uygula** ile uygula. |
| **Izgara (Snap) ve Izgara: AÇIK/KAPALI** | Sürükleme hizalama adımını piksel olarak ayarlar (0–64; 0 serbest taşır) ve görsel hizalama ızgarasını açar/kapatır. Ekran merkezi manyetik kılavuzları **Shift** basılı değilken otomatik yakalar. |
| **Hızlı Kaydırma Çubuğu (Nudge Bar)** | Seçili bileşenin yanında görünür: `< ^ v >` okları 1 px kaydırır (**Shift** ile Izgara / 5 px adım), `0X` yatay ortalar, **Sıfırla** konumu sıfırlar ve **Stil** Denetçi'yi açıp kapatır. |
| **Köşe boyutlandırma tutamacı** | Ölçeklenebilir bileşenlerin (Yetenek çubuğu, Ultimate, İksir, Cast bar, Sinerji, Kaynak çubukları, Dikey kavis, Setler, Efekt ızgaraları, Off Balance) sağ alt köşesindeki altın tutamacı sürükleyerek doğrudan boyutlandır. |
| **Sağ tık bağlam menüsü** | Herhangi bir bileşene veya liste satırına sağ tıkla: *Özelleştir*, *Yatay ortala (X = 0)*, *Dikey ortala (Y = 0)*, *Izgaraya hizala*, bileşene özel anahtarlar (Kaynak çubuğu modu/düzeni/ayırma, Set yönü, Efekt tek satır) ve *Konum / Görünüm / İkisini sıfırla*. |
| **Birlikte taşı / Tümünü sıfırla** | **Birlikte taşı** ana HUD parçalarını birbirine bağlar. **Tümünü sıfırla** iki tık onayıyla tüm konumları varsayılana döndürür. |
| **Kaydet / İptal** | **Kaydet** tüm konum ve görünüm değişikliklerini kaydedip Ayarlar panelini yeniler. **İptal** oturum boyunca yapılan tüm konum, boyut, yazı tipi, renk ve düzen değişikliklerini geri alır. |

<a id="denetci-referansi"></a>

### Canlı Denetçi (Inspector) referansı

Hiçbir bileşen seçili değilken (veya üstteki **Genel** düğmesine tıklandığında) Denetçi **HUD Genel Bakış** ekranını gösterir. Herhangi bir bileşene tıklandığında o bileşenin canlı ayarları ve altta **Görünümü sıfırla** / **Konumu sıfırla** düğmeleri açılır.

| Bileşen | Canlı Denetçi'deki ayarlar |
| --- | --- |
| **HUD Genel Bakış** | HUD ölçeği (0.60–1.60), Kaynak çubukları modu (Kapalı / Varsayılan / Özel), genel Yazı tipi, genel Süre konturu, HUD'u birlikte taşı, Hizalama ızgarasını göster, Izgara adımı (0–64 px). |
| **Yetenek çubuğu (Action bar)** | İkon boyutu (32–96), yatay/dikey boşluk, **Aktif çubuk konumu** (Varsayılan / Üstte / Altta), **Pasif çubukta aktif olmayan yetenekleri gizle** anahtarı, aktif çubuk oku ve stili (Klasik, Büyük, Sol, Çift), tuş etiketleri ve boyutu, pasif ikon doygunluğu ve saydamlığı, kullanılamayan yetenek parlaklığı ve saydamlığı, süre yazı boyutu ve konturu, uyarı renkleri, varsayılan/yakın/son/ikinci/üçüncü süre renkleri, sol-alt ve sağ-alt köşe sayaç boyutları ve X/Y ofsetleri, stack/kullanım hakkı/rozet ve renkleri, hedef sayısı ve yardımcı rozet boyutları, yeşil süre dolgusu ve parlama/toggle/proc renkleri. |
| **Kaynak çubukları (Attributes / Can / Magicka / Stamina)** | Kaynak çubukları modu (Kapalı / Varsayılan / Özel), Düzen (Varsayılan: Piramit / Orijinal; Özel: Dikey kavis / Orijinal / Üst üste / Piramit), Kaynakları ayrı taşı, çubuk ölçeği (0.50–1.80), genişlik (100–300), aralık (0–20), yazı tipi ve kontur, değer biçimi (Kısa / Tam / Tam / Maks), yüzde gösterimi, yazı boyutu (10–28), dikey ofset (-10..10). |
| **Dikey kavis (Resource arcs)** | Kaynak çubukları modu ve Düzen seçimi, Yay boyutu (0.60–1.80), Yaylar arası mesafe (250–800), yazı tipi ve kontur, değer biçimi, yüzde gösterimi, yüzde ve değer yazı boyutları, kalkan saydamlığı (0.10–1.00). |
| **Ultimate** | Ultimate boyutu (0.50–1.80), Overload stili (Klasik / Kesintisiz parlak çekirdek), puan / maliyet / süre yazı boyutları, halka, aktif halka ve yeterli/yetersiz maliyet renkleri. |
| **İksir (Potion)** | Hızlı yuva boyutu (0.50–1.80), süre ve iksir sayısı yazı boyutları, iksir sayısı konumu (İç alt, Alt, Üst, Sol, Sol üst, Sağ üst), halka rengi. |
| **Cast bar** | GCD boyutu (0.50–1.80), yetenek adı ve geri sayım yazı boyutları, yazı dikey konumu (-8..8), **Kanal çubuğu yönü** (Boşalan / Dolan), GCD ve kanal dolgu renkleri. |
| **Sinerji (Synergy)** | Sinerji boyutu (0.50–1.80), ad ve tuş gösterimi, yazı boyutları, Sinerji görünümünü önizle düğmesi. |
| **Sınıf ultimate üretim bekleme süreleri** | Sınıf bekleme süresi yazı boyutu (0–40). |
| **Set Bekleme Süreleri (Set Cooldowns)** | Konumu kilitle, dizilim yönü (Dikey / Yatay), ikon boyutu (24–128), ölçek (0.50–2.00), aralık (0–40), yazı tipi ve kontur, geri sayım/stack/ikincil/ad yazı boyutları, stack ve set adı gösterimi/konumu/arka planı, ilerleme dolgusu, parlama, çerçeve, beklemede/pasif çubuk grileştirme, duruma göre renklendirme ve tam renk paleti. |
| **Kendi Buff / Kendi Debuff / Hedef Buff / Hedef Debuff** | Konumu kilitle, satır başına ikon (1–16), yatay büyüme yönü, tek satır, ikon boyutu (20–100), boşluk (0–20), yazı tipi ve kontur, süre/stack yazı ölçekleri, stack gösterimi, geri sayım dolgusu, bitiş parlaması ve eşiği, debuff vurgusu ve dolgu/vurgu rengi. |
| **Off Balance** | Konumu kilitle, ikon boyutu (20–100), süre yazı ölçeği (12–48), yazı tipi ve kontur, geri sayım dolgusu, aktif / bağışıklık / hazır renkleri. |
| **Yerel ESO HUD taşıyıcıları** (Oyuncu Etkileşimi `[F]`, Leave Now, Etkileşim bildirimi `[E]`, Öğretici ipucu, NPC Diyalog Penceresi) | Orijinal ESO bildirimleri ve pencereleri: Düzenleme Modunda sürükle, kaydır, hizala veya konumu sıfırla (yerel HUD Düzenleyici tarafından yönetiliyorsa otomatik kilitlenir); görünümü ESO yönetir. |

## 01 GENEL

**Ayarlar → Eklentiler → Zera UI** (`/zeraset`) panelindeki üst düzey ayarlar.

| Ayar | Ne yapar? |
| --- | --- |
| **Language / Dil** | Ayarlar menüsünü ve Düzenleme Modunu *English* ve *Türkçe* arasında değiştirir. Arayüz yenilemesi gerektirir. |
| **Zera UI'ı etkinleştir** | Özel HUD ve takipçilerin ana anahtarı. Kapatıldığında Zera UI'ın yönettiği yerel ESO kontrolleri geri yüklenir. |
| **HUD Düzenle (Etkileşimli Düzenleyici)** | Her bileşenin konum, boyut, yazı tipi ve renklerini tam Kaydet/İptal ile canlı düzenlemek için Etkileşimli Düzenleme Modunu açar. |
| **HUD önizlemesini aç/kapat** | Savaş dışında örnek süre, stack, buff, set ve göstergeleri açar. |
| **Yazı tipi** | Genel varsayılan HUD yazı tipi (*Rajdhani Bold*, *Rajdhani SemiBold*, *Univers 67*, *Univers 57*). `HUD yazı tipi` seçili bileşenler bunu kullanır. |
| **Süre konturu** | Genel varsayılan metin konturu (`thick-outline`, `outline`, `thin-outline`, `normal`, `shadow`, `soft-shadow-thin`, `soft-shadow-thick`). |
| **Görünümü varsayılana sıfırla** | Renkleri, boyutları, konumları ve animasyonları sıfırlar; özel yetenek takip kurallarını korur. |

<a id="02-yetenek-çubuğu-ve-animasyonlar"></a>

## 02 YETENEK ÇUBUĞU VE ANİMASYONLAR

<a id="kullanilabilirlik-ve-sureler"></a>

### Kullanılabilirlik ve süreler

| Ayar | Ne yapar? |
| --- | --- |
| **Yetenek ipuçlarını göster** | İmleç açıkken yetenek yuvalarının üzerine gelindiğinde ESO ipuçlarını gösterir. |
| **Aktif çubuk konumu** | Ön/arka çubuk satırlarının sabit kalması (*Varsayılan (Ön üstte)*) veya silah değişiminde aktif çubuğun yuvaları yeniden bağlamadan otomatik olarak *üst* ya da *alt* satıra taşınmasını seçer; Kurt adam ve tek çubuklu formlar `Q` ile `R` arasında ortalanmayı korur. |
| **Pasif çubukta aktif olmayan yetenekleri gizle** | Pasif silah çubuğundaki boş veya aktif süresi, köşe sayacı, stack/kullanım hakkı, toggle'ı, proc'u, altın döngüsü, hedef/yardımcı/pasif rozeti ya da bitiş/çıkış animasyonu olmayan kutucukları gizler (kapalıyken sıfır ek yük). |
| **Kullanılamayan yetenekleri karart** | Aktif çubukta kullanılamayan yetenekleri grileştirir; silah değişiminde 300 ms gecikme olmadan anında güncellenir. |
| **Kaynağı yetersiz yetenekleri karart** | Magicka veya Stamina maliyeti mevcut kaynağını aşan yetenekleri karartır. |
| **Ceset gerektiren yetenekleri karart** | ESO ceset bulunmadığını bildirdiğinde Blastbones ve ceset tüketen yetenekleri karartır. |
| **Geçerli hedefi olmayan yetenekleri karart** | Geçerli düşman hedefi yoksa veya menzil dışındaysan düşman hedefli yetenekleri karartır. |
| **Yakın / Son uyarı eşiği (saniye)** | Süre metninin uyarı renklerine geçeceği eşikler (1–10 sn ve 0.5–5 sn). |
| **Ondalık gösterim eşiği (saniye)** | Bu sürenin altında onda bir saniye gösterir (0–10 sn). |
| **Debuff süreleri hedefini takip etsin** | Baktığın düşmandaki DoT/debuff kalan süresini gösterir. Yetenek bazında Skill Tracking üzerinden En erken / En geç seçilebilir. |
| **Başka yere bakınca son hedefin süresini koru** | Boşluğa veya dost bir birime bakarken son düşman hedefinin debuff süresini ve stack sayısını (Magma Fist, Carve ve öğrenilmiş alan/koni DoT'ları dahil) göstermeye devam eder; süre bitince veya hedef ölünce temizce sıfırlar. |

### Animasyonlar ve parlamalar

| Ayar | Ne yapar? |
| --- | --- |
| **Altın cast / sinerji animasyonları** | HUD animasyonlarının ana anahtarı. |
| **Cast parlaması / Basılı düğme efekti / Çubuk geçiş animasyonu** | Kullanım parlaması, tuş batma efekti ve silah değişim geçişini kontrol eder. |
| **Efekt bitince altın parlama** | Takip edilen bir efekt sona erdiğinde kısa altın parlama oynatır. |
| **Altın çerçeve (bitişe yakın / stack eşiği / pasif çubuk)** | Bitişe yakınken (0.5–10 sn), bitiş sonrasında (0–10 sn, varsayılan 1 sn), Crystal Fragments anlık proc'larında, belirlenen stack eşiğinde (1–10) ve isteğe bağlı pasif çubukta yenilenmiş dönen altın çerçeve (şampanya-altın kenarlık, sıcak iç parlama, kenarda belirgin dönen şerit, giriş darbesi ve `DL_OVERLAY` üzerinde `2.22×` çıkış halkası) gösterir. |
| **Toggle ve proc parlaması** | Açık toggle yetenekler (Overload dahil) ve oyuncu proc efektleri için kenar parlaması ve tekrarlı nabız. **Örnek parlama animasyonlarını oynat** düğmesini içerir. |

<a id="03-hud-bileşenleri-ve-performans"></a>

## 03 HUD BİLEŞENLERİ VE PERFORMANS

<a id="kaynak-cubuklari-ayarlari"></a>

### Kaynak çubukları

Birleştirilmiş `AttributeCore` altyapısıyla çalışır. Boyut, yazı tipi, konum ve kalkan saydamlığı **HUD Düzenle** içinden canlı ayarlanır.

| Ayar | Ne yapar? |
| --- | --- |
| **Kaynak çubukları** | *Kapalı* (ESO yönetir), *Varsayılan Kaynak Çubuğu* (ESO çubuklarını Zera UI yerleştirir) veya *Özel Kaynak Çubuğu* (Zera UI kendi çubuklarını çizer; ESO'nun çubukları ve yerel uyarı animasyonları temiz biçimde gizlenip durdurulur). |
| **Düzen** | *Varsayılan:* Piramit veya Orijinal. *Özel:* Dikey kavis, Orijinal, Üst üste veya Piramit. Düzen değişince konum sıfırlanır. |
| **Hasar kalkanı değerini göster** | Can değerinin yanında mavi kalkan miktarını gösterir, örn. `19.7k (8.4k) 100%`. |
| **Travma göster / İyileşmeme göster** | Özel çubuklarda can barı üzerinde mor travma işareti ve iyileşme engelliyken koyu kırmızı ton. |
| **Güncelleme hızı** | Özel çubuklarda hızlı değişimlerde yeniden çizim sıklığı (*Her değişimde* veya yoğun savaşlarda sınırlı; son değer her zaman gösterilir). |
| **%25 ve altında kırmızı yazı** | Can %25 ve altına indiğinde metin kırmızıya döner (Dikey kavislerde üç kaynak için de). |

<a id="ultimate-iksir-cast-sinerji"></a>

### Ultimate, iksir, cast ve sinerji

| Ayar | Ne yapar? |
| --- | --- |
| **Ultimate seçenekleri** | *Ultimate hazır olunca parlasın*, *Metalik halka ışıltısı*, *Ultimate aktif süresini göster*, *Pasif ultimate'i göster* ve *Ultimate maliyetlerini göster* (yeterliyse yeşil, değilse kırmızı). |
| **İksir / hızlı yuva** | *İksir / hızlı yuva göstergesini göster* — bekleme halkasını ve kalan iksir sayısını gösterir. |
| **Cast / kanal / GCD çubuğu** | *Global cooldown çubuğunu göster* (ana anahtar), *Anlık yetenek GCD'sini göster*, *Kanallı yetenekleri göster* (Meditate geçen süreyi gösterir), *Kanal çubuğu yönü* (*Boşalan* veya *Dolan*) ve *Cast süreli yetenekleri göster*. |
| **Sinerji** | *Sinerji uyarısını göster*, *Sinerji kaybolma stili* (*Anında*, *Solma*, *Parlama + solma*) ve *Sinerji tuş etiketi*. |

<a id="04-takip-ve-sınıf-mekanikleri"></a>

## 04 TAKİP VE SINIF MEKANİKLERİ

<a id="grup-bufflari-ve-hedef-sayilari"></a>

### Grup buff'ları ve hedef sayıları

| Ayar | Ne yapar? |
| --- | --- |
| **Hedef sayısını göster** | Desteklenen iyileştirme, kalkan ve grup buff'larından etkilenen benzersiz düşman veya müttefik sayısını gösterir (kendin hariç). |
| **Tek hedef / Tek grup buff alıcısı sayısını göster** | Normal tek hedeflerde veya yalnızca desteklenen grup buff'larında `1` sayısının gösterilip gösterilmeyeceğini belirler. |
| **Yalnızca grup üyeleri (dost alıcılar)** | ESO'nun tanımladığı durumlarda grup dışındaki dost oyuncuları hariç tutar; düşman sayıları etkilenmez. |
| **Çoklu hedef süre bitimi** | Alıcı sayısını veya stack'leri değiştirmeden *En son biten* veya *İlk biten* alıcının süresini gösterir. |
| **Çoklu hedef kara listesi** | Seçili yetenek için hedef sayacını gizler (Scribing script'leri dahil yeteneğe kaydedilir). |

<a id="sinif-mekanikleri"></a>

### Sınıf mekanikleri

| Sınıf / Kapsam | Ayarlar ve davranış |
| --- | --- |
| **Vampire** | *Strike from the Shadows süresi* — Blood Frenzy ve morph'larında pasif buff aktifken kalan süreyi gösterir. |
| **Arcanist** | *Arcanist ustalık süresi konumu* (*Kapalı*, *Fatecarver*, *Tentacular Dread*, *İkisi de*) — gözlemlenen Abyssal Emergence (`A`) ve Fate Realigned (`F`) sürelerini gösterir. |
| **Necromancer** | *Nothing Wasted süresini göster*, *Nothing Wasted bitiş uyarısı* (pasif çubukta bile altın halka) ve uyarı eşiği (1–5 sn). |
| **Dragonknight** | *Whip üzerinde Landslide / Inexorable Descent* (`L`) — Seething Fury ve Whip haklarından bağımsız gerçek oyuncu buff stack'ini gösterir. |
| **Tüm sınıflar** | *Harici iyileştirme uygulama sayısı* (desteklenen Vigor/Regeneration morph'larında `E`) ve yetenek çubuğu üzerinde *Sınıf ultimate üretim bekleme süreleri*. Sınıf ustalığı sahipliği subclass ve respec sonrası otomatik güncellenir. |

## 05 SETLER

Her iki silah çubuğundaki tam setleri otomatik takip eder. Perfected setler `GetItemSetUnperfectedSetId` ile doğrudan tanınır, No-Proc Cyrodiil bastırmaları `GetItemSetSuppressionInfo` ile algılanır ve **Jorvuld's Guidance** kuşanılıyken Ultimate süreli setler ile Roaring Opportunist otomatik +40% ölçeklenir. İkon düzeni, yazı tipi ve renkler **HUD Düzenle** içinden ayarlanır.

<a id="set-takibi-ozel"></a>

### Set takibi ve özel mekanikler

| Ayar | Ne yapar? |
| --- | --- |
| **Set bekleme süresi takibini aç** | Kuşanılan set takibinin ana anahtarı. |
| **Görünürlük ve geri sayım** | *Savaş dışında göster*, *Hazır set ikonlarını göster*, *Pasif çubuk set ikonlarını göster*, *Aktif efekt sırasında bekleme süresini göster* ve *Ondalık eşiği* (0–10 sn). |
| **Görsel geri bildirim** | *Set proc olabiliyorken altın halka* (≥ 3 sn bekleme süreleri için), *Set proc olunca altın parlama*, *Kaynak eşiği parlaması* (Coral Riptide, Bahsei's Mania, Martial Knowledge) ve *Örnek ikonları aç/kapat*. |
| **Z'en's Redress** | *Z'en: tek boss'a odaklan* (`EVENT_BOSSES_CHANGED` olay tabanlı) ve *Z'en: sayım yöntemi* (*Tüm hasar efektleri* veya *1 sn'den uzun*). |
| **Roaring Opportunist** | *Tahmini süre* (Perfected kimliği ve silah değişiminde Jorvuld +40% dahil) ve *Etkilenen alıcılar*. |
| **Pearls / Esoteric** | *Kaynak yüzdesi* ve *Proc sayısı* anahtarları. |

<a id="set-filtreleri-ozel-ayarlar-sesler"></a>

### Set filtreleri, özel ayarlar ve sesler

| Ayar | Ne yapar? |
| --- | --- |
| **Genel sesler** | Test düğmeleriyle birlikte *Set proc sesi* ve *Set hazır sesi*. |
| **Tekil set ayarları** | Filtre modu (*Tüm kuşanılanlar*, *Seçilenleri gizle*, *Yalnızca seçilenler*), filtre listesi, sete özel ikon boyutu, aktif/bekleme renkleri ve proc/hazır sesleri. Normal ve Perfected varyantlar tercihleri otomatik paylaşır. |

<a id="06-buff-debuff-ve-araçlar"></a>

## 06 BUFF, DEBUFF VE ARAÇLAR

<a id="buff-debuff-takibi"></a>

### Buff ve debuff takibi

Tek birim taramasını paylaşan dört bağımsız ızgara (*Kendi Buff'ların*, *Kendi Debuff'ların*, *Hedef Buff'ları*, *Hedef Debuff'ları*). Sütun, büyüme yönü, tek satır, boyut, yazı tipi ve renkler doğrudan **HUD Düzenle** içinden özelleştirilir.

| Ayar | Ne yapar? |
| --- | --- |
| **Genel efekt anahtarları** | *Uzun efektler* (> 60 sn), *Savaş dışında efektleri göster*, *Eşleşen yerel buff kutularını gizle* ve *Etkin efekt ızgaralarını önizle*. |
| **Alan bazlı filtreler** | Bir alan seçerek *Etkinleştir*, *Kalıcı efektler*, *Sıralama düzeni* (En kısa önce / Oyun sırası) ve *Yalnızca benim hedef efektlerim* kurallarını belirle. |
| **Gizle ve beyaz liste** | *Fare ipuçları ve sağ tık menüsü* açıkken imleçle herhangi bir buff/debuff ikonuna sağ tıklayıp kara listeye veya beyaz listeye ekle. İstersen Ayarlar içinden ID veya tam ad ekleyip alan bazında yalnızca beyaz liste modunu aç. |

<a id="off-balance-ayarlari"></a>

### Off Balance takipçisi

| Ayar | Ne yapar? |
| --- | --- |
| **Off Balance seçenekleri** | *Off Balance ikonunu aç*, *Hedef ızgarasından hariç tut*, *Hazır olduğunda göster*, *Eksik Off Balance bağışıklığını tahmin et* (aynı hedefte doğal bitiş sonrası 15 sn yedek; hedefler arası aktarılmaz), *Bitiş parlaması* ve eşiği (1–10 sn). Boyut, yazı tipi ve renkler **HUD Düzenle** içindedir. |

<a id="yetenek-bazli-ve-studio"></a>

### Yetenek bazlı animasyonlar ve Skill Tracking (Studio)

| Araç | Ne yapar? |
| --- | --- |
| **Yetenek bazlı animasyon ve stack eşikleri** | Ön/Arka yuvadaki bir yetenek için cast parlaması, bitiş parlaması, altın halkalar, pasif çubuk halkası, stack eşiği (1–30) ve bitiş uyarısını (0.1–10 sn) özelleştir. Scribing script'leri dahil yeteneğe kaydedilir ve Ayarlar açıldığında otomatik yenilenir. |
| **Skill Tracking ve efekt ID'leri (`/zera track`)** | Studio penceresini açarak yerleşik süreleri incele, Efekt Bulucu ile gerçek savaş efektlerini kaydet, en fazla üç sayaç (Orta, Sol alt, Sağ alt) veya Sahte Efekt tanımla ve tüm özel kuralları yönet. |
| **Arayüzü yeniden yükle (Reload UI)** | Dil değişikliği gibi yeniden yükleme gerektiren ayarları uygulamak için ESO arayüzünü yeniler. |

<a id="sohbet-komutları"></a>

## Sohbet komutları

`/zeraui`, `/zera` için takma addır. Takip komutlarında `<bar>` için `front`, `back`, `active` (veya `f`, `b`, `a`); `<slot>` için 1–5 kullanılır. `auto` gözlemlenen efekti yedek süreyle takip eder, `cast` sabit kullanım süresi sayar, `effect` yalnızca gözlemlenen efekti kullanır.

| Komut | Sonuç |
| --- | --- |
| `/zeraset` | Zera UI ayarlar panelini açar. |
| `/zera` | Komut özetini sohbete yazar. |
| `/zera on` · `/zera off` | Zera UI'ı açar veya kapatır; ESO'nun yerel yetenek çubuğu süre ayarını senkronize tutar. |
| `/zera replace` | ESO'nun orijinal yetenek çubuğunu gizlemeyi açıp kapatır; yetenek kullanımı ve tuş atamaları çalışmaya devam eder. |
| `/zera preview` | Savaş dışında örnek HUD görünümünü açar/kapatır. |
| `/zera animations` | Ana HUD animasyon anahtarını değiştirir. |
| `/zera scale <sayı>` | Genel HUD ölçeğini ayarlar (0.5–1.6). Örnek: `/zera scale 0.9`. |
| `/zera y <sayı>` | Ana HUD'un alt kenara göre dikey konumunu ayarlar; negatif değer yukarı taşır. |
| `/zera track` · `/zera tracking` · `/zera finder` | Skill Tracking Studio penceresini ve efekt bulucuyu açar. |
| `/zera ids` | İki çubuktaki yetenekleri, kimliklerini ve varsa aktif özel takip kuralını listeler. |
| `/zera track <bar> <slot> martial` | Martial hazır kuralını uygular (efekt 217353, 5 sn yedek). |
| `/zera track <bar> <slot> status` | Status hazır kuralını uygular (efekt 217358, 10 sn yedek). |
| `/zera track <bar> <slot> <effectID> <saniye> [mod]` | Özel ana sayaç kuralı kaydeder. Örnek: `/zera track front 2 217353 5 auto`. |
| `/zera untrack <bar> <slot>` | Özel süre kurallarını kaldırıp otomatik takibe döner. |
| `/zera sets` | Takılan desteklenen setleri ve takip durumunu listeler. |
| `/zera sets on` · `/zera sets off` | Set bekleme süresi bileşenini açar veya kapatır. |
| `/zera sets preview` | Örnek set ikonlarını açar/kapatır (set takibini de etkinleştirir). |
| `/zera sets refresh` | Kuşanılan setleri yeniden tarar ve sonucu bildirir. |
| `/zera sets gear` | Ön/arka çubuk parça sayılarını, kanonik set kimliklerini ve durumunu (`TRACKABLE`, No-Proc Cyrodiil'de `SUPPRESSED` vb.) raporlar. |
| `/zera sets zen` | Taranan Z'en hedefini, işaret durumunu ve her iki sayım yönteminde sayılan efektleri döker. |
| `/zera sets probe` · `/zera sets probe stop` | Merciless Charge veya Corpseburster kimliklerini öğrenmek için 30 saniyelik savaş olayı kaydını başlatır/durdurur. |
| `/zera attributes` | Kaynak çubuğu motorunun entegrasyon durumunu yazar. |
