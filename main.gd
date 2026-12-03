extends Control

@onready var kategori_label: Label = $AnaDuzen/UstBar/KategoriLabel
@onready var kelime_listesi: VBoxContainer = $AnaDuzen/KelimeAlani/KelimeListesi
@onready var ipucu_label: Label = $AnaDuzen/IpucuBar/IpucuLabel
@onready var klavye_alani: VBoxContainer = $AnaDuzen/KlavyeAlani

var bolumler: Array = []
var aktif_bolum_index: int = 0
var aktif_satir: int = 0
var aktif_sutun: int = 0
var satir_verileri: Array = []

# Ekonomi ve İstatistikler
var ipucu_hakki: int = 5
var kullanilan_ipucu: int = 0
var toplam_oyun_suresi: float = 0.0 # Saniye cinsinden
var muzik_acik: bool = true

# UI ve Ses Bileşenleri
var joker_btn: Button
var menu_btn: Button
var muzik_calar: AudioStreamPlayer
var muzik_listesi: Array[AudioStream] = []
var mevcut_muzik_index: int = 0
var giris_paneli: Control
var basla_btn: Button
var ayarlar_paneli: PanelContainer
var muzik_toggle_btn: Button
var sonraki_sarki_btn: Button
var stat_ipucu_label: Label
var stat_sure_label: Label

# Stiller
var stil_kutu_normal: StyleBoxFlat
var stil_kutu_secili: StyleBoxFlat
var stil_kutu_zincir: StyleBoxFlat
var stil_kutu_dogru: StyleBoxFlat
var stil_klavye_tus: StyleBoxFlat
var stil_klavye_sil: StyleBoxFlat

const KAYIT_YOLU = "user://ilerleme.cfg"
var kayit_sayaci: float = 0.0

const KLAVYE_SATIRLARI = [
	["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "Ğ", "Ü"],
	["A", "S", "D", "F", "G", "H", "J", "K", "L", "Ş", "İ"],
	["Z", "X", "C", "V", "B", "N", "M", "Ö", "Ç", "SİL"]
]

func _ready() -> void:
	randomize()
	var ekran = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	position = Vector2.ZERO
	size = ekran
	
	var arka_plan = ColorRect.new()
	arka_plan.color = Color("F5EFE6")
	arka_plan.set_anchors_preset(Control.PRESET_FULL_RECT)
	arka_plan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(arka_plan)
	move_child(arka_plan, 0)
	
	stilleri_hazirla()
	
	var ana_duzen: VBoxContainer = $AnaDuzen
	ana_duzen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ana_duzen.position = Vector2(16, 16)
	ana_duzen.size = Vector2(ekran.x - 32, ekran.y - 32)
	ana_duzen.add_theme_constant_override("separation", 12)

	var ust_h = 84.0
	var ipucu_h = 104.0
	var klavye_h = 250.0
	var orta_h = ana_duzen.size.y - (ust_h + ipucu_h + klavye_h + 36.0)

	var ust_bar: PanelContainer = $AnaDuzen/UstBar
	ust_bar.custom_minimum_size = Vector2(0, ust_h)
	ust_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ust_bar.add_theme_stylebox_override("panel", _panel_stili(Color("2C3E50"), 14))
	
	var ust_hbox = HBoxContainer.new()
	ust_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	ust_hbox.add_theme_constant_override("separation", 10)
	
	# Menüye Dön Butonu
	menu_btn = Button.new()
	menu_btn.text = "☰"
	menu_btn.focus_mode = Control.FOCUS_NONE
	menu_btn.custom_minimum_size = Vector2(54, 54)
	menu_btn.add_theme_font_size_override("font_size", 24)
	menu_btn.add_theme_color_override("font_color", Color("FFFFFF"))
	menu_btn.add_theme_stylebox_override("normal", _panel_stili(Color("34495E"), 10))
	menu_btn.add_theme_stylebox_override("hover", _panel_stili(Color("415B76"), 10))
	menu_btn.add_theme_stylebox_override("pressed", _panel_stili(Color("22313F"), 10))
	menu_btn.pressed.connect(ana_menuyu_ac)
	ust_hbox.add_child(menu_btn)
	
	kategori_label.reparent(ust_hbox)
	ust_bar.add_child(ust_hbox)
	
	kategori_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kategori_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	kategori_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	kategori_label.add_theme_font_size_override("font_size", 22)
	kategori_label.add_theme_color_override("font_color", Color("FFFFFF"))
	
	joker_btn = Button.new()
	joker_btn.focus_mode = Control.FOCUS_NONE
	joker_btn.custom_minimum_size = Vector2(145, 54)
	joker_btn.add_theme_font_size_override("font_size", 20)
	joker_btn.add_theme_color_override("font_color", Color("2C3E50"))
	joker_btn.add_theme_stylebox_override("normal", _panel_stili(Color("F1C40F"), 10))
	joker_btn.add_theme_stylebox_override("hover", _panel_stili(Color("F39C12"), 10))
	joker_btn.add_theme_stylebox_override("pressed", _panel_stili(Color("D68910"), 10))
	joker_btn.pressed.connect(_on_joker_basildi)
	ust_hbox.add_child(joker_btn)

	var kelime_alani: ScrollContainer = $AnaDuzen/KelimeAlani
	kelime_alani.custom_minimum_size = Vector2(0, orta_h)
	kelime_alani.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kelime_alani.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kelime_alani.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kelime_alani.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	kelime_listesi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kelime_listesi.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kelime_listesi.alignment = BoxContainer.ALIGNMENT_CENTER
	kelime_listesi.add_theme_constant_override("separation", 8)

	var ipucu_bar: PanelContainer = $AnaDuzen/IpucuBar
	ipucu_bar.custom_minimum_size = Vector2(0, ipucu_h)
	ipucu_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ipucu_bar.add_theme_stylebox_override("panel", _panel_stili(Color("34495E"), 14))
	
	ipucu_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ipucu_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ipucu_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ipucu_label.add_theme_font_size_override("font_size", 22)
	ipucu_label.add_theme_color_override("font_color", Color("ECF0F1"))

	klavye_alani.custom_minimum_size = Vector2(0, klavye_h)
	klavye_alani.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	klavye_alani.add_theme_constant_override("separation", 6)

	verileri_yukle()
	ilerlemeyi_yukle()
	muzik_kurulumu()
	joker_guncelle()
	klavye_olustur()
	bolumu_yukle(aktif_bolum_index)
	
	giris_ekrani_olustur(ekran)
	ayarlar_ekrani_olustur(ekran)
	ana_menuyu_ac()

func _process(delta: float) -> void:
	toplam_oyun_suresi += delta
	kayit_sayaci += delta
	if kayit_sayaci >= 15.0:
		kayit_sayaci = 0.0
		ilerlemeyi_kaydet()
	if ayarlar_paneli and ayarlar_paneli.visible:
		istatistikleri_guncelle()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		ilerlemeyi_kaydet()

func muzik_kurulumu() -> void:
	muzik_calar = AudioStreamPlayer.new()
	muzik_calar.bus = "Master"
	muzik_calar.volume_db = -4.0
	add_child(muzik_calar)
	muzik_calar.finished.connect(sonraki_muzige_gec)
	
	muzik_listesi.clear()
	for i in range(1, 13):
		var aday_yollar = [
			"res://muzikler/muzik%d.mp3" % i,
			"res://muzikler/muzik%d.ogg" % i,
			"res://muzik%d.mp3" % i
		]
		for yol in aday_yollar:
			if ResourceLoader.exists(yol):
				var stream = load(yol)
				if stream:
					if stream is AudioStreamMP3 or stream is AudioStreamOggVorbis:
						stream.loop = false
					muzik_listesi.append(stream)
					break
					
	if muzik_listesi.size() > 0:
		muzik_listesi.shuffle()
		mevcut_muzik_index = 0
		muzik_calar.stream = muzik_listesi[mevcut_muzik_index]
		
	muzik_durumu_uygula()

func sonraki_muzige_gec() -> void:
	if muzik_listesi.is_empty() or not muzik_calar:
		return
	mevcut_muzik_index += 1
	if mevcut_muzik_index >= muzik_listesi.size():
		muzik_listesi.shuffle()
		mevcut_muzik_index = 0
	muzik_calar.stream = muzik_listesi[mevcut_muzik_index]
	if muzik_acik:
		muzik_calar.play()

func muzik_durumu_uygula() -> void:
	if muzik_calar and muzik_calar.stream:
		if muzik_acik:
			if not muzik_calar.playing:
				muzik_calar.play()
		else:
			muzik_calar.stop()
	if muzik_toggle_btn:
		muzik_toggle_btn.text = "Müzik: AÇIK" if muzik_acik else "Müzik: KAPALI"
		var renk = Color("27AE60") if muzik_acik else Color("7F8C8D")
		muzik_toggle_btn.add_theme_stylebox_override("normal", _panel_stili(renk, 12))
		muzik_toggle_btn.add_theme_stylebox_override("hover", _panel_stili(renk, 12))
		muzik_toggle_btn.add_theme_stylebox_override("pressed", _panel_stili(renk, 12))
	if sonraki_sarki_btn:
		sonraki_sarki_btn.disabled = (not muzik_acik) or muzik_listesi.size() <= 1

func giris_ekrani_olustur(ekran: Vector2) -> void:
	giris_paneli = Control.new()
	giris_paneli.set_anchors_preset(Control.PRESET_TOP_LEFT)
	giris_paneli.position = Vector2.ZERO
	giris_paneli.size = ekran
	add_child(giris_paneli)
	
	var bg_renk = ColorRect.new()
	bg_renk.color = Color("F5EFE6")
	bg_renk.position = Vector2.ZERO
	bg_renk.size = ekran
	giris_paneli.add_child(bg_renk)
	
	# Logo Kutucukları ("KELİME" ve kaydırılmış "OYUNU")
	var logo_alani = VBoxContainer.new()
	logo_alani.position = Vector2(0, ekran.y * 0.30)
	logo_alani.size = Vector2(ekran.x, 220)
	logo_alani.alignment = BoxContainer.ALIGNMENT_CENTER
	logo_alani.add_theme_constant_override("separation", 18)
	giris_paneli.add_child(logo_alani)
	
	var kutu_boyut = 68.0
	var ara_bosluk = 10.0
	var logo_kutu_stili = _kutu_stili(Color("FFFFFF"), Color("D5D8DC"), 12, 2)
	
	# 1. Satır: K E L İ M E (Sola kaydırılmış)
	var satir1 = HBoxContainer.new()
	satir1.alignment = BoxContainer.ALIGNMENT_CENTER
	satir1.add_theme_constant_override("separation", int(ara_bosluk))
	logo_alani.add_child(satir1)
	
	for harf in ["K", "E", "L", "İ", "M", "E"]:
		satir1.add_child(_logo_kutusu_olustur(harf, kutu_boyut, logo_kutu_stili))
	var sag_bosluk = Control.new()
	sag_bosluk.custom_minimum_size = Vector2(kutu_boyut + ara_bosluk, kutu_boyut)
	satir1.add_child(sag_bosluk)
	
	# 2. Satır: O Y U N U (Sağa kaydırılmış)
	var satir2 = HBoxContainer.new()
	satir2.alignment = BoxContainer.ALIGNMENT_CENTER
	satir2.add_theme_constant_override("separation", int(ara_bosluk))
	logo_alani.add_child(satir2)
	
	var sol_bosluk = Control.new()
	sol_bosluk.custom_minimum_size = Vector2((kutu_boyut + ara_bosluk) * 2.0, kutu_boyut)
	satir2.add_child(sol_bosluk)
	for harf in ["O", "Y", "U", "N", "U"]:
		satir2.add_child(_logo_kutusu_olustur(harf, kutu_boyut, logo_kutu_stili))
	
	# Alt Kısım: Butonlar ve Yapımcı İmzası
	var alt_alan = VBoxContainer.new()
	alt_alan.position = Vector2(0, ekran.y * 0.62)
	alt_alan.size = Vector2(ekran.x, ekran.y * 0.35)
	alt_alan.alignment = BoxContainer.ALIGNMENT_CENTER
	alt_alan.add_theme_constant_override("separation", 20)
	giris_paneli.add_child(alt_alan)
	
	basla_btn = Button.new()
	basla_btn.focus_mode = Control.FOCUS_NONE
	basla_btn.custom_minimum_size = Vector2(360, 76)
	basla_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	basla_btn.add_theme_font_size_override("font_size", 26)
	basla_btn.add_theme_color_override("font_color", Color("FFFFFF"))
	basla_btn.add_theme_stylebox_override("normal", _panel_stili(Color("27AE60"), 16))
	basla_btn.add_theme_stylebox_override("hover", _panel_stili(Color("2ECC71"), 16))
	basla_btn.add_theme_stylebox_override("pressed", _panel_stili(Color("1E8449"), 16))
	basla_btn.pressed.connect(func():
		giris_paneli.visible = false
	)
	alt_alan.add_child(basla_btn)
	
	var ayarlar_btn = Button.new()
	ayarlar_btn.text = "Ayarlar ve İstatistikler"
	ayarlar_btn.focus_mode = Control.FOCUS_NONE
	ayarlar_btn.custom_minimum_size = Vector2(360, 68)
	ayarlar_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ayarlar_btn.add_theme_font_size_override("font_size", 22)
	ayarlar_btn.add_theme_color_override("font_color", Color("FFFFFF"))
	ayarlar_btn.add_theme_stylebox_override("normal", _panel_stili(Color("34495E"), 16))
	ayarlar_btn.add_theme_stylebox_override("hover", _panel_stili(Color("415B76"), 16))
	ayarlar_btn.add_theme_stylebox_override("pressed", _panel_stili(Color("22313F"), 16))
	ayarlar_btn.pressed.connect(func():
		istatistikleri_guncelle()
		ayarlar_paneli.visible = true
	)
	alt_alan.add_child(ayarlar_btn)
	
	var bosluk = Control.new()
	bosluk.custom_minimum_size = Vector2(0, 12)
	alt_alan.add_child(bosluk)
	
	var imza_label = Label.new()
	imza_label.text = "Made by Gürkan Yiğit Günay"
	imza_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	imza_label.add_theme_font_size_override("font_size", 20)
	imza_label.add_theme_color_override("font_color", Color("5D6D7E"))
	alt_alan.add_child(imza_label)

func _logo_kutusu_olustur(harf: String, boyut: float, stil: StyleBoxFlat) -> PanelContainer:
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(boyut, boyut)
	panel.add_theme_stylebox_override("panel", stil)
	
	var lbl = Label.new()
	lbl.text = harf
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 34)
	lbl.add_theme_color_override("font_color", Color("2C3E50"))
	panel.add_child(lbl)
	return panel

func ayarlar_ekrani_olustur(ekran: Vector2) -> void:
	ayarlar_paneli = PanelContainer.new()
	ayarlar_paneli.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ayarlar_paneli.position = Vector2.ZERO
	ayarlar_paneli.size = ekran
	ayarlar_paneli.visible = false
	ayarlar_paneli.add_theme_stylebox_override("panel", _panel_stili(Color(0.1, 0.12, 0.15, 0.85), 0))
	add_child(ayarlar_paneli)
	
	var kart = PanelContainer.new()
	kart.custom_minimum_size = Vector2(560, 560)
	kart.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	kart.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	kart.add_theme_stylebox_override("panel", _panel_stili(Color("FFFFFF"), 20))
	ayarlar_paneli.add_child(kart)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 18)
	kart.add_child(vbox)
	
	var baslik = Label.new()
	baslik.text = "Ayarlar ve İstatistikler"
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	baslik.add_theme_font_size_override("font_size", 30)
	baslik.add_theme_color_override("font_color", Color("2C3E50"))
	vbox.add_child(baslik)
	
	muzik_toggle_btn = Button.new()
	muzik_toggle_btn.focus_mode = Control.FOCUS_NONE
	muzik_toggle_btn.custom_minimum_size = Vector2(360, 62)
	muzik_toggle_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	muzik_toggle_btn.add_theme_font_size_override("font_size", 22)
	muzik_toggle_btn.add_theme_color_override("font_color", Color("FFFFFF"))
	muzik_toggle_btn.pressed.connect(func():
		muzik_acik = not muzik_acik
		muzik_durumu_uygula()
		ilerlemeyi_kaydet()
	)
	vbox.add_child(muzik_toggle_btn)
	
	sonraki_sarki_btn = Button.new()
	sonraki_sarki_btn.text = "Sonraki Şarkıya Geç ⏭"
	sonraki_sarki_btn.focus_mode = Control.FOCUS_NONE
	sonraki_sarki_btn.custom_minimum_size = Vector2(360, 56)
	sonraki_sarki_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sonraki_sarki_btn.add_theme_font_size_override("font_size", 20)
	sonraki_sarki_btn.add_theme_color_override("font_color", Color("FFFFFF"))
	sonraki_sarki_btn.add_theme_stylebox_override("normal", _panel_stili(Color("2980B9"), 12))
	sonraki_sarki_btn.add_theme_stylebox_override("hover", _panel_stili(Color("3498DB"), 12))
	sonraki_sarki_btn.add_theme_stylebox_override("pressed", _panel_stili(Color("1F618D"), 12))
	sonraki_sarki_btn.pressed.connect(sonraki_muzige_gec)
	vbox.add_child(sonraki_sarki_btn)
	
	muzik_durumu_uygula()
	
	stat_ipucu_label = Label.new()
	stat_ipucu_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stat_ipucu_label.add_theme_font_size_override("font_size", 22)
	stat_ipucu_label.add_theme_color_override("font_color", Color("34495E"))
	vbox.add_child(stat_ipucu_label)
	
	stat_sure_label = Label.new()
	stat_sure_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stat_sure_label.add_theme_font_size_override("font_size", 22)
	stat_sure_label.add_theme_color_override("font_color", Color("34495E"))
	vbox.add_child(stat_sure_label)
	
	var kapat_btn = Button.new()
	kapat_btn.text = "Kapat"
	kapat_btn.focus_mode = Control.FOCUS_NONE
	kapat_btn.custom_minimum_size = Vector2(260, 60)
	kapat_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	kapat_btn.add_theme_font_size_override("font_size", 22)
	kapat_btn.add_theme_color_override("font_color", Color("FFFFFF"))
	kapat_btn.add_theme_stylebox_override("normal", _panel_stili(Color("E67E22"), 14))
	kapat_btn.add_theme_stylebox_override("hover", _panel_stili(Color("D35400"), 14))
	kapat_btn.add_theme_stylebox_override("pressed", _panel_stili(Color("BA4A00"), 14))
	kapat_btn.pressed.connect(func():
		ayarlar_paneli.visible = false
	)
	vbox.add_child(kapat_btn)

func ana_menuyu_ac() -> void:
	if basla_btn:
		var gosterilen_bolum = min(aktif_bolum_index + 1, bolumler.size())
		if aktif_bolum_index == 0 and toplam_oyun_suresi < 5.0:
			basla_btn.text = "Oyuna Başla"
		else:
			basla_btn.text = "Devam Et (" + str(gosterilen_bolum) + ". Bölüm)"
	if giris_paneli:
		giris_paneli.visible = true

func istatistikleri_guncelle() -> void:
	if stat_ipucu_label:
		stat_ipucu_label.text = "Kullanılan İpucu: " + str(kullanilan_ipucu) + " Adet"
	if stat_sure_label:
		var toplam_dakika = int(toplam_oyun_suresi / 60.0)
		var saat = int(toplam_dakika / 60.0)
		var dakika = toplam_dakika % 60
		stat_sure_label.text = "Oyunda Geçen Süre: " + str(saat) + " Saat " + str(dakika) + " Dakika"

func stilleri_hazirla() -> void:
	stil_kutu_normal = _kutu_stili(Color("FFFFFF"), Color("BDC3C7"), 10)
	stil_kutu_secili = _kutu_stili(Color("FFF8DC"), Color("E67E22"), 10, 3)
	stil_kutu_zincir = _kutu_stili(Color("FEF5E7"), Color("F39C12"), 10, 2)
	stil_kutu_dogru = _kutu_stili(Color("27AE60"), Color("1E8449"), 10)
	stil_klavye_tus = _kutu_stili(Color("FFFFFF"), Color("BDC3C7"), 8)
	stil_klavye_sil = _kutu_stili(Color("E74C3C"), Color("C0392B"), 8)

func _kutu_stili(bg: Color, border: Color, radius: int, border_w: int = 2) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.shadow_color = Color(0, 0, 0, 0.08)
	s.shadow_size = 2
	s.shadow_offset = Vector2(0, 2)
	return s

func _panel_stili(bg: Color, radius: int) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func maks_acik_harf_kotasi(cevap: String) -> int:
	var saf_uzunluk = cevap.replace(" ", "").length()
	# 2 ve 3 harfli kelimelere başka sorular çözüldüğünde otomatik harf açılmaz
	if saf_uzunluk <= 3:
		return 0
	elif saf_uzunluk <= 6:
		return 2
	elif saf_uzunluk <= 8:
		return 3
	else:
		return 4

func satirdaki_acilan_harf_sayisi(veri: Dictionary) -> int:
	return veri["zincir"].size()

func verileri_yukle() -> void:
	var dosya = FileAccess.open("res://data/bolumler.json", FileAccess.READ)
	if dosya:
		var json = JSON.new()
		if json.parse(dosya.get_as_text()) == OK:
			bolumler = json.data

func ilerlemeyi_kaydet() -> void:
	var cfg = ConfigFile.new()
	cfg.set_value("oyun", "bolum", aktif_bolum_index)
	cfg.set_value("oyun", "joker", ipucu_hakki)
	cfg.set_value("oyun", "kullanilan_ipucu", kullanilan_ipucu)
	cfg.set_value("oyun", "toplam_sure", toplam_oyun_suresi)
	cfg.set_value("ayarlar", "muzik_acik", muzik_acik)
	cfg.save(KAYIT_YOLU)

func ilerlemeyi_yukle() -> void:
	var cfg = ConfigFile.new()
	if cfg.load(KAYIT_YOLU) == OK:
		aktif_bolum_index = cfg.get_value("oyun", "bolum", 0)
		ipucu_hakki = cfg.get_value("oyun", "joker", 5)
		kullanilan_ipucu = cfg.get_value("oyun", "kullanilan_ipucu", 0)
		toplam_oyun_suresi = cfg.get_value("oyun", "toplam_sure", 0.0)
		muzik_acik = cfg.get_value("ayarlar", "muzik_acik", true)

func joker_guncelle() -> void:
	if joker_btn:
		joker_btn.text = "İpucu (" + str(ipucu_hakki) + ")"
		joker_btn.disabled = ipucu_hakki <= 0

func _on_joker_basildi() -> void:
	if ipucu_hakki <= 0 or satir_verileri.is_empty():
		return
	var veri = satir_verileri[aktif_satir]
	if veri["tamamlandi"]:
		return
	
	var hedef_idx = -1
	if not (aktif_sutun in veri["kilitli"]) and veri["kutular"][aktif_sutun].text != veri["cevap"][aktif_sutun]:
		hedef_idx = aktif_sutun
	else:
		var kapali_indeksler: Array = []
		for i in range(veri["cevap"].length()):
			if not (i in veri["kilitli"]) and veri["kutular"][i].text != veri["cevap"][i]:
				kapali_indeksler.append(i)
		if kapali_indeksler.is_empty():
			return
		kapali_indeksler.shuffle()
		hedef_idx = kapali_indeksler[0]
		
	var dogru_harf = veri["cevap"][hedef_idx]
	veri["harfler"][hedef_idx] = dogru_harf
	veri["kutular"][hedef_idx].text = dogru_harf
	veri["kilitli"].append(hedef_idx)
	veri["zincir"].append(hedef_idx)
	
	ipucu_hakki -= 1
	kullanilan_ipucu += 1
	joker_guncelle()
	ilerlemeyi_kaydet()
	satir_kontrol_et(aktif_satir)
	gorunumu_guncelle()

func klavye_olustur() -> void:
	for cocuk in klavye_alani.get_children():
		cocuk.queue_free()
		
	for satir in KLAVYE_SATIRLARI:
		var hbox = HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hbox.add_theme_constant_override("separation", 5)
		klavye_alani.add_child(hbox)
		
		for tus in satir:
			var btn = Button.new()
			btn.text = tus
			btn.focus_mode = Control.FOCUS_NONE
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
			btn.add_theme_font_size_override("font_size", 24 if tus != "SİL" else 18)
			if tus == "SİL":
				btn.add_theme_stylebox_override("normal", stil_klavye_sil)
				btn.add_theme_stylebox_override("hover", stil_klavye_sil)
				btn.add_theme_stylebox_override("pressed", stil_klavye_sil)
				btn.add_theme_color_override("font_color", Color("FFFFFF"))
			else:
				btn.add_theme_stylebox_override("normal", stil_klavye_tus)
				btn.add_theme_stylebox_override("hover", stil_klavye_tus)
				btn.add_theme_stylebox_override("pressed", stil_klavye_tus)
				btn.add_theme_color_override("font_color", Color("2C3E50"))
			btn.pressed.connect(_on_tus_basildi.bind(tus))
			hbox.add_child(btn)

func bolumu_yukle(index: int) -> void:
	for cocuk in kelime_listesi.get_children():
		cocuk.queue_free()
	satir_verileri.clear()

	if index >= bolumler.size():
		kategori_label.text = str(bolumler.size()) + " / " + str(bolumler.size()) + " • Tamamlandı!"
		ipucu_label.text = "Tebrikler! Tüm bölümleri başarıyla tamamladınız!"
		var yenile_btn = Button.new()
		yenile_btn.text = "1. Bölümden Tekrar Başla"
		yenile_btn.focus_mode = Control.FOCUS_NONE
		yenile_btn.custom_minimum_size = Vector2(320, 68)
		yenile_btn.add_theme_font_size_override("font_size", 22)
		yenile_btn.add_theme_color_override("font_color", Color("FFFFFF"))
		yenile_btn.add_theme_stylebox_override("normal", _panel_stili(Color("27AE60"), 14))
		yenile_btn.add_theme_stylebox_override("hover", _panel_stili(Color("2ECC71"), 14))
		yenile_btn.add_theme_stylebox_override("pressed", _panel_stili(Color("1E8449"), 14))
		yenile_btn.pressed.connect(func():
			ipucu_hakki = 5
			joker_guncelle()
			bolumu_yukle(0)
		)
		kelime_listesi.add_child(yenile_btn)
		return
		
	aktif_bolum_index = index
	ilerlemeyi_kaydet()
	var bolum = bolumler[index]
	kategori_label.text = str(int(bolum["bolum_no"])) + ". Bölüm • " + bolum["kategori"]
	
	var kelimeler = bolum["kelimeler"]
	var max_kutu_yukseklik = clamp(int(720 / max(kelimeler.size(), 5)), 44, 64)
	
	for s_idx in range(kelimeler.size()):
		var k_veri = kelimeler[s_idx]
		var cevap: String = k_veri["cevap"]
		var ipucu: String = k_veri["ipucu"]
		var kota = maks_acik_harf_kotasi(cevap)
		
		var hbox = HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		hbox.add_theme_constant_override("separation", 5)
		kelime_listesi.add_child(hbox)
		
		var kutular: Array = []
		var kilitli_indeksler: Array = []
		var zincir_indeksler: Array = []
		var mevcut_harfler: Array = []
		
		var bosluk_sayisi = cevap.count(" ")
		var harf_sayisi = cevap.length() - bosluk_sayisi
		var kullanilabilir_genislik = 640.0 - (bosluk_sayisi * 12.0) - ((cevap.length() - 1) * 5.0)
		var genislik_limit = clamp(int(kullanilabilir_genislik / max(harf_sayisi, 5)), 24, 64)
		var kutu_boyutu = min(genislik_limit, max_kutu_yukseklik)
		
		for h_idx in range(cevap.length()):
			var karakter = cevap[h_idx]
			if karakter == " ":
				var bosluk = Control.new()
				bosluk.custom_minimum_size = Vector2(12, kutu_boyutu)
				hbox.add_child(bosluk)
				kutular.append(null)
				mevcut_harfler.append(" ")
				kilitli_indeksler.append(h_idx)
				continue
				
			var btn = Button.new()
			btn.focus_mode = Control.FOCUS_NONE
			btn.custom_minimum_size = Vector2(kutu_boyutu, kutu_boyutu)
			btn.add_theme_font_size_override("font_size", int(kutu_boyutu * 0.52))
			btn.text = ""
			mevcut_harfler.append("")
				
			btn.pressed.connect(_on_kutu_secildi.bind(s_idx, h_idx))
			hbox.add_child(btn)
			kutular.append(btn)
			
		satir_verileri.append({
			"cevap": cevap,
			"ipucu": ipucu,
			"kutular": kutular,
			"kilitli": kilitli_indeksler,
			"zincir": zincir_indeksler,
			"harfler": mevcut_harfler,
			"kota": kota,
			"tamamlandi": false
		})
		
	satir_sec(0)

func zincirleme_harf_aktar(cozulen_idx: int) -> void:
	var cozulen_cevap: String = satir_verileri[cozulen_idx]["cevap"]
	var kullanilan_kaynak_harfler: Array = []
	
	for i in range(cozulen_cevap.length()):
		var ch = cozulen_cevap[i]
		if ch != " " and not (ch in kullanilan_kaynak_harfler):
			kullanilan_kaynak_harfler.append(ch)
			
	for hedef_s in range(satir_verileri.size()):
		if hedef_s == cozulen_idx:
			continue
		var hedef_veri = satir_verileri[hedef_s]
		if hedef_veri["tamamlandi"]:
			continue
		
		# 2 ve 3 harfli kelimeleri zincirleme harf açılımından hariç tut
		var hedef_harf_sayisi = hedef_veri["cevap"].replace(" ", "").length()
		if hedef_harf_sayisi <= 3 or hedef_veri["kota"] <= 0:
			continue
			
		if satirdaki_acilan_harf_sayisi(hedef_veri) >= hedef_veri["kota"]:
			continue
			
		for ch in kullanilan_kaynak_harfler:
			if satirdaki_acilan_harf_sayisi(hedef_veri) >= hedef_veri["kota"]:
				break
			for h_idx in range(hedef_veri["cevap"].length()):
				if hedef_veri["cevap"][h_idx] == ch and not (h_idx in hedef_veri["kilitli"]):
					hedef_veri["harfler"][h_idx] = ch
					hedef_veri["kutular"][h_idx].text = ch
					hedef_veri["kilitli"].append(h_idx)
					hedef_veri["zincir"].append(h_idx)
					break

func satir_sec(s_idx: int) -> void:
	aktif_satir = s_idx
	ipucu_label.text = satir_verileri[s_idx]["ipucu"]
	var veri = satir_verileri[s_idx]
	for i in range(veri["cevap"].length()):
		if not (i in veri["kilitli"]) and veri["kutular"][i].text == "":
			aktif_sutun = i
			gorunumu_guncelle()
			return
	for i in range(veri["cevap"].length()):
		if not (i in veri["kilitli"]):
			aktif_sutun = i
			break
	gorunumu_guncelle()

func _on_kutu_secildi(s_idx: int, h_idx: int) -> void:
	if satir_verileri[s_idx]["tamamlandi"]:
		return
	aktif_satir = s_idx
	ipucu_label.text = satir_verileri[s_idx]["ipucu"]
	if not (h_idx in satir_verileri[s_idx]["kilitli"]):
		aktif_sutun = h_idx
	gorunumu_guncelle()

func _on_tus_basildi(tus: String) -> void:
	if giris_paneli.visible or ayarlar_paneli.visible:
		return
	var veri = satir_verileri[aktif_satir]
	if veri["tamamlandi"]:
		return
		
	if tus == "SİL":
		if not (aktif_sutun in veri["kilitli"]):
			veri["harfler"][aktif_sutun] = ""
			veri["kutular"][aktif_sutun].text = ""
		for i in range(aktif_sutun - 1, -1, -1):
			if not (i in veri["kilitli"]):
				aktif_sutun = i
				break
	else:
		if not (aktif_sutun in veri["kilitli"]):
			veri["harfler"][aktif_sutun] = tus
			veri["kutular"][aktif_sutun].text = tus
			
		satir_kontrol_et(aktif_satir)
		
		if not veri["tamamlandi"]:
			for i in range(aktif_sutun + 1, veri["cevap"].length()):
				if not (i in veri["kilitli"]) and veri["kutular"][i].text == "":
					aktif_sutun = i
					break
					
	gorunumu_guncelle()

func satir_kontrol_et(s_idx: int) -> void:
	var veri = satir_verileri[s_idx]
	if veri["tamamlandi"]:
		return
		
	var yazilan = ""
	for i in range(veri["cevap"].length()):
		if veri["cevap"][i] == " ":
			yazilan += " "
		else:
			var kutu: Button = veri["kutular"][i]
			if kutu.text == "":
				return
			yazilan += kutu.text
			
	if yazilan == veri["cevap"]:
		veri["tamamlandi"] = true
		for i in range(veri["kutular"].size()):
			var kutu = veri["kutular"][i]
			if kutu != null:
				kutu.add_theme_stylebox_override("normal", stil_kutu_dogru)
				kutu.add_theme_stylebox_override("hover", stil_kutu_dogru)
				kutu.add_theme_stylebox_override("pressed", stil_kutu_dogru)
				kutu.add_theme_color_override("font_color", Color("FFFFFF"))
		
		zincirleme_harf_aktar(s_idx)
		gorunumu_guncelle()
		
		for sonraki in range(satir_verileri.size()):
			if not satir_verileri[sonraki]["tamamlandi"]:
				satir_sec(sonraki)
				return
				
		ipucu_hakki += 2
		joker_guncelle()
		await get_tree().create_timer(1.0).timeout
		bolumu_yukle(aktif_bolum_index + 1)

func gorunumu_guncelle() -> void:
	for s_idx in range(satir_verileri.size()):
		var veri = satir_verileri[s_idx]
		if veri["tamamlandi"]:
			continue
		for h_idx in range(veri["kutular"].size()):
			var kutu: Button = veri["kutular"][h_idx]
			if kutu == null:
				continue
			if s_idx == aktif_satir and h_idx == aktif_sutun:
				kutu.add_theme_stylebox_override("normal", stil_kutu_secili)
				kutu.add_theme_stylebox_override("hover", stil_kutu_secili)
				kutu.add_theme_stylebox_override("pressed", stil_kutu_secili)
				kutu.add_theme_color_override("font_color", Color("D35400"))
			elif h_idx in veri["zincir"]:
				kutu.add_theme_stylebox_override("normal", stil_kutu_zincir)
				kutu.add_theme_stylebox_override("hover", stil_kutu_zincir)
				kutu.add_theme_stylebox_override("pressed", stil_kutu_zincir)
				kutu.add_theme_color_override("font_color", Color("B9770E"))
			else:
				kutu.add_theme_stylebox_override("normal", stil_kutu_normal)
				kutu.add_theme_stylebox_override("hover", stil_kutu_normal)
				kutu.add_theme_stylebox_override("pressed", stil_kutu_normal)
				kutu.add_theme_color_override("font_color", Color("2C3E50"))
