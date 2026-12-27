class_name Refugio
extends Node3D

## Quem vive no lobby entre as partidas: o mercador na barraca, o bot no posto, e a cena de quem chega.

signal chegou
## O bot está falando dos portais: hora de acender.
signal falou_dos_portais

## Encostada na borda esquerda, de lado, virada para o meio da ilha.
const BARRACA := Vector3(-12.4, 0, -1.5)
const GIRO := 1.0
## Frente da barraca: 2,6 para a frente dela, já girado (seno e cosseno de GIRO).
const BALCAO := BARRACA + Vector3(2.19, 0, 1.4)
const INICIO := Vector3(0, 0, 13.0)
const PARADA := Vector3(0, 0, -0.5)

## Onde o bot fica.
const POSTO := Vector3(0, 2.9, -12.0)
const TAMANHO_DO_BOT := 4.6
## Quem fala, o texto e o que acontece quando a fala começa. Em "eu", o texto sai da tabela indicada.
const FALAS := [
	["bot", "Você morreu. Eu catei os seus pedacinhos e colei aqui, no Cache.", "chegar"],
	["eu", QUEIXAS, ""],
	["bot", "Morreu porque está fraco. E está fraco porque falta upgrade.", ""],
	["eu", RESPOSTAS, ""],
	["bot", "As cartas da partida somem quando você cai. O upgrade comprado fica para sempre.", ""],
	["bot", "Vá até o mercador e compre um. É só seguir as setas.", "mercador"],
	["mercador", "Psiu! Aqui! Morto também compra!", ""],
	["bot", "Comprou? Entre num portal, um de cada lado meu, e tente de novo.", "portais"],
]
const PAPOS := ["Missão eu ainda não tenho.\nEstou juntando os pedaços.", "Eu salvei uma cópia sua.\nA qualidade caiu um pouco.", "Você gritou quando morreu.\nEu guardei o áudio."]

const QUEIXAS := {
	"iuri": "Fui barrado na minha própria porta.",
	"bampa": "Eu topei. Eu não devia ter topado.",
	"dantas": "Isso aqui precisa de um nerf urgente.",
	"aboema": "Fiquei mais branco ainda.",
	"junin": "Protagonista também apanha. Faz parte.",
	"crusi": "Errei um sinal na conta. Só um.",
	"zurui": "Eu avisei! Ninguém me escuta!",
	"markin": "Caí da moto. A culpa foi do cavalo.",
	"naka": "Apostei tudo e perdi. Acontece toda semana.",
	"italos": "Óbvio que ia dar errado. Óbvio.",
	"gian": "Acabou a bateria. A minha e a do pod.",
	"nico": "Meu melhor desenho ficou lá no chão.",
	"kaik": "Finalmente uma pausa.",
}
## O que cada um responde quando o bot chama de fraco.
const RESPOSTAS := {
	"iuri": "Fraco? Eu só estava esperando a transformação.",
	"bampa": "Fraco? Então me dá outro. Eu topo de novo.",
	"dantas": "Não sou fraco. Me nerfaram e não avisaram.",
	"aboema": "Fraco não. Eu estava era sem afinar.",
	"junin": "Isso é o começo do filme. Depois eu melhoro.",
	"crusi": "Fraco quanto? Quero ver essa conta.",
	"zurui": "Fraco nada! Vocês começaram sem mim!",
	"markin": "Fraco é o cavalo. Eu estava parado.",
	"naka": "Fraco não. Azarado. Na próxima eu recupero.",
	"italos": "Óbvio que não. O bicho que é roubado.",
	"gian": "Calma aí. Deixa eu puxar uma e a gente conversa.",
	"nico": "Pode falar que ficou feio. Mas fala com jeitinho.",
	"kaik": "Estou é cansado. Fraco é outra coisa.",
}
const BOAS_VINDAS := ["Voltou rápido. Que pena. Para você.", "De novo? Já deixei o balcão limpo.", "Eu ouvi a pancada daqui.",
	"Não conto para ninguém. Conto para quase ninguém.", "Hoje durou mais. Ou eu cochilei."]

var mercador := Modelo.new("mercador")
var _luz := OmniLight3D.new()
var _placa := Label3D.new()
var bot := Bot.new()
var _placa_bot := Label3D.new()
var _camera: Camera3D
var _p: Personagem
var _camada := CanvasLayer.new()
var _legenda := Telas.Legenda.new()
var _passos: Tween
var _primeira := false
## Primeira derrota de verdade: sem pular. "Rever morte" ensina de novo, mas deixa pular.
var _obrigatoria := false
var _encenando := false
var _no_bot := false
var _forma := 0.0
var _tempo := 0.0
var _na_fala := 0.0
var _fala := -1
## Posição e alvo da câmera: onde está e para onde vai.
var _agora: Array = []
var _plano: Array = []
var _alvo := Vector3.ZERO
## Caminho de setas até a barraca, só para quem ainda está aprendendo.
var _trilha: Node3D
var _setas: Array[MeshInstance3D] = []
var _aponta: Node3D


func montar(sala: Sala) -> void:
	var madeira := Formas.fixo(Color("7a5232"))
	var escura := Formas.fixo(Color("4a3020"))
	var pecas := Node3D.new()
	pecas.position = BARRACA
	pecas.rotation.y = GIRO
	add_child(pecas)
	Formas.peca(pecas, Formas.caixa(Vector3(5.6, 0.06, 4.6)), Vector3(0, 0.03, 0.8), Formas.fixo(Color("5a2f52")))
	Formas.peca(pecas, Formas.caixa(Vector3(4.0, 0.95, 0.8)), Vector3(0, 0.48, 1.1), madeira)
	Formas.peca(pecas, Formas.caixa(Vector3(4.3, 0.12, 1.0)), Vector3(0, 1.0, 1.1), escura)
	for x: float in [-2.2, 2.2]:
		Formas.peca(pecas, Formas.cilindro(0.09, 3.3), Vector3(x, 1.65, -1.1), escura)
		Formas.peca(pecas, Formas.cilindro(0.09, 2.8), Vector3(x, 1.4, 1.3), escura)
	# Toldo listrado, atrás de quem vende para a câmera de cima não perder o rosto.
	for i in 7:
		var pano := Formas.peca(pecas, Formas.caixa(Vector3(0.7, 0.07, 1.5)), Vector3(-2.1 + i * 0.7, 3.2, -1.2),
				Formas.fixo(Color("a83a5a") if i % 2 else Color("e8d6b0")))
		pano.rotation.x = 0.25
	_mercadoria(pecas)
	for lugar: Vector3 in [Vector3(-2.7, 0.35, 0.4), Vector3(2.8, 0.35, 0.2), Vector3(2.75, 1.0, 0.2)]:
		Formas.peca(pecas, Formas.caixa(Vector3.ONE * 0.68), lugar, madeira).rotation.y = lugar.y
	mercador.rotation.y = PI
	pecas.add_child(mercador)
	_luz.light_color = Color("ffb45a")
	_luz.light_energy = 0.0
	_luz.omni_range = 13.0
	_luz.position = Vector3(0, 3.0, 2.4)
	pecas.add_child(_luz)
	_por_placa(_placa, Color("ffd9a0"), pecas, Vector3(0, 3.5, 0.6))
	bot.position = POSTO
	bot.scale = Vector3.ONE * TAMANHO_DO_BOT
	add_child(bot)
	bot._luz.omni_range = 12.0
	_por_placa(_placa_bot, Color("ffc2cc"), self, POSTO + Vector3(0, 4.9, 0))
	Formas.peca(self, Formas.cilindro(3.0, 0.25), Vector3(POSTO.x, 0.12, POSTO.z), Formas.fixo(Color("34305e")))
	Tinta.anel(self, 3.5, 0.3, Bot.VERMELHO, 0.04, 12.0).position += Vector3(POSTO.x, 0, POSTO.z)
	var forma := BoxShape3D.new()
	forma.size = Vector3(5.6, 4.0, 3.2)
	var corpo := StaticBody3D.new()
	corpo.position.y = 1.0
	Formas.colisao(corpo, forma, Vector3.ZERO)
	pecas.add_child(corpo)
	sala._coluna(Vector3(POSTO.x, 0, POSTO.z), 2.6)
	for x: float in [-3.6, 3.6]:
		sala._lampiao(pecas.transform * Vector3(x, 0, 2.2))


## O que está à venda em cima do balcão: frascos de vida e recarga, uma espada e notas empilhadas.
func _mercadoria(pecas: Node3D) -> void:
	var rolha := Formas.fixo(Color("c9a26a"))
	var aco := Formas.fixo(Color("c4ccd8"))
	for frasco: Array in [[-1.65, "e0485a"], [-1.05, "a06cf0"]]:
		var vidro := Formas.fixo(Color(frasco[1]), 1.1)
		Formas.peca(pecas, Formas.esfera(0.24), Vector3(frasco[0], 1.28, 1.1), vidro)
		Formas.peca(pecas, Formas.cilindro(0.09, 0.24), Vector3(frasco[0], 1.56, 1.1), vidro)
		Formas.peca(pecas, Formas.cilindro(0.11, 0.1), Vector3(frasco[0], 1.7, 1.1), rolha)
	var espada := Node3D.new()
	espada.position = Vector3(0.1, 1.12, 1.15)
	espada.rotation.y = 0.2
	pecas.add_child(espada)
	Formas.peca(espada, Formas.caixa(Vector3(0.95, 0.07, 0.17)), Vector3(0.2, 0, 0), aco)
	Formas.peca(espada, Formas.caixa(Vector3(0.09, 0.1, 0.44)), Vector3(-0.3, 0, 0), Formas.fixo(Color("ffd05a")))
	Formas.peca(espada, Formas.caixa(Vector3(0.28, 0.08, 0.1)), Vector3(-0.48, 0, 0), rolha)
	for i in 3:
		var maco := Formas.peca(pecas, Formas.caixa(Vector3(0.55, 0.13, 0.34)), Vector3(1.4, 1.13 + i * 0.14, 1.1),
				Formas.fixo(Color("4fbf85") if i % 2 == 0 else Color("8fe3a8")))
		maco.rotation.y = i * 0.35


func _por_placa(placa: Label3D, cor: Color, pai: Node3D, pos: Vector3) -> void:
	placa.font = Enfeites.LETRA
	placa.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	placa.no_depth_test = true
	placa.font_size = 56
	placa.outline_size = 20
	placa.pixel_size = 0.01
	placa.modulate = cor
	placa.outline_modulate = Enfeites.ESCURO
	placa.render_priority = 11
	placa.outline_render_priority = 10
	placa.position = pos
	placa.hide()
	pai.add_child(placa)


## Remonta quem morreu. Da primeira vez, o bot explica o lugar e o mercador chama.
func encenar(camera: Camera3D, p: Personagem, primeira: bool, obrigatoria := false) -> void:
	_obrigatoria = obrigatoria
	_camera = camera
	_p = p
	_primeira = primeira
	_encenando = true
	p.set_physics_process(false)
	p.olhar = Vector3.FORWARD
	p.modelo.rotation = Vector3.ZERO
	p.modelo.desfazer(1.0, p.ficha.cor)
	_forma = 3.2 if primeira else 2.2
	var luzes := Morte.brilhos(p.ficha.cor, true)
	luzes.position = p.position + Vector3(0, 0.9, 0)
	add_child(luzes)
	var t := luzes.create_tween()
	t.tween_interval(_forma - 0.8)
	t.tween_callback(luzes.set_emitting.bind(false))
	t.tween_interval(1.0)
	t.tween_callback(luzes.queue_free)
	Som.tocar("poder")
	_camada.layer = 5
	add_child(_camada)
	if primeira:
		bot.position = POSTO + Vector3(0, 22, 0)
		_camada.add_child(_legenda)
		_legenda.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		_acender()
	if not obrigatoria:
		_camada.add_child(Enfeites.pular(pular))
	_alvo = POSTO + Vector3(0, -0.6, 0)
	_plano = ombro(p.position, _alvo)
	# Começa perto e do lado, e recua para o ombro enquanto o corpo se junta.
	_agora = [p.position + Vector3(2.6, 1.0, 1.0), p.position + Vector3(0, 0.9, 0)]
	_filmar(0.0)


## Câmera por cima do ombro direito de quem está em pos, olhando para alvo.
static func ombro(pos: Vector3, alvo: Vector3) -> Array:
	var rumo := Vector3(alvo.x - pos.x, 0, alvo.z - pos.z).normalized()
	return [pos - rumo * 2.9 + rumo.cross(Vector3.UP) * 0.95 + Vector3(0, 2.0, 0), alvo]


func _filmar(delta: float) -> void:
	for i in 2:
		_agora[i] = _agora[i].lerp(_plano[i], 1.0 - exp(-(1.1 if _tempo < _forma else 3.5) * delta))
	_camera.look_at_from_position(_agora[0], _agora[1])


func _process(delta: float) -> void:
	# Uma travada não pode engolir a cena.
	delta = minf(delta, 0.05)
	_tempo += delta
	_correr_setas()
	if not _encenando:
		_conversar_com_o_bot()
		return
	_na_fala += delta
	if _tempo < _forma:
		_p.modelo.desfazer(1.0 - _tempo / _forma)
	elif _fala < 0:
		_p.modelo.desfazer(0.0)
		if not _primeira:
			_soltar()
			return
		_proxima()
	elif _fala < FALAS.size():
		var texto: String = _texto(_fala)
		bot.falando = FALAS[_fala][0] == "bot" and _na_fala < texto.length() / Telas.Legenda.LETRAS
		# Quem morre clicando na luta pularia a conversa inteira: o clique só vale com a fala já escrita.
		var escrita := _na_fala > texto.length() / Telas.Legenda.LETRAS + 0.4
		if _na_fala >= 1.5 + texto.length() / 19.0 or escrita and (Input.is_action_just_pressed("ataque") or Input.is_action_just_pressed("ui_accept")):
			_proxima()
	_plano = _enquadrar()
	if _tempo < _forma * 0.6:
		_plano[1] = _p.position + Vector3(0, 0.9, 0)
	_filmar(delta)


## Quem fala aparece de frente. Quando o assunto é um lugar, a câmera olha para ele por cima do ombro.
func _enquadrar() -> Array:
	if _primeira and _fala >= 0 and _fala < FALAS.size() and not FALAS[_fala][2] in ["mercador", "portais"]:
		match FALAS[_fala][0]:
			"bot":
				return [POSTO + Vector3(1.3, -0.9, 9.0), POSTO + Vector3(0, -0.7, 0)]
			"eu":
				var frente := _p.olhar
				return [_p.position + frente * 3.0 + frente.cross(Vector3.UP) * 0.8 + Vector3(0, 1.5, 0), _p.position + Vector3(0, 1.0, 0)]
			"mercador":
				var fora := Vector3(sin(GIRO), 0, cos(GIRO))
				return [BARRACA + fora * 6.0 + Vector3(0, 2.3, 0), BARRACA + Vector3(0, 1.3, 0)]
	return ombro(_p.position, _alvo)


func _texto(i: int) -> String:
	return FALAS[i][1][_p.id] if FALAS[i][0] == "eu" else FALAS[i][1]


func _proxima() -> void:
	_fala += 1
	_na_fala = 0.0
	if _fala >= FALAS.size():
		bot.falando = false
		_legenda.hide()
		if _passos and _passos.is_running():
			_passos.finished.connect(_soltar)
		else:
			_soltar()
		return
	if _fala > 0:
		# Corte seco entre quem fala, começando um passo atrás para a câmera ainda chegar perto.
		_cortar.call_deferred()
	# De perto, a placa sairia cortada.
	_placa.visible = FALAS[_fala][0] != "mercador"
	match FALAS[_fala][0]:
		"eu":
			_legenda.falar(_p.ficha.nome, _p.ficha.cor, _texto(_fala))
			Som.tocar("mensagem", -2.0)
		"bot":
			_legenda.falar("BOT DO SERVIDOR", Bot.VERMELHO, _texto(_fala))
			Som.tocar("aviso", -8.0)
		"mercador":
			_legenda.falar("MERCADOR", Color("ffb45a"), _texto(_fala))
			Som.tocar("mensagem", -2.0)
	match FALAS[_fala][2]:
		"chegar":
			var cai := bot.create_tween()
			cai.tween_property(bot, "position", POSTO, 0.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			cai.tween_callback(Som.tocar.bind("queda"))
			cai.tween_property(bot, "scale:y", TAMANHO_DO_BOT * 0.7, 0.08)
			cai.tween_property(bot, "scale:y", TAMANHO_DO_BOT, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
			_andar()
		"portais":
			falou_dos_portais.emit()
			_virar_para(POSTO)
			_alvo = POSTO + Vector3(0, -0.6, 0)
		"mercador":
			_acender()
			_virar_para(BALCAO)
			_alvo = BARRACA + Vector3(0, 1.5, 0)
			_abrir_trilha()


func _cortar() -> void:
	var novo := _enquadrar()
	if _agora[0].distance_to(novo[0]) > 1.0:
		_agora = [novo[0] + (novo[0] - novo[1]).normalized() * 1.2, novo[1]]


## Setas no chão até o balcão e uma maior quicando em cima da barraca.
func _abrir_trilha() -> void:
	if _trilha:
		return
	_trilha = Node3D.new()
	add_child(_trilha)
	var cor := Color("ffb45a")
	var rumo := (BALCAO - PARADA).normalized()
	for i in 8:
		var seta := Formas.peca(_trilha, Formas.seta(), PARADA + rumo * (1.6 + i * 1.1) + Vector3(0, 0.08, 0), Formas.material(cor, 1.6))
		seta.rotation.y = atan2(-rumo.x, -rumo.z)
		seta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_setas.append(seta)
	_aponta = Node3D.new()
	_trilha.add_child(_aponta)
	Formas.peca(_aponta, Formas.cilindro(0.0, 0.9, 0.75), Vector3(0, 0.45, 0), Formas.material(cor, 1.6))
	Formas.peca(_aponta, Formas.cilindro(0.3, 0.9), Vector3(0, 1.3, 0), Formas.material(cor, 1.6))
	dizer("COMPRE AQUI")
	_correr_setas()


func _correr_setas() -> void:
	if not _trilha:
		return
	for i in _setas.size():
		_setas[i].scale = Vector3.ONE * (1.1 + 0.8 * maxf(0.0, sin(_tempo * 6.0 - i * 0.8)))
	_aponta.position = BARRACA + Vector3(0, 4.6 + absf(sin(_tempo * 4.0)) * 0.6, 0)


func fechar_trilha() -> void:
	if _trilha:
		_trilha.queue_free()
		_trilha = null
		_setas.clear()


func _virar_para(alvo: Vector3) -> void:
	var d := alvo - _p.position
	_p.olhar = Vector3(d.x, 0, d.z).normalized()
	create_tween().tween_property(_p.modelo, "rotation:y", atan2(-d.x, -d.z), 0.4)


func _andar() -> void:
	_virar_para(PARADA)
	_p.modelo.mover = (PARADA - _p.position).normalized() * 3.6
	_passos = create_tween()
	_passos.tween_property(_p, "position", PARADA, 4.0)
	_passos.tween_callback(func() -> void: _p.modelo.mover = Vector3.ZERO)


func pular() -> void:
	if not _encenando or _obrigatoria:
		return
	if _primeira:
		_p.position = PARADA
	_soltar()


func dizer(texto: String) -> void:
	_placa.text = texto
	_placa.show()


## Portal na primeira visita, antes da primeira compra.
func barrar() -> void:
	_no_bot = true
	_tempo = 0.0
	_placa_bot.text = "Primeiro o mercador.\nCompre uma melhoria e volte."
	_placa_bot.show()


## Fala uma vez por visita ao posto dele.
func _conversar_com_o_bot() -> void:
	var longe := _p.position.distance_to(POSTO * Vector3(1, 0, 1))
	if longe > 7.0:
		_no_bot = false
	elif longe < 5.2 and not _no_bot:
		_no_bot = true
		_tempo = 0.0
		_placa_bot.text = PAPOS.pick_random()
		_placa_bot.show()
		Som.tocar("aviso", -8.0)
	bot.falando = _no_bot and _tempo < 1.6
	if _tempo > 5.0:
		_placa_bot.hide()


func _acender() -> void:
	mercador.pose = "acenando"
	create_tween().tween_property(_luz, "light_energy", 4.0, 0.5)


func _soltar() -> void:
	_encenando = false
	if _passos:
		_passos.kill()
	_camada.queue_free()
	_acender()
	if _primeira:
		_abrir_trilha()
	bot.position = POSTO
	_p.modelo.mover = Vector3.ZERO
	_p.modelo.desfazer(0.0)
	_p.set_physics_process(true)
	chegou.emit()
