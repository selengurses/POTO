extends RefCounted

# Set a positive time in seconds once the full route has been timed.
const SPEED_LIMIT_SECONDS := 0.0
const EMPTY_ROUTE_VERIFIED := false
const ATLAS = preload("res://Assets/Spritesheet/spritesheet-tiles-default.png")
const BADGES = [
	Rect2(0, 130, 64, 64), Rect2(780, 130, 64, 64), Rect2(260, 130, 64, 64),
	Rect2(65, 1105, 64, 64), Rect2(390, 130, 64, 64), Rect2(195, 195, 64, 64),
	Rect2(260, 195, 64, 64), Rect2(130, 455, 64, 64), Rect2(325, 195, 64, 64),
	Rect2(390, 195, 64, 64), Rect2(650, 325, 64, 64), Rect2(195, 455, 64, 64),
	Rect2(325, 130, 64, 64), Rect2(195, 65, 64, 64)
]
const CATEGORIES = ["Yolculuk", "Keşif", "Mekanikler", "Ustalık ve Gizli Başarımlar", "Düşmanlar", "Azim ve Dayanıklılık"]

# ID, title, editable story, gem range, star range, badge.
const ENDINGS = [
	["stranger", "Kasabanın Yabancısı", "Poto kasabanın çıkışına ulaştı. Yürüdüğü sokakların hikâyesi hâlâ biraz yabancıydı.", 0,15,0,11,0],
	["quiet", "Sessiz Yolcu", "Poto, kasaba sessizleştiğinde görünen yıldızları takip etti. Yolculuğundan geriye saklamak istediği birkaç sessiz an kaldı.", 0,15,12,23,1],
	["tracks", "Kayıp İzler", "Poto, elmasların bıraktığı izleri bir süre takip etti. Son iz, bir gün yeniden bakmak isteyeceği bir sokağa sapıyordu.", 16,30,0,11,2],
	["paths", "Gizli Patikalar", "Yıldızlar, Poto'ya evlerin arasından geçen küçük patikaları gösterdi. Dönüş yolunda bildiği kasabayı yeni bir gözle gördü.", 16,30,12,23,3],
	["roads", "Keşfedilmemiş Yollar", "Poto kasabadaki yolculuğunu tamamladı. Geçtiği sokakların ardında düşündüğünden çok daha fazla sır saklıydı.", 31,40,0,11,4],
	["passages", "Unutulmuş Geçitler", "Poto, ışığın taşların üzerine düştüğü yerlerde unutulmuş geçitler buldu. Kasabanın altında da yol üstündeki kadar çok şey keşfedilebiliyordu.", 31,40,12,23,5],
	["unfinished", "Yarım Kalan Keşif", "Poto birçok yeni yer keşfetti. Bazı sokaklar ve onların sakladığı sırlar bir sonraki yolculuğu bekliyordu.", 41,48,0,11,6],
	["echoes", "Geçmişin Yankıları", "Poto'nun adımları eski tünellerde yankılandı. Yukarı döndüğünde yıldızların altında aynı sokaklar bu kez çok daha tanıdıktı.", 41,48,12,23,7],
	["last_secret", "Son Bir Sır", "Poto kasabanın neredeyse bütün sırlarını ortaya çıkardı. Sokakların birinde hâlâ keşfedilmeyi bekleyen son bir sır vardı.", 49,50,0,23,8],
	["town_secrets", "Kasabanın Sırları", "Poto saklı elmasların tamamını buldu. Bir zamanlar bilinmeyen bu sokaklarda artık evine döner gibi yürüyordu.", 51,51,0,11,9],
	["truth", "Saklı Gerçek", "Elmaslar yerde, yıldızlar yukarıda Poto'ya yol gösterdi. Kasabanın en güzel yanının, bildiğini sandığı yerlerde yeniden şaşırmak olduğunu anladı.", 51,51,12,22,10],
	["legend", "Kasabanın Efsanesi", "Poto saklı elmasların ve gizli yıldızların tamamını buldu. Bilinmeyen sokakların küçük gezgini, kasabanın efsanesine dönüştü.", 51,51,23,23,11],
]

# ID, title, description, category, condition metric, target, hidden, badge.
const ACHIEVEMENTS = [
	["first_step","İlk Adım","Level 1'i tamamla.",0,"level",1,false,1],
	["halfway","Yolun Yarısı","İlk beş bölümü tamamla.",0,"level",5,false,4],
	["first_finish","Yolculuğun Sonu","Oyunu ilk kez tamamla.",0,"finished",1,false,10],
	["five_runs","Bir Kez Daha","Oyunu toplam beş kez tamamla.",0,"finished",5,false,2],
	["six_stories","Hikâye Koleksiyoncusu","Altı farklı hikâye sonu keşfet.",0,"endings",6,false,5],
	["all_stories","Bütün Hikâyeler","On iki farklı hikâye sonu keşfet.",0,"endings",12,false,11],
	["first_gem","Parlayan Bir Şey","İlk elmasını topla.",1,"gems",1,false,5],
	["hunter","Elmas Avcısı","Bir yolculukta 25 elmasa ulaş.",1,"gems",25,false,6],
	["treasure","Kayıp Hazine","Bir yolculukta 51 elması topla.",1,"gems",51,false,9],
	["first_star","İlk Yıldız","İlk yıldızını topla.",1,"stars",1,false,11],
	["sky","Gökyüzünün Peşinde","Bir yolculukta 12 yıldıza ulaş.",1,"stars",12,false,1],
	["star_collection","Yıldız Koleksiyoncusu","Bir yolculukta 23 yıldızı topla.",1,"stars",23,false,11],
	["perfect","Kusursuz Keşif","Bir yolculukta tüm elmasları ve yıldızları topla.",1,"perfect",1,false,9],
	["first_blast","Büyük Patlama","Bombayla ilk kırılabilir engeli parçala.",2,"blast",1,false,13],
	["first_torch","Karanlığa Bir Işık","İlk meşaleni yak.",2,"torch",1,false,3],
	["first_spring","Gökyüzüne Doğru","İlk kez zıplatma yayı kullan.",2,"spring",1,false,7],
	["first_checkpoint","Güvenli Liman","İlk kontrol noktanı etkinleştir.",2,"checkpoint",1,false,1],
	["second_chance","İkinci Şans","Öldükten sonra bir kontrol noktasında doğ.",2,"checkpoint_respawn",1,false,4],
	["first_death","Her Şeyin Bir İlki Var","İlk kez öl.",3,"death",1,true,0],
	["persistence","Vazgeçmeyen Poto","Bir yolculukta en az 25 ölümle bitir.",3,"finish_deaths",25,false,8],
	["undefeated","Yenilmez Gezgin","Hiç ölmeden oyunu tamamla.",3,"zero_death",1,false,10],
	["immortal","Ölümsüz Efsane","Hiç ölmeden tüm elmas ve yıldızlarla bitir.",3,"immortal",1,true,11],
	["speed","Rüzgâr Gibi","Oyunu belirlenen süreden hızlı tamamla.",3,"speed",1,false,7],
	["bomb_death","Fazla Yaklaştın!","Bomba patlaması nedeniyle öl.",3,"bomb_death",1,true,13],
	["empty","Eli Boş Gezgin","Elmas veya yıldız almadan oyunu bitir.",3,"empty",1,true,2],
	["first_enemy","İlk Karşılaşma","İlk düşman etkisiz hâle getirildi!",4,"defeated",1,false,7],
	["enemy_hunter","Düşman Avcısı","Yolculukların boyunca 10 düşmanı etkisiz hâle getir.",4,"defeated",10,false,8],
	["master_hunter","Usta Avcı","Yolculukların boyunca 20 düşmanı etkisiz hâle getir.",4,"defeated",20,false,9],
	["town_guardian","Kasabanın Koruyucusu","Tek bir yolculukta 13 düşmanın tamamını etkisiz hâle getirerek oyunu bitir.",4,"all_enemies",1,false,10],
	["deaths_10","Yeniden Ayağa Kalk","Toplam 10 kez öldün.",5,"lifetime_deaths",10,false,0],
	["deaths_20","Pes Etmek Yok","Toplam 20 kez öldün.",5,"lifetime_deaths",20,false,1],
	["deaths_30","İnatçı Gezgin","Toplam 30 kez öldün.",5,"lifetime_deaths",30,false,2],
	["deaths_40","Düşe Kalka","Toplam 40 kez öldün.",5,"lifetime_deaths",40,false,3],
	["deaths_50","Vazgeçmek Yok","Toplam 50 kez öldün.",5,"lifetime_deaths",50,false,4],
	["deaths_100","Sonsuz Azim","Toplam 100 kez öldün.",5,"lifetime_deaths",100,false,11],
]

static func ending_for(gems: int, stars: int) -> Array:
	for row in ENDINGS:
		if gems >= row[3] and gems <= row[4] and stars >= row[5] and stars <= row[6]:
			return row
	return []

static func ending_named(id: String) -> Array:
	for row in ENDINGS:
		if row[0] == id:
			return row
	return []

static func enabled(row: Array) -> bool:
	return (row[0] != "speed" or SPEED_LIMIT_SECONDS > 0.0) and (row[0] != "empty" or EMPTY_ROUTE_VERIFIED)

static func badge(index: int) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = ATLAS
	icon.region = BADGES[index]
	icon.filter_clip = true
	return icon
