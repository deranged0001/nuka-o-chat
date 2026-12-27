class_name Abertura
extends Node3D

## A noite da nuke: todo mundo rindo na call, o chat some, silêncio, e o grupo cai na Lixeira.

signal acabou

## Longe da água e das salas, para a queda ter para onde ir.
const ALTURA := 60.0
const CORTES := 5.0
const CORTE := 0.85
const ENXURRADA := CORTES + CORTE * 13
## Quartos no andar de baixo; o resto fica em cima.
const EMBAIXO := 7
const ANDAR := 3.5
const SILENCIO := ENXURRADA + 3.6
const PUXAO := SILENCIO + 4.2
const QUEDA := PUXAO + 1.3
const FIM := QUEDA + 2.7

const GRITOS := {
	"iuri": "KKKKKK aumenta o Drain Gang aí",
	"bampa": "KKKKKKK gente, comprei uma canoa",
	"dantas": "KKKK tecnicamente isso dá processo",
	"aboema": "KKKK eu vi tudo. Eu sempre vejo",
	"junin": "KKKKK filma eu, filma eu!",
	"crusi": "KKKKK isso não cai na USP",
	"zurui": "começaram a rir sem mim?? KKKK",
	"markin": "KKKKK ATROPELEI UM CAVALO",
	"naka": "KKKKKK apostei e perdi tudo",
	"italos": "que dia horrível KKKKKK",
	"gian": "me empresta 10 reais? KKKK",
	"nico": "desenhei vocês KKKKK",
	"kaik": "tô no trabalho KKKK",
}

var _camera: Camera3D
var _chat := Chat.new()
var _tempo := 0.0
var _marcos: Array = []
var _pessoas: Array[Modelo] = []
var _mesas: Array[Node3D] = []
var _luzes: Array[OmniLight3D] = []
var _telas: Array[MeshInstance3D] = []
var _foco := -1
var _acabou := false


func _init(camera: Camera3D) -> void:
	_camera = camera


func _ready() -> void:
	position.y = ALTURA
	for i in Elenco.ORDEM.size():
		_estacao(i, Elenco.ORDEM[i])
	var camada := CanvasLayer.new()
	camada.layer = 5
	add_child(camada)
	camada.add_child(_chat)
	_chat.add_child(Enfeites.pular(pular))
	_chat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_marcos = [[0.2, func() -> void: Som.tocar("risada", -4.0)]]
	for i in Elenco.ORDEM.size():
		_marcos.append([CORTES + CORTE * i, _cortar_para.bind(i)])
	_marcos.append_array([
		[ENXURRADA, _enxurrada], [SILENCIO - 0.8, _chat.ultima], [SILENCIO, _apagar], [PUXAO, _puxar], [QUEDA, _cair], [FIM, pular]])


## Cada um no seu quarto, de frente para a câmera, com o monitor de lado para não tapar o rosto.
func _estacao(i: int, id: String) -> void:
	var cor: Color = Elenco.FICHAS[id].cor
	var em_cima := i >= EMBAIXO
	var quantos := Elenco.ORDEM.size() - EMBAIXO if em_cima else EMBAIXO
	var lado := (i - EMBAIXO if em_cima else i) - (quantos - 1) / 2.0
	var mesa := Node3D.new()
	mesa.position = Vector3(lado * 2.5, ANDAR if em_cima else 0.0, absf(lado) * 0.3)
	mesa.rotation.y = -lado * 0.09
	add_child(mesa)
	_mesas.append(mesa)
	var madeira := Formas.fixo(Color("6b4a30"))
	var escuro := Formas.fixo(Color("262235"))
	Formas.peca(mesa, Formas.caixa(Vector3(2.4, 3.4, 0.12)), Vector3(0, 1.7, -1.0), Formas.fixo(cor.darkened(0.5)))
	Formas.peca(mesa, Formas.caixa(Vector3(2.5, 0.1, 3.2)), Vector3(0, -0.05, 0.5), Formas.fixo(Color("3a2b3f")))
	Formas.peca(mesa, Formas.caixa(Vector3(0.6, 0.8, 0.04)), Vector3(-0.7, 2.15, -0.92), Formas.fixo(cor))
	Formas.peca(mesa, Formas.caixa(Vector3(0.6, 0.1, 0.55)), Vector3(0, 0.36, -0.02), escuro)
	Formas.peca(mesa, Formas.caixa(Vector3(0.6, 1.0, 0.1)), Vector3(0, 0.9, -0.36), escuro)
	Formas.peca(mesa, Formas.caixa(Vector3(2.1, 0.08, 0.75)), Vector3(0, 0.76, 0.75), madeira)
	for x: float in [-0.98, 0.98]:
		Formas.peca(mesa, Formas.caixa(Vector3(0.08, 0.76, 0.7)), Vector3(x, 0.38, 0.75), madeira)
	Formas.peca(mesa, Formas.caixa(Vector3(0.62, 0.04, 0.2)), Vector3(0, 0.82, 0.55), escuro)
	var monitor := Node3D.new()
	monitor.position = Vector3(0.72, 1.12, 0.62)
	monitor.rotation.y = PI + 0.95
	mesa.add_child(monitor)
	Formas.peca(monitor, Formas.caixa(Vector3(0.75, 0.5, 0.06)), Vector3.ZERO, escuro)
	Formas.peca(monitor, Formas.caixa(Vector3(0.1, 0.3, 0.06)), Vector3(0, -0.3, 0), escuro)
	_telas.append(Formas.peca(monitor, Formas.caixa(Vector3(0.67, 0.42, 0.02)), Vector3(0, 0, 0.04), Formas.material(cor.lightened(0.4), 1.6)))
	var luz := OmniLight3D.new()
	luz.light_color = cor.lightened(0.55)
	luz.light_energy = 1.7
	luz.omni_range = 3.4
	luz.position = Vector3(0.3, 1.9, 1.3)
	mesa.add_child(luz)
	_luzes.append(luz)
	var m := Modelo.new(id)
	m.rotation.y = PI
	m.pose = "sentado"
	m.rindo = 0.6
	mesa.add_child(m)
	m.esconder_arma()
	var escudo := m.find_child("Escudo", true, false) as Node3D
	if escudo:
		escudo.hide()
	_pessoas.append(m)


func _process(delta: float) -> void:
	if _acabou:
		return
	_tempo += delta
	while _marcos and _tempo >= _marcos[0][0]:
		(_marcos.pop_front()[1] as Callable).call()
		if _acabou:
			return
	if Input.is_action_just_pressed("pausa"):
		pular()
		return
	_chat.ritmo = 0.0 if _tempo >= SILENCIO else (0.05 if _tempo >= ENXURRADA else lerpf(0.75, 0.22, _tempo / ENXURRADA))
	if _tempo < SILENCIO:
		for luz in _luzes:
			luz.light_energy = 1.7 + randf_range(-0.25, 0.25)
	_filmar()


func _filmar() -> void:
	var olho := Vector3(0, 3.6, 13.0)
	var alvo := Vector3(0, 3.2, 0)
	if _foco >= 0:
		var m := _mesas[_foco]
		var perto := 1.0 - 0.12 * (_tempo - CORTES - CORTE * _foco)
		olho = m.transform * Vector3(-0.75, 1.55, 1.2 + 1.5 * perto)
		alvo = m.transform * Vector3(-0.1, 1.25, 0)
	elif _tempo < CORTES:
		# De lado, para a coluna do chat não tapar ninguém.
		olho = Vector3(4.0, 3.6, 18.4 - _tempo * 0.22)
		alvo.x = 4.0
	elif _tempo >= QUEDA:
		olho = Vector3(0, _pessoas[2].position.y + 2.4, 9.5)
		alvo = Vector3(0, _pessoas[2].position.y - 0.6, 0)
	elif _tempo >= SILENCIO:
		olho = Vector3(0, 3.6, 13.0 + (_tempo - SILENCIO) * 0.25)
		var tranco := maxf(0.0, 0.5 - (_tempo - SILENCIO)) * 0.9
		olho += Vector3(randf_range(-tranco, tranco), randf_range(-tranco, tranco), 0)
	elif _tempo >= ENXURRADA:
		olho = Vector3(0, 3.6, 13.0) + Vector3(randf_range(-0.03, 0.03), randf_range(-0.03, 0.03), 0)
	_camera.global_position = global_position + olho
	_camera.look_at(global_position + alvo)


func _cortar_para(i: int) -> void:
	_foco = i
	_pessoas[i].rindo = 1.0
	_chat.legenda = [Elenco.FICHAS[Elenco.ORDEM[i]].nome, Elenco.FICHAS[Elenco.ORDEM[i]].cor, GRITOS[Elenco.ORDEM[i]]]
	Som.tocar("mensagem")
	if i % 4 == 2:
		Som.tocar("risada")


func _enxurrada() -> void:
	_foco = -1
	_chat.legenda = []
	_chat.espalhar = true
	for m in _pessoas:
		m.rindo = 1.0
	Som.tocar("risada", 3.0)


## Corta tudo no mesmo quadro: riso, mensagens e luz.
func _apagar() -> void:
	Som.calar()
	Som.tocar("apagao", 8.0)
	_chat.apagar()
	for m in _pessoas:
		m.rindo = 0.0
		m.pose = "parado"
	for i in _luzes.size():
		_luzes[i].light_energy = 0.35
		_luzes[i].light_color = Color("ff3347")
		_telas[i].material_override = Formas.material(Color("1a1830"), 0.2)


func _puxar() -> void:
	Som.tocar("puxao", 3.0)
	_chat.aviso = false
	for i in _pessoas.size():
		_telas[i].material_override = Formas.material(Color("ff4f6a"), 3.0)
		_luzes[i].light_color = Color("ff4f6a")
		_luzes[i].light_energy = 3.0
		var m := _pessoas[i]
		m.pose = "caindo"
		var t := m.create_tween().set_parallel().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		var espera := 0.04 * i
		t.tween_property(m, "position", Vector3(0.72, 1.12, 0.62), 0.75).set_delay(espera)
		t.tween_property(m, "scale", Vector3.ONE * 0.04, 0.75).set_delay(espera)
		t.tween_property(m, "rotation:z", TAU, 0.75).set_delay(espera)


func _cair() -> void:
	Som.tocar("queda", 2.0)
	_chat.clarao = 1.0
	for i in _pessoas.size():
		_mesas[i].hide()
		var m := _pessoas[i]
		m.reparent(self, false)
		m.scale = Vector3.ONE
		m.position = Vector3((i % 5 - 2) * 2.0 + (i / 5) * 0.5, [0.0, 2.0, -2.0][i / 5] + (0.5 if i % 2 else 0.0), [0.0, 0.8, -0.4, 0.5, -0.6][i % 5])
		m.rotation = Vector3(0.5, PI, i * 1.3)
		var t := m.create_tween().set_parallel()
		t.tween_property(m, "position:y", m.position.y - ALTURA + 3.0, FIM - QUEDA).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
		t.tween_property(m, "rotation:z", m.rotation.z + (3.0 if i % 2 else -3.0), FIM - QUEDA)
	var luz := OmniLight3D.new()
	luz.light_color = Color("ffb0a0")
	luz.light_energy = 2.5
	luz.omni_range = 12.0
	luz.position = Vector3(0, 1.5, 4.0)
	_pessoas[2].add_child(luz)
	luz.top_level = true
	luz.global_position = global_position + Vector3(0, 2, 5)
	luz.create_tween().tween_property(luz, "global_position:y", 5.0, FIM - QUEDA).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	# Pedaços do canal caem junto, mais devagar: passam subindo pela câmera.
	for i in 46:
		var cor: Color = Elenco.FICHAS[Elenco.ORDEM[i % Elenco.ORDEM.size()]].cor
		var folha := Formas.peca(self, Formas.caixa(Vector3(randf_range(0.5, 1.3), 0.45, 0.04)),
				Vector3(randf_range(-9, 9), randf_range(-50, 4), randf_range(-7, 2)), Formas.material(cor.darkened(0.2), 0.5))
		folha.rotation = Vector3(randf(), randf(), randf_range(-0.6, 0.6))


func pular() -> void:
	if _acabou:
		return
	_acabou = true
	Som.calar()
	_chat.hide()
	acabou.emit()


## Mensagens e imagens por cima da cena.
class Chat extends Control:
	const LARGURA := 330.0
	const MARGEM := 80.0
	## Vitals só existe aqui.
	const VITALS := {"nome": "Vitals", "cor": Color("c8b8ff")}
	const APAGADO := Color("9a94ac")

	var ritmo := 0.8
	var espalhar := false
	var aviso := false
	var clarao := 0.0
	var legenda: Array = []
	var _travado := false
	var _itens: Array[Dictionary] = []
	var _soltos: Array[Dictionary] = []
	var _espera := 0.4
	var _numero := 0
	var _apagado := 0.0
	var _fila: Array[Dictionary] = []
	var _rostos := {}

	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		texture_filter = TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		for id in Elenco.ORDEM:
			var r := Interface._retrato(id)
			r.hide()
			add_child(r)
			_rostos[id] = r.texture

	## A última mensagem antes do silêncio fica sozinha no meio, por cima de tudo.
	func ultima() -> void:
		_travado = true
		var item := _montar({"q": "naka", "t": "que botão é esse aqui?"})
		item.pos = Vector2((size.x - LARGURA) / 2.0, size.y * 0.42)
		_soltos.append(item)
		Som.tocar("mensagem", 2.0)

	func apagar() -> void:
		_itens.clear()
		_soltos.clear()
		legenda = []
		espalhar = false
		aviso = true

	func _process(delta: float) -> void:
		clarao = maxf(0.0, clarao - delta * 1.6)
		_apagado = _apagado + delta if aviso else 0.0
		_espera -= delta
		if ritmo > 0.0 and _espera <= 0.0 and not _travado:
			_espera = ritmo
			var item := _novo()
			if espalhar and _numero % 3:
				item.pos = Vector2(randf_range(60, size.x - LARGURA - 60), randf_range(50, size.y - item.alto - 40))
				_soltos.append(item)
				if _soltos.size() > 26:
					_soltos.pop_front()
			else:
				_itens.append(item)
				if _itens.size() > 9:
					_itens.pop_front()
			Som.tocar("mensagem", -10.0)
		for item in _itens + _soltos:
			item.idade += delta
		queue_redraw()

	## Passa por todas antes de repetir. Na enxurrada, uma risada a cada três.
	func _novo() -> Dictionary:
		_numero += 1
		if espalhar and _numero % 3 == 0:
			return _montar({"q": Elenco.ORDEM.pick_random(), "t": Mensagens.RISOS.pick_random()})
		if _fila.is_empty():
			_fila = Mensagens.TODAS.duplicate()
			_fila.shuffle()
			# As do chat de verdade passam primeiro (a fila sai pelo fim).
			_fila = _fila.filter(func(m: Dictionary) -> bool: return not m.has("nome")) + _fila.filter(func(m: Dictionary) -> bool: return m.has("nome"))
		return _montar(_fila.pop_back())

	func _montar(m: Dictionary) -> Dictionary:
		var ficha: Dictionary = VITALS if m.q == "vitals" else Elenco.FICHAS[m.q]
		var item := {"m": m, "nome": m.get("nome", ficha.nome), "cor": Color(ficha.cor), "idade": 0.0, "quadros": []}
		if m.has("img"):
			item.quadros = [load("res://cartas/%s.png" % m.img)]
		elif m.has("gif"):
			item.quadros = [load("res://cartas/%s_1.png" % m.gif), load("res://cartas/%s_2.png" % m.gif)]
		if m.has("reage"):
			# Guardada no item: carregada só na hora de desenhar, some antes de chegar na tela.
			item.reacao = load("res://cartas/reacao_%s.png" % m.reage[0])
		item.linhas = Enfeites.LETRA.get_multiline_string_size(m.t, HORIZONTAL_ALIGNMENT_LEFT, LARGURA - 28, 18).y
		item.alto = item.linhas + (16.0 if m.has("sis") else 46.0)
		item.alto += 24.0 if m.has("re") else 0.0
		item.alto += 116.0 if item.quadros else 0.0
		item.alto += ceilf(m.rostos.size() / 3.0) * 100.0 if m.has("rostos") else 0.0
		item.alto += 36.0 if m.has("audio") else 0.0
		item.alto += m.enquete.size() * 30.0 if m.has("enquete") else 0.0
		item.alto += 30.0 if m.has("reage") else 0.0
		return item

	func _draw() -> void:
		if aviso:
			_carimbo()
		var y := size.y - 60.0
		for i in range(_itens.size() - 1, -1, -1):
			var item := _itens[i]
			y -= (item.alto + 14.0) * minf(1.0, item.idade * 9.0)
			if y < 40.0:
				break
			_balao(item, Vector2(size.x - MARGEM - LARGURA, y))
		for item in _soltos:
			_balao(item, item.pos)
		if legenda:
			var r := Rect2(MARGEM, size.y - 176, 660, 104)
			draw_rect(Rect2(r.position + Vector2(8, 8), r.size), Color(0, 0, 0, 0.4))
			draw_rect(r.grow(5), legenda[1])
			draw_rect(r, Enfeites.ESCURO)
			draw_string(Enfeites.LETRA, r.position + Vector2(22, 38), legenda[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 26, legenda[1])
			draw_string(Enfeites.LETRA, r.position + Vector2(22, 78), legenda[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 28)
		if clarao > 0.0:
			draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.9, 0.9, clarao))

	## O apagão: a tela fica vermelha e o aviso bate no meio.
	func _carimbo() -> void:
		var t := _apagado
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.2, 0, 0.03, 0.62))
		for y in range(0, int(size.y), 6):
			draw_rect(Rect2(0, y, size.x, 2), Color(0, 0, 0, 0.3))
		var pulso := 0.55 + 0.25 * sin(t * 5.0)
		for i in 5:
			draw_rect(Rect2(Vector2.ZERO, size).grow(-i * 9.0), Color(1, 0.12, 0.2, pulso * (1.0 - i / 5.0)), false, 9.0)
		var tranco := maxf(0.0, 0.45 - t) * 60.0
		var meio := size / 2.0 + Vector2(randf_range(-tranco, tranco), randf_range(-tranco, tranco))
		draw_set_transform(meio, 0.0, Vector2.ONE * lerpf(2.6, 1.0, ease(minf(1.0, t / 0.13), 3.0)))
		draw_rect(Rect2(-size.x, -104, size.x * 2.0, 208), Color(0.05, 0, 0.01, 0.94))
		for y: float in [-104.0, 96.0]:
			draw_rect(Rect2(-size.x, y, size.x * 2.0, 8), Color("ff2f45"))
		var corpo := int(100.0 * size.x * 0.76 / Enfeites.LETRA.get_string_size("CANAL APAGADO", HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x)
		for sombra: Array in [[Vector2(7, 7), Color("5c0713")], [Vector2.ZERO, Color("ff2f45")]]:
			draw_string(Enfeites.LETRA, Vector2(-size.x / 2.0, 26) + sombra[0], "CANAL APAGADO", HORIZONTAL_ALIGNMENT_CENTER, size.x, corpo, sombra[1])
		if t > 0.9:
			draw_string(Enfeites.LETRA, Vector2(-size.x / 2.0, 74), "Todas as mensagens foram perdidas.", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24)
		draw_set_transform(Vector2.ZERO)
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.12, 0.18, maxf(0.0, 1.0 - t * 2.5)))

	func _balao(item: Dictionary, em: Vector2) -> void:
		var m: Dictionary = item.m
		var r := Rect2(em.round(), Vector2(LARGURA, item.alto))
		var sis := m.has("sis")
		draw_rect(Rect2(r.position + Vector2(6, 6), r.size), Color(0, 0, 0, 0.4))
		draw_rect(r.grow(2 if sis else 4), APAGADO.darkened(0.4) if sis else item.cor)
		draw_rect(r, Enfeites.ESCURO)
		var x := r.position.x + 14
		var y := r.position.y + 8
		if not sis:
			_texto(Vector2(x, y + 19), item.nome, 19, item.cor)
			y += 28
		if m.has("re"):
			draw_rect(Rect2(x, y, 3, 18), APAGADO)
			_texto(Vector2(x + 10, y + 14), "%s: %s" % m.re, 14, APAGADO)
			y += 24
		draw_multiline_string(Enfeites.LETRA, Vector2(x, y + 18), m.t, HORIZONTAL_ALIGNMENT_LEFT, LARGURA - 28, 18, -1, APAGADO if sis else Color.WHITE)
		y += item.linhas + 6
		if item.quadros:
			draw_texture_rect(item.quadros[int(item.idade * 4.0) % item.quadros.size()], Rect2(x, y, 192, 108), false)
			if item.quadros.size() > 1:
				draw_rect(Rect2(x + 4, y + 4, 34, 18), Enfeites.ESCURO)
				_texto(Vector2(x + 8, y + 18), "GIF", 14, Color.WHITE)
			y += 116
		if m.has("rostos"):
			for i: int in m.rostos.size():
				var quadro := Rect2(x + i % 3 * 100, y + i / 3 * 100, 96, 96)
				draw_rect(quadro, Color(Elenco.FICHAS[m.rostos[i]].cor).darkened(0.35))
				draw_texture_rect(_rostos[m.rostos[i]], quadro, false)
			y += ceilf(m.rostos.size() / 3.0) * 100
		if m.has("audio"):
			draw_colored_polygon([Vector2(x, y + 2), Vector2(x + 18, y + 13), Vector2(x, y + 24)], item.cor)
			for i in 26:
				var alto := 4.0 + 18.0 * absf(sin(i * 1.7 + m.audio) * cos(i * 0.6))
				draw_rect(Rect2(x + 30 + i * 8, y + 13 - alto / 2, 4, alto), item.cor if i < item.idade * 8.0 else APAGADO.darkened(0.3))
			_texto(Vector2(x + 248, y + 19), "%d:%02d" % [m.audio / 60, m.audio % 60], 16, Color.WHITE)
			y += 36
		if m.has("enquete"):
			for opcao: Array in m.enquete:
				var barra := Rect2(x, y, LARGURA - 28, 24)
				draw_rect(barra, Color(1, 1, 1, 0.08))
				draw_rect(Rect2(barra.position, Vector2(barra.size.x * opcao[1] * minf(1.0, item.idade * 2.0), 24)), Color(item.cor).darkened(0.5))
				_texto(Vector2(x + 8, y + 18), opcao[0], 16, Color.WHITE)
				y += 30
		if m.has("reage"):
			draw_rect(Rect2(x, y, 62, 24), Color(item.cor).darkened(0.65))
			draw_texture_rect(item.reacao, Rect2(x + 5, y - 1, 26, 26), false)
			_texto(Vector2(x + 36, y + 18), str(clampi(int(item.idade * 9.0), 1, m.reage[1])), 16, Color.WHITE)

	func _texto(em: Vector2, texto: String, tamanho: int, cor: Color) -> void:
		draw_string(Enfeites.LETRA, em, texto, HORIZONTAL_ALIGNMENT_LEFT, LARGURA - 28, tamanho, cor)
