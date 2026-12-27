class_name MorteDoChefe
extends Node3D

## O fim do chefe, filmado: ele cai de barriga para cima, pede desculpa, leva o último golpe,
## racha em luz e explode nas mensagens que tinha engolido.

signal acabou

const VIROU := 1.4
const DESCULPA := 1.9
const BOTAS := 5.0
const ANDA := 8.2
const RECADO := 9.3
const GOLPE := 12.6
const RACHA := GOLPE + Apresentacao.IMPACTO
const EXPLODE := RACHA + 2.6
const DOURADA := EXPLODE + 2.6
const FIM := DOURADA + 4.6
const ESPERA_PULAR := 1.2
## O clique leva para o próximo destes momentos.
const PASSOS := [DESCULPA, BOTAS, ANDA, GOLPE]
const CARTAS := 26
const OURO := Color("ffd05a")
## Onde fica quem bate, na frente do chefe.
const POSTO := 7.0

const NOME := "Caranguejão da Praia"
const PEDIDO := "Tá bom, tá bom, parei! Desculpa pelo hardcore! Foi só um beliscão!"
const BOTAS_COM_BAMPA := "Bampa, leva as botas! Eu nem usei! Eu tenho oito pés, elas nem servem!"
const BOTAS_SEM_BAMPA := "Fala para o Bampa que as botas dele estão guardadas! As duas! Eu tenho oito pés!"
const RECADOS := {
	"bampa": "Quarenta horas de personagem. Quarenta! Isso aqui é pelo hardcore.",
	"iuri": "Entrada só com nome na lista. E o seu não está.",
	"dantas": "Pedido de desculpa indeferido. Cabe recurso, mas não vai dar tempo.",
	"aboema": "Essa é para o Bampa. Em mi menor.",
	"junin": "Todo protagonista tem a cena do golpe final. Fica paradinho.",
	"crusi": "Oito patas, uma batida, zero caranguejo. A conta fecha.",
	"zurui": "Desculpa errada. Tom errado, hora errada. Tudo errado.",
	"markin": "Saindo um caranguejo no capricho. É para viagem?",
	"naka": "Apostei que você caía hoje. Nada pessoal, é investimento.",
	"italos": "Pela primeira vez alguém teve um dia pior que o meu.",
	"gian": "Bota usada vende bem. Mas primeiro, respira fundo aí.",
	"nico": "Fica assim, a pose está ótima. Só falta a última pincelada.",
	"kaik": "Bati o ponto. Agora bato em você.",
}

## Os testes desligam, como a Novela.
static var ligada := true

var _camera: Camera3D
var _quem: String
var _tem_bampa: bool
var _pivo := Node3D.new()
var _chefe: Modelo
var _modelo: Modelo
var _quadros: Array
var _feixes: Array[MeshInstance3D] = []
var _tinta_dos_feixes: StandardMaterial3D
var _luz := OmniLight3D.new()
var _cartas: Array[Node3D] = []
var _destinos: Array[Vector3] = []
var _foto: Cacos
var _mundo: int
var _legenda := Telas.Legenda.new()
var _branco := ColorRect.new()
var _titulo: Label
var _tempo := 0.0
var _tremor := 0.0
var _acabou := false


## Bate o Bampa, se estiver no time. Senão, quem você está jogando.
func _init(camera: Camera3D, protagonista: String, tem_bampa: bool, mundo := 0) -> void:
	_camera = camera
	_mundo = mundo
	_tem_bampa = tem_bampa
	_quem = "bampa" if tem_bampa else protagonista


func _ready() -> void:
	_chefe = Modelo.new("caranguejo")
	_chefe.scale = Vector3.ONE * Chefe.TAMANHO
	_chefe.rotation.y = PI
	_chefe.position.y = -_meio()
	_pivo.position.y = _meio()
	_pivo.add_child(_chefe)
	add_child(_pivo)
	# Troca a pintura já aqui: compilar na hora de rachar trava a imagem.
	_chefe.desfazer(0.0, OURO)
	_modelo = Modelo.new(_quem)
	_modelo.position = Vector3(0, 0, 15.0)
	_modelo.hide()
	add_child(_modelo)
	_quadros = _modelo.quadros_da_cena(Apresentacao.GOLPES[_quem])
	_luz.light_color = OURO
	_luz.light_energy = 0.0
	_luz.omni_range = 18.0
	_luz.position.y = 3.0
	add_child(_luz)
	_por_feixes()
	for i in CARTAS:
		_por_carta(i)
	_por_tela()
	Som.tocar("puxao")


func _meio() -> float:
	return 2.2 * Chefe.TAMANHO


func _por_feixes() -> void:
	_tinta_dos_feixes = StandardMaterial3D.new()
	_tinta_dos_feixes.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tinta_dos_feixes.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_tinta_dos_feixes.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_tinta_dos_feixes.cull_mode = BaseMaterial3D.CULL_DISABLED
	_tinta_dos_feixes.albedo_color = Color(OURO, 0.22)
	var cone := CylinderMesh.new()
	cone.height = 12.0
	cone.top_radius = 0.9
	cone.bottom_radius = 0.05
	cone.radial_segments = 6
	for i in 11:
		var feixe := Formas.peca(_pivo, cone, Vector3.ZERO, _tinta_dos_feixes)
		feixe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var rumo := Vector3.UP.rotated(Vector3.RIGHT, 0.5 + fmod(i * 0.77, 2.2)).rotated(Vector3.UP, i * 2.4)
		feixe.quaternion = Quaternion(Vector3.UP, rumo)
		feixe.position = rumo * 6.0
		feixe.hide()
		_feixes.append(feixe)


## Uma foto ou uma mensagem do canal, ainda dentro do casco.
func _por_carta(i: int) -> void:
	var com_foto := Mensagens.TODAS.filter(func(m: Dictionary) -> bool: return m.has("img"))
	var so_texto := Mensagens.TODAS.filter(func(m: Dictionary) -> bool: return not m.has("img") and str(m.get("t", "")).length() in range(4, 30))
	var carta := Node3D.new()
	carta.hide()
	add_child(carta)
	if i % 2 == 0:
		var m: Dictionary = com_foto[(i / 2) % com_foto.size()]
		_placa(carta, Vector2(2.0, 1.26), Color("f4efe2"))
		var foto := Sprite3D.new()
		foto.texture = load("res://cartas/%s.png" % m.img)
		foto.pixel_size = 1.76 / foto.texture.get_width()
		foto.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		foto.position.z = 0.02
		carta.add_child(foto)
	else:
		var m: Dictionary = so_texto[(i / 2) % so_texto.size()]
		var texto := Label3D.new()
		texto.text = m.t
		texto.font = Enfeites.LETRA
		texto.font_size = 40
		texto.pixel_size = 0.008
		texto.position.z = 0.02
		texto.modulate = Elenco.FICHAS[m.q].cor.lightened(0.4)
		var largo := Enfeites.LETRA.get_string_size(m.t, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x * 0.008
		_placa(carta, Vector2(largo + 0.4, 0.6), Color("2b2640"))
		carta.add_child(texto)
	_cartas.append(carta)
	var a := i * 2.4
	_destinos.append(Vector3(cos(a) * (3.0 + i % 5 * 1.5), 2.2 + fmod(i * 1.7, 8.0), sin(a) * 4.0 - 2.0))


func _placa(pai: Node3D, tamanho: Vector2, cor: Color) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = tamanho
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = cor
	return Formas.peca(pai, q, Vector3.ZERO, m)


func _por_tela() -> void:
	var camada := CanvasLayer.new()
	camada.layer = 5
	add_child(camada)
	camada.add_child(_legenda)
	_legenda.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_titulo = Label.new()
	_foto = Cacos.new(Loja.cacos, _mundo)
	_foto.hide()
	camada.add_child(_foto)
	_foto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_titulo.text = "PEDAÇO RECUPERADO: %d DE %d" % [_foto.achados.size(), Partida.MUNDOS.size()]
	_titulo.add_theme_font_override("font", Enfeites.LETRA)
	_titulo.add_theme_font_size_override("font_size", 44)
	_titulo.add_theme_color_override("font_color", OURO)
	_titulo.add_theme_color_override("font_outline_color", Enfeites.ESCURO)
	_titulo.add_theme_constant_override("outline_size", 16)
	_titulo.modulate.a = 0.0
	camada.add_child(_titulo)
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_titulo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_titulo.offset_top = 56.0
	_branco.color = Color.WHITE
	_branco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(_branco)
	_branco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	camada.add_child(Enfeites.pular(pular))


func _input(evento: InputEvent) -> void:
	var clicou: bool = evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT
	if clicou or evento.is_action_pressed("ui_accept"):
		avancar()


## Só passa a fala que já deu para ler: quem estava batendo no chefe ainda está clicando.
func avancar() -> void:
	for i in PASSOS.size() - 1:
		if _tempo > PASSOS[i] + 1.3 and _tempo < PASSOS[i + 1]:
			_tempo = PASSOS[i + 1] - 0.001
			return


func pode_pular() -> bool:
	return _tempo > ESPERA_PULAR


func pular() -> void:
	if pode_pular() and not _acabou:
		_acabou = true
		acabou.emit()


func _process(delta: float) -> void:
	if _acabou:
		return
	# Uma travada não come a cena.
	delta = minf(delta, 0.05)
	var antes := _tempo
	_tempo += delta
	_tremor = maxf(0.0, _tremor - delta * 1.2)
	var passou := func(quando: float) -> bool: return antes < quando and _tempo >= quando
	if passou.call(VIROU):
		_tremer(0.5, "ult_queda")
		Efeitos.onda(self, Vector3.ZERO, 7.0, Color("d8c49a"), 0.0)
	if passou.call(DESCULPA):
		_legenda.falar(NOME, Color("ff8a5a"), PEDIDO)
	if passou.call(BOTAS):
		_legenda.falar(NOME, Color("ff8a5a"), BOTAS_COM_BAMPA if _tem_bampa else BOTAS_SEM_BAMPA)
	if passou.call(ANDA):
		_legenda.falar("", Color.WHITE, "")
		_modelo.show()
	if passou.call(RECADO):
		_legenda.falar(Elenco.FICHAS[_quem].nome, Elenco.FICHAS[_quem].cor.lightened(0.2), RECADOS[_quem])
	if passou.call(GOLPE):
		_legenda.falar("", Color.WHITE, "")
	if passou.call(GOLPE + 1.2):
		Som.tocar("dash")
	if passou.call(RACHA):
		_tremer(0.6, "impacto_forte")
		if Apresentacao.SONS.has(_quem):
			Som.tocar(Apresentacao.SONS[_quem])
		Efeitos.estilhacos(self, Vector3(0, 1.4, POSTO - 1.6), Elenco.FICHAS[_quem].cor, 30, 9.0)
	for i in 4:
		if passou.call(RACHA + 0.5 + i * 0.5):
			_tremer(0.15 + i * 0.08, "impacto")
	if passou.call(EXPLODE):
		_explodir()
	if passou.call(EXPLODE + 0.7) and _tem_bampa:
		_legenda.falar("Bampa", Elenco.FICHAS.bampa.cor.lightened(0.2), "Hardcore vingado! Agora, cadê as minhas botas?")
	if passou.call(DOURADA):
		_legenda.falar("", Color.WHITE, "")
		_foto.show()
		Som.tocar("puxao")
	if passou.call(DOURADA + Cacos.ENCAIXA):
		_tremer(0.25, "escudo")
		Som.tocar("poder")
	_posar()
	_filmar()
	if _tempo >= FIM:
		pular()


func _tremer(forca: float, som: String) -> void:
	_tremor = maxf(_tremor, forca)
	Som.tocar(som)


func _explodir() -> void:
	_tremer(0.9, "estouro")
	Som.tocar("apagao")
	_pivo.hide()
	Efeitos.estilhacos(self, Vector3(0, 2.0, 0), Color("c4553a"), 60, 16.0)
	Efeitos.estilhacos(self, Vector3(0, 2.0, 0), OURO, 40, 20.0)
	Efeitos.onda(self, Vector3.ZERO, 12.0, OURO, 0.0)
	for carta in _cartas:
		carta.show()


func _posar() -> void:
	# Cambaleia, pula e cai de casco no chão. Depois só esperneia.
	var vira := smoothstep(0.5, VIROU, _tempo)
	var esperneia := sin(_tempo * 13.0) * 0.07 * float(_tempo > VIROU and _tempo < RACHA)
	var treme := sin(_tempo * 70.0) * 0.05 * smoothstep(RACHA, EXPLODE, _tempo)
	_pivo.rotation.z = vira * PI + esperneia + treme + sin(_tempo * 20.0) * 0.06 * float(_tempo < 0.5)
	# De casco no chão, inclinado: assim os olhos não furam o piso.
	_pivo.rotation.x = vira * -0.42
	_pivo.position.y = _meio() + sin(vira * PI) * 3.0 - vira * 1.9
	if _tempo >= GOLPE:
		_modelo.position.z = POSTO
		_modelo.encenar(_quadros, minf(_tempo - GOLPE, Apresentacao.FIM))
	elif _tempo >= ANDA:
		var antes := _modelo.position.z
		_modelo.position.z = lerpf(15.0, POSTO, clampf((_tempo - ANDA) / 2.2, 0.0, 1.0))
		_modelo.mover = Vector3(0, 0, -3.6 if antes != _modelo.position.z else 0.0)
	var racha := clampf((_tempo - RACHA) / (EXPLODE - RACHA), 0.0, 1.0)
	_chefe.desfazer(racha * 0.35, OURO)
	for i in _feixes.size():
		var abre := clampf(racha * _feixes.size() * 1.1 - i, 0.0, 1.0)
		_feixes[i].visible = abre > 0.0
		_feixes[i].scale = Vector3(abre, 1.0, abre)
	_luz.light_energy = racha * 7.0 if _tempo < EXPLODE else 3.0
	var voo := maxf(0.0, _tempo - EXPLODE)
	var saiu := 1.0 - exp(-2.6 * voo)
	for i in _cartas.size():
		_cartas[i].position = Vector3(0, 2.5, 0).lerp(_destinos[i].rotated(Vector3.UP, voo * 0.12), saiu) + Vector3(0, sin(voo * 1.6 + i) * 0.2, 0)
		_cartas[i].basis = _camera.basis * Basis(Vector3.BACK, sin(i * 5.0) * 0.25 + (1.0 - saiu) * 6.0)
	_foto.por(_tempo - DOURADA)
	_titulo.modulate.a = smoothstep(Cacos.ENCAIXA, Cacos.ENCAIXA + 0.4, _tempo - DOURADA)
	_branco.color.a = maxf(1.0 - _tempo / 0.35, 0.0)
	if _tempo >= EXPLODE:
		_branco.color.a = maxf(1.0 - (_tempo - EXPLODE) / 0.7, 0.0)
	elif _tempo >= RACHA:
		_branco.color.a = maxf(0.7 - (_tempo - RACHA) / 0.2, smoothstep(EXPLODE - 0.25, EXPLODE, _tempo))
	_branco.color.a = maxf(_branco.color.a, smoothstep(FIM - 0.5, FIM - 0.05, _tempo))


## Um corte por momento: a queda, a cara dele, o ombro de quem bate, o golpe de lado, a volta e a chuva.
func _filmar() -> void:
	var olho: Vector3
	var alvo := Vector3(0, 2.6, 0)
	if _tempo < DESCULPA:
		olho = Vector3(8.5, 3.0, 12.5).lerp(Vector3(7.5, 2.6, 11.5), _tempo / DESCULPA)
	elif _tempo < ANDA:
		olho = Vector3(2.6, 2.4, 13.0).lerp(Vector3(-1.6, 2.0, 11.2), (_tempo - DESCULPA) / (ANDA - DESCULPA))
	elif _tempo < GOLPE:
		olho = Vector3(1.5, 2.1, _modelo.position.z + 3.4)
	elif _tempo < RACHA + 0.35:
		olho = Vector3(-5.2, 1.4, 9.6).lerp(Vector3(-4.2, 1.3, 9.2), (_tempo - GOLPE) / Apresentacao.IMPACTO)
		alvo = Vector3(0, 1.6, 5.6)
	elif _tempo < EXPLODE:
		var a := lerpf(-0.7, 2.6, smoothstep(RACHA, EXPLODE, _tempo))
		olho = Vector3(sin(a) * 13.0, 4.5, cos(a) * 13.0)
	else:
		var voo := smoothstep(EXPLODE, DOURADA, _tempo)
		olho = Vector3(0, 2.4, 14.5)
		alvo = Vector3(0, lerpf(3.0, 5.0, voo), 0).lerp(Vector3(0, 3.0, 9.4), smoothstep(DOURADA, DOURADA + 1.3, _tempo))
	olho += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _tremor * 0.4
	_camera.look_at_from_position(to_global(olho), to_global(alvo))
