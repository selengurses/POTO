# POTO – Üçüncü taraf bildirimleri

Bu liste bileşenlerin kaynaklarını ve kullanım biçimlerini açıklar. Her lisans yalnızca ilgili bileşen için kaydedilmiştir. Projenin bütünü için yeni bir lisans tanımlanmamıştır.

## Oyun motoru

**Godot Engine 4.7.2**, Godot Engine katkıcıları, MIT. Windows ZIP paketindeki `licenses/GODOT_LICENSE.txt` motorun lisansını, `licenses/GODOT_COPYRIGHT.txt` motorun üçüncü taraf telif ve lisans bildirimlerini içerir.

[Motor lisansı](https://godotengine.org/license/) · [4.7.2 telif bildirimleri](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt)

## Başlangıç projesi

[2D Platformer – Starter Kit](https://godotengine.org/asset-library/asset/2201) · G2P Studios / Games2Play Studios · MIT

[Kaynak depo ve özgün Kenney/gdfxr kredileri](https://github.com/AdilDevStuff/2D-Platformer-Starter-Kit)

Ders kapsamında verilen başlangıç projesindeki hareket, çarpışma, ses, puan ve geçiş altyapısı kullanıldı. Mevcut projeyle gelen [LICENSE](LICENSE) dosyası değiştirilmeden saklandı.

Copyright (c) 2022 Leon Oscar Kidando

## Görseller

[Kenney – 2D Starter Pack](https://kenney.nl/) ders kapsamında kullanılan görsel kaynaklar arasında yer almaktadır. Aşağıdaki paketlerde [CC0 1.0 Universal](licenses/CC0-1.0.txt) lisansı belirtilmektedir.

| Paket ve üretici | Projedeki karşılığı | Uygulama |
|---|---|---|
| [New Platformer Pack](https://kenney.nl/assets/new-platformer-pack) · Kenney | `new character/character_pink_*.png`, `spritesheet-enemies-default.png`, `spritesheet-tiles-default.png` | Poto için bekleme, yürüme ve zıplama görselleri. Fare, salyangoz, uğur böceği ve balçık için atlas bölgeleri, yürüme ve ölüm kareleri, ölçek ve hizalama. |
| [Simplified Platformer Pack](https://kenney.nl/assets/simplified-platformer-pack) · Kenney | `platformPack_tilesheet.png`, `platformPack_item008.png` ve aynı ad düzenindeki platform görselleri | Platform, elmas, anahtar ve kapı bölgeleri. Üçüncü bölümde turuncu karelere kırmızı ton uygulandı. |

`extensions/scenery/` içindeki 18 PNG, ana menü ve ilk beş bölümün parallax manzaraları için proje kapsamında üretildi. Kasaba katmanları açılış ve dönüş sinematiklerinde ve POTO Boot Splash görselinde de kullanılır.

`Assets/Spritesheet/spritesheet-backgrounds-double.png` sonraki bölümlerin parallax manzaralarında ve açılış montajında kullanılır. Bu atlas Kenney'nin New Platformer Pack görsel ailesiyle ilişkilendirilmiştir.

`Assets/POTO Icon.png` ve `Assets/POTO Icon.ico`, mevcut Poto karakter karesiyle proje için oluşturuldu. `Assets/Splash/POTO Boot Splash.png`, mevcut kasaba katmanlarını, Poto'yu, DynaPuff logosunu ve atlas simgelerini birleştirir.

## Yazı tipi

[DynaPuff](https://github.com/googlefonts/dynapuff) · Toshi Omagari

Copyright 2021 The DynaPuff Project Authors (https://github.com/googlefonts/dynapuff)

[SIL Open Font License, Version 1.1](licenses/OFL.txt)

`DynaPuff-Regular.ttf`, `DynaPuff-Medium.ttf`, `DynaPuff-SemiBold.ttf` ve `DynaPuff-Bold.ttf` dosyaları `Assets/Fonts/DynaPuff/` altındadır.

DynaPuff menülerde, sayaçlarda, altyazılarda ve bölüm yazılarında kullanılır.

## Müzik

**“Carefree” — Kevin MacLeod (incompetech.com)**

[Kaynak ve sanatçının atıf bilgisi](https://www.incompetech.com/music/royalty-free/index.html?isrc=USUAN1400037) · [Orijinal MP3](https://incompetech.com/music/royalty-free/mp3-royaltyfree/Carefree.mp3)

Licensed under Creative Commons: By Attribution 4.0 License

https://creativecommons.org/licenses/by/4.0/

[Lisansın tam metni](licenses/CC-BY-4.0.txt)

ISRC USUAN1400037 · 2014 · 96 BPM.

Eser `Assets/Sound/Carefree.mp3` üzerinden kullanılır. Oyun çalışırken son ve başlangıç kısımları dört saniyelik çapraz geçişle birleştirilir. Ses seviyesi oyun, video ve duraklatma durumuna göre ayarlanır.

## Ses efektleri

[Daily Sounds](https://dailysounds.org/) · © 2026 Daily Sounds · [DailySounds Sound License](https://dailysounds.org/license)

Projede kullanılan `Assets/Sound/FX/DS_*.wav` ses efektleri Daily Sounds tarafından üretilmiştir. Bu efektlerden beşi [Game Starter Sound Pack (Free)](https://dailysounds.itch.io/free-game-sound-effects-pack) koleksiyonunda yer almaktadır.

Ses efektleri zıplama, elmas ve anahtar toplama, menü etkileşimleri, bölüm geçişleri ve oyun içi olaylarda kullanılmıştır.

**gdfxr** · Haoyu Qiu (timothyqiu) · MIT License

Başlangıç projesinin ses efektleriyle ilgili kredilerinde gdfxr ses efekti üretim aracı da yer almaktadır.

[Başlangıç kredileri](https://github.com/AdilDevStuff/2D-Platformer-Starter-Kit#credits) · [gdfxr](https://store.godotengine.org/asset/timothyqiu/gdfxr/)

## Bölüm geçiş videoları

Tüm dosyalar `Videos/` altındadır. Oyunda en-boy oranı korunarak ekranı dolduracak şekilde gösterilir. Dokuz OGV dosyasının tamamı Theora görüntü akışı içerir.

Bölüm geçiş videoları proje geliştiricisi tarafından PowerPoint'te hazırlanmış ve Godot içerisinde kullanılmak üzere OGV biçimine dönüştürülmüştür.

| Geçiş | OGV dosyası |
|---|---|
| 1 → 2 | `BÖLÜM-2_YE-GEÇMEYİ-BAŞARDIN_.ogv` |
| 2 → 3 | `BÖLÜM-3_E-GEÇMEYİ-BAŞARDIN_.ogv` |
| 3 → 4 | `BÖLÜM-4_E-GEÇMEYİ-BAŞARDIN_.ogv` |
| 4 → 5 | `level_05.ogv` |
| 5 → 6 | `level_06.ogv` |
| 6 → 7 | `level_07.ogv` |
| 7 → 8 | `level_08.ogv` |
| 8 → 9 | `level_09.ogv` |
| 9 → 10 | `FİNAL-BÖLÜMÜNE-GEÇMEYİ-BAŞARDIN_.ogv` |

## Vize ve final kapsamı

Vize projesinde Starter Kit, Kenney New Platformer Pack, Daily Sounds Game Starter Sound Pack (Free), ders içerikleri ve yapay zekâ desteğinden yararlanılmıştır.

Final projesinde mevcut kaynaklara ek olarak Simplified Platformer Pack, Carefree ve DynaPuff kullanımı belgelenmiştir.

Ders içerikleri ve ChatGPT/OpenAI Codex desteği kodlama, geliştirme, hata giderme ve teknik denetim süreçlerini kapsamaktadır.

Dört vize geçişi ve beş final geçişi, proje geliştiricisinin PowerPoint'te hazırlayıp OGV biçimine dönüştürdüğü proje içerikleridir.

## Kullanılan dosyalar ve kaynakları

| Dosya veya grup | Kaynak ve kullanım |
|---|---|
| `DS_Game_Platformer_Jump_01.wav` | Daily Sounds, Arcade & UI Essentials. Zıplama, yay ve menü seçimi. |
| `DS_Game_Retro_Coin_Collect_01.wav` | Daily Sounds, Arcade & UI Essentials. Elmas ve anahtar toplama. |
| `DS_UI_Clear_Bell_Ding_01.wav` | Daily Sounds, Arcade & UI Essentials. Bölüm sonu, checkpoint, meşale ve sinematik. |
| `DS_UI_Tiny_Click_01.wav` | Daily Sounds, Arcade & UI Essentials. Menü ve sinematik düğmeleri. |
| `DS_SciFi_Laser_Zap_01.wav` | Daily Sounds, Sci-Fi Tech & Blasters. Bomba patlaması. |
| `Assets/Sound/FX/hurt.wav` | Starter Kit. Oyuncunun ölüm sesi. |
| `Assets/Textures/CloudTexture.png` | Starter Kit. Oyuncu parçacık dokusu. |
| `Assets/Textures/star_07.png` | Starter Kit. Yıldız, elmas ve anahtar parıltısı. |
| `extensions/how_to_play.tscn` | Sayfalı ve animasyonlu öğretici. İki tileset atlası, Poto ve salyangoz görselleri, DynaPuff ve kasaba katmanları kullanılır. |
| `extensions/story_opening.tscn`, `extensions/story_return.tscn` | Godot içinde oluşturulan sinematikler. Kasaba katmanları, Poto, kapı sahnesi, atlaslar, DynaPuff ve Daily Sounds efektleri kullanılır. |

Tablodaki beş `DS_*.wav` dosyasının tam dizini `Assets/Sound/FX/` şeklindedir.

[Starter Kit kaynak deposu](https://github.com/AdilDevStuff/2D-Platformer-Starter-Kit)