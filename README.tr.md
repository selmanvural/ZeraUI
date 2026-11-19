<a id="top"></a>

<div align="center">
  <a href="README.md">English</a> &nbsp;·&nbsp; <a href="README.tr.md"><b>Türkçe</b></a>
</div>

<p align="center">
  <a href="images/00-banner.png">
    <img src="images/00-banner.png" alt="Zera UI — Yetenek Çubuğu, Buff/Debuff Takibi, Set Bekleme Süreleri" width="100%">
  </a>
</p>

## Zera UI nedir?

Zera UI, **The Elder Scrolls Online** için bir savaş HUD'udur ve ihtiyaç duyduğun bilgiyi zaten baktığın yeteneğin üzerinde tutar. Ayrı bir pencere yok, peşinde koşman gereken ayrı bir takipçi yok — süreler, stack'ler, buff'lar ve proc durumları ikonların üzerinde ve yetenek çubuğunun çevresinde yaşar.

| **Yetenek Çubuğu** | **Buff / Debuff Takibi** | **Setler ve Bekleme Süreleri** |
|:---:|:---:|:---:|
| Yetenek süreleri, stack'ler, ikincil sayaçlar, sahte efektler ve ultimate dolumu. | Grup buff'ları, sınıf pasifleri, toggle'lar, filtreler, beyaz listeler ve Off Balance. | Hazır halkaları, proc animasyonları, yanlış çubuk uyarıları ve set bekleme durumu. |

Buff ve debuff'lar filtrelenebilir, gizlenebilir veya beyaz listeye alınabilir; böylece HUD yalnızca build'in için önemli olanı gösterir.

[Kurulum](#kurulum) &nbsp;·&nbsp; [Kullanım rehberi](UserGUIDE.tr.md) &nbsp;·&nbsp; [Destek](#destek)

> [!NOTE]
> **Proje durumu:** Bilinen kritik bir hata yok ve temel özellikler çalışıyor. Zera UI henüz oyunda her arayüz ve ayar kombinasyonunda test edilmediği için beklenmedik uç durumlar görülebilir. Karşılaşırsan [GitHub Issues](../../issues), Discord veya e-posta ile bildir.

### Kişisel bir proje, toplulukla büyüdü

Zera UI tek bir oyuncunun kişisel HUD'u olarak doğdu. Daha fazla kişi belirli sayaçlar, set takibi ve sınıfa özel göstergeler istedikçe modül modül bugünkü eklentiye dönüştü. **Gönüllü bir projedir ve hiçbir şekilde para kazandırmaz** — abonelik, ücretli sürüm veya reklam yok. Kod ve görsel varlıklarda AI araçlarından destek alındı; her özellik elle incelenip test ediliyor.

Modüllerin görsel dili, izin alınarak **Hyperioxes**'in arayüz çalışmalarından esinlenmiştir. ESO build'leri ve savaş rehberleri arıyorsan [hyperioxes.com](https://hyperioxes.com) adresine göz at.

## Genel görünüm

<p align="center">
  <img src="images/01-general-preview.gif" alt="Zera UI savaş HUD'u oyun içinde" width="640">
</p>

Savaş sırasında HUD: yetenek çubuğu sayaçları, takip edilen buff ve debuff'lar, grup çerçeveleri ve kaynak çubukları. Zera UI bilgiyi yeni bir pencere açmak yerine yeteneklerin üzerinde ve yetenek çubuğunun çevresinde tutar.

## Stack takibi

Stack biriktiren bir yetenek son stack'ine ulaştığında ikon nabız gibi parlar. Bu, Arcanist'in 3 Crux'u, Molten Whip'in 3 stack'i ve stack eşiği tanımlanmış her yetenek için çalışır. Stack sayısı köşede görünmeye devam eder; böylece hem sayıyı hem de kullanma anını birlikte görürsün.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/02-stack-pulse.gif" alt="Molten Whip'te maksimum stack parlaması" width="100%"><br>
  <sub><b>Maksimum stack parlaması</b> — son stack hazır olduğunda ikon parlar.</sub>
</td>
<td align="center" width="50%">
  <img src="images/03-skill-stacks.png" alt="Yetenek stack sayaçları" width="100%"><br>
  <sub><b>Birden fazla sayaç</b> — ana süre, mor stack rozeti ve yeşil ikincil sayaç.</sub>
</td>
</tr>
</table>

## Ulfsild hazır durumu

Ulfsild's Contingency tetiklenmeye hazır olduğunda ikonu mavi bir kenar sarar. Etki tetiklendikten sonra bu kenar kaybolur ve kalan efekt süresi ile dolgusu devreye girer — böylece "tetiklenmeye hazır" ve "etki sürüyor" durumlarını buff çubuğuna bakmadan görürsün.

<p align="center">
  <img src="images/04-ulfsild-ready.gif" alt="Ulfsild hazır proc" width="360">
</p>

## Sınıf ve pasif takibi

Sınıf mekanikleri, yetenek sayaçlarıyla aynı görsel dili kullanır. Arcanist mastery (A/F), Nothing Wasted, Landslide stack'leri ve Vampire'ın Strike from the Shadows'u kendi sayacına ve bitiş davranışına sahiptir. Ultimate üretimi sağlayan pasifler de metin olarak gösterilir; karakter sayfasını açmadan okuyabilirsin.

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
  <img src="images/07-landslide.png" width="100%" alt="Landslide stack'leri"><br>
  <sub><b>Dragonknight</b> — Landslide stack'leri</sub>
</td>
<td align="center" width="50%">
  <img src="images/08-strike-from-the-shadows-1s.png" width="100%" alt="Strike from the Shadows"><br>
  <sub><b>Vampire</b> — Strike from the Shadows</sub>
</td>
</tr>
</table>

## Grup buff'ları

Grup buff'ları her kullanımın kaç müttefike ulaştığını gösterir. Altın rozet alıcı sayısıdır; ana sayaç süreyi korur. Combat Prayer, Echoing Vigor, Igneous Weapons ve diğer grup etkileri için çalışır.

<p align="center">
  <img src="images/09-group-buffs.png" alt="Grup buff'ı alıcıları" width="720">
</p>

## Toggle ve Vampire takibi

Banner Bearer, Blood Frenzy ve Vampire pasifleri gibi toggle etkileri toggle olarak takip edilir. Mavi parıltı etkin toggle'ı işaretler; böylece etkinin açık olup olmadığını bir bakışta anlarsın. Vampire pasifi kalan süresi için aynı rozet sistemini kullanır.

<p align="center">
  <img src="images/10-strike-from-the-shadows.gif" alt="Strike from the Shadows toggle'ı" width="360">
</p>

## Ultimate ve Overload

Overload etkinken mavi bir yıldırım halkası alır ve normal bir ultimateden anında ayırt edilir. Mevcut ultimate değeri ultimate ikonunun üzerine yazılır; çubuktaki ultimate'in maliyeti çubuğun yanında durur ve ödeyebiliyorsan **yeşil**, ödeyemiyorsan **kırmızı** olur. Ultimate kullanılabilir hale geldiği anda hazır parıltısı belirir.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/11-overload-ultimate.gif" width="100%" alt="Overload etkin"><br>
  <sub><b>Overload etkin</b> — altın dolum yayının dışında mavi yıldırım</sub>
</td>
<td align="center" width="50%">
  <img src="images/12-ultimate.png" width="100%" alt="Ultimate maliyeti"><br>
  <sub><b>Ultimate maliyeti</b> — 206 mevcut; 175 yeşil, 250 kırmızı</sub>
</td>
</tr>
</table>

## Off Balance takibi

Off Balance takipçisi mevcut hedefini izler ve önemli olan durumu gösterir: proc/bekleme penceresi, etkin Off Balance ve bağışıklık. Halkanın rengi hangi durumda olduğunu gösterir; böylece burst'ünü ne zaman tutacağını veya harcayacağını bilirsin.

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

## Powerful Assault

Powerful Assault seti kuşanılmışken Zera UI, PA süresini ve kaç oyuncuya ulaştığını doğrudan yeteneğin üzerine koyar. Özellik kapatılabilir. Yalnızca Vigor'da değil, diğer dört Assault yeteneğinde de çalışır. PA görsel düzenleyicisini `/zera pa` ile aç; her değeri sürükle, yazı boyutunu ayarla veya Auto sığdırmayı kullan, iki değerin yerini değiştir, etkin ve pasif durumları önizle ve yerleşimi sıfırla.

<table>
<tr>
<td align="center" width="50%">
  <img src="images/16-powerful-assault.png" width="100%" alt="Vigor üzerinde Powerful Assault"><br>
  <sub><b>Yeteneğin üzerinde</b> — PA süresi, alıcı sayısı ve Vigor sayacı</sub>
</td>
<td align="center" width="50%">
  <img src="images/17-pa-tracker.png" width="100%" alt="PA Tracker düzenleyicisi"><br>
  <sub><b>PA Tracker</b> — değerleri taşı, yazı boyutu, yer değiştir ve önizle</sub>
</td>
</tr>
</table>

## Yetenek takibi ve efekt kimlikleri

Çubuğa yerleştirilen her yeteneğin bir ana sayacı ve iki bağımsız ikincil sayacı (sol alt ve sağ alt) olabilir. Her birine farklı bir efekt kimliği, süre ve davranış ata. Seçtiğin köşe sayacı, ana geri sayım bittiğinde merkeze geçebilir; böylece daha kısa süren takip efekti okunaklı yerde devam eder.

Yerleşik **Efekt ID'sini bul** (*Find the Effect ID*) aracı bir kullanımı kaydeder, efektleri listeler ve doğru olanı bir slota atamana izin verir. **@SkullElf**'e teşekkürler — bu özellik **DebuffTracker** eklentisinden esinlendi.

**Diğer ayarlar** (*More options*), belirli bir yetenek için tüm parlamaları kapatabilir. **Sahte efekt** (*Fake Effect*), oyunun bildirmediği bir süre eklemeni sağlar; yeteneği her kullandığında sayaç mutlaka çalışır.

<table>
<tr>
<td align="center" width="68%">
  <img src="images/19-skill-tracking-panel.png" width="100%" alt="Yetenek takip paneli"><br>
  <sub><b>Skill Tracking</b> — özel kimlikler, konumlar, sahte efektler ve efekt bulucu</sub>
</td>
<td align="center" width="32%">
  <img src="images/18-skill-secondary-timer.gif" width="100%" alt="İkincil sayaç"><br>
  <sub><b>İkincil sayaç</b> — ana geri sayım ve bağımsız köşe sayacı</sub>
</td>
</tr>
</table>

## Set takibi

Set takipçisi, bir set proc için hazır olduğunda bunu altın bir halkayla gösterir. Set proc tetiklediğinde ikinci bir savaş animasyonu oynar. Set yanlış çubuktaysa ikonu grileşir; böylece neden tetiklenmediğini görürsün.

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
  <img src="images/22-set-off-bar.png" height="210" alt="Yanlış çubuktaki set"><br>
  <sub><b>Yanlış çubuk</b> — gri</sub>
</td>
</tr>
</table>

## Kaynak çubukları

**Üst üste**, **doğal** ve **piramit** kaynak çubuğu yerleşimleri arasından seçim yap. Oyunun kendi kaynak çubuklarını tercih ediyorsan özel çubuklar tamamen kapatılabilir.

<p align="center">
  <img src="images/23-custom-resource-bar.png" alt="Oyun içinde özel kaynak çubukları" width="100%">
</p>

<p align="center">
  <img src="images/24-resource-bars.png" alt="Üst üste kaynak çubukları" width="640">
</p>

## Kurulum

> [!TIP]
> **Gereksinimler:** PC/Mac'te The Elder Scrolls Online ve **LibAddonMenu-2.0** (revizyon 40 veya üzeri).

1. Bu depoyu indir (**Code → Download ZIP**) veya son sürümü indir.
2. **`ZeraUI`** klasörünü `Documents/Elder Scrolls Online/live/AddOns/` altına kopyala.
3. Bildirim dosyası `AddOns/ZeraUI/ZeraUI.txt` konumunda olmalı — ikinci bir `ZeraUI` klasörü iç içe olmamalı.
4. Karakter seçiminde **Zera UI** ve **LibAddonMenu-2.0** eklentilerini etkinleştir.
5. Oyunda **Ayarlar → Eklentiler → Zera UI** yolunu izle veya `/zeraset` yaz. Eklenti zaten etkinse `/reloadui` çalıştır.

## Belgeler

- **[Türkçe kullanım rehberi](UserGUIDE.tr.md)** — tüm ayarlar, komutlar ve modüller.
- **[English user guide](UserGUIDE.md)** — every setting, command and module.

## Katkılar ve şeffaflık

| Katkı | Açıklama |
| --- | --- |
| **[Hyperioxes](https://hyperioxes.com)** | Modüllerin görsel dili onun arayüz çalışmalarından esinlendi; izin alınarak kullanıldı. Build'ler ve savaş rehberleri sitesinde yayınlanıyor. |
| **@SkullElf** | **Find the Effect ID** akışı **DebuffTracker** eklentisinden esinlendi. |
| **AI araçları** | Kod ve görsel varlıklarda destek; her özellik elle incelenip test edildi. |
| **ESO topluluğu** | Modülleri şekillendiren istekler, geri bildirimler ve testler. |

Zera UI kişisel bir proje olarak başladı ve oyuncu istekleriyle büyüdü. **Ücretsizdir, gönüllüdür ve hiçbir gelir modeli yoktur.**

## Destek

Bir sorun mu var? Lütfen bildir. Zera UI sürümünü, ESO sürümünü, bir ekran görüntüsünü ve mümkünse hatayı yeniden üretme adımlarını ekle.

- **Discord:** `Zerakthion`
- **E-posta:** [selmanvural@outlook.com](mailto:selmanvural@outlook.com)
- **GitHub:** [Issues](../../issues) — varsa **Report** şablonunu kullan.

## Yasal not

<p align="center"><sub>Zera UI ücretsiz ve hayran yapımı bir eklentidir. ZeniMax Online Studios ile bağlantılı değildir ve onlar tarafından onaylanmamıştır. The Elder Scrolls Online ve ilgili varlıklar ZeniMax Media Inc. şirketinin ticari markalarıdır. Oyun ikonları ve dokuları ilgili sahiplerinin mülkiyetinde kalır.</sub></p>

<p align="center"><sub>ESO topluluğu için özenle yapıldı · <a href="#top">Başa dön</a></sub></p>
