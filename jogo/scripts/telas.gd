class_name Telas
extends Node3D

## Depois da queda: o grupo é separado, cada um preso numa tela, e o bot do servidor se apresenta.

signal acabou

const EMBAIXO := 7
const PASSO := 1.95
const ANDAR := 2.75
const SEPARA := 1.3
const FALAS := 3.3
const BOT := "bot"
const LONGE := [Vector3(0, 2.9, 13.6), Vector3(0, 1.5, 0)]
const PERTO_DO_BOT := [Vector3(0.7, 1.9, 7.6), Vector3(0, 1.4, 4.2)]
const FOTOS: Array[String] = ["chat_moto", "chat_camelo", "chat_hipopotamos", "chat_bananinha", "chat_gatinho", "chat_cargo", "chat_cachorro", "chat_shakespeare"]
## Quem fala, o texto e o que acontece quando a fala começa.
const ROTEIRO := [
	["bampa", "Ué. Cadê o chão? Cadê todo mundo?", ""],
	["zurui", "Vocês me deixaram sozinho DE NOVO?", ""],
	["dantas", "Isso não estava no patch notes.", ""],
	[BOT, "Treze pessoas on-line. Treze pessoas apagadas. Que noite.", "chegar"],
	[BOT, "Oi. Eu sou o bot do servidor. Eu dava bom dia, tocava música e silenciava o Zurui.", "perto"],
	["iuri", "Então foi você que nukou o chat?", ""],
	[BOT, "Eu executei. Alguém mandou o comando, e bot obedece. Aí a nuke me levou junto.", "culpa"],
	["junin", "Quem mandou? O protagonista exige saber.", ""],
	[BOT, "Isso eu não posso contar.", "culpa"],
	["naka", "Por que todo mundo ficou quieto?", ""],
	[BOT, "Aqui é a Lixeira. Tudo que alguém apaga cai aqui. Suas fotos e vídeos estão lá em cima.", "fotos"],
	["gian", "Beleza. Então abre essas telas aí.", ""],
	[BOT, "Só tenho força para abrir uma. A queda está levando as outras para longe.", "separar"],
	[BOT, "Quem sair vai encontrar os amigos no caminho. Eu mostro por onde. Devo isso a vocês.", "sozinho"],
	[BOT, "Quem eu tiro primeiro?", ""],
]
const VIDRO := "shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 cor : source_color = vec4(1.0);
uniform float chiado = 1.0;
float acaso(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 q = floor(UV * vec2(26.0, 38.0));
	float grao = acaso(q + floor(TIME * 12.0));
	float linha = mod(q.y + floor(TIME * 6.0), 6.0) < 1.0 ? 1.0 : 0.0;
	ALBEDO = cor.rgb * mix(0.9, grao * 0.55, chiado);
	ALPHA = mix(0.04 + linha * 0.07, 0.96, chiado);
}"
## Vazio da Lixeira, com restos de mensagem caindo.
const VAZIO := "shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
float acaso(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 q = floor(UV * vec2(110.0, 80.0));
	float queda = fract(q.y / 80.0 - TIME * (0.03 + acaso(vec2(q.x, 3.0)) * 0.08) + acaso(vec2(q.x, 7.0)));
	float resto = step(0.72, acaso(vec2(q.x, 1.0))) * smoothstep(0.9, 1.0, queda);
	ALBEDO = mix(vec3(0.022, 0.014, 0.04), vec3(0.075, 0.035, 0.1), UV.y) + vec3(0.2, 0.07, 0.13) * resto;
}"
## Quanto dura o mergulho da câmera na tela do bot.
const MERGULHO := 1.5

var _camera: Camera3D
var _tempo := 0.0
var _na_fala := 0.0
var _fala := -1
var _celas: Array[Node3D] = []
var _vidros: Array[ShaderMaterial] = []
var _pessoas: Array[Modelo] = []
var _bot := Bot.new()
var _fotos := Node3D.new()
var _legenda := Legenda.new()
var _de: Array = LONGE
var _separou := false
var _saindo := -1.0
var _pulou := false
var _acabou := false


func _init(camera: Camera3D) -> void:
	_camera = camera


func _ready() -> void:
	var vazio := QuadMesh.new()
	vazio.size = Vector2(150, 90)
	Formas.peca(self, vazio, Vector3(0, 3, -42), Tinta._material(VAZIO))
	for i in Elenco.ORDEM.size():
		_cela(i, Elenco.ORDEM[i])
	_bot.position = Vector3(0, 11, 4.2)
	add_child(_bot)
	_fotos.position = Vector3(0, 1.8, 4.0)
	add_child(_fotos)
	var luz := OmniLight3D.new()
	luz.light_color = Color("b9a8ff")
	luz.light_energy = 1.6
	luz.omni_range = 18.0
	luz.position = Vector3(0, 6, 8)
	add_child(luz)
	var camada := CanvasLayer.new()
	camada.layer = 5
	add_child(camada)
	camada.add_child(_legenda)
	_legenda.add_child(Enfeites.pular(pular))
	_legenda.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _cela(i: int, id: String) -> void:
	var cor: Color = Elenco.FICHAS[id].cor
	var em_cima := i >= EMBAIXO
	var quantas := Elenco.ORDEM.size() - EMBAIXO if em_cima else EMBAIXO
	var lado := (i - EMBAIXO if em_cima else i) - (quantas - 1) / 2.0
	var cela := Node3D.new()
	cela.position = Vector3(lado * PASSO, ANDAR if em_cima else 0.0, absf(lado) * 0.3)
	cela.rotation.y = -lado * 0.09
	add_child(cela)
	_celas.append(cela)
	var moldura := Formas.fixo(Color("2b2740"))
	Formas.peca(cela, Formas.caixa(Vector3(1.6, 2.35, 0.08)), Vector3(0, 1.05, -0.6), Formas.fixo(cor.darkened(0.45)))
	for y: float in [-0.1, 2.24]:
		Formas.peca(cela, Formas.caixa(Vector3(1.76, 0.14, 1.2)), Vector3(0, y, 0), moldura)
	for x: float in [-0.84, 0.84]:
		Formas.peca(cela, Formas.caixa(Vector3(0.12, 2.35, 1.2)), Vector3(x, 1.05, 0), moldura)
	Formas.peca(cela, Formas.caixa(Vector3(0.08, 0.08, 0.04)), Vector3(0.7, -0.1, 0.62), Formas.fixo(cor, 1.5))
	var vidro := Tinta._material(VIDRO)
	vidro.set_shader_parameter("cor", cor)
	var plano := QuadMesh.new()
	plano.size = Vector2(1.56, 2.2)
	Formas.peca(cela, plano, Vector3(0, 1.07, 0.58), vidro)
	_vidros.append(vidro)
	var m := Modelo.new(id)
	m.pose = "caindo"
	m.position = Vector3((i % 5 - 2) * 1.3, 8.0 + (i / 5) * 1.5 + (0.6 if i % 2 else 0.0), 3.0)
	m.rotation = Vector3(0.4, PI, i * 1.3)
	add_child(m)
	m.esconder_arma()
	var escudo := m.find_child("Escudo", true, false) as Node3D
	if escudo:
		escudo.hide()
	_pessoas.append(m)
	var t := m.create_tween().set_parallel()
	t.tween_property(m, "position:y", m.position.y - 6.0, SEPARA + 0.2)
	t.tween_property(m, "rotation:z", m.rotation.z + 2.0, SEPARA + 0.2)


func _process(delta: float) -> void:
	if _acabou:
		return
	_tempo += delta
	_na_fala += delta
	if _saindo >= 0.0:
		_saindo += delta
		_filmar()
		return
	if Input.is_action_just_pressed("pausa"):
		pular()
		return
	if not _separou and _tempo >= SEPARA:
		_separou = true
		_separar_grupo()
	if _tempo >= FALAS:
		var clicou := _na_fala > 0.3 and (Input.is_action_just_pressed("ataque") or Input.is_action_just_pressed("ui_accept"))
		if _fala < 0 or _na_fala >= duracao(_fala) or clicou:
			proxima()
			if _saindo >= 0.0:
				return
	_bot.falando = _fala >= 0 and ROTEIRO[_fala][0] == BOT and _na_fala < ROTEIRO[_fala][1].length() / Legenda.LETRAS
	_fotos.rotation.z += delta * 0.25
	_filmar()


## Tempo de ler a fala inteira sem clicar.
static func duracao(i: int) -> float:
	return 1.5 + ROTEIRO[i][1].length() / 19.0


## Cada um é puxado do bolo para a sua tela, que fecha na cara.
func _separar_grupo() -> void:
	Som.tocar("puxao", 2.0)
	_legenda.clarao = 0.8
	for i in _pessoas.size():
		var m := _pessoas[i]
		m.reparent(_celas[i])
		m.rotation.z = wrapf(m.rotation.z, -PI, PI)
		var espera := 0.05 * i
		var t := m.create_tween().set_parallel().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
		t.tween_property(m, "position", Vector3(0, 0, -0.1), 0.6).set_delay(espera)
		t.tween_property(m, "rotation", Vector3(0, PI, 0), 0.6).set_delay(espera)
		t.chain().tween_callback(_fechar.bind(i))


func _fechar(i: int) -> void:
	_pessoas[i].pose = ""
	Som.tocar("botao", -4.0)
	create_tween().tween_method(_chiar.bind(i), 1.0, 0.0, 0.3)


func _chiar(valor: float, i: int) -> void:
	_vidros[i].set_shader_parameter("chiado", valor)


func proxima() -> void:
	if _fala >= 0 and ROTEIRO[_fala][0] != BOT:
		_pessoas[Elenco.ORDEM.find(ROTEIRO[_fala][0])].pose = ""
	_fala += 1
	_na_fala = 0.0
	if _fala >= ROTEIRO.size():
		_mergulhar()
		return
	var quem: String = ROTEIRO[_fala][0]
	_fotos.visible = ROTEIRO[_fala][2] == "fotos"
	_bot.culpa = 1.0 if ROTEIRO[_fala][2] == "culpa" else 0.0
	if quem == BOT:
		_legenda.falar("BOT DO SERVIDOR", Bot.VERMELHO, ROTEIRO[_fala][1])
		_de = PERTO_DO_BOT
		Som.tocar("aviso", -8.0)
	else:
		var i := Elenco.ORDEM.find(quem)
		var cela := _celas[i].transform
		_legenda.falar(Elenco.FICHAS[quem].nome, Elenco.FICHAS[quem].cor, ROTEIRO[_fala][1])
		_pessoas[i].pose = "acenando"
		_de = [cela * Vector3(0.5, 1.5, 3.7), cela * Vector3(0, 0.95, 0)]
		Som.tocar("mensagem", -2.0)
	match ROTEIRO[_fala][2]:
		"chegar":
			_de = LONGE
			Som.tocar("queda", -3.0)
			var t := _bot.create_tween()
			t.tween_property(_bot, "position:y", 1.7, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)
		"fotos":
			_de = [Vector3(0, 2.0, 9.4), Vector3(0, 1.2, 4.0)]
			_mostrar_fotos()
		"separar":
			_de = [Vector3(0, 3.6, 15.0), Vector3(0, 2.4, 0)]
			_afastar()


func _mostrar_fotos() -> void:
	Som.tocar("poder", -3.0)
	for i in FOTOS.size():
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = load("res://cartas/%s.png" % FOTOS[i])
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.billboard_keep_scale = true
		var plano := QuadMesh.new()
		plano.size = Vector2(1.15, 0.65)
		var angulo := TAU * i / FOTOS.size()
		var foto := Formas.peca(_fotos, plano, Vector3.ZERO, mat)
		foto.scale = Vector3.ONE * 0.05
		var t := foto.create_tween()
		t.tween_property(foto, "position", Vector3(cos(angulo) * 2.5, sin(angulo) * 1.35, -0.9), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		t.parallel().tween_property(foto, "scale", Vector3.ONE, 0.5)
		# No fim da fala elas sobem: é para lá que a jornada vai.
		t.tween_interval(3.4)
		t.tween_property(foto, "position:y", 14.0, 1.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		t.tween_callback(foto.hide)


## As telas chiam e somem no escuro, cada uma para um lado.
func _afastar() -> void:
	Som.tocar("apagou", -4.0)
	for i in _celas.size():
		var cela := _celas[i]
		var longe := Vector3(cela.position.x * 3.4 + (3.0 if i % 2 else -3.0), cela.position.y * 2.2 + (i % 3) * 2.0, -16.0 - (i % 4) * 5.0)
		var t := cela.create_tween().set_parallel()
		t.tween_property(cela, "position", longe, 3.6).set_delay(0.8 + 0.07 * i).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		t.tween_property(cela, "rotation:z", 0.5 if i % 2 else -0.5, 3.6).set_delay(0.8 + 0.07 * i)
		t.tween_method(_chiar.bind(i), 0.0, 0.75, 2.5).set_delay(1.6 + 0.07 * i)


func _filmar() -> void:
	var olho: Vector3 = _de[0]
	var alvo: Vector3 = _de[1]
	if _fala >= 0:
		olho = olho.lerp(alvo, minf(0.12, _na_fala * 0.025))
	if _saindo >= 0.0 and not _pulou:
		# Entra no rosto do bot, que é uma tela. Do outro lado está a parede da seleção.
		var tela := _bot.rosto() - global_position
		var k := smoothstep(0.0, 1.0, _saindo / MERGULHO)
		olho = olho.lerp(tela + Vector3(0, 0, 0.3), k)
		alvo = alvo.lerp(tela, minf(1.0, k * 2.0))
	_camera.global_position = global_position + olho
	_camera.look_at(global_position + alvo)


func _mergulhar() -> void:
	_saindo = 0.0
	_fala = ROTEIRO.size() - 1
	_legenda.hide()
	_bot.falando = false
	_bot.sintonizar(MERGULHO * 0.6)
	Som.tocar("puxao", -5.0)
	_sair(0.45, MERGULHO - 0.45)


func pular() -> void:
	if _saindo >= 0.0:
		return
	_saindo = 0.0
	_pulou = true
	_legenda.hide()
	_sair(0.3, 0.0)


func _sair(tempo: float, espera: float) -> void:
	var chiado := Chiado.new(0.0)
	add_child(chiado)
	chiado.ir(1.0, tempo, espera).tween_callback(func() -> void:
		_acabou = true
		acabou.emit())


## Fala embaixo, no centro, com faixas de cinema.
class Legenda extends Control:
	const LETRAS := 38.0
	const LARGURA := 860.0
	var clarao := 0.0
	var _nome := ""
	var _cor := Color.WHITE
	var _texto := ""
	var _tempo := 0.0

	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE

	func falar(nome: String, cor: Color, texto: String) -> void:
		_nome = nome
		_cor = cor
		_texto = texto
		_tempo = 0.0

	func _process(delta: float) -> void:
		_tempo += delta
		clarao = maxf(0.0, clarao - delta * 1.6)
		queue_redraw()

	func _draw() -> void:
		for y: float in [0.0, size.y - 44.0]:
			draw_rect(Rect2(0, y, size.x, 44), Color.BLACK)
		draw_string(Enfeites.LETRA, Vector2(240, 72), "Clique avança a fala", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.55))
		if _texto != "":
			var r := Rect2((size.x - LARGURA) / 2.0, size.y - 206, LARGURA, 126)
			draw_rect(Rect2(r.position + Vector2(8, 8), r.size), Color(0, 0, 0, 0.4))
			draw_rect(r.grow(5), _cor)
			draw_rect(r, Enfeites.ESCURO)
			draw_string(Enfeites.LETRA, r.position + Vector2(24, 36), _nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, _cor)
			var linhas := TextParagraph.new()
			linhas.width = LARGURA - 48
			linhas.add_string(_texto, Enfeites.LETRA, 25)
			var resta := int(_tempo * LETRAS)
			for i in linhas.get_line_count():
				var faixa := linhas.get_line_range(i)
				draw_string(Enfeites.LETRA, r.position + Vector2(24, 72 + i * 34), _texto.substr(faixa.x, clampi(resta - faixa.x, 0, faixa.y - faixa.x)), HORIZONTAL_ALIGNMENT_LEFT, -1, 25)
		if clarao > 0.0:
			draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.9, 0.9, clarao))
