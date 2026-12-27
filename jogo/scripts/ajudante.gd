class_name Ajudante
extends Node3D

## Bichinho que sai da bola do Ítalos: corre até o inimigo mais perto e bate até o tempo acabar.
## shortcut: anda em linha reta e passa por cima da água, trocar se o mapa ganhar paredes no meio.

const PAUSA := 0.5
const CORES := [Color("ff7a4d"), Color("5db7ff"), Color("8ee05a"), Color("ffd84d"), Color("c78bff"), Color("ff8fc4")]
const DANO := 16.0

var dono: Personagem
var tempo := 6.0
var tipo := 0
var _espera := 0.3
var _corpo := Node3D.new()
var _relogio := 0.0


static func soltar(quem: Personagem, onde: Vector3, qual: int, duracao: float) -> void:
	var a := Ajudante.new()
	a.dono = quem
	a.tipo = qual % CORES.size()
	a.tempo = duracao
	quem.get_parent().add_child(a)
	a.global_position = onde * Vector3(1, 0, 1)
	Efeitos.estilhacos(quem.get_parent(), onde, CORES[a.tipo], 14, 7.0)


func _ready() -> void:
	add_to_group("ajudantes")
	add_child(_corpo)
	var pele := Formas.fixo(CORES[tipo])
	var escuro := Formas.fixo(CORES[tipo].darkened(0.45))
	Formas.peca(_corpo, Formas.esfera(0.42), Vector3(0, 0.45, 0), pele)
	Formas.peca(_corpo, Formas.esfera(0.3), Vector3(0, 0.85, -0.18), pele)
	for lado: float in [-1.0, 1.0]:
		Formas.peca(_corpo, Formas.esfera(0.07), Vector3(lado * 0.13, 0.92, -0.45), Formas.fixo(Color("1d1420")))
		Formas.peca(_corpo, Formas.cilindro(0.11, 0.38, 0.02), Vector3(lado * 0.2, 1.2, -0.12), escuro)
		Formas.peca(_corpo, Formas.esfera(0.13), Vector3(lado * 0.24, 0.1, -0.12), escuro)
	Tinta.anel(self, 0.6, 0.16, CORES[tipo])


func _physics_process(delta: float) -> void:
	tempo -= delta
	if tempo <= 0.0 or not is_instance_valid(dono):
		queue_free()
		return
	_relogio += delta
	_espera -= delta
	_corpo.position.y = absf(sin(_relogio * 11.0)) * 0.25
	var alvo: Inimigo = null
	for ini in dono._inimigos_ate(14.0):
		if alvo == null or ini.global_position.distance_to(global_position) < alvo.global_position.distance_to(global_position):
			alvo = ini
	var ate: Vector3 = (alvo if alvo else dono).global_position - global_position
	ate.y = 0.0
	var perto := (alvo.raio_corpo if alvo else 1.4) + 0.7
	if ate.length() > perto:
		global_position += ate.normalized() * minf(10.0 * delta, ate.length() - perto)
	if ate.length() > 0.1:
		_corpo.rotation.y = atan2(-ate.x, -ate.z)
	if alvo and ate.length() <= perto + 0.3 and _espera <= 0.0:
		_espera = PAUSA
		_corpo.scale = Vector3(1.3, 0.8, 1.3)
		create_tween().tween_property(_corpo, "scale", Vector3.ONE, 0.2)
		alvo.receber(roundi(DANO * dono._extras._forca()), ate.normalized() * 3.0)
