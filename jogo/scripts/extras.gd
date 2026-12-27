class_name Extras
extends Node3D

## Efeitos dos poderes que não são só número: armas girando, raio, explosão, brasa e espinhos.

const RAIO_ORBITA := 2.7
const VOLTA := 3.0
const DANO_ORBITA := 14.0
## O mesmo inimigo só leva outra pancada das armas girando depois disto.
const PAUSA_ORBITA := 0.5
const ACERTOS_DO_RAIO := 8
const ALVOS_DO_RAIO := 3
const RAIO_EXPLOSAO := 2.8
const TEMPO_BRASA := 3.0
const TEMPO_LENTO := 1.5
const RAIO_ESPINHOS := 3.0
## Desenhos de explosão por quadro. O dano sai sempre.
const MAX_DESENHOS := 3
const TEMPO_HIPNOSE := 3.0
const RAIO_CONTAGIO := 3.5
const TEMPO_CHAO := 3.0
const FOGO_NO_CHAO := 12.0

var dono: Personagem
var _pecas: Array[Node3D] = []
var _giro := 0.0
var _relogio := 0.0
var _acertos := 0
var _pausas := {}
var _varridos: Array[Inimigo] = []
var _desenhos := 0
## O golpe atual é o acorde mais alto do Aboema.
var acorde_cheio := false


func _init(quem: Personagem) -> void:
	dono = quem


func _physics_process(delta: float) -> void:
	_desenhos = 0
	visible = dono.vida.atual > 0
	if not visible or dono.stats.orbita < 1.0:
		return
	while _pecas.size() < int(dono.stats.orbita):
		var arma := Efeitos._arma(dono.id, 0.8)
		add_child(arma)
		_pecas.append(arma)
	_relogio += delta
	_giro += delta * VOLTA
	for i in _pecas.size():
		var angulo := _giro + TAU * i / _pecas.size()
		_pecas[i].position = Vector3(cos(angulo) * RAIO_ORBITA, 0.9, sin(angulo) * RAIO_ORBITA)
		_pecas[i].rotation = Vector3(PI / 2.0, -angulo * 3.0, 0)
	if Engine.get_physics_frames() % 4 == 0:
		_bater_com_as_pecas()


func _bater_com_as_pecas() -> void:
	for ini in dono._inimigos_ate(RAIO_ORBITA + 2.5):
		var quem := ini.get_instance_id()
		if _pausas.get(quem, 0.0) > _relogio:
			continue
		for peca in _pecas:
			var d := (ini.global_position - peca.global_position) * Vector3(1, 0, 1)
			if d.length() < 0.8 + ini.raio_corpo:
				_pausas[quem] = _relogio + PAUSA_ORBITA
				ini.receber(dono.dano_final(DANO_ORBITA), (ini.global_position - dono.global_position).normalized() * 4.0)
				if ini.vida.atual > 0 and dono.tem("estocolmo"):
					ini.esfriar(0.5)
				break
	if _pausas.size() > 400:
		_pausas.clear()


## Golpe da arma acertou alguém. `livro`: foi o livro do Dantas.
func no_acerto(alvo: Inimigo, livro := false) -> void:
	var s := dono.stats
	if s.raio > 0.0:
		_acertos += 1
		if _acertos >= ACERTOS_DO_RAIO:
			_acertos = 0
			_soltar_raio()
	if alvo.vida.atual > 0:
		if s.veneno > 0.0:
			if dono.tem("radioativo"):
				alvo.praga = self
			alvo.envenenar(s.veneno * _forca())
		if livro and dono.nivel("geladeira") > 0:
			alvo.esfriar(1.0)
		elif s.gelo > 0.0:
			alvo.esfriar(s.gelo)
		if (acorde_cheio and dono.nivel("boiada") > 0) or randf() < s.hipnose:
			alvo.hipnotizar(TEMPO_HIPNOSE)
		if s.queima > 0.0:
			alvo.queimar(s.queima * _forca(), TEMPO_BRASA)
		if s.lentidao > 0.0:
			alvo.atrasar(s.lentidao, TEMPO_LENTO)
		if s.execucao > 0.0 and not alvo.campeao and alvo.vida.atual <= alvo.vida.maxima * s.execucao:
			alvo.receber(alvo.vida.atual, Vector3.ZERO)
	if alvo.vida.atual <= 0:
		if dono.tem("beijo"):
			dono.vida.curar(2)
			_desenhar_onda(alvo.global_position, RAIO_CONTAGIO, Color("8fe3ff"))
			for ini in dono._inimigos_ate(RAIO_CONTAGIO, alvo.global_position):
				ini.esfriar(1.0)
		if s.explosao > 0.0:
			_explodir(alvo.global_position)


func _desenhar_onda(onde: Vector3, raio: float, cor: Color) -> void:
	if _desenhos < MAX_DESENHOS:
		_desenhos += 1
		Efeitos.onda(dono.get_parent(), onde, raio, cor, 0.0)


## Chão em chamas ou com veneno, onde o dono está se ninguém disser outro lugar.
func por_no_chao(tipo: String, raio: float, onde := dono.global_position) -> void:
	var z := Zona.new(dono, tipo, raio, TEMPO_CHAO, (FOGO_NO_CHAO if tipo == "fogo" else 3.0) * _forca())
	dono.get_parent().add_child(z)
	z.global_position = onde * Vector3(1, 0, 1)


func espalhar(onde: Vector3, por_segundo: float, doses: int) -> void:
	_desenhar_onda(onde, RAIO_CONTAGIO, Zona.CORES.veneno)
	for ini in dono._inimigos_ate(RAIO_CONTAGIO, onde):
		ini.praga = self
		ini.envenenar(por_segundo, doses)


## Recruta causa metade, como nos outros golpes dele.
func _forca() -> float:
	return dono.stats.dano * (1.0 if dono.controlado else Personagem.DANO_RECRUTA)


func _soltar_raio() -> void:
	var perto := dono._inimigos_ate(9.0)
	perto.shuffle()
	var supremo := dono.tem("supremo")
	for ini: Inimigo in perto.slice(0, ALVOS_DO_RAIO * 2 if supremo else ALVOS_DO_RAIO):
		if supremo:
			ini.enfraquecer(4.0)
		Efeitos.feixe(dono.get_parent(), ini.global_position, dono.ficha.cor, 0.14, 0.25)
		ini.receber(roundi(dono.stats.raio * _forca()), Vector3.ZERO)


## Quem morre na explosão não explode de novo.
func _explodir(onde: Vector3) -> void:
	_desenhar_onda(onde, RAIO_EXPLOSAO, dono.ficha.cor)
	for ini in dono._inimigos_ate(RAIO_EXPLOSAO, onde):
		ini.receber(roundi(dono.stats.explosao * _forca()), (ini.global_position - onde).normalized() * 5.0)


func ao_apanhar() -> void:
	if dono.tem("intoxicacao"):
		por_no_chao("veneno", 3.5)
	if dono.stats.espinhos <= 0.0:
		return
	Efeitos.onda(dono.get_parent(), dono.global_position, RAIO_ESPINHOS, dono.ficha.cor, 0.0)
	for ini in dono._inimigos_ate(RAIO_ESPINHOS):
		ini.receber(roundi(dono.stats.espinhos * _forca()), (ini.global_position - dono.global_position).normalized() * 9.0)


func novo_dash() -> void:
	_varridos.clear()


## Cada esquiva acerta o mesmo inimigo uma vez.
func no_dash() -> void:
	if dono.stats.dash_dano <= 0.0:
		return
	for ini in dono._inimigos_ate(1.9):
		if ini not in _varridos:
			_varridos.append(ini)
			ini.receber(roundi(dono.stats.dash_dano * _forca()), dono._direcao_dash * 8.0)
