class_name Projetil
extends Node3D

signal acertou(alvo: Node3D)

var direcao := Vector3.FORWARD
var velocidade := 18.0
var alcance := 12.0
var dano := 10
var forca := 4.0
var raio := 0.35
var grupo := &"inimigos"
var perfura := false
## Quem recebe o projétil de volta. Sem dono, ele não volta.
var volta_para: Node3D

var _andado := 0.0
var _voltando := false
var _atingidos: Array[Node3D] = []


func _ready() -> void:
	add_to_group("projeteis")


func _physics_process(delta: float) -> void:
	if _voltando:
		if not is_instance_valid(volta_para):
			queue_free()
			return
		var d := volta_para.global_position + Vector3(0, 1, 0) - global_position
		if d.length() < 0.8:
			queue_free()
			return
		direcao = d.normalized()
	var passo := direcao * velocidade * delta
	var raio_fisico := PhysicsRayQueryParameters3D.create(global_position, global_position + passo, 1)
	if not _voltando and get_world_3d().direct_space_state.intersect_ray(raio_fisico):
		_fim_da_ida()
		return
	global_position += passo
	_andado += passo.length()
	rotation.y += 14.0 * delta
	for alvo: Node3D in get_tree().get_nodes_in_group(grupo):
		if alvo in _atingidos:
			continue
		var d := alvo.global_position - global_position
		d.y = 0.0
		if d.length() > raio + alvo.raio_corpo:
			continue
		_atingidos.append(alvo)
		if alvo.receber(dano, direcao * forca):
			acertou.emit(alvo)
		if not perfura:
			queue_free()
			return
	if not _voltando and _andado >= alcance:
		_fim_da_ida()


func _fim_da_ida() -> void:
	if volta_para:
		_voltando = true
		_atingidos.clear()
	else:
		queue_free()
