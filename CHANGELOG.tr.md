<a id="top"></a>

# Zera UI · Sürüm notları

[English](CHANGELOG.md) · [Eklenti tanıtımı](README.tr.md) · [Kullanım rehberi](UserGUIDE.tr.md) · [v1.2.16 İndir](https://github.com/selmanvural/ZeraUI/releases/latest)

## v1.2.16

- **Süre dolgusu:** Ulfsild's Contingency (Bloody Contingency dahil) ve Fetcher Infection yeteneklerinin tetiklendikten sonraki aktif geri sayım sırasında yeşil süre dolgusunu göstermemesi düzeltildi (hazır/kurulu parlama aktifken gizli kalır); ayrıca sprint atarken, hedef dışına bakarken veya kaynak azaldığında yetenek ikonu kararsa bile devam eden yeşil süre dolgusunun kaybolmaması sağlandı.
- **Mist Form ve Bolt Escape:** Blood Mist'in 4 saniyelik Fatigue debuff'ı bitince kalan 20 saniyelik süreyi göstermemesi düzeltildi; Mist Form, Elusive Mist ve Bolt Escape morph'ları için stack sayılarıyla birlikte 4 saniyelik geri sayım takibi eklendi.
- **Silah ve bar uyumu kontrolü:** Elle tutulan silah hattı ve elemental varyant tabloları, ESO'nun yerleşik `CanAbilityBeUsedFromHotbar` kontrolüyle değiştirildi; ön ve arka bar (Scribing yetenekleri ile normal barlara konulan Werewolf yetenekleri dahil — artık doğru şekilde kararır ve basma animasyonu oynatmaz) yalnızca slot veya ekipman değiştiğinde güncellenir.
- **Destruction Staff ikonları:** Başka bir silaha geçildiğinde (ör. arka barda Inferno Staff varken ön barda Dual Wield'a geçince) pasif bardaki Destruction Staff yetenek ve ulti ikonlarının genel ikona dönmesi düzeltildi; elemental ikonlar ve aktif Skill Style'lar sınıf proc dönüşümlerini etkilemeden korunur.
- **Sul-Xan's Torment:** Ana ikon yalnızca 30 saniyelik buff'a odaklanacak şekilde, ruh süresi için ikonun hemen altına özel yatay bir süre çubuğu eklendi.
- **Yerel hedef ve süre eşleştirme:** Hedef tipi sınıflandırması ve tooltip saniye ayrıştırması, güvenli yedekler ve çakışma korumaları korunarak ESO'nun yerleşik `GetString(SI_...)` dil sabitlerini öncelikli kullanacak şekilde güncellendi.
- **Kaynak çubuğu yazıları:** Varsayılan ve Özel düz kaynak çubuklarında yazı boyutu veya yazı tipi değiştikçe rakamların aşağı kayması ve dikey hizasını kaybetmesi düzeltildi; etiketler artık ESO'nun yerleşik tek satır otomatik boyutlandırmasıyla çubuğun tam ortasına hizalanıyor ve 10–28 yazı boyutu kaydırıcısı artık 19 pt'de gizlice sınırlanmıyor (dar çubuklarda yatay sığdırma korunur).
- **İksir ve Ulti sayaçları:** Dairesel sayaç halka ve dolgu dokuları daha pürüzsüz kenar yumuşatma, ince saf siyah dış çerçeve ve çizgisiz yarı saydam saf siyah boş kanalla yenilendi; varsayılan İksir, Ulti, ikincil Ulti, kısayol tuşu ve aktif bar oku konumlandırmaları iyileştirildi.

## v1.2.15

- **Traveling Knife:** Warrior's Opportunity (5 sn) ve Assassin's Misery (10 sn) sayaçlarının özellikle gruplarda başka bir oyuncu aynı debuff'ı uyguladığında, yenileme sırasında veya hedef değişimlerinde bazen hiç görünmemesi düzeltildi.

## v1.2.14

- **Stampede:** Mevcut hedefe atıldığında yerdeki alan hasarı sayacının hiç başlamaması düzeltildi; hedef erken ölse veya yetenek yenilense bile kalan 15 saniyelik geri sayımın erken silinmesi engellendi.

## v1.2.13

- **Kavisli kaynak çubukları:** Kavisli düzende Magicka ve Stamina'yı yer değiştirme seçeneği eklendi; Magicka üst sağ yaya, Stamina ise (yenilenme, dodge ve binek göstergeleriyle birlikte) alt sağ yaya alınabilir.
- **Yazı tipleri ve rozetler:** Rajdhani konturları inceltilip keskinleştirildi, yerleşik kontur + gölge metin stilleri eklendi (Kalın kontur + gölge yeni varsayılan oldu); ikon sayaçları ve büyütülmüş stack/köşe rozetleri kutularının tam ortasına hizalandı.

## v1.2.12

- **Golden Loop:** Sınıflar genelinde proc olmayan yeteneklerdeki gereksiz stack parlamaları ve altın rozetler kaldırıldı; uygun süre bitiş uyarıları ve 3 Crux proc parlamaları korundu.
- **Necromancer Siphon:** Skull önceliği ve silah değişiminde ceset takibiyle birlikte isteğe bağlı ceset-hazır Golden Loop eklendi (varsayılan açık). Detonating Siphon yerde ceset varken her zaman parlar; Mystic ve Shocking Siphon süre bitimine yakın veya bitince parlar.
- **Siphon ve Power Lash:** Her kullanımda anlık Golden Loop çıkış animasyonu oynar; başka ceset veya şarj varsa parlama yeniden yanar.

## v1.2.11

- **Ceset gerektiren yetenekler:** Yerel yetenek çubuğu gizliyken ikon karartması düzeltildi. Yerde ceset oluştuğunda ikonlar anında aydınlanır.
- **Alana atılan yetenek sayaçları:** Boneyard, Wall of Elements, Caltrops, Liquid Lightning, Spear Shards, Stampede, Endless Hail, Cleansing Ritual ve diğer yer yeteneklerindeki eksik veya kaybolan sayaçlar düzeltildi.

## v1.2.1

- **Ceset gerektiren yetenekler:** Necromancer ceset gerektiren yetenekleri ve Templar Repentance için (Vengeance varyantları dahil) ikon karartması düzeltildi.
- **Grim Focus ve morph'ları:** Golden Loop ve altın stack rozeti artık Relentless Focus için 4, Grim Focus ve Merciless Resolve için 5 stack'te etkinleşir. Kullanım geri bildirimi anlıktır ve başka bir ok proc'u hazırsa parlama yeniden yanar.
- **Werewolf:** Brutal Pounce / Brutal Carnage kanama takibi (1–3 stack, 12/22/32 sn) morph değişimlerinde, çoklu hedeflerde ve başka yere bakarken korunacak şekilde geri getirildi. Eski Ruinous Scythe stack takibi kaldırıldı.

## v1.2.0

- **Tam PC-Gamepad desteği:** Tüm savaş HUD bileşenleri ile Varsayılan, Özel ve Kavisli kaynak çubukları artık Gamepad modunda çalışır; Klavye ↔ Gamepad arasında kesintisiz geçiş ve yerel Xbox/PlayStation tuş simgeleri sunar.
- **HUD özelleştirme:** Düzenleme Modu, Önizleme, Takip Stüdyosu, yetenek ipuçları ve desteklenen yerel bildirim taşıyıcıları artık PC-Gamepad modunda çalışır.
- **Performans:** Gereksiz işlem yükü, bellek tahsisleri ve oyun API çağrıları azaltıldı.
- **Yetenek sayaçları:** Hızlı kullanımlar, bar değişimleri, yenilemeler ve buff ezilmeleri sırasında kaybolan sayaçlar düzeltildi. Frozen Colossus takibi iyileştirildi; geçici barlarda sayaçlar, şarjlar ve stack'ler korundu.
- **Son hedef takibi:** Seçenek açıkken DoT ve debuff'lar başka yere bakıldığında süre bitene veya hedef ölene kadar hem süresini hem stack sayısını korur.
- **Golden Loop:** Flame Lash / Power Lash Off Balance geri bildirimi ve Molten Whip animasyonları iyileştirildi; Molten Whip'in yeşil süre dolgusu kaldırıldı.
- **Yetenek Çubuğu ve ayarlar:** Lucent Citadel bulmaca ve diğer bekleme süresi grileştirmeleri, Traveling Knife debuff takibi, yetenek bazlı görsel ayarlar, Gamepad modunda Ulfsild's Contingency ve çeviri sorunları düzeltildi.

## v1.1.96

- **Genel hata düzeltmeleri.**

## v1.1.95

- **Taunt takibi:** Gereksiz stack rozetleri kaldırıldı; başka bir oyuncu taunt'u devraldığında veya hedef öldüğünde süre ve düşman sayıları düzeltildi.
- **Golden Loop:** Harcanmış stack parlamaları ve silah değişiminde tekrarlayan giriş animasyonları düzeltildi. Kullanılamayan yetenekler yanlış silah takılı olmadığı sürece hazır parlamasını bölmez.
- **Molten Whip:** Tam stack atışları çıkış animasyonunu anında başlatır. Pasif barda biten döngüler gecikmeli çıkış animasyonu olmadan kaybolur.
- **Stackli yetenekler:** Stackli yeteneklerdeki ek süre-sonrası Golden Loop parlamaları kaldırıldı.
- **Grup buff'ları:** Başka bir kaynak aynı Major/Minor buff'ı yenilediğinde alıcı sayıları doğru kalır.
- **Gorethief:** Hazır parlaması ve flaşı artık yalnızca 10 stack'te görünür.
- **Roaring Opportunist + Jorvuld's Guidance:** Süre bonusunun iki kez uygulanması düzeltildi.
- **Spaulder of Ruin:** Artık aurandan o an etkilenen takım arkadaşlarını sayar (en fazla 6).
- **Symphony of Blades:** 18 saniyelik bekleme süresi takibi eklendi.
- **Oakensoul Ring:** Takılıyken otomatik olarak tek yetenek barı gösterilir.
- **Düzenleme Modu ve Kaynak Çubukları:** Renk seçicinin beklenmedik şekilde kapanması ve Varsayılan Kaynak Çubuğu parlama kaldırma açıkken giriş/sahne değişimi hatası düzeltildi.

## v1.1.94

- **Anthelmir's Construct:** 10 saniyelik bekleme süresi ve 5 saniyelik zırh kırma takibi (baltaya dokununca 5 sn bekleme süresi azaltımı dahil) eklendi.
- **Stack tüketen setler:** Gorethief ve benzeri setler harcanan stack'leri anında sıfırlar ve yenilenen buff'ları yanlışlıkla silmez.
- **Bakım:** Kod temizliği ve kararlılık iyileştirmeleri.

## v1.1.93

- **Warden portalları:** Birden fazla portal yerleştirildiğinde Frozen Gate, Frozen Device ve Frozen Retreat sayıları ile tekrarlayan bitiş parlamaları düzeltildi.
- **Kalkan şarjları:** Shimmering Shield veya Annulment'ı yenilemek artık taze şarjları silmez.
- **Crystal Weapon:** Yeniden kullanım üç şarjı ve altı saniyelik sayacı korur.
- **Carve:** Boss ve ek hedefler arasında stack doğruluğu iyileştirildi.

## v1.1.92

- **Build değişimleri:** Build değiştirirken (Wizard's Wardrobe dahil) eski yetenek stack'lerinin ve parlamalarının yeni yeteneklere taşınması düzeltildi.
- **Major/Minor buff'ları:** Kişisel kullanım sayaçları aynı buff'ın dış kaynaklı yenilenmesinden etkilenmez; gerçek bitiş veya silinmede temizlenir.

## v1.1.91

- **HUD katman sırası:** Savaş bileşenleri artık Wizard's Wardrobe gibi eklenti ve oyun pencerelerinin üstüne binmez.
- **Cast Bar:** Dikey metin hizalaması iyileştirildi ve metin dikey konum kaydırıcısı eklendi.
- **Golden Loop:** Ayarlanabilir süre-sonrası parlama süresi eklendi (0–10 saniye, varsayılan 1 saniye).
- **Daha akıcı animasyonlar:** Golden Loop ek çizim yükü olmadan 128 kareye (~111 FPS) yükseltildi.

## v1.1.9

- **Yetenek okunabilirliği:** Aktif bardaki kullanılamayan yetenekler artık ESO'nun kendi stiline uygun olarak renkli kalıp kararır.
- **Görünüm:** Kullanılamayan yetenek parlaklık ve saydamlık kaydırıcıları eklendi; pasif ikon saydamlık aralığı genişletildi.
- **Kanal Çubuğu:** Boşalan / Dolan yön seçenekleri eklendi.
- **Golden Loop:** Yeni profillerde pasif bar parlaması varsayılan olarak açık gelir.

## v1.1.8

- **Stack takibi:** Crystal Weapon, Bound Armaments ve Grim Focus için gereksiz yoklamalar kaldırıldı; anlık stack güncellemeleri ve yeniden yükleme kurtarması korundu.
- **Genel performans:** Tekrarlayan sayaç biçimlendirmesi, API çağrıları ve gereksiz bar yenilemeleri azaltıldı; yerel ESO uyumu ve Banner Bearer takibi iyileştirildi.

## v1.1.7

- **Performans ve uyumluluk:** Savaş içi işlem sıçramaları ve gereksiz HUD güncellemeleri azaltıldı, ESOUI uyumluluğu iyileştirildi ve LibAddonMenu bağımlılığı güncellendi.

## v1.1.6

- **Aktif bar konumu:** Aktif silah barı için Varsayılan, Üstte veya Altta seçimi eklendi; canlı Düzenleme Modu ve Önizleme desteklenir.
- **Boştaki yetenekleri gizle:** Aktif sayaç, stack, proc ve animasyonları görünür tutarak pasif bardaki boş yuvaları isteğe bağlı gizler.
- **Golden Loop yenilemesi:** Yetenekler ve set bekleme süreleri için yeni parlak altın çerçeveler, giriş patlamaları ve çıkış halkaları eklendi.
- **Proc geri bildirimi:** Crystal Fragments artık Golden Loop tetikler; desteklenen proc'lar harcandığında anlık çıkış halkası oynar.
- **Performans:** Efekt sayacı, yazı tipi ve animasyon verimliliği artırıldı.
- **Kararlılık:** Örnek ikon flaşları, proc parlaması titremesi, yardımcı sayaçlar ve Önizleme/gizli yuva temizliği düzeltildi.

## v1.1.5

- **Aktif bar üstte:** Silah değişimlerinde isteğe bağlı otomatik konumlandırma eklendi.
- **Tek bar düzenleri:** Kurt adam ve diğer tek barlı yetenek dizilimleri İksir ile Ultimate arasına ortalanır.
- **Yerel HUD taşıyıcıları:** Düzenleme Modu'na taşınabilir etkileşim bildirimleri, öğretici ipuçları ve NPC diyalog/görev pencereleri eklendi.
- **Uyumluluk:** Yetenek, Ultimate ve Hızlı Yuva ikonları için isteğe bağlı AbilityIconsFramework desteği eklendi.
- **Kaynak çubukları:** Ölüyken düşük can uyarıları kapatıldı; yerel çubuk geri yükleme, düzen geçişleri ve Hızlı Yuva güncellemeleri iyileştirildi.
- **Cast Bar:** Sıralı kullanımlar, GCD zamanlaması, hızlı bar değişimleri, kesintiler ve Meditate geçişleri iyileştirildi.
- **Savaş takibi:** Dirilme sonrası grup buff sayıları, Sinerji uyarıları, Crystal Weapon, Off Balance ve Huntsman's Warmask, Turning Tide, Z'en dahil birçok set takipçisi düzeltildi.
- **Düzenleme Modu ve Stüdyo:** Önizleme, sürükleme, sıfırlama, yerel bildirim konumlandırma, takip kontrolleri ve Türkçe çeviri iyileştirildi.

## v1.1.4

- **Savaş HUD performansı:** Yetenek çubuğu çizimi, yetenek takibi, Cast Bar, kaynak çubukları ve efekt bileşenleri optimize edildi. 30 saniyelik kukla testinde toplam eklenti Lua süresi %28,7 düştü (592,93 ms → 422,67 ms).
- **Sinerji uyumluluğu:** Zera UI Sinerji'yi kapatmadan BSC's Advanced Synergy 2.3.8 ile tam uyumlu çalışır.
- **Güvenilirlik:** Cast sıralama, raid takibi, Off Balance, Power Lash, Class Mastery, Hızlı Yuva ve Önizleme davranışı iyileştirildi; kullanılmayan kodlar temizlendi.

## v1.1.3

- **HUD verimliliği:** Yetenek çubukları, buff/debuff ızgaraları, hedef ve grup sayaçları, Hızlı Yuva, Cast Bar, Ultimate ve Set Bekleme Süreleri genelinde gereksiz güncellemeler azaltıldı.
- **Power Lash:** Hızlı weave ve animasyon iptallerinde şarj ve süre doğruluğu artırıldı; harcanan şarjlar kalan bekleme süresini kırmızı gösterir.
- **Önizleme:** Eklenti kapatılıp açıldıktan sonra örnek Cast Bar'ın görünür kalması düzeltildi.

## v1.1.2

- **SavedVariables sıfırlaması:** v1.1.2'ye güncellemek HUD konumlarını, görünümü, filtreleri, özel takip kurallarını ve ayar tuşunu sıfırlar. Güncelleme sonrası düzeninizi yeniden ayarlayın.
- **Yerel HUD:** Düzen değiştirirken veya Zera UI'ı kapatırken ESO'nun Yetenek Çubuğu, Kaynak Çubukları ve buff/debuff alanlarının geri yüklenmesi düzeltildi.
- **Cast Bar:** Ardışık ve sıralı kullanım sayaçları düzeltildi.
- **Düzenleme Modu:** Renk seçici etkileşimi, sürükleme, ok kaymaları ve etkileşim bildirimleri ile Leave Now için özel UI ölçek hizalaması düzeltildi.
- **Takip ve Stüdyo:** Off Balance, hedef sahipliği, giriş ipuçları ve doğrulama iyileştirildi.
- **Performans:** Gereksiz HUD izleme, savaş efekti tahsisleri ve düzen güncellemeleri azaltıldı.

## v1.1.1

- **Düzenleme Modu:** Kaynak Çubuğu modları doğrudan HUD Genel Bakış, Denetçi veya sağ tık menülerinden Ayarlar senkronizasyonu ve İptal desteğiyle değiştirilebilir.
- **HUD düzenleme:** Yerel sağ tık menüleri, bileşen seçimi, sürükleme iptali, sıfırlama ve etkileşim bildirimi konumlandırması iyileştirildi.
- **Ayarlar ve takip:** Varsayılan sıfırlamaları, düzen yenilemeleri, set hazır sesleri ve Stüdyo/Efekt Bulucu davranışı düzeltildi; kullanılmayan yazı tipi karşılaştırma penceresi kaldırıldı.

## v1.1.0

- **Etkileşimli HUD Düzenleyici ve Canlı Denetçi:** HUD öğe listesi, canlı özelleştirme, hizalama ızgarası, ok tuşuyla ince ayar, boyutlandırma, sağ tık menüleri ve tam Kaydet/İptal desteğiyle Düzenleme Modu baştan tasarlandı.
- **Birleşik kaynak çubukları:** Varsayılan, Özel ve Kavisli kaynak çubukları tutarlı kalkan, travma, iyileşme ve düşük can uyarılarıyla geliştirildi.
- **Set takibi:** Otomatik Perfected set tanıma, No-Proc Cyrodiil algılaması ve Jorvuld's Guidance süre ölçeklendirmesi eklendi.
- **Ayarlar:** Menü altı bölüme sadeleştirildi ve bileşen stilleri Düzenleme Modu'na taşındı. Kullanılmayan savaş dışı Yetenek Çubuğu anahtarı kaldırıldı; Set Bekleme Süresi ve Efekt Izgarası seçenekleri korundu.
- **Yetenek Çubuğu ve Class Mastery:** Bar değişimi titremesi ve stack şartlı yetenek karartması düzeltildi; alt sınıf (subclassing) ve Landslide ile Inexorable Descent dahil yerelleştirilmiş takipler iyileştirildi.
- **Setler:** Turning Tide, Spaulder of Ruin, Bloodlord's Embrace, Roaring Opportunist, Huntsman's Warmask, Magma Incarnate ve hazır sesleri iyileştirildi.
- **Kaynak çubukları ve arayüz:** Kavisli Çubuk görünürlüğü, kalkanlar, binek ikonları, yerel çubuk geri yükleme, UI ölçekleme ve Stüdyo/Ayarlar sorunları düzeltildi.
- **Performans:** Savaş, ekipman ve boss takip yükü ile gereksiz bileşen güncellemeleri azaltıldı.

## v1.0.3

- **Kavisli kaynak çubukları:** Stamina yenilenme çizgileri, dodge yorgunluğu/binek staminası ve dodge sonrası stamina işaretçileriyle can, stamina ve magicka yayları eklendi.
- **Flame Lash / Power Lash:** Power Lash şarjları ve Golden Loop ile yeşil Off Balance ve kırmızı bağışıklık sayaçları eklendi.
- **Görünüm:** Kesintisiz parlak çekirdekli Overload halkası ve iç/dış İksir sayısı konumları eklendi.
- **HUD davranışı:** Buff/debuff ızgaraları artık bağımsız anahtarlar kullanır. Yerel Yetenek Çubuğu gizleme, pasif bar görünümü ve 60 saniyelik efekt işleme iyileştirildi.
- **Yetenek takibi:** Ulfsild's Contingency, Traveling Knife, Bolt Escape, taunt sayıları, ikon titremesi ve Off Balance iyileştirildi.
- **Setler ve ayarlar:** Z'en sayımı, yerelleştirilmiş set algılama, Spectre's Eye ve Hex Siphon yeniden yükleme takibi, sıfırlama ve ızgara yönü iyileştirildi.
- **Performans:** Hedef efekt taramaları ile Sinerji, cast, dodge ve taunt işlem yükü azaltıldı.

## v1.0.2

- **HUD seçenekleri:** Klasik, Büyük, Sol ve Çift aktif bar okları, sınıf Ultimate üretim bekleme süresi yazı boyutu ve taşınabilir Leave Now uyarısı eklendi.
- **Powerful Assault:** En erken bitecek süreyle birlikte grup kapsam sayacı eklendi.
- **İyileştirmeler:** Genel performans ve hata düzeltmeleri.

## v1.0.1

- **Yetenek Çubuğu ve HUD:** Kurt adam tuş atamaları, Sinerji konumu, yetenek karartması, süre dolguları, hatalı GCD sayaçları, boş İksir parlaması ve kaynak hizalaması düzeltildi; varsayılan Ultimate süre yazı boyutu 24'e çıkarıldı.
- **Werewolf:** Blood Hunger, Bloody Gnash ve Ferocious Roar takibi iyileştirildi, Rampage Fury/Ultimate halkaları yeniden tasarlandı ve Yetenek Takip desteği eklendi.
- **Yetenek takibi:** Grim Focus morph'ları, Crystal Fragments, Crystal Weapon, Bound Armaments, Haunting Curse aşama göstergeleri, Daedric Mines, Conjured Ward, Runeblade, Off Balance ve Siphoning Attacks iyileştirildi.
- **Set takibi:** Roar of Alkosh'un 10 saniyelik sayacı ve ikonu düzeltildi; hatalı bekleme süresi ve gereksiz CD etiketleri kaldırıldı.

## v1.0.0

- The Elder Scrolls Online için **Zera UI** ilk genel sürümü (yetenek çubuğu sayaçları, stack'ler, cast bar, buff/debuff ızgaraları, Off Balance takipçisi, kaynak çubukları, set bekleme süresi takibi, sinerji uyarısı, Yetenek Takip Stüdyosu ve Düzenleme Modu).

## Gerekli bağımlılık

**[LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu-2.0.html)** (revizyon 43 veya üzeri).
