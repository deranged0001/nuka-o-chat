class_name Pezinho
extends Node3D

## Área marcada no chão. Vermelha: saia antes de estourar. Verde: é o único lugar seguro.

var seguro: bool
var tempo: float
var raio: float

var _total: float
var _dano: int
var _enchendo: MeshInstance3D


func _init(tamanho: float, duracao: float, dano := 0, eh_seguro := false) -> void:
	raio = tamanho
	tempo = duracao
	_total = duracao
	_dano = dano
	seguro = eh_seguro


func _ready() -> void:
	add_to_group("pezinhos")
	var cor := Color("58e08a") if seguro else Color("ff3b30")
	Tinta.anel(self, raio, 0.22, cor, 0.07, 0.0, 0.35)
	_enchendo = Tinta.anel(self, 0.1, 0.3, cor.lightened(0.35), 0.08)


func dentro(pos: Vector3) -> bool:
	return Vector2(pos.x - global_position.x, pos.z - global_position.z).length() <= raio


func _physics_process(delta: float) -> void:
	tempo -= delta
	(_enchendo.material_override as ShaderMaterial).set_shader_parameter("raio", maxf(0.1, raio * (1.0 - tempo / _total)))
	if tempo > 0.0:
		return
	set_physics_process(false)
	remove_from_group("pezinhos")
	if not seguro:
		for m: Personagem in get_tree().get_nodes_in_group("time"):
			if dentro(m.global_position):
				m.receber(_dano, global_position.direction_to(m.global_position) * 8.0)
		Formas.clarao(get_parent(), Formas.cilindro(raio, 0.5), global_position + Vector3(0, 0.25, 0), Color(1.0, 0.45, 0.2, 0.8), 0.2)
		Som.tocar("impacto", -6.0)
	queue_free()
