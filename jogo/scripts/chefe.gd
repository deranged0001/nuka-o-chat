class_name Chefe
extends Inimigo

## Caranguejão da Praia: o que matou o Bampa no hardcore.
## Com pinça inteira, nada passa do casco. Sem as duas, ele tomba e leva mais.
## Na maré ele mergulha: ninguém bate em ninguém, e só o lugar verde salva.

signal abalou(forca: float)
signal chamou(quantos: int)

const TAMANHO := 1.4
const OURO := Color("ffd05a")
const AZUL := Color("4fb8ff")
const VERMELHO := Color("ff5a4d")
const VIDA := 3200
const VIDA_DA_PINCA := 320
const TOMBO := 6.0
const VOLTA_DA_PINCA := 18.0
const TEMPO_MARE := 8.0
## Parte da vida máxima que a onda tira de quem ficou fora do verde.
const DANO_MARE := 0.8
const FUNDO := -7.0
const TRAUMA := 5.0
const GOLPES: Array[String] = ["pezinhos", "bolhas", "investida", "pincada"]

## Ele provoca, o Bampa responde.
const CONVERSAS: Array[Array] = [
	["Bampa! Quanto tempo!", "Você de novo não, pô!"],
	["Eu ainda uso as suas botas.", "Eram verdes! Eram verdes!"],
	["Nível alto, hein? Seria uma pena.", "Dessa vez eu trouxe amigo!"],
	["Hardcore só tem uma vida, Bampa.", "Por isso que eu fiz outro char!"],
	["Vem tomar um banho de mar.", "Eu tenho trauma de praia, sai!"],
	["Você caiu para um caranguejo.", "Era elite! ERA ELITE!"],
]
const SEM_BAMPA: Array[String] = ["Cadê o Bampa? Ainda estou com o loot dele.", "Fala para o Bampa que eu mandei um beijo.", "Mais um char para a coleção."]

var pincas: Array[Pinca] = []
var tombado := 0.0

var _acao := ""
var _t := 1.5
var _fila: Array[String] = []
var _mares := 0
var _sem_pincas := 0.0
var _concha: Pezinho
var _agua: MeshInstance3D
var _avisou_casco := 0.0
var _onda: MeshInstance3D
var _corrida := Vector3.ZERO
var _faixa: MeshInstance3D
var _lado := 1.0
var _papo := 5.0
var _conversa := 0
var _resposta := ""
var _bampa_caiu := false
var _balao := Label3D.new()
var _tempo_balao := 0.0


func _init(fator_dano := 1.0) -> void:
	super("caranguejo", 1.0, true, fator_dano)
	raio_corpo = 2.3 * TAMANHO
	_porte = 3.0 * TAMANHO


func _ready() -> void:
	super()
	_modelo.scale = Vector3.ONE * TAMANHO
	collision_mask = 1
	_balao.font = Enfeites.LETRA
	_balao.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_balao.no_depth_test = true
	_balao.font_size = 40
	_balao.outline_size = 14
	_balao.pixel_size = 0.012
	_balao.position.y = 4.6 * TAMANHO
	_balao.hide()
	add_child(_balao)
	_criar_pincas()


func falar(texto: String) -> void:
	_balao.text = texto
	_balao.show()
	_tempo_balao = 3.0


func _criar_pincas() -> void:
	for lado: float in [-1.0, 1.0]:
		var malha: Node3D = _modelo.find_child("PincaD" if lado > 0.0 else "PincaE", true, false)
		malha.show()
		var p := Pinca.new(malha, lado, VIDA_DA_PINCA)
		p.equipe = equipe
		p.levou.connect(func(quem: Inimigo, valor: int) -> void: levou.emit(quem, valor))
		p.vida.morreu.connect(_ao_quebrar.bind(p))
		add_child(p)
		pincas.append(p)
	_por_pincas()


func _por_pincas() -> void:
	for p in pincas:
		p.position = (Vector3(2.0 * p.lado, 0, -2.2) * TAMANHO).rotated(Vector3.UP, _modelo.rotation.y)


func _ao_quebrar(p: Pinca) -> void:
	pincas.erase(p)
	Efeitos.estilhacos(get_parent(), p.global_position + Vector3.UP, OURO, 26, 13.0)
	Som.tocar("impacto_forte")
	abalou.emit(0.6)
	var bampa := _bampa()
	if bampa:
		bampa.falar("Essa foi pelo meu hardcore!")
	if pincas.is_empty():
		_sem_pincas = VOLTA_DA_PINCA
		tombar()


func tombar() -> void:
	_largar_golpe()
	tombado = TOMBO
	Efeitos.onda(get_parent(), global_position, 9.0, OURO, 0.0)
	abalou.emit(0.75)
	falar("Minhas patinhas!")
	Som.tocar("impacto_forte")


## Limpa tudo que o golpe atual deixou na tela.
func _largar_golpe() -> void:
	_golpe = null
	if na_mare():
		_submergir(false)
	_acao = ""
	_t = 1.0
	# Um por um: lista não aceita objeto que já foi apagado.
	if is_instance_valid(_concha):
		_concha.queue_free()
	if is_instance_valid(_agua):
		_agua.queue_free()
	if is_instance_valid(_onda):
		_onda.queue_free()
	if is_instance_valid(_faixa):
		_faixa.queue_free()


func receber(valor: int, impulso: Vector3, carrega := true) -> bool:
	if na_mare():
		return false
	if fechado():
		# Faísca, tinido e as pinças acendem. Nenhum número sai.
		if _avisou_casco <= 0.0:
			_avisou_casco = 0.3
			Efeitos.estilhacos(get_parent(), global_position + _direcao * raio_corpo * 0.8 + Vector3(0, 1.8, 0), Color("dfe8f5"), 9, 9.0)
			Som.tocar("escudo", -6.0)
			for p in pincas:
				p.chamar_atencao()
		return false
	if tombado > 0.0:
		valor = roundi(valor * 1.5)
	return super(valor, impulso, carrega)


func empurrar(_forca: Vector3) -> void:
	pass


func hipnotizar(_tempo_preso: float) -> void:
	pass


func travar(_tempo_preso: float) -> void:
	pass


## O casco não deixa passar nada.
func fechado() -> bool:
	return tombado <= 0.0 and not pincas.is_empty()


func na_mare() -> bool:
	return _acao == "mare"


## No fundo ele some da mira de todo mundo e ninguém esbarra nele.
func _submergir(sim: bool) -> void:
	collision_layer = 0 if sim else 4
	for ini: Inimigo in [self] + pincas:
		if sim:
			ini.remove_from_group("inimigos")
		else:
			ini.add_to_group("inimigos")
	for p in pincas:
		p.visible = not sim
	if sim:
		_brasa = 0.0
		_veneno = 0.0
		_gelado = 0.0
	Efeitos.estilhacos(get_parent(), global_position + Vector3.UP, AZUL, 40, 14.0)
	Efeitos.onda(get_parent(), global_position, 8.0, AZUL, 0.0)


func _physics_process(delta: float) -> void:
	_arder(delta)
	if vida.atual <= 0:
		return
	_fragil = maxf(0.0, _fragil - delta)
	_avisou_casco -= delta
	_tempo_balao -= delta
	if _tempo_balao <= 0.0:
		_balao.hide()
	velocity = Vector3.ZERO
	_conversar(delta)
	if tombado > 0.0:
		tombado -= delta
	else:
		if pincas.is_empty() and not na_mare():
			_sem_pincas -= delta
			if _sem_pincas <= 0.0:
				_criar_pincas()
				for p in pincas:
					Efeitos.estilhacos(get_parent(), p.global_position + Vector3.UP, OURO, 18, 8.0)
				Som.tocar("escudo")
		_lutar(delta)
	_modelo.rotation.y = atan2(-_direcao.x, -_direcao.z)
	_modelo.rotation.z = lerpf(_modelo.rotation.z, 0.3 if tombado > 0.0 else sin(Time.get_ticks_msec() * 0.012) * 0.04, 0.2)
	_modelo.position.y = move_toward(_modelo.position.y, FUNDO if na_mare() else (-0.35 if tombado > 0.0 else 0.0), 14.0 * delta)
	_por_pincas()
	move_and_slide()
	position.y = 0.0


func _lutar(delta: float) -> void:
	var alvo := equipe.mais_perto(global_position)
	if alvo == null:
		return
	_t -= delta
	if _acao == "":
		_andar_de_lado(alvo)
		if _t <= 0.0:
			_escolher(alvo)
		return
	match _acao:
		"bolhas":
			_mirar_em(alvo)
			_proximo_tiro -= delta
			if _proximo_tiro <= 0.0:
				_proximo_tiro = 0.13 if _furia() else 0.17
				_giro += 0.34
				for i in 4:
					_atirar(Vector3.FORWARD.rotated(Vector3.UP, _giro + i * TAU / 4.0), 7.0)
				Som.tocar("tiro", -14.0)
		"avisa_investida":
			if _t <= 0.0:
				_acao = "investida"
				_t = 0.75
				_golpe = Golpe.new(_dados.dano, raio_corpo, 360, 14.0)
				Som.tocar("dash")
			return
		"investida":
			velocity = _corrida * 19.0
			if _golpe:
				_golpe.processar(delta, global_position, _corrida, get_tree().get_nodes_in_group("time"))
		"mare":
			(_onda.material_override as ShaderMaterial).set_shader_parameter("raio", lerpf(14.0, 2.5, _t / TEMPO_MARE))
			_agua.position.y = lerpf(1.0, 0.1, _t / TEMPO_MARE)
			_concha.position.y = _agua.position.y + 0.1
			if _t <= 0.0:
				_soltar_mare()
			return
	if _t <= 0.0:
		_largar_golpe()


func _furia() -> bool:
	return vida.atual < vida.maxima * 0.5


func _mirar_em(alvo: Node3D) -> void:
	var d := (alvo.global_position - global_position) * Vector3(1, 0, 1)
	if d.length() > 0.1:
		_direcao = _direcao.slerp(d.normalized(), 0.12).normalized() if _direcao.dot(d.normalized()) > -0.9 else d.normalized()


## Caranguejo anda de lado, em volta de quem ele quer pegar.
func _andar_de_lado(alvo: Node3D) -> void:
	_mirar_em(alvo)
	if is_on_wall():
		_lado = -_lado
	var perto := clampf((global_position.distance_to(alvo.global_position) - 7.0) * 0.4, -1.0, 1.0)
	velocity = _direcao.rotated(Vector3.UP, PI / 2.0) * _lado * 3.2 + _direcao * perto * 3.0


func _escolher(alvo: Personagem) -> void:
	if _mares < 2 and vida.atual < vida.maxima * [0.7, 0.35][_mares]:
		_mares += 1
		_comecar_mare(alvo)
		return
	if _fila.is_empty():
		_fila = GOLPES.duplicate()
		_fila.shuffle()
	usar(_fila.pop_back(), alvo)


func usar(golpe: String, alvo: Personagem) -> void:
	_acao = golpe
	Som.tocar("aviso", -4.0)
	match golpe:
		"pezinhos":
			_t = 1.6
			for m in equipe.vivos():
				_marcar(m.global_position, 2.5, 1.3)
			for i in (9 if _furia() else 5):
				_marcar(alvo.global_position + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(3.5, 9.0), 2.2, randf_range(1.3, 1.9))
		"bolhas":
			_t = 3.2
			_proximo_tiro = 0.5
		"investida":
			_acao = "avisa_investida"
			_t = 0.9
			_corrida = ((alvo.global_position - global_position) * Vector3(1, 0, 1)).normalized()
			_direcao = _corrida.rotated(Vector3.UP, PI / 2.0)
			_faixa = Formas.peca(get_parent(), Formas.caixa(Vector3(raio_corpo * 2.0, 0.04, 14.0)), global_position + _corrida * 7.0 + Vector3(0, 0.08, 0), Formas.material(Color(1.0, 0.2, 0.15, 0.45), 0.6))
			_faixa.rotation.y = atan2(_corrida.x, _corrida.z)
		"pincada":
			_t = 1.2
			_marcar(global_position + _direcao * 3.6 * TAMANHO, 3.8 * TAMANHO, 0.9)
			if _furia():
				chamou.emit(8)


func _marcar(onde: Vector3, raio: float, tempo: float) -> void:
	var z := Pezinho.new(raio, tempo, _dados.dano)
	get_parent().add_child(z)
	z.global_position = onde * Vector3(1, 0, 1)


func _comecar_mare(alvo: Personagem) -> void:
	_acao = "mare"
	_t = TEMPO_MARE
	_submergir(true)
	_onda = Tinta.anel(self, 2.5, 0.9, AZUL, 0.09, 24.0)
	_concha = Pezinho.new(3.2, TEMPO_MARE + 0.2, 0, true)
	get_parent().add_child(_concha)
	_concha.global_position = _lugar_seguro(alvo)
	_agua = Formas.peca(get_parent(), Formas.caixa(Vector3(70, 0.1, 70)), _concha.global_position + Vector3(0, 0.1, 0), Formas.material(Color(0.15, 0.5, 1.0, 0.42), 0.5))
	_agua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var luz := Formas.peca(_concha, Formas.cilindro(_concha.raio, 6.0), Vector3(0, 3.0, 0), Formas.material(Color(0.35, 1.0, 0.55, 0.2), 1.0))
	luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	falar("Olha a maré!")
	Som.tocar("ult_queda")
	abalou.emit(0.6)
	chamou.emit(10)


## Longe do chefe e longe de quem joga: tem que atravessar a horda.
func _lugar_seguro(alvo: Personagem) -> Vector3:
	var melhor := alvo.global_position
	var nota := -INF
	for i in 24:
		var ponto := equipe.sala.ponto_livre(global_position, 10.0, equipe.sala.trechos.size() - 1)
		var vale := ponto.distance_to(global_position) + minf(ponto.distance_to(alvo.global_position), 12.0)
		if vale > nota:
			nota = vale
			melhor = ponto
	return melhor


func _soltar_mare() -> void:
	for m in equipe.vivos():
		if not _concha.dentro(m.global_position):
			m.afogar(DANO_MARE, global_position.direction_to(m.global_position) * 16.0)
	Formas.clarao(get_parent(), Formas.caixa(Vector3(70, 2.6, 70)), global_position + Vector3(0, 1.3, 0), Color(0.3, 0.7, 1.0, 0.75), 0.7)
	Efeitos.estilhacos(get_parent(), global_position, AZUL, 40, 18.0)
	Som.tocar("estouro")
	Som.tocar("ult_queda")
	abalou.emit(1.0)
	_largar_golpe()


func _bampa() -> Personagem:
	for m in equipe.vivos():
		if m.id == "bampa":
			return m
	return null


## Só zoeira: o Bampa treme e anda um pouco mais devagar por uns segundos.
func _conversar(delta: float) -> void:
	_papo -= delta
	if _resposta != "" and _papo <= 0.0:
		var ele := _bampa()
		if ele:
			ele.falar(_resposta)
		_resposta = ""
		_papo = 11.0
		return
	var tem := equipe.membros.any(func(m: Personagem) -> bool: return m.id == "bampa")
	if tem and _bampa() == null:
		if not _bampa_caiu:
			_bampa_caiu = true
			falar("Bampa 0, caranguejo 2.")
		return
	_bampa_caiu = false
	if _papo > 0.0 or na_mare() or tombado > 0.0:
		return
	if tem:
		var par: Array = CONVERSAS[_conversa % CONVERSAS.size()]
		falar(par[0])
		_resposta = par[1]
		_bampa().trauma = TRAUMA
		_papo = 1.8
	else:
		falar(SEM_BAMPA[_conversa % SEM_BAMPA.size()])
		_papo = 14.0
	_conversa += 1


func _ao_morrer() -> void:
	_largar_golpe()
	for p in pincas:
		p.remove_from_group("inimigos")
	super()
