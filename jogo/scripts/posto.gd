class_name Posto
extends Node3D

## Um acampamento do mapa aberto: barracas, fogueira, bandeira com o prêmio à vista e o baú que só abre depois da luta.

enum Estado { DORMINDO, LUTANDO, LIMPO, ABERTO }

const COR_CHAVE := Color("ffd05a")
const COR_RECRUTA := Color("6fd8ff")
const COR_HORDA := Color("ff7a3c")
const ALCANCE_BAU := 2.3

var tipo := "bando"
var premio := ""
var nivel := 1
var estado := Estado.DORMINDO
## Quem ainda vai aparecer aqui.
var cota := 0
var vivos: Array[Inimigo] = []
var elite: Inimigo
## A chave só sai uma vez, mesmo se a luta for largada depois.
var tem_chave := false
## Já foi visto de perto: aparece no mapa com o que tem dentro.
var visto := false

var _tampa: Node3D
var _correntes: Node3D
var _placa: Label3D
var _icone: Node3D
var _luz: OmniLight3D
var _tempo := 0.0


func _init(dados: Dictionary) -> void:
	tipo = dados.tipo
	premio = dados.premio
	nivel = dados.nivel
	position = dados.pos
	cota = cota_cheia()
	tem_chave = tipo == "chave"


func cota_cheia() -> int:
	var base := 66 + 16 * nivel
	return roundi(base * (1.6 if tipo == "horda" else 1.0))


func cor() -> Color:
	match tipo:
		"chave":
			return COR_CHAVE
		"recruta":
			return COR_RECRUTA
	return Sala.PREMIOS[premio].cor


func nome() -> String:
	match tipo:
		"chave":
			return "Chave da ponte"
		"recruta":
			return "Amigo preso"
		"horda":
			return "Horda: " + Sala.PREMIOS[premio].nome
	return Sala.PREMIOS[premio].nome


## Quem falta cair para o acampamento acabar.
func restam() -> int:
	return cota + vivos.size()


func vencido() -> bool:
	return estado in [Estado.LIMPO, Estado.ABERTO]


func _ready() -> void:
	var pano := Formas.fixo(Color("7a3b34") if tipo != "horda" else Color("8a4a1f"))
	var lona := Formas.fixo(Color("5d5a43"))
	var pau := Formas.fixo(Color("4a3322"))
	for i in 3 if tipo != "horda" else 4:
		var a := -PI * 0.86 + i * PI * (0.36 if tipo != "horda" else 0.24)
		var barraca := Node3D.new()
		barraca.position = Vector3(cos(a), 0, sin(a)) * 7.6
		barraca.rotation.y = -a - PI / 2.0
		add_child(barraca)
		var teto := PrismMesh.new()
		teto.size = Vector3(2.8, 1.9, 2.6)
		Formas.peca(barraca, teto, Vector3(0, 0.95, 0), pano if i % 2 else lona)
		var boca := PrismMesh.new()
		boca.size = Vector3(1.5, 1.4, 0.06)
		Formas.peca(barraca, boca, Vector3(0, 0.7, 1.3), Formas.fixo(Color("17121c")))
		Formas.peca(barraca, Formas.cilindro(0.06, 2.3), Vector3(0, 1.1, 1.34), pau)
	var fogo := Node3D.new()
	fogo.position = Vector3(3.6, 0, 1.0)
	add_child(fogo)
	for i in 5:
		var lenha := Formas.peca(fogo, Formas.cilindro(0.1, 1.1), Vector3(0, 0.14, 0), pau)
		lenha.rotation = Vector3(PI / 2.0, i * TAU / 5.0, 0)
	Formas.peca(fogo, Formas.cilindro(0.32, 0.9, 0.0), Vector3(0, 0.55, 0), Formas.fixo(Color("ff8a2c"), 2.6))
	Formas.peca(fogo, Formas.cilindro(0.18, 0.6, 0.0), Vector3(0, 0.5, 0.12), Formas.fixo(Color("ffe08a"), 3.0))
	_luz = OmniLight3D.new()
	_luz.light_color = Color(1.0, 0.55, 0.25)
	_luz.omni_range = 11.0
	_luz.position = Vector3(3.6, 1.8, 1.0)
	add_child(_luz)
	_icone = Node3D.new()
	_icone.position = Vector3(0, 2.9, 0)
	add_child(_icone)
	if tipo == "chave":
		chave(_icone, 1.0)
	_placa = Label3D.new()
	_placa.text = nome()
	_placa.font = Enfeites.LETRA
	_placa.font_size = 44
	_placa.outline_size = 14
	_placa.pixel_size = 0.014
	_placa.modulate = cor()
	_placa.outline_modulate = Enfeites.ESCURO
	_placa.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_placa.no_depth_test = true
	_placa.position = Vector3(0, 4.1, 0)
	add_child(_placa)
	if premio != "":
		var bau := bau_em(self, Vector3.ZERO, cor())
		_tampa = bau.get_node("tampa")
		_correntes = Node3D.new()
		bau.add_child(_correntes)
		for lado: float in [-1.0, 1.0]:
			var faixa := Formas.peca(_correntes, Formas.caixa(Vector3(0.14, 0.14, 2.3)), Vector3(0, 0.62, 0.0), Formas.fixo(Color("8f93a3")))
			faixa.rotation.y = lado * 0.95
	mudar(estado)


func _process(delta: float) -> void:
	_tempo += delta
	_luz.light_energy = 2.6 + sin(_tempo * 11.0) * 0.35 + sin(_tempo * 7.3) * 0.25
	_icone.rotation.y = _tempo * 1.6
	_icone.position.y = 2.9 + sin(_tempo * 2.4) * 0.15


func mudar(novo: Estado) -> void:
	estado = novo
	if not is_inside_tree():
		return
	_icone.visible = not vencido()
	_placa.visible = estado != Estado.ABERTO and not (vencido() and premio == "")
	if vencido():
		_placa.text = "Abra o baú"
	if _correntes:
		_correntes.visible = not vencido()
	if _tampa:
		_tampa.rotation.x = -1.9 if estado == Estado.ABERTO else 0.0


## Baú de madeira com ferragem na cor do prêmio. A tampa é o nó "tampa", que gira na dobradiça.
static func bau_em(pai: Node3D, pos: Vector3, tom: Color) -> Node3D:
	var bau := Node3D.new()
	bau.position = pos
	pai.add_child(bau)
	var madeira := Formas.fixo(Color("6e4526"))
	var ferro := Formas.fixo(tom.darkened(0.15), 0.35)
	Formas.peca(bau, Formas.caixa(Vector3(1.7, 0.75, 1.1)), Vector3(0, 0.38, 0), madeira)
	Formas.peca(bau, Formas.caixa(Vector3(1.5, 0.1, 0.9)), Vector3(0, 0.74, 0), Formas.fixo(tom, 1.8))
	var tampa := Node3D.new()
	tampa.name = "tampa"
	tampa.position = Vector3(0, 0.76, -0.55)
	bau.add_child(tampa)
	Formas.peca(tampa, Formas.caixa(Vector3(1.76, 0.34, 1.16)), Vector3(0, 0.17, 0.55), madeira)
	Formas.peca(tampa, Formas.caixa(Vector3(1.4, 0.16, 0.8)), Vector3(0, 0.4, 0.55), madeira)
	Formas.peca(tampa, Formas.caixa(Vector3(0.3, 0.34, 0.1)), Vector3(0, 0.05, 1.16), Formas.fixo(tom, 1.2))
	for x: float in [-0.62, 0.62]:
		Formas.peca(bau, Formas.caixa(Vector3(0.16, 0.8, 1.16)), Vector3(x, 0.4, 0), ferro)
		Formas.peca(tampa, Formas.caixa(Vector3(0.16, 0.4, 1.22)), Vector3(x, 0.2, 0.55), ferro)
	return bau


static func chave(pai: Node3D, tamanho: float) -> void:
	var ouro := Formas.fixo(COR_CHAVE, 1.1)
	var no := Node3D.new()
	no.scale = Vector3.ONE * tamanho
	pai.add_child(no)
	var aro := TorusMesh.new()
	aro.inner_radius = 0.2
	aro.outer_radius = 0.42
	Formas.peca(no, aro, Vector3(0, 0.5, 0), ouro).rotation.x = PI / 2.0
	Formas.peca(no, Formas.caixa(Vector3(0.17, 1.0, 0.17)), Vector3(0, -0.35, 0), ouro)
	for y: float in [-0.78, -0.48]:
		Formas.peca(no, Formas.caixa(Vector3(0.34, 0.15, 0.17)), Vector3(0.2, y, 0), ouro)
