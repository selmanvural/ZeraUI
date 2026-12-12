<a id="top"></a>

<div align="center">
  <a href="README.md">English</a> &nbsp;·&nbsp; <a href="README.tr.md"><b>Türkçe</b></a>
</div>

<p align="center">
  <a href="images/00-banner.png">
    <img src="images/00-banner.png" alt="Zera UI — The Elder Scrolls Online için savaş HUD eklentisi" width="100%">
  </a>
</p>

<p align="center">
  <strong><a href="https://github.com/selmanvural/ZeraUI/releases/latest">ZeraUI v1.2.16 İndir</a></strong> &nbsp;·&nbsp;
  <a href="UserGUIDE.tr.md">Kullanım rehberi</a> &nbsp;·&nbsp;
  <a href="CHANGELOG.tr.md">Sürüm notları</a> &nbsp;·&nbsp;
  <a href="https://www.esoui.com/downloads/info7-LibAddonMenu-2.0.html">LibAddonMenu-2.0</a>
</p>

<p align="center">
  <sub>PC / MAC &nbsp;·&nbsp; KLAVYE &amp; GAMEPAD &nbsp;·&nbsp; v1.2.16</sub>
</p>

## Zera UI nedir?

Zera UI, **The Elder Scrolls Online** için geliştirilmiş modüler bir savaş HUD eklentisidir. Yüksek okunurluklu yetenek çubuğu zamanlayıcılarını, stack ve pasif takibini, filtrelenebilir buff/debuff ızgaralarını, birleştirilmiş kaynak çubuklarını ve yerel set bekleme süresi takibini tek çatı altında toplar.

| **Yetenek Çubuğu** | **Buff / Debuff Takibi** | **Setler ve Bekleme Süreleri** |
| :---: | :---: | :---: |
| Ana ve köşe sayaçları, stack rozetleri, cast bar, özel kurallar ve ultimate dolumu. | Grup buff sayaçları, sınıf pasifleri, toggle'lar, beyaz/kara liste ızgaraları ve Off Balance. | Hazır halkaları, proc animasyonları, pasif çubuk göstergeleri ve yerel set bastırma algılaması. |

[Kurulum](#kurulum) &nbsp;·&nbsp; [Kullanım rehberi](UserGUIDE.tr.md) &nbsp;·&nbsp; [Sürüm notları](CHANGELOG.tr.md) &nbsp;·&nbsp; [Destek](#destek)

> [!NOTE]
> **Proje durumu:** ESO API 101051 için aktif olarak güncellenmektedir. Hata ve kenar durum bildirimlerini Discord veya [e-posta](mailto:selmanvural@outlook.com) üzerinden iletebilirsiniz.

### Proje hakkında

Kişisel bir savaş HUD'u olarak başlayan Zera UI, topluluk geri bildirimleriyle herkese açık ve tamamen ücretsiz bir projeye dönüştü. Geliştirme ve görsel üretim süreçlerinde yapay zekâ araçlarından yararlanıldı.

Görsel tasarım yönü, izin alınarak **Hyperioxes**'in arayüzünden esinlenmiştir ([hyperioxes.com](https://hyperioxes.com)).

## Genel görünüm

<p align="center">
  <img src="images/01-general-preview.gif" alt="Zera UI savaş HUD&#x27;u oyun içinde" width="640">
</p>

Yetenek çubuğu, buff/debuff ızgaraları, set takibi ve özel kaynak çubuklarının canlı savaş yerleşimi.

## Etkileşimli HUD Düzenleyici

Yerleşim ve görsel özelleştirmeler doğrudan oyun ekranı üzerinde **Etkileşimli HUD Düzenleyici** ile yönetilir. Aktif tüm bileşenler ızgaraya hizalanabilir, köşeden boyutlandırılabilir ve yazı tipi, kontur, boşluk, çubuk modu ile renk şemaları işlemsel geri alma desteğiyle canlı önizlenebilir.

<p align="center">
  <img src="images/25-edit-mode-overview.jpg" alt="Zera UI Etkileşimli HUD Düzenleyici genel görünümü" width="100%">
</p>

<table>
<tr>
<td align="center" width="33%">
  <img src="images/26-edit-mode-panel.png" width="100%" alt="Düzenleme modu paneli ve HUD Elemanları listesi"><br>
  <sub><b>Düzenleme Modu paneli</b> — koordinat göstergesi, hizalama ızgarası ve aktif HUD Elemanları dizini.</sub>
</td>
<td align="center" width="33%">
  <img src="images/27-edit-inspector.png" width="100%" alt="Canlı bileşen Denetçisi (Inspector)"><br>
  <sub><b>Canlı Denetçi (Inspector)</b> — gerçek zamanlı boyut, tipografi, yerleşim ve renk denetimleri.</sub>
</td>
<td align="center" width="33%">
  <img src="images/28-edit-context-menu.png" width="100%" alt="Kaydırma çubuğu ve sağ tık bağlam menüsü"><br>
  <sub><b>Hızlı kaydırma ve sağ tık menüsü</b> — piksel hassasiyetinde hizalama, ortalama ve kapsamlı sıfırlama.</sub>
</td>
</tr>
</table>

Tüm görsel düzenlemeler sadeleştirilmiş 6 bölümlü Ayarlar paneliyle otomatik senkronize kalır ve ilgisiz kayıtlı tercihleri etkilemez.

## Stack takibi

Stack tabanlı yetenekler tanımlanan eşiğe ulaştığında (ör. 3 Crux veya 3 Molten Whip) ikon üzerinde hazır uyarısı tetiklenir; anlık stack sayısı köşe rozetinde okunaklı kalır.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/02-stack-pulse.gif" alt="Molten Whip&#x27;te maksimum stack parlaması" width="100%"><br>
  <sub><b>Maksimum stack parlaması</b> — eşik dolduğunda ikon üzerinde hazır uyarısı.</sub>
</td>
<td align="center" width="50%">
  <img src="images/03-skill-stacks.png" alt="Yetenek stack sayaçları" width="100%"><br>
  <sub><b>Çoklu sayaç katmanı</b> — ana süre, stack rozeti ve ikincil sayaç.</sub>
</td>
</tr>
</table>

## Ulfsild hazır durumu

Ulfsild's Contingency hazır durumdayken mavi çerçeveyle belirtilir; tetiklendiğinde aktif efekt sayacına ve süre dolgusuna geçer.

<p align="center">
  <img src="images/04-ulfsild-ready.gif" alt="Ulfsild hazır proc" width="360">
</p>

## Sınıf ve pasif takibi

Arcanist Mastery (A/F), Nothing Wasted, Landslide / Inexorable Descent, Strike from the Shadows ve ultimate üreten pasifler ayrı göstergelerle izlenir; Subclassing ve yetenek sıfırlamalarında arayüz yenilemesi gerekmeden otomatik senkronize olur.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/05-arcanist-mastery.png" width="100%" alt="Arcanist mastery"><br>
  <sub><b>Arcanist</b> — A/F mastery sayaçları</sub>
</td>
<td align="center" width="50%">
  <img src="images/06-nothing-wasted.png" width="100%" alt="Nothing Wasted"><br>
  <sub><b>Necromancer</b> — Nothing Wasted</sub>
</td>
</tr>
<tr>
<td align="center" width="50%">
  <img src="images/07-landslide.png" width="100%" alt="Landslide stack&#x27;leri"><br>
  <sub><b>Dragonknight</b> — Landslide stack'leri</sub>
</td>
<td align="center" width="50%">
  <img src="images/08-strike-from-the-shadows-1s.png" width="100%" alt="Strike from the Shadows"><br>
  <sub><b>Vampire</b> — Strike from the Shadows</sub>
</td>
</tr>
</table>

## Grup buff'ları

Combat Prayer, Echoing Vigor ve Igneous Weapons gibi paylaşılan grup buff'ları ana süre sayacını altın alıcı sayacıyla birlikte gösterir.

<p align="center">
  <img src="images/09-group-buffs.png" alt="Grup buff&#x27;ı alıcıları" width="720">
</p>

## Toggle ve Vampire takibi

Banner Bearer ve Blood Frenzy gibi aktif toggle yetenekleri mavi aktif haleyle ayrışır; süreli Vampire pasifleri bağımsız geri sayım tutar.

<p align="center">
  <img src="images/10-strike-from-the-shadows.gif" alt="Strike from the Shadows toggle&#x27;ı" width="360">
</p>

## Ultimate ve Overload

Ultimate modülü anlık dolumu, hazır parlamasını ve çubuk bazlı maliyet durumunu gösterir (yeterliyse **yeşil**, yetersizse **kırmızı**). Aktif Overload dolum yayının dışına mavi yıldırım halkası ekler; alternatif **Kesintisiz parlak çekirdek** hale stili de desteklenir.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/11-overload-ultimate.gif" width="100%" alt="Overload etkin"><br>
  <sub><b>Overload etkin</b> — dolum yayının dışında mavi yıldırım halkası</sub>
</td>
<td align="center" width="50%">
  <img src="images/12-ultimate.png" width="100%" alt="Ultimate maliyeti"><br>
  <sub><b>Ultimate maliyeti</b> — 206 mevcut; 175 hazır (yeşil), 250 yetersiz (kırmızı)</sub>
</td>
</tr>
</table>

## Aktif çubuk oku

Aktif silah çubuğunu belirtmek için dört yapılandırılabilir stil sunulur:

- **Klasik** — kompakt varsayılan ok.
- **Büyük** — yetenek çubuğuyla orantılı ölçeklenen ok.
- **Sol** — sol kenarda altın şerit ve büyük gösterge.
- **Çift** — her iki yanda simetrik altın şeritler ve göstergeler.

İksir ve Ultimate ofsetleri büyük ok stilleriyle yalnızca çakışma oluşacak durumlarda otomatik açılır; özel konumlandırmalar korunur. **Aktif çubuk konumu** seçeneğiyle (*Varsayılan (Ön üstte)*, *Aktif çubuğu üstte göster* veya *Aktif çubuğu altta göster*) silah değişiminde aktif çubuğu istediğin satırda sabitleyebilir; isteğe bağlı **Pasif çubukta aktif olmayan yetenekleri gizle** seçeneğiyle pasif satırda yalnızca aktif süresi, stack'i, toggle'ı, proc'u veya uyarı animasyonu bulunan yeteneklerin görünür kalmasını sağlayabilirsin. Kurt adam ve tek çubuklu formlarda yetenek satırı İksir (`Q`) ile Ultimate (`R`) arasında otomatik ortalanır.

## Off Balance takibi

Hedef odaklı ayrı bir gösterge, Off Balance döngüsünün hazır/proc penceresi, aktif süre ve bağışıklık aşamalarını renk kodlu halkalarla takip eder.

<table>
<tr>
<td align="center" width="33%">
  <img src="images/13-offbalance-wait.png" width="100%" alt="Off Balance bekleme"><br>
  <sub><b>Bekleme / proc</b></sub>
</td>
<td align="center" width="33%">
  <img src="images/14-offbalance-active.png" width="100%" alt="Off Balance etkin"><br>
  <sub><b>Etkin</b> — 2.8 sn</sub>
</td>
<td align="center" width="33%">
  <img src="images/15-offbalance-immunity.png" width="100%" alt="Off Balance bağışıklığı"><br>
  <sub><b>Bağışıklık</b> — 13 sn</sub>
</td>
</tr>
</table>

## Flame Lash ve Power Lash

Flame Lash, hedefin Off Balance durumunu ve oyuncunun kendi Power Lash stack'lerini ve bekleme süresini takip eder:

- **Power Lash** — kalan stack sayısını (en fazla 5), 20 saniyelik aktif sürenin geri sayımını ve altın hazır halkasını gösterir. Stack sayısı ve kalan aktif süre, skill kullanımları sayılmadan doğrudan oyundan alınır.
- **Power Lash bekleme süresi** — tüm stack'ler erken tüketilirse Power Lash yeniden tetiklenebilene kadar kalan süre kırmızı gösterilir; altın halka ve stack sayacı gizlenir. Hedef değiştirmek bu süreyi sıfırlamaz.
- **Off Balance** — Power Lash bekleme süresi sona erdiğinde hedefin kalan Off Balance süresi yeşil gösterilir ve Flame Lash'in Power Lash'e dönüştürülebileceği bu pencere boyunca altın hazır halkası yanar; basıldığında Power Lash'e kesintisiz devam eder.
- **Bağışıklık** — Power Lash bekleme süresi sona erdiğinde hedefin Off Balance bağışıklık süresi kırmızı gösterilir.

## Powerful Assault

Oyun efekt olaylarından üye bazlı buff sahipliğini takip ederek aktif alıcı oranını (ör. **11/12**) ve en erken bitiş süresini set ikonunda gösterir; Assault yeteneklerinin kendi zamanlayıcılarını korur.

## Yetenek takibi ve efekt kimlikleri

Her yetenek bir ana sayaç ve iki bağımsız köşe sayacı destekler; efekt kimlikleri, süreler, yedek kurallar, süre bitiminde ortaya taşıma, parlama geçersiz kılma ve manuel kullanım sayaçları (**Fake Effect**) ayrı ayrı yapılandırılabilir.

Entegre **Efekt Bulucu**, hızlı kural ataması için yetenek kullanımı sırasındaki efektleri kaydeder (iş akışı **@SkullElf**'in **DebuffTracker** eklentisinden esinlenmiştir).

<table>
<tr>
<td align="center" width="68%">
  <img src="images/19-skill-tracking-panel.png" width="100%" alt="Yetenek takip paneli"><br>
  <sub><b>Skill Tracking Studio</b> — özel kimlikler, sayaç yuvaları, sahte efektler ve efekt bulucu</sub>
</td>
<td align="center" width="32%">
  <img src="images/18-skill-secondary-timer.gif" width="100%" alt="İkincil sayaç"><br>
  <sub><b>İkincil sayaç</b> — ana geri sayımla birlikte çalışan bağımsız köşe sayacı</sub>
</td>
</tr>
</table>

## Set takibi

Kuşanılan savaş setleri altın hazır halkası, proc animasyonu ve pasif çubukta soluk görünümle ayrışır. Perfected varyantları ve No-Proc Cyrodiil bastırmaları ESO API 101051 üzerinden yerel olarak çözülür; Jorvuld's Guidance desteklenen Major buff sürelerini otomatik +%40 ölçekler ve Turning Tide gibi release setleri normal, kritik, bloklu ve kalkanlı vuruşları doğru algılar.

<table>
<tr>
<td align="center" width="33%">
  <img src="images/20-set-coral-proc.gif" height="210" alt="Set hazır"><br>
  <sub><b>Hazır</b> — altın halka</sub>
</td>
<td align="center" width="33%">
  <img src="images/21-set-combat-animation.gif" height="210" alt="Set proc animasyonu"><br>
  <sub><b>Proc</b> — savaş animasyonu</sub>
</td>
<td align="center" width="33%">
  <img src="images/22-set-off-bar.png" height="210" alt="Pasif çubuktaki set"><br>
  <sub><b>Pasif çubuk</b> — soluk görünüm</sub>
</td>
</tr>
</table>

## Kaynak çubukları

Varsayılan, Özel ve Dikey kavis kaynak çubukları tek bir `AttributeCore` altyapısı üzerinde çalışır; **stacked**, **native**, **pyramid** ve **dikey kavis** yerleşimlerini destekler, yerel çubuk geri yüklemesini temiz tutar ve mükerrer düşük can uyarı animasyonlarını bastırır.

**Dikey kavis** yerleşimi karakterin soluna can yayını, sağına stamina/magicka yaylarını konumlandırarak ek göstergeler sunar:

- **Regen tick barı** — 2 saniyelik stamina yenilenme döngüsü: aktif yenilenme (yeşil), block/sprint sırasında duraklatılmış durum (kırmızı) ve yaklaşan tick uyarısı (sarı → turuncu).
- **Dodge cezası** — 1'den 5 stack'e sarıdan kırmızıya geçiş ve dıştaki azalma yayı (binekteyken binek staminasına geçer).
- **Dodge eşik çizgisi** — dodge sonrası kalan staminayı öngörür ve yetersiz kaynakta kırmızıya döner.

<p align="center">
  <img src="images/23-custom-resource-bar.png" alt="Oyun içinde özel kaynak çubukları" width="100%">
</p>

<p align="center">
  <img src="images/24-resource-bars.png" alt="Üst üste kaynak çubukları" width="640">
</p>

## Kurulum

> [!TIP]
> **Gereksinimler:** The Elder Scrolls Online (PC / Mac — Klavye ve PC-Gamepad) ve **[LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu-2.0.html)** (r43+).

1. [ZeraUI v1.2.16'ü indir](https://github.com/selmanvural/ZeraUI/releases/latest) ve bildirim dosyası `AddOns/ZeraUI/ZeraUI.txt` konumunda olacak şekilde `Documents/Elder Scrolls Online/live/AddOns/` altına çıkar.
2. Eklentiler menüsünden **Zera UI** ve **LibAddonMenu-2.0** eklentilerini etkinleştir.
3. Oyun içinde `/zeraset` veya **Ayarlar → Eklentiler → Zera UI** üzerinden yapılandır.

## Belgeler

- **[Türkçe kullanım rehberi](UserGUIDE.tr.md)** — ayarlar, modüller ve sohbet komutları için tam başvuru.
- **[English user guide](UserGUIDE.md)** — complete reference for settings, modules, and slash commands.

## Katkılar

| Katkı | Açıklama |
| --- | --- |
| **[Hyperioxes](https://hyperioxes.com)** | İzin alınarak kullanılan arayüz tasarımı ilhamı. |
| **@SkullElf** | **Find the Effect ID** akışı **DebuffTracker** eklentisinden esinlendi. |
| **AI araçları** | Kod ve görsel içeriklerde destek. |
| **Arkadaşlarım** | Geri bildirim ve özellik önerileri. |

## Destek

Hata bildirimlerinde Zera UI sürümü, ESO sürümü, ekran görüntüsü ve yeniden üretme adımlarını paylaşabilirsiniz.

- **Discord:** `Zerakthion`
- **E-posta:** [selmanvural@outlook.com](mailto:selmanvural@outlook.com)
- **GitHub:** [Issues](../../issues)

## Yasal not

<p align="center"><sub>Zera UI ücretsiz ve hayran yapımı bir eklentidir. ZeniMax Online Studios ile bağlantılı değildir ve onlar tarafından onaylanmamıştır. The Elder Scrolls Online ve ilgili varlıklar ZeniMax Media Inc. şirketinin ticari markalarıdır. Oyun ikonları ve dokuları ilgili sahiplerinin mülkiyetinde kalır.</sub></p>

<p align="center"><sub><a href="#top">Başa dön</a></sub></p>
