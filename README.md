# POTO

## Proje Hakkında

POTO, yaşadığı küçük kasabada daha önce görmediği gizemli bir kapıyla karşılaşan Poto’nun keşif yolculuğunu anlatan bir 2D platform oyunudur. Proje, ders kapsamında sağlanan Godot 2D Platformer Starter Kit’i temel alır.

## Proje Bağlantıları

- [Itch.io – Oyunu Oyna](https://selengurses.itch.io/poto)
- [PFG Platform Games – Game Jam](https://itch.io/jam/pfg-platform-games/rate/5824961)
- [YouTube – Oynanış Videosu](YOUTUBE_LINKI)

## Oynanış

On bölüm boyunca platformlardan ilerle, düşmanların üzerine zıpla ve tuzaklardan kaç. İlk dokuz bölümün çıkışı için kapıyla aynı renkteki anahtarı topla. Son bölümde gizemli kapı açıktır.

Elmaslar ve yıldızlar isteğe bağlıdır. Bir yolculukta toplanabilecek **51 elmas** ve **23 yıldız**, Poto’nun karşılaşacağı **12 alternatif sondan** hangisinin açılacağını belirler. Yıldızlar ayrıca ayrı bir keşif unvanı verir.

Bombaların yanına yaklaş, E ile etkinleştir ve patlamadan önce güvenli mesafeye çekil. Bağlı meşaleleri E ile yakarak geçitleri aç ve yayların üstüne inerek yüksek platformlara ulaş. Ölümde bölümün başından veya etkinleştirdiğin son kontrol noktasından devam edersin.

## Kontroller

| Girdi | İşlev |
|---|---|
| A / D | Sola / sağa hareket |
| Boşluk | Zıplama |
| E | Yakındaki bombayı etkinleştirme veya meşaleyi yakma |
| Esc | Oyun sırasında duraklatma veya devam etme |
| Fare / sol tık | Menüde seçim |
| Ok tuşları veya Tab | Menüde odağı taşıma |
| Enter veya Boşluk | Odaktaki düğmeyi çalıştırma |

## Özellikler

- On farklı bölüm, dönen çarklar, devriye gezen düşmanlar, tuzaklar ve yer altı güzergâhları.
- Bomba, meşale, yay ve kontrol noktası bulmacaları.
- Animasyonlu ve sayfalı Nasıl Oynanır ekranı.
- Pastel kasaba görseliyle başlayan animasyonlu hikâye, dokuz bölüm geçiş videosu ve gizemli kapıyla kasabaya dönüş sinematiği.
- On iki alternatif son, **33 etkin başarım**, yıldız unvanları ve açılan sonları gösteren koleksiyon.
- Yerel istatistikler ve kişisel rekorlar. Koleksiyon ve ayarlar ayrı kaydedilir.
- Ana menüden ve duraklatma ekranından erişilen ses, pencere modu ve çözünürlük ayarları.

## Ekran Görüntüleri

| | |
|---|---|
| **Ana menü**<br>![POTO ana menüsü](docs/screenshots/ana_menu.png) | **Nasıl Oynanır?**<br>![Animasyonlu Nasıl Oynanır? ekranı](docs/screenshots/nasil_oynanir.png) |
| **Level 2**<br>![Level 2 platformları ve dönen çarklar](docs/screenshots/level_02.png) | **Level 9**<br>![Level 9 yer altı tüneli](docs/screenshots/level_09.png) |
| **Koleksiyon**<br>![Alternatif sonlar koleksiyonu](docs/screenshots/koleksiyon.png) | **Final ekranı**<br>![Tamamlanan yolculuğun sonuç ekranı](docs/screenshots/final_ekrani.png) |

## Kurulum ve Çalıştırma

1. Projeyi **Godot 4.7.2** ile aç. Proje Yöneticisi’nde `project.godot` dosyasını içe aktar.
2. Kaynakların içe aktarılması tamamlanınca **F5** ile ana menüyü aç.
3. **Oyuna Başla** açılış sinematiğini oynatır. Sinematik tamamlanınca veya **Atla** seçilince ilk bölüm otomatik açılır. Finalde **Tekrar Oyna** yeni bir yolculuğu ilk bölümden başlatır.

## Teknolojiler

- Godot Engine 4.7.2 ve GDScript
- Godot 2D sahneleri, TileMapLayer ve AnimationPlayer
- OGV geçiş videoları, DynaPuff yazı tipi ve Godot ConfigFile ile yerel kayıt
- PowerPoint ile bölüm geçiş videolarının hazırlanması

## Kaynaklar ve Krediler

- **Godot Engine 4.7.2**, Godot Engine katkıcıları, MIT. Windows paketinde motorun ve motorla gelen üçüncü taraf bileşenlerin bildirimleri bulunur. [Godot lisansı](https://godotengine.org/license/)
- **2D Platformer – Starter Kit**, Games2Play Studios / G2P Studios, MIT. Başlangıç paketinin Leon Oscar Kidando telif bildirimi ile Kenney ve gdfxr kredileri korunmuştur. [Godot Asset Library](https://godotengine.org/asset-library/asset/2201) · [Kaynak depo](https://github.com/AdilDevStuff/2D-Platformer-Starter-Kit) · [MIT lisansı](LICENSE)
- **Kenney – 2D Starter Pack**, ders atfı. İlişkilendirilen New Platformer Pack ve Simplified Platformer Pack paketlerinin lisansı CC0 1.0’dır. Yerel atlasların kaynak eşleşmeleri üçüncü taraf bildirimlerinde açıklanır. [New Platformer Pack](https://kenney.nl/assets/new-platformer-pack) · [Simplified Platformer Pack](https://kenney.nl/assets/simplified-platformer-pack) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)
- **Daily Sounds**. Beş ses efektinin üreticisi WAV üstverilerinden doğrulandı. Yayımlanan koşullar efektlerin paketlenmiş oyunda kullanılmasına izin veriyor ve ham dosya paylaşımını kısıtlıyor. WAV’ların herkese açık GitHub deposuna eklenmesi için açık yazılı izin alınmalıdır. [Game Starter Sound Pack (Free)](https://dailysounds.itch.io/free-game-sound-effects-pack) · [DailySounds lisansı](https://dailysounds.org/license)
- **Carefree**, Kevin MacLeod (incompetech.com), CC BY 4.0. Oyun içinde çapraz geçişli döngü ve ses düzeyi ayarlamalarıyla kullanılır. [Eser](https://www.incompetech.com/music/royalty-free/index.html?isrc=USUAN1400037) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
- **DynaPuff**, Toshi Omagari tasarımı, © 2021 The DynaPuff Project Authors. Oyunda dört yazı tipi ağırlığı kullanılır. [Kaynak](https://github.com/googlefonts/dynapuff) · [SIL Open Font License 1.1](licenses/OFL.txt)
- **Özgün proje içerikleri**. Vizedeki dört ve finalde eklenen beş bölüm geçiş videosu, proje geliştiricisi tarafından PowerPoint’te hazırlanıp OGV biçimine dönüştürüldü. Dokuz OGV dosyası da ses akışı içermiyor.
- **Geliştirme desteği**. Ders içerikleri ve ChatGPT kodlama geliştirme, hata giderme ve teknik denetimde destek olarak kullanıldı.

Dosya eşleşmeleri, ayrı lisanslar ve yayın öncesi açık konular [üçüncü taraf bildirimlerinde](THIRD_PARTY_NOTICES.md) yer alır.
