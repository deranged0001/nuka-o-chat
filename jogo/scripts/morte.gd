class_name Morte
extends Node3D

## A morte filmada: a câmera desce da luta até o ombro de quem caiu, o corpo se desfaz em luz e a luz sobe.

signal acabou

const DESCE := 1.7
const DESFAZ := 2.8
const SOBE := 6.0
const FIM := 8.4
## Teclas da luta não pulam a cena sem querer.
const ESPERA_PULAR := 1.2

var _camera: Camera3D
var _p: Personagem
var _sala: Sala
## Primeira derrota: sem pular.
var _obrigatoria: bool
var _tempo := 0.0
var _tras := Vector3.BACK
var _inicio: Vector3
var _brilhos: CPUParticles3D
var _luz := OmniLight3D.new()
var _branco := ColorRect.new()
var _texto: Label
var _acabou := false


func _init(camera: Camera3D, p: Personagem, sala: Sala, obrigatoria := false) -> void:
	_camera = camera
	_p = p
	_sala = sala
	_obrigatoria = obrigatoria


func _ready() -> void:
	_inicio = _camera.global_position - _p.global_position
	_p.set_physics_process(false)
	_p._balao.hide()
	for no in _p.get_children():
		if no is MeshInstance3D:
			no.hide()
	# Vira o corpo para o lado em que a câmera cabe atrás dele.
	for i in 8:
		var rumo := Vector3.BACK.rotated(Vector3.UP, i * TAU / 8.0)
		var ponto := _p.global_position + rumo * 4.2
		if _sala.livre(ponto) and _sala.trechos.any(func(r: Rect2) -> bool: return r.has_point(Vector2(ponto.x, ponto.z))):
			_tras = rumo
			break
	_p.modelo.rotation.y = atan2(_tras.x, _tras.z)
	_p.modelo.cair(true)
	# Troca a pintura já aqui: compilar na hora de desfazer trava a imagem.
	_p.modelo.desfazer(0.0, _p.ficha.cor)
	_luz.light_color = _p.ficha.cor.lightened(0.4)
	_luz.light_energy = 0.0
	_luz.omni_range = 9.0
	_luz.position = _p.global_position + _tras * 0.8 + Vector3(0, 1.2, 0)
	add_child(_luz)
	_brilhos = brilhos(_p.ficha.cor, false)
	_brilhos.emitting = false
	_brilhos.position = _p.global_position + _tras * 0.8 + Vector3(0, 0.25, 0)
	_brilhos.rotation.y = _p.modelo.rotation.y
	add_child(_brilhos)
	var camada := CanvasLayer.new()
	camada.layer = 5
	add_child(camada)
	_texto = Label.new()
	_texto.text = "MENSAGEM APAGADA"
	_texto.add_theme_font_override("font", Enfeites.LETRA)
	_texto.add_theme_font_size_override("font_size", 28)
	_texto.add_theme_color_override("font_outline_color", Enfeites.ESCURO)
	_texto.add_theme_constant_override("outline_size", 10)
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.modulate.a = 0.0
	camada.add_child(_texto)
	_texto.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_texto.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_texto.offset_top = 110.0
	_branco.color = Color(0.85, 0.97, 1.0, 0.0)
	_branco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(_branco)
	_branco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not _obrigatoria:
		camada.add_child(Enfeites.pular(pular))


func _process(delta: float) -> void:
	if _acabou:
		return
	var antes := _tempo
	# Uma travada não pode engolir a cena.
	_tempo += minf(delta, 0.05)
	if antes < DESFAZ and _tempo >= DESFAZ:
		Som.tocar("puxao")
		Som.tocar("poder", -4.0)
	if antes < SOBE and _tempo >= SOBE:
		Som.tocar("puxao", -3.0)
	var desfeito := clampf((_tempo - DESFAZ) / (SOBE - DESFAZ), 0.0, 1.0)
	_p.modelo.desfazer(desfeito, _p.ficha.cor)
	_brilhos.emitting = _tempo >= DESFAZ and _tempo < SOBE
	_luz.light_energy = 5.0 * smoothstep(DESFAZ, DESFAZ + 1.2, _tempo) * (1.0 - smoothstep(SOBE, SOBE + 1.2, _tempo))
	_texto.modulate.a = smoothstep(0.5, 1.0, _tempo) * (1.0 - smoothstep(4.4, 5.0, _tempo))
	_branco.color.a = smoothstep(FIM - 0.9, FIM - 0.1, _tempo)
	_filmar()
	if _tempo >= FIM:
		pular()


func pode_pular() -> bool:
	return not _obrigatoria and _tempo > ESPERA_PULAR


func pular() -> void:
	if not _acabou:
		_acabou = true
		acabou.emit()


## Desce da vista da luta até o ombro, ronda o corpo devagar e no fim acompanha a luz subindo.
func _filmar() -> void:
	var ronda := smoothstep(DESCE, SOBE, _tempo)
	var sobe := smoothstep(SOBE - 0.3, FIM, _tempo)
	var rumo := _tras.rotated(Vector3.UP, lerpf(0.25, -0.3, ronda))
	var corpo := _p.global_position + _tras * 0.8
	var onde := corpo + rumo * lerpf(3.3, 2.7, ronda) + Vector3(0, 1.5 + sobe * 0.6, 0)
	var fim := onde - _p.global_position
	# Desce em curva em volta do corpo: em linha reta a câmera passaria por dentro dele.
	var t := smoothstep(0.15, DESCE, _tempo)
	var giro := lerp_angle(atan2(_inicio.x, _inicio.z), atan2(fim.x, fim.z), t)
	var raio := lerpf(Vector2(_inicio.x, _inicio.z).length(), Vector2(fim.x, fim.z).length(), t)
	var ponto := _p.global_position + Vector3(sin(giro) * raio, lerpf(_inicio.y, fim.y, t), cos(giro) * raio)
	_camera.look_at_from_position(ponto, _p.global_position.lerp(corpo + Vector3(0, 0.45 + sobe * 5.5, 0), t))


## Pedacinhos de luz: soltam do corpo e sobem ou, ao formar, vêm de volta para o centro.
static func brilhos(cor: Color, formando: bool) -> CPUParticles3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	var p := CPUParticles3D.new()
	p.mesh = Formas.caixa(Vector3.ONE * 0.06)
	p.material_override = mat
	p.amount = 320
	p.local_coords = false
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.2
	var tons := Gradient.new()
	tons.set_color(0, Color.WHITE)
	tons.set_color(1, cor.lightened(0.35))
	p.color_initial_ramp = tons
	if formando:
		p.lifetime = 0.9
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
		p.emission_sphere_radius = 2.2
		p.gravity = Vector3.ZERO
		p.radial_accel_min = -8.0
		p.radial_accel_max = -6.0
	else:
		p.lifetime = 2.4
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = Vector3(0.45, 0.15, 0.9)
		p.direction = Vector3.UP
		p.spread = 25.0
		p.initial_velocity_min = 0.3
		p.initial_velocity_max = 1.2
		p.gravity = Vector3(0, 1.8, 0)
	return p
