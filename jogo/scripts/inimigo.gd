class_name Inimigo
extends CharacterBody3D

enum Estado { PERSEGUIR, AVISAR, ATACAR, DESCANSAR }

const TIPOS := {
	"siri": {"vida": 19, "velocidade": 4.4, "alcance": 1.5, "aviso": 0.4, "ataque": 0.15, "descanso": 0.7, "dano": 5},
	"piranha": {"vida": 20, "velocidade": 4.6, "alcance": 5.5, "aviso": 0.55, "ataque": 0.4, "descanso": 1.2, "dano": 7},
	"mosquito": {"vida": 12, "velocidade": 4.0, "alcance": 9.0, "aviso": 0.5, "ataque": 0.1, "descanso": 1.9, "dano": 5},
	"sapo": {"vida": 34, "velocidade": 2.6, "alcance": 10.0, "aviso": 0.7, "ataque": 0.1, "descanso": 2.4, "dano": 6},
	"jacare": {"vida": 110, "velocidade": 3.0, "alcance": 6.5, "aviso": 0.8, "ataque": 0.6, "descanso": 1.6, "dano": 12},
	"caranguejo": {"vida": Chefe.VIDA, "dano": 16},
	"pinca": {"vida": 1, "dano": 0},
}

const NOMES := {"sapo": "Sapo-Boi Nukado", "jacare": "Jacaré Papo-Amarelo", "mosquito": "Mosquito da Dengue", "caranguejo": "Caranguejão da Praia"}
const VIDA_DE_CAMPEAO := {"sapo": 420, "jacare": 480, "mosquito": 340}
## Acima disso ninguém mais atira: a tela tem que dar para ler.
const MAX_TIROS := 130
const CELULA := 1.3
const MAX_DOSES := 5
const TEMPO_VENENO := 4.0
const TEMPO_GELO := 1.2
## O dano dos bichos é feito para a vida do time. Contra outro bicho, precisa ser maior.
const FORCA_HIPNOSE := 4

static var _grade := {}
static var _quadro := -1
static var _bala: Mesh
static var _cor_bala: Material

signal levou(quem: Inimigo, valor: int)

var tipo: String
var campeao: bool
var cascudo := false
var equipe: Equipe
var vida: Vida
## Até onde o corpo vai, para o golpe acertar bicho grande na beirada.
var raio_corpo := 0.5
## Vai de 1 a 0 depois de cada golpe levado.
var _amasso := 0.0

var _dados: Dictionary
var _estado := Estado.DESCANSAR
var _tempo := 0.6
var _travado := 0.0
var _fragil := 0.0
var _brasa := 0.0
var _dano_brasa := 0.0
var _lento := 0.0
var _atraso := 0.0
var _doses := 0
var _dano_veneno := 0.0
var _veneno := 0.0
var _frio := 0.0
var _gelado := 0.0
## Depois de congelar, fica um tempo sem pegar frio.
var _descongela := 0.0
var _hipnose := 0.0
var _enfeiticado: Inimigo
## Quem espalha o veneno quando este bicho morre.
var praga: Extras
var _marcas := {}
var _marcado := 0
var _empurrao := Vector3.ZERO
var _direcao := Vector3.BACK
var _modelo: Node3D
var _golpe: Golpe
var _porte := 1.0
var _idade := 0.0
var _barrinha: MeshInstance3D
var _afasta := Vector3.ZERO
var _repete := 0
var _especial := 0
var _ataques := 0
var _pulo_de := Vector3.ZERO
var _pulo_para := Vector3.ZERO
var _giro := 0.0
var _proximo_tiro := 0.0


func _init(qual := "siri", fator_vida := 1.0, eh_campeao := false, fator_dano := 1.0) -> void:
	tipo = qual
	campeao = eh_campeao
	_dados = TIPOS[qual].duplicate()
	var base: float = _dados.vida
	if campeao and qual != "caranguejo":
		_porte = 2.0
		raio_corpo = 0.9
		base = VIDA_DE_CAMPEAO[qual]
		_dados.dano = int(_dados.dano * 1.5)
	_dados.dano = roundi(_dados.dano * fator_dano)
	vida = Vida.new(int(base * fator_vida))
	if qual != "pinca":
		_modelo = Modelo.new(qual)


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	# Bicho pequeno não tranca ninguém: a horda se afasta sozinha, sem física.
	collision_layer = 4 if campeao or tipo == "jacare" else 0
	collision_mask = 1
	add_to_group("inimigos")
	var capsula := CapsuleShape3D.new()
	capsula.radius = maxf(0.45, raio_corpo * 0.95)
	capsula.height = 1.3 * _porte
	Formas.colisao(self, capsula, Vector3(0, 0.65 * _porte, 0))
	add_child(vida)
	add_child(_modelo)
	if campeao:
		Tinta.anel(self, raio_corpo * 1.6, 0.3, Color("e83aa8"), 0.05, 8.0)
	vida.morreu.connect(_ao_morrer)


## `carrega`: o dano enche a ult dos recrutados. A própria ult não conta.
func receber(valor: int, impulso: Vector3, carrega := true) -> bool:
	if _fragil > 0.0:
		valor = roundi(valor * 1.5)
	var antes := vida.atual
	if not vida.ferir(valor):
		return false
	if carrega and is_instance_valid(equipe):
		equipe.carregar(antes - vida.atual)
		equipe.manter_sequencia()
	levou.emit(self, antes - vida.atual)
	if not campeao:
		if _barrinha == null:
			_barrinha = Tinta.barrinha(self, 1.75)
		_barrinha.set_instance_shader_parameter("vida", float(vida.atual) / vida.maxima)
	empurrar(impulso)
	_amasso = 0.35 if campeao else 1.0
	Formas.piscar(_modelo, Color(1, 1, 1, 0.35 if campeao else 1.0), 0.08)
	return true


func apressar(fator: float) -> void:
	_dados.velocidade *= fator


## Depois de nascer: maior, mais duro e com um anel laranja no chão.
func engrossar() -> void:
	cascudo = true
	_porte = 1.45
	raio_corpo = 0.7
	_dados.dano = roundi(_dados.dano * 1.3)
	vida.maxima = roundi(vida.maxima * 3.0)
	vida.atual = vida.maxima
	Tinta.anel(self, 1.0, 0.24, Color("ff8a2e"), 0.05, 6.0)


func empurrar(forca: Vector3) -> void:
	if campeao:
		# Grande demais para sair voando ou perder o golpe.
		_empurrao = forca * 0.15
		return
	_empurrao = forca * (0.4 if cascudo else 1.0)
	# Golpe forte interrompe o ataque.
	if forca.length() > 10.0:
		_golpe = null
		_mudar(Estado.DESCANSAR, 0.5)


func travar(tempo: float) -> void:
	if campeao:
		tempo *= 0.5
	_travado = maxf(_travado, tempo)
	_golpe = null
	_mudar(Estado.DESCANSAR, 0.2)
	Formas.piscar(_modelo, Color(0.3, 0.8, 1.0), tempo)


func enfraquecer(tempo: float) -> void:
	_fragil = maxf(_fragil, tempo)
	Formas.piscar(_modelo, Color(0.65, 0.3, 1.0), tempo)


func queimar(por_segundo: float, tempo: float) -> void:
	_dano_brasa = maxf(_dano_brasa, por_segundo) if _brasa > 0.0 else por_segundo
	_brasa = tempo


## Cada golpe soma uma dose, até o limite.
func envenenar(por_segundo: float, doses := 1) -> void:
	_dano_veneno = maxf(_dano_veneno, por_segundo) if _veneno > 0.0 else por_segundo
	_doses = mini(MAX_DOSES, (_doses if _veneno > 0.0 else 0) + doses)
	_veneno = TEMPO_VENENO


## Junta frio. Quando enche, congela.
func esfriar(quanto: float) -> void:
	if _descongela > 0.0:
		return
	_frio += quanto
	if _frio < 0.999:
		if _lento <= 0.0 or _atraso < 0.25:
			atrasar(0.25, 1.5)
		return
	_frio = 0.0
	_gelado = TEMPO_GELO * (0.5 if campeao else 1.0)
	_descongela = _gelado + 2.5
	travar(TEMPO_GELO)


## O bicho ataca os outros bichos.
func hipnotizar(tempo: float) -> void:
	if campeao:
		tempo *= 0.5
	if _hipnose <= 0.0:
		_golpe = null
		_enfeiticado = null
		_mudar(Estado.PERSEGUIR, 0.0)
	_hipnose = maxf(_hipnose, tempo)


func _alvo() -> Node3D:
	if _hipnose <= 0.0:
		return equipe.mais_perto(global_position) if is_instance_valid(equipe) else null
	if not is_instance_valid(_enfeiticado) or _enfeiticado.vida.atual <= 0:
		_enfeiticado = null
		for ini: Inimigo in get_tree().get_nodes_in_group("inimigos"):
			if ini != self and (_enfeiticado == null or ini.global_position.distance_squared_to(global_position)
					< _enfeiticado.global_position.distance_squared_to(global_position)):
				_enfeiticado = ini
	return _enfeiticado


## Um ícone por status em cima da cabeça.
func _marcar_status() -> void:
	var agora := int(_brasa > 0.0) | int(_veneno > 0.0) << 1 | int(_gelado > 0.0) << 2 | int(_hipnose > 0.0) << 3
	if agora == _marcado:
		return
	_marcado = agora
	var ativos := {"fogo": _brasa > 0.0, "veneno": _veneno > 0.0, "gelo": _gelado > 0.0, "hipnose": _hipnose > 0.0}
	for s: String in ativos:
		var antes: bool = _marcas.has(s) and _marcas[s].visible
		if antes == ativos[s]:
			continue
		if not _marcas.has(s):
			var m := Sprite3D.new()
			m.texture = load("res://cartas/status_%s.png" % s)
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			m.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			m.no_depth_test = true
			m.pixel_size = 0.036 * minf(_porte, 1.5)
			add_child(m)
			_marcas[s] = m
		_marcas[s].visible = ativos[s]
	var acesos := _marcas.values().filter(func(m: Sprite3D) -> bool: return m.visible)
	for i in acesos.size():
		acesos[i].position = Vector3((i - (acesos.size() - 1) / 2.0) * 0.95 * minf(_porte, 1.5), 4.6 if tipo == "caranguejo" else 1.6 * _porte + 0.7, 0)


## Tira uma fração da velocidade por um tempo. O chefe não perde velocidade.
func atrasar(fracao: float, tempo: float) -> void:
	_atraso = clampf(fracao, 0.0, 0.6)
	_lento = tempo


## Conta o tempo dos status. Brasa e veneno mordem a cada meio segundo.
func _arder(delta: float) -> void:
	_gelado = maxf(0.0, _gelado - delta)
	_descongela = maxf(0.0, _descongela - delta)
	if _hipnose > 0.0:
		_hipnose = maxf(0.0, _hipnose - delta)
		if _hipnose <= 0.0:
			_golpe = null
			_mudar(Estado.DESCANSAR, 0.4)
	var brasa := ceili(_brasa * 2.0)
	_brasa = maxf(0.0, _brasa - delta)
	if ceili(_brasa * 2.0) < brasa:
		_morder(_dano_brasa * 0.5, Color("ff7a2f"))
	var veneno := ceili(_veneno * 2.0)
	_veneno = maxf(0.0, _veneno - delta)
	if ceili(_veneno * 2.0) < veneno and vida.atual > 0:
		_morder(_dano_veneno * _doses * 0.5, Color("7ed957"))
	if vida.atual > 0:
		_marcar_status()


func _morder(valor: float, cor: Color) -> void:
	var solavanco := _empurrao
	receber(maxi(1, roundi(valor)), Vector3.ZERO)
	_empurrao = solavanco
	if vida.atual > 0:
		Formas.piscar(_modelo, cor, 0.15)


func travado() -> bool:
	return _travado > 0.0


func _physics_process(delta: float) -> void:
	_arder(delta)
	if vida.atual <= 0:
		return
	_lento = maxf(0.0, _lento - delta)
	_empurrao = _empurrao.move_toward(Vector3.ZERO, 40.0 * delta)
	_travado = maxf(0.0, _travado - delta)
	_fragil = maxf(0.0, _fragil - delta)
	velocity = _empurrao
	if _travado <= 0.0:
		_tempo = maxf(0.0, _tempo - delta)
		_agir(delta)
	if _lento > 0.0:
		velocity *= 1.0 - _atraso
	_modelo.rotation.y = atan2(-_direcao.x, -_direcao.z)
	# Levou: tomba para trás, achata e volta esticando.
	_modelo.rotation.x = minf(0.6, _empurrao.length() * 0.055)
	_amasso = move_toward(_amasso, 0.0, delta * 5.0)
	var amassa := sin(_amasso * PI * 1.5) * _amasso * -0.38
	var passo := sin(Time.get_ticks_msec() * 0.012 + get_instance_id() % 7) if _travado <= 0.0 else 0.0
	_idade += delta
	_modelo.scale = (Vector3(1.2, 0.8, 1.2) if _estado == Estado.AVISAR \
			else Vector3(1.0 + passo * 0.05, 1.0 - passo * 0.07, 1.0 + passo * 0.05)) * Vector3(1.0 + amassa, 1.0 - amassa, 1.0 + amassa) \
			* _porte * clampf(_idade * 4.0, 0.1, 1.0)
	velocity += _separar()
	move_and_slide()
	position.y = 0.0


func _agir(delta: float) -> void:
	var alvo := _alvo()
	match _estado:
		Estado.PERSEGUIR:
			if alvo == null:
				return
			var d := alvo.global_position - global_position
			d.y = 0.0
			if d.length() > 0.01:
				_direcao = d.normalized()
			if d.length() <= _dados.alcance:
				_mudar(Estado.AVISAR, _dados.aviso)
				Formas.piscar(_modelo, Color(1, 0.15, 0.1), _dados.aviso)
				Som.tocar("aviso", -10.0)
			else:
				if is_instance_valid(equipe.sala):
					_direcao = global_position.direction_to(equipe.sala.rumo(global_position, alvo.global_position) * Vector3(1, 0, 1))
				velocity += Desvio.ajustar(self, _direcao * float(_dados.velocidade))
		Estado.AVISAR:
			if _tempo <= 0.0:
				_atacar()
				if _golpe and _hipnose > 0.0:
					_golpe._dano *= FORCA_HIPNOSE
				_mudar(Estado.ATACAR, _dados.ataque if _especial == 0 else (0.9 if tipo == "sapo" else 2.0))
		Estado.ATACAR:
			match tipo:
				"siri":
					velocity += _direcao * 7.0
				"piranha":
					velocity += _direcao * 15.0
				"jacare":
					velocity += _direcao * 13.0
				"sapo":
					if _especial > 0:
						var k := 1.0 - _tempo / 0.9
						global_position = _pulo_de.lerp(_pulo_para, k)
						_modelo.position.y = sin(k * PI) * 5.0
				"mosquito":
					if _especial > 0:
						_proximo_tiro -= delta
						if _proximo_tiro <= 0.0:
							_proximo_tiro = 0.09
							_giro += 0.42
							_atirar(Vector3.FORWARD.rotated(Vector3.UP, _giro), 7.0)
							_atirar(Vector3.BACK.rotated(Vector3.UP, _giro), 7.0)
			if _golpe:
				_golpe.processar(delta, global_position, _direcao, get_tree().get_nodes_in_group("time") if _hipnose <= 0.0 \
						else get_tree().get_nodes_in_group("inimigos").filter(func(x: Node) -> bool: return x != self))
			if _tempo <= 0.0:
				_golpe = null
				if tipo == "sapo" and _especial > 0:
					_modelo.position.y = 0.0
					for i in 16:
						_atirar(Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 16.0), 7.0)
				_especial = 0
				if _repete > 0:
					# Jacaré campeão emenda três botes.
					_repete -= 1
					if alvo:
						_direcao = global_position.direction_to(alvo.global_position * Vector3(1, 0, 1))
					_mudar(Estado.AVISAR, 0.35)
					Formas.piscar(_modelo, Color(1, 0.15, 0.1), 0.35)
				else:
					_mudar(Estado.DESCANSAR, _dados.descanso)
		Estado.DESCANSAR:
			if _tempo <= 0.0:
				_mudar(Estado.PERSEGUIR, 0.0)


func _atacar() -> void:
	match tipo:
		"siri":
			_golpe = Golpe.new(_dados.dano, 1.5, 110, 5.0)
		"piranha":
			_golpe = Golpe.new(_dados.dano, 0.6, 360, 8.0)
		"jacare":
			if campeao and _dados.get("emendou", false) == false:
				_repete = 2
			_dados.emendou = _repete > 0
			_golpe = Golpe.new(_dados.dano, 0.8 * _porte, 360, 12.0)
			Som.tocar("dash", -6.0)
		"mosquito":
			_ataques += 1
			if campeao and _ataques % 2 == 0:
				_especial = 1
			else:
				_leque(5 if campeao else 1, 13.0)
		"sapo":
			_ataques += 1
			var alvo := equipe.mais_perto(global_position) if campeao and _ataques % 2 == 0 else null
			if alvo:
				# Pulo em cima de quem está perto: o círculo mostra onde ele cai.
				_especial = 1
				_pulo_de = global_position
				_pulo_para = equipe.sala.ajustar(alvo.global_position) if is_instance_valid(equipe.sala) else alvo.global_position
				var z := Pezinho.new(3.0, 0.9, _dados.dano * 2)
				get_parent().add_child(z)
				z.global_position = _pulo_para
			else:
				_leque(7 if campeao else 3, 16.0)


func _leque(quantos: int, graus: float) -> void:
	for i in quantos:
		_atirar(_direcao.rotated(Vector3.UP, deg_to_rad((i - (quantos - 1) / 2.0) * graus)))
	Som.tocar("tiro", -10.0)


func _atirar(para: Vector3, velocidade := 8.5) -> void:
	if get_tree().get_node_count_in_group("projeteis") >= MAX_TIROS:
		return
	if _bala == null:
		_bala = Formas.esfera(0.26)
		_cor_bala = Formas.material(Color(1.0, 0.45, 0.75), 2.4)
	var p := Projetil.new()
	p.grupo = &"time"
	p.direcao = para
	p.velocidade = velocidade
	p.alcance = 18.0
	p.dano = _dados.dano
	if _hipnose > 0.0:
		p.grupo = &"inimigos"
		p.dano *= FORCA_HIPNOSE
		p._atingidos.append(self)
	p.raio = 0.2
	Formas.peca(p, _bala, Vector3.ZERO, _cor_bala).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_parent().add_child(p)
	p.global_position = global_position + Vector3(0, 0.9, 0) + para * 0.6 * _porte


## Empurra para longe dos vizinhos. A grade é montada uma vez por quadro para a horda toda.
func _separar() -> Vector3:
	var agora := Engine.get_physics_frames()
	if agora != _quadro:
		_quadro = agora
		_grade.clear()
		for ini: Inimigo in get_tree().get_nodes_in_group("inimigos"):
			var c := Vector2i((Vector2(ini.global_position.x, ini.global_position.z) / CELULA).floor())
			if _grade.has(c):
				_grade[c].append(ini.global_position)
			else:
				_grade[c] = [ini.global_position]
	if (agora + get_instance_id()) % 3 != 0:
		return _afasta
	_afasta = Vector3.ZERO
	var eu := Vector2i((Vector2(global_position.x, global_position.z) / CELULA).floor())
	for x in range(-1, 2):
		for y in range(-1, 2):
			for outro: Vector3 in _grade.get(eu + Vector2i(x, y), []):
				var d := (global_position - outro) * Vector3(1, 0, 1)
				var longe := d.length()
				if longe > 0.001 and longe < CELULA:
					_afasta += d / longe * (CELULA - longe) * 4.0
	_afasta = _afasta.limit_length(4.0)
	return _afasta


func _mudar(novo: Estado, tempo: float) -> void:
	_estado = novo
	_tempo = tempo


func _ao_morrer() -> void:
	_golpe = null
	remove_from_group("inimigos")
	if _veneno > 0.0 and is_instance_valid(praga):
		praga.espalhar(global_position, _dano_veneno, _doses)
	Som.tocar("estouro" if campeao else "esmaga", -3.0 if campeao else -7.0)
	queue_free()
