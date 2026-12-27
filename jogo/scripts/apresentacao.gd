class_name Apresentacao
extends Node3D

## Confirmação da escolha: a câmera mergulha na arma, passa pelo rosto, gira em volta e abre no golpe.

signal acabou

const IMPACTO := 1.75
const FIM := 2.9
## Só na primeira escolha: tempo para ler a ficha que acabou de ser revelada.
const LEITURA := 2.4
const ESPERA_PULAR := 0.35

## [tempo, ângulo em volta da pessoa, altura, distância, altura do alvo, lente, inclinação, folga para o lado]
const CAMERA := [
	[0.4, -22.0, 0.75, 1.75, 0.95, 42.0, 10.0, 0.0],
	[0.62, -16.0, 0.8, 1.65, 1.0, 42.0, 8.0, 0.0],
	[0.95, 34.0, 1.55, 1.7, 1.35, 40.0, -8.0, 0.0],
	[1.15, 38.0, 1.55, 1.75, 1.35, 40.0, -6.0, 0.0],
	[1.6, 62.0, 0.9, 3.0, 1.0, 50.0, 8.0, 0.2],
	[1.75, 6.0, 0.3, 2.9, 1.15, 66.0, -7.0, 0.75],
	[2.9, 12.0, 0.4, 3.3, 1.15, 58.0, -4.0, 0.85],
]

## O movimento de cada um, em tempos. Falta de um campo mantém o valor anterior.
## d, e: punhos direito e esquerdo, no espaço do tronco (frente = -Z); e = null agarra a arma. a: para onde a arma aponta.
## f: para onde vira o lado de cima dela. g: voltas da arma. t: giro do tronco em graus. y: pulo. c: agachamento.
## v: giro do corpo em graus. s: arma solta no ar. q: curva (abaixo de 1 chega rápido, acima de 1 sai devagar).
const GOLPES := {
	"iuri": [
		[0.75, {"d": Vector3(0.2, 0.5, -0.42), "e": Vector3(-0.5, 0.25, 0.1), "a": Vector3(0.2, 1, 0)}],
		[1.4, {"g": 3.0}, 1.0],
		[1.6, {"d": Vector3(0.45, 0.6, 0.0), "a": Vector3(0.7, 0.6, 0.4), "t": Vector3(0, -70, 0), "c": 0.5}],
		[1.75, {"d": Vector3(-0.15, 0.25, -0.5), "a": Vector3(-0.9, 0.0, -0.4), "t": Vector3(-12, 55, 0), "c": 0.9}, 0.4],
		[2.2, {"d": Vector3(0.42, 0.3, -0.2), "a": Vector3(0.35, 0.95, 0.0), "t": Vector3(0, 12, 0), "c": 0.3}],
	],
	"bampa": [
		[0.8, {"e": Vector3(-0.1, 0.4, -0.5), "d": Vector3(0.45, 0.1, 0.1), "t": Vector3(-8, -30, 0), "c": 0.6}],
		[1.2, {"e": Vector3(-0.25, 0.45, -0.58), "t": Vector3(-14, -45, 0), "c": 0.8}, 0.3],
		[1.55, {"d": Vector3(0.35, 0.98, 0.1), "a": Vector3(0.1, 0.7, 0.7), "e": Vector3(-0.4, 0.25, -0.3), "t": Vector3(12, -20, 0), "y": 0.55, "c": 0.4}, 0.5],
		[1.75, {"d": Vector3(0.2, 0.12, -0.5), "a": Vector3(-0.2, -0.25, -1), "t": Vector3(-24, 20, 0), "y": 0.0, "c": 1.0}, 2.0],
		[2.2, {"d": Vector3(0.38, 1.0, -0.12), "a": Vector3(0.15, 1, 0), "e": Vector3(-0.3, 0.3, -0.45), "t": Vector3(0, 8, 0), "c": 0.35}],
	],
	"dantas": [
		[0.75, {"d": Vector3(0.3, 0.05, -0.42), "c": 0.6}],
		[1.15, {"d": Vector3(0.32, 0.75, -0.3), "s": Vector3(0, 1.0, 0), "g": 1.5, "c": 0.0}, 0.5],
		[1.55, {"d": Vector3(0.34, 0.85, -0.12), "s": Vector3.ZERO, "g": 3.0, "t": Vector3(10, -25, 0)}, 2.0],
		[1.75, {"d": Vector3(0.12, 0.12, -0.52), "t": Vector3(-22, 18, 0), "c": 0.9}, 0.4],
		[2.2, {"d": Vector3(0.4, 0.2, -0.3), "e": Vector3(-0.12, 0.72, -0.58), "t": Vector3(0, -14, 0), "c": 0.2}],
	],
	"aboema": [
		[0.75, {"t": Vector3(14, 0, 0), "c": 0.5}],
		[1.1, {"d": Vector3(0.35, 0.75, -0.3), "e": Vector3(-0.5, 0.6, -0.1), "s": Vector3(0, 0.75, -0.2), "g": 1.0, "t": Vector3(8, 0, 0), "c": 0.0}, 0.5],
		[1.5, {"d": Vector3(0.42, 0.36, -0.26), "e": null, "s": Vector3.ZERO, "g": 2.0}, 2.0],
		[1.62, {"t": Vector3(-16, 0, 0), "y": 0.3}],
		[1.75, {"t": Vector3(22, 12, 0), "y": 0.0, "c": 0.9}, 0.4],
		[2.2, {"t": Vector3(16, 16, 0), "c": 0.6}],
	],
	"junin": [
		[0.75, {"d": Vector3(0.3, 0.85, -0.15), "e": Vector3(-0.5, 0.35, -0.1), "a": Vector3(0.2, 1, 0)}],
		[1.35, {"g": 2.0}, 1.0],
		[1.55, {"d": Vector3(0.12, 1.0, 0.05), "e": Vector3(-0.1, 0.95, 0.05), "a": Vector3(0, 0.6, 0.8), "t": Vector3(16, 0, 0), "y": 0.8, "c": 0.7}, 0.5],
		[1.75, {"d": Vector3(0.1, 0.1, -0.52), "e": Vector3(-0.08, 0.16, -0.5), "a": Vector3(0, -0.3, -0.95), "t": Vector3(-26, 0, 0), "y": 0.0, "c": 1.1}, 2.0],
		[2.25, {"d": Vector3(0.24, 0.42, -0.24), "e": Vector3(-0.32, 0.06, -0.06), "a": Vector3(0.42, 0.75, 0.5), "t": Vector3(4, 14, 0), "c": 0.15}],
	],
	"crusi": [
		[0.8, {"d": Vector3(0.3, 0.4, -0.42), "c": 0.3}],
		[1.1, {"s": Vector3(0, 0.75, 0), "g": 1.0, "c": 0.0}, 0.5],
		[1.4, {"s": Vector3.ZERO, "g": 2.0}, 2.0],
		[1.6, {"d": Vector3(0.45, 0.35, 0.05), "t": Vector3(4, -40, 0), "c": 0.5}],
		[1.75, {"d": Vector3(0.16, 0.5, -0.56), "a": Vector3(0, 1, -0.1), "t": Vector3(-8, 16, 0), "e": Vector3(-0.42, 0.1, 0.05), "c": 0.7}, 0.4],
		[2.2, {"d": Vector3(0.56, 0.3, -0.3), "a": Vector3(0.3, 1, 0), "e": Vector3(-0.16, 0.78, -0.32), "c": 0.25}],
	],
	"zurui": [
		[0.8, {"d": Vector3(0.34, 0.45, -0.4), "c": 0.4}],
		[1.15, {"s": Vector3(0, 0.85, 0), "g": 2.0, "c": 0.0}, 0.5],
		[1.5, {"s": Vector3.ZERO, "g": 4.0, "d": Vector3(0.38, 0.7, -0.2), "t": Vector3(12, -20, 0)}, 2.0],
		[1.75, {"d": Vector3(0.08, 0.66, -0.38), "e": Vector3(-0.6, 0.6, -0.15), "t": Vector3(-20, 0, 0), "c": 0.9}, 0.4],
		[2.25, {"d": Vector3(0.45, 0.95, -0.15), "a": Vector3(0.2, 1, 0), "e": Vector3(-0.42, 0.1, 0.0), "t": Vector3(6, 0, 0), "c": 0.5}],
	],
	"markin": [
		[0.8, {"d": Vector3(0.3, 0.1, -0.46), "a": Vector3(-0.2, 0.1, -1), "f": Vector3.UP, "c": 0.6}],
		[1.0, {"d": Vector3(0.3, 0.55, -0.44), "a": Vector3(-0.2, 0.45, -1), "c": 0.0}, 0.4],
		[1.5, {"d": Vector3(0.34, 0.5, -0.36), "v": 360.0, "e": Vector3(-0.5, 0.4, -0.1)}],
		[1.75, {"d": Vector3(0.26, 0.28, -0.5), "a": Vector3(-0.35, 0.05, -1), "c": 0.8}, 0.4],
		[2.2, {"d": Vector3(0.3, 0.42, -0.48), "e": Vector3(-0.38, 0.06, 0.0), "t": Vector3(0, 10, 0), "c": 0.2}],
	],
	"naka": [
		[0.8, {"d": Vector3(0.28, 0.1, -0.45), "c": 0.5}],
		[1.25, {"d": Vector3(0.3, 0.45, -0.42), "s": Vector3(0, 1.15, 0), "g": 3.0, "c": 0.0}, 0.45],
		[1.65, {"s": Vector3(0, 0.1, 0), "g": 6.0, "d": Vector3(0.4, 0.75, -0.2)}, 2.0],
		[1.75, {"s": Vector3.ZERO, "d": Vector3(0.18, 0.48, -0.56), "t": Vector3(-8, 18, 0), "c": 0.7}, 0.4],
		[2.2, {"d": Vector3(0.58, 0.55, -0.25), "t": Vector3(0, 8, 0), "c": 0.15}],
	],
	"italos": [
		[0.7, {"d": Vector3(0.3, 0.6, -0.42)}],
		[1.25, {"g": 2.0, "s": Vector3(0, 0.12, 0)}, 1.0],
		[1.55, {"d": Vector3(0.5, 0.75, 0.3), "s": Vector3.ZERO, "e": Vector3(-0.3, 0.5, -0.5), "t": Vector3(12, -65, 0), "c": 0.5}],
		[1.75, {"d": Vector3(0.0, 0.5, -0.58), "e": Vector3(-0.45, 0.1, 0.15), "t": Vector3(-18, 40, 0), "c": 0.9}, 0.4],
		[1.95, {"s": Vector3(0.1, 0.1, -1.7), "g": 5.0}, 0.5],
		[2.3, {"s": Vector3.ZERO, "g": 7.0, "d": Vector3(0.56, 0.45, -0.3), "t": Vector3(0, 8, 0), "c": 0.2}, 2.0],
	],
	"gian": [
		[0.8, {"d": Vector3(0.1, 0.66, -0.34), "c": 0.2}],
		[1.55, {"t": Vector3(18, 0, 0), "e": Vector3(-0.5, 0.2, 0.1), "c": 0.5}],
		[1.75, {"d": Vector3(0.42, 0.3, -0.3), "t": Vector3(-20, 10, 0), "c": 0.7}, 0.4],
		[2.3, {"d": Vector3(0.36, 0.55, -0.4), "g": 1.0, "e": Vector3(-0.38, 0.0, -0.05), "t": Vector3(6, 12, 0), "c": 0.2}],
	],
	"nico": [
		[0.75, {"d": Vector3(0.2, 0.55, -0.42), "e": Vector3(-0.5, 0.25, 0.1), "a": Vector3(0.2, 1, 0)}],
		[1.3, {"g": 2.0}, 1.0],
		[1.55, {"d": Vector3(0.45, 0.4, 0.05), "e": Vector3(-0.35, 0.4, -0.3), "a": Vector3(0.9, 0.1, 0.3), "t": Vector3(0, -65, 0), "c": 0.6}],
		[1.75, {"d": Vector3(-0.1, 0.25, -0.5), "a": Vector3(-0.8, -0.15, -0.5), "t": Vector3(-10, 50, 0), "v": 360.0, "c": 0.9}, 0.5],
		[2.25, {"d": Vector3(0.42, 0.3, -0.25), "a": Vector3(0.12, 1, 0), "e": Vector3(-0.36, 0.06, 0.0), "t": Vector3(0, 10, 0), "c": 0.1}],
	],
	"kaik": [
		[0.6, {"t": Vector3(-8, 0, 0), "c": 0.5}],
		[0.8, {"d": Vector3(0.05, 0.5, -0.58), "e": Vector3(-0.24, 0.45, -0.25), "t": Vector3(-8, 30, 0)}, 0.3],
		[0.98, {"d": Vector3(0.24, 0.45, -0.25), "e": Vector3(-0.05, 0.5, -0.58), "t": Vector3(-8, -30, 0)}, 0.3],
		[1.16, {"d": Vector3(0.05, 0.55, -0.58), "e": Vector3(-0.24, 0.45, -0.25), "t": Vector3(-8, 30, 0)}, 0.3],
		[1.34, {"d": Vector3(0.24, 0.45, -0.25), "e": Vector3(-0.05, 0.5, -0.58), "t": Vector3(-8, -30, 0)}, 0.3],
		[1.58, {"d": Vector3(0.36, -0.05, -0.1), "e": Vector3(-0.2, 0.5, -0.35), "t": Vector3(-20, -35, 0), "c": 1.1}],
		[1.75, {"d": Vector3(0.12, 1.05, -0.3), "e": Vector3(-0.35, 0.15, -0.1), "t": Vector3(14, 30, 0), "y": 0.4, "c": 0.0}, 0.4],
		[2.1, {"y": 0.0, "c": 0.5}, 2.0],
		[2.4, {"d": Vector3(0.18, 0.4, -0.46), "e": Vector3(-0.18, 0.36, -0.44), "t": Vector3(-4, 12, 0), "c": 0.35}],
	],
}
const SONS := {"iuri": "foice", "bampa": "espada", "dantas": "livro", "aboema": "guitarra3", "junin": "osso", "nico": "foice", "gian": "puxao"}
## Quem varre com arma comprida deixa rastro.
const RASTRO := ["iuri", "bampa", "nico", "junin"]

var _tempo := 0.0
var _camera: Camera3D
var _saida: Transform3D
var _lente := 0.0
var _modelo: Modelo
var _tela: Control
var _estreia := false
var _id := ""
var _cor := Color.WHITE
var _tocados := 0
var _camada := CanvasLayer.new()
var _barras: Array[ColorRect] = []
var _textos := VBoxContainer.new()
var _nome := Interface._rotulo(84, HORIZONTAL_ALIGNMENT_LEFT)
var _clarao := ColorRect.new()
var _quadros: Array = []
var _hamburguer: Node3D


## `estreia`: no fim, volta para a ficha antes de começar.
func _init(camera: Camera3D, modelo: Modelo, id: String, tela: Control, estreia: bool) -> void:
	_camera = camera
	_modelo = modelo
	_id = id
	_tela = tela
	_estreia = estreia
	_cor = Elenco.FICHAS[id].cor


func _ready() -> void:
	_saida = _camera.global_transform
	_lente = _camera.fov
	_quadros = _modelo.quadros_da_cena(GOLPES[_id])
	_camada.layer = 5
	add_child(_camada)
	for i in 2:
		var b := ColorRect.new()
		b.color = Color.BLACK
		_por(b, Control.PRESET_BOTTOM_WIDE if i else Control.PRESET_TOP_WIDE)
		_barras.append(b)
	_por(_textos, Control.PRESET_CENTER)
	_textos.alignment = BoxContainer.ALIGNMENT_CENTER
	_textos.offset_left = 10
	_textos.offset_right = 560
	_textos.offset_top = -120
	_textos.offset_bottom = 120
	_textos.modulate.a = 0.0
	_nome.text = str(Elenco.FICHAS[_id].nome).to_upper()
	_nome.add_theme_constant_override("outline_size", 24)
	_nome.add_theme_color_override("font_color", _cor.lightened(0.25))
	_textos.add_child(_nome)
	var arma := Interface._rotulo(30, HORIZONTAL_ALIGNMENT_LEFT)
	arma.text = Elenco.FICHAS[_id].arma
	_textos.add_child(arma)
	_por(_clarao, Control.PRESET_FULL_RECT)
	_clarao.color = Color(1, 1, 1, 0.0)
	Som.tocar("dash")
	if _id == "markin":
		_hamburguer = Node3D.new()
		_modelo.add_child(_hamburguer)
		for camada: Array in [[0.0, "c98a45", 0.17], [0.07, "5a3020", 0.18], [0.12, "8fd04a", 0.19], [0.18, "d99a50", 0.17]]:
			Formas.peca(_hamburguer, Formas.cilindro(camada[2], 0.07), Vector3(0, camada[0], 0), Tinta.pintar(Color(camada[1])))
	_posar()


func _por(c: Control, lugar: Control.LayoutPreset) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_camada.add_child(c)
	c.set_anchors_and_offsets_preset(lugar)


## O mundo troca com a câmera ainda no meio do caminho: devolve como estava.
func _exit_tree() -> void:
	_camera.global_transform = _saida
	_camera.fov = _lente


func _input(evento: InputEvent) -> void:
	var clicou: bool = evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT
	if (clicou or evento.is_action_pressed("ui_accept")) and _tempo > ESPERA_PULAR and _tempo < FIM:
		get_viewport().set_input_as_handled()
		pular()


## Na estreia a ficha ainda precisa ser lida: pular leva até ela.
func pular() -> void:
	if _tempo > ESPERA_PULAR:
		_tempo = maxf(_tempo, FIM)


func _process(delta: float) -> void:
	# Uma travada não come a cena. O golpe segura por um instante na batida.
	delta = minf(delta, 0.05)
	_tempo += delta * (0.3 if _tempo > IMPACTO and _tempo < IMPACTO + 0.05 else 1.0)
	_posar()
	if _tempo >= FIM + (LEITURA if _estreia else 0.0):
		set_process(false)
		acabou.emit()


func _posar() -> void:
	_modelo.encenar(_quadros, _tempo)
	_filmar()
	var volta := smoothstep(FIM, FIM + 0.4, _tempo) if _estreia else 0.0
	var saiu := maxf(1.0 - _tempo / 0.15, volta)
	_tela.modulate.a = clampf(saiu, 0.0, 1.0)
	# Escondida, a tela não recebe o clique que pula a cena.
	_tela.visible = saiu > 0.0
	for i in 2:
		var alto := 62.0 * smoothstep(0.0, 0.25, _tempo) * (1.0 - volta)
		_barras[i].offset_top = -alto if i else 0.0
		_barras[i].offset_bottom = 0.0 if i else alto
	var bate := clampf((_tempo - IMPACTO - 0.05) / 0.12, 0.0, 1.0)
	_textos.modulate.a = bate * (1.0 - volta)
	_nome.pivot_offset = Vector2(0, _nome.size.y / 2.0)
	_nome.scale = Vector2.ONE * lerpf(2.0, 1.0, bate)
	_clarao.color.a = 0.75 * clampf(1.0 - (_tempo - IMPACTO) / 0.16, 0.0, 1.0) if _tempo >= IMPACTO else 0.0
	if not _estreia:
		_clarao.color.a = maxf(_clarao.color.a, smoothstep(FIM - 0.14, FIM, _tempo))
	if _hamburguer:
		_virar_hamburguer()
	if _tocados == 0 and _tempo >= 0.62:
		_tocados = 1
		Som.tocar("dash", -4.0)
	if _tocados == 1 and _tempo >= 1.2:
		_tocados = 2
		Som.tocar("dash")
	if _tocados == 2 and _tempo >= IMPACTO:
		_tocados = 3
		if _tempo < FIM:
			_bater()


func _filmar() -> void:
	var i := 0
	while i < CAMERA.size() - 1 and _tempo > CAMERA[i + 1][0]:
		i += 1
	var de: Array = CAMERA[i]
	var ate: Array = CAMERA[mini(i + 1, CAMERA.size() - 1)]
	var x := clampf((_tempo - de[0]) / maxf(0.001, ate[0] - de[0]), 0.0, 1.0)
	x = 1.0 - pow(1.0 - x, 3.0) if i == CAMERA.size() - 2 else smoothstep(0.0, 1.0, x)
	var v: Array[float] = []
	for n in de.size():
		v.append(lerpf(de[n], ate[n], x))
	var a := deg_to_rad(v[1])
	var pes := _modelo.global_position
	var olho := pes + Vector3(sin(a) * v[3], v[2], cos(a) * v[3])
	var alvo := pes + Vector3(0, v[4], 0) + Vector3(cos(a), 0, -sin(a)) * v[7]
	# No pulo, a cabeça não sai do quadro.
	alvo.y += _modelo.pulo() * 0.7
	var plano := Transform3D(Basis.looking_at(alvo - olho) * Basis(Vector3.BACK, deg_to_rad(v[6])), olho)
	var mergulho := smoothstep(0.0, CAMERA[0][0], _tempo)
	if _estreia:
		mergulho *= 1.0 - smoothstep(FIM, FIM + 0.5, _tempo)
	_camera.global_transform = _saida.interpolate_with(plano, mergulho)
	_camera.fov = lerpf(_lente, v[5], mergulho)


func _bater() -> void:
	Som.tocar("impacto_forte", 2.0)
	if SONS.has(_id):
		Som.tocar(SONS[_id])
	var pai := get_parent_node_3d()
	var pes := _modelo.global_position
	Efeitos.estilhacos(pai, pes + Vector3(0, 0, -0.6), _cor, 26, 8.0)
	Efeitos.onda(pai, pes, 2.6, _cor, 0.0)
	Efeitos.onda(pai, pes, 3.6, _cor.lightened(0.5), 0.08)
	if _id in RASTRO:
		Tinta.pincelada(_modelo, 1.7, 0.7, 200, Vector3(0, 0.75, 0), _cor.lightened(0.3), 0.4)
	if _id == "gian":
		_soltar_fumaca()


func _soltar_fumaca() -> void:
	var p := CPUParticles3D.new()
	p.mesh = Formas.esfera(0.15)
	p.material_override = Tinta.pintar(Color("ffc4de"), 0.5)
	p.amount = 34
	p.lifetime = 0.8
	p.one_shot = true
	p.explosiveness = 0.55
	# Para o lado oposto ao nome na tela.
	p.direction = Vector3(1.0, 0.25, -0.5)
	p.spread = 24.0
	p.gravity = Vector3(0, 0.6, 0)
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 2.6
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.5
	p.position = Vector3(0.4, 1.4, -0.3)
	_modelo.add_child(p)
	p.emitting = true


## Sobe da espátula, dá duas voltas e cai nela na batida.
func _virar_hamburguer() -> void:
	var x := clampf((_tempo - 1.0) / (IMPACTO - 1.0), 0.0, 1.0)
	_hamburguer.global_position = _modelo.ponta_da_arma() + Vector3(0, 0.06 + sin(x * PI) * 1.0, 0)
	_hamburguer.rotation = Vector3(x * TAU * 2.0, 0, 0)
