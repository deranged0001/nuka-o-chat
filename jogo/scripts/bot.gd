class_name Bot
extends Node3D

## O bot do servidor: a bomba do menu com rosto de tela. Executou a nuke porque alguém mandou, e caiu junto.

const VERMELHO := Color("ff4f6a")

var falando := false
## 0 normal, 1 olhos baixos de culpa.
var culpa := 0.0
var _corpo := Node3D.new()
var _olhos: Array[MeshInstance3D] = []
var _boca: MeshInstance3D
var _faisca: MeshInstance3D
var _maos: Array[MeshInstance3D] = []
var _luz := OmniLight3D.new()
var _tempo := 0.0
var _balanco := 1.0
var _tristeza := 0.0
var _sintonia := false


func _ready() -> void:
	add_child(_corpo)
	var casco := Formas.fixo(Color("3b3752"))
	var escuro := Formas.fixo(Color("15121f"))
	var ferro := Formas.fixo(Color("7d7896"))
	var aceso := Formas.material(VERMELHO, 2.6)
	Formas.peca(_corpo, Formas.esfera(0.5), Vector3.ZERO, casco)
	Formas.peca(_corpo, Formas.caixa(Vector3(0.74, 0.5, 0.2)), Vector3(0, 0.02, 0.4), ferro)
	Formas.peca(_corpo, Formas.caixa(Vector3(0.64, 0.4, 0.04)), Vector3(0, 0.02, 0.5), escuro)
	for lado: float in [-1.0, 1.0]:
		# Um olho menor: a nuke quebrou metade da tela.
		_olhos.append(Formas.peca(_corpo, Formas.caixa(Vector3(0.11, 0.18 if lado < 0.0 else 0.1, 0.02)), Vector3(lado * 0.15, 0.07, 0.53), aceso))
		var fone := Formas.peca(_corpo, Formas.cilindro(0.17, 0.12), Vector3(lado * 0.51, 0.02, 0), ferro)
		fone.rotation.z = PI / 2.0
		_maos.append(Formas.peca(_corpo, Formas.esfera(0.12), Vector3(lado * 0.72, -0.3, 0.25), casco))
	_boca = Formas.peca(_corpo, Formas.caixa(Vector3(0.22, 0.04, 0.02)), Vector3(0, -0.11, 0.53), aceso)
	for x: float in [0.0, 1.0]:
		var racha := Formas.peca(_corpo, Formas.caixa(Vector3(0.02, 0.15, 0.01)), Vector3(0.24 + x * 0.03, 0.15 - x * 0.12, 0.525), ferro)
		racha.rotation.z = -0.5 + x * 1.1
	Formas.peca(_corpo, Formas.cilindro(0.17, 0.16), Vector3(0, 0.52, 0), ferro)
	var pavio := Formas.fixo(Color("c9a26a"))
	Formas.peca(_corpo, Formas.cilindro(0.035, 0.22), Vector3(0.03, 0.68, 0), pavio).rotation.z = -0.3
	Formas.peca(_corpo, Formas.cilindro(0.035, 0.2), Vector3(0.13, 0.82, 0), pavio).rotation.z = -0.9
	_faisca = Formas.peca(_corpo, Formas.caixa(Vector3.ONE * 0.12), Vector3(0.23, 0.89, 0), Formas.material(Color("ffd35a"), 4.0))
	_luz.light_color = VERMELHO.lightened(0.25)
	_luz.omni_range = 6.0
	_luz.position = Vector3(0, 0.3, 1.4)
	add_child(_luz)


## Centro da tela do rosto, no mundo.
func rosto() -> Vector3:
	return _corpo.to_global(Vector3(0, 0.02, 0.53))


## O rosto some e a tela fica chiando: vira a passagem para a seleção.
func sintonizar(tempo: float) -> void:
	_sintonia = true
	var chiado := Tinta._material(Telas.VIDRO)
	chiado.set_shader_parameter("cor", Color(0.3, 0.7, 0.5))
	chiado.set_shader_parameter("chiado", 0.0)
	var plano := QuadMesh.new()
	plano.size = Vector2(0.64, 0.4)
	Formas.peca(_corpo, plano, Vector3(0, 0.02, 0.55), chiado)
	create_tween().tween_property(chiado, "shader_parameter/chiado", 1.0, tempo)


func _process(delta: float) -> void:
	_tempo += delta
	_tristeza = lerpf(_tristeza, culpa, 1.0 - exp(-5.0 * delta))
	_balanco = move_toward(_balanco, 0.0 if _sintonia else 1.0, delta * 2.5)
	_corpo.position.y = sin(_tempo * 2.2) * 0.08 - _tristeza * 0.12
	_corpo.rotation = Vector3(_tristeza * 0.28, sin(_tempo * 0.9) * 0.12, sin(_tempo * 1.6) * 0.06) * _balanco
	var piscando := fmod(_tempo, 2.9) < 0.12
	for i in 2:
		_olhos[i].scale.y = 0.12 if piscando else lerpf(1.0, 0.45, _tristeza)
		_olhos[i].position.y = 0.07 - _tristeza * 0.05
		_olhos[i].rotation.z = (0.45 if i == 0 else -0.45) * _tristeza
		var gesto := absf(sin(_tempo * 5.0 + i * 1.4)) * 0.22 if falando else 0.0
		_maos[i].position.y = -0.3 + gesto * (1.0 - _tristeza)
	_boca.scale.y = 1.0 + (absf(sin(_tempo * 16.0)) * 2.4 if falando else 0.0)
	_faisca.rotation += Vector3(9, 7, 5) * delta
	_faisca.scale = Vector3.ONE * randf_range(0.6, 1.2)
	_luz.light_energy = lerpf(2.4, 1.2, _tristeza) + randf_range(-0.15, 0.15)
