class_name Zona
extends Node3D

## Pedaço de chão com fogo ou veneno. Quem pisa pega o status.

const PULSO := 0.5
const CORES := {"fogo": Color("ff7a2f"), "veneno": Color("7ed957")}

static var _malha: Mesh
static var _tintas := {}

var tipo: String
var raio: float
var tempo: float
var dano: float
var dono: Personagem
var _espera := 0.0


func _init(quem: Personagem, qual: String, tamanho: float, duracao: float, por_segundo: float) -> void:
	dono = quem
	tipo = qual
	raio = tamanho
	tempo = duracao
	dano = por_segundo


func _ready() -> void:
	Tinta.anel(self, raio, 0.3, CORES[tipo], 0.05, 14.0, 0.35)
	if _malha == null:
		_malha = Formas.caixa(Vector3(0.34, 0.6, 0.34))
	if not _tintas.has(tipo):
		_tintas[tipo] = Formas.material(CORES[tipo], 1.6)
	var p := CPUParticles3D.new()
	p.mesh = _malha
	p.material_override = _tintas[tipo]
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.amount = int(raio * 14.0)
	p.lifetime = 0.6
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_height = 0.1
	p.emission_ring_radius = raio * 0.92
	p.emission_ring_inner_radius = 0.0
	p.position.y = 0.2
	p.direction = Vector3.UP
	p.spread = 10.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.4
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.4
	add_child(p)


func _physics_process(delta: float) -> void:
	tempo -= delta
	if tempo <= 0.0 or not is_instance_valid(dono):
		queue_free()
		return
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = PULSO
	for ini in dono._inimigos_ate(raio, global_position):
		if tipo == "fogo":
			ini.queimar(dano, Extras.TEMPO_BRASA)
		else:
			ini.envenenar(dano)
