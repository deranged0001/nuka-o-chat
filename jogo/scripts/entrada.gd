class_name Entrada
extends Control

## Entrada da ult, como especial de jogo de luta: faixa na cor da pessoa, ela em tamanho grande e a fala.

signal acabou

const DURACAO := 1.35
const _FAIXA := "shader_type canvas_item;
uniform vec4 cor : source_color;
uniform float abre;
uniform float tempo;
float sorte(float n) { return fract(sin(n * 91.7) * 4375.5); }
void fragment() {
	vec2 p = floor(UV * vec2(640.0, 360.0)) / vec2(640.0, 360.0);
	float d = (p.y - 0.5 + (p.x - 0.5) * 0.2) / (0.33 * abre + 0.0001);
	if (abs(d) > 1.0) {
		COLOR = vec4(0.02, 0.01, 0.05, 0.75 * abre);
	} else if (abs(d) > 0.95) {
		COLOR = vec4(1.0);
	} else {
		float linha = floor(d * 30.0);
		float x = fract(p.x * (0.5 + sorte(linha + 9.0)) + tempo * (1.5 + sorte(linha) * 3.0) + sorte(linha + 3.0));
		float risco = step(x, 0.15 + 0.3 * sorte(linha + 5.0)) * step(0.4, sorte(linha + 1.0));
		vec3 fundo = cor.rgb * floor(mix(0.55, 0.15, abs(d)) * 12.0) / 12.0;
		COLOR = vec4(mix(fundo, mix(cor.rgb, vec3(1.0), 0.4), risco * 0.6), 1.0);
	}
}"


func _init(quem: Personagem, fala: String) -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var cor: Color = quem.ficha.cor
	var faixa := ColorRect.new()
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = _FAIXA
	mat.set_shader_parameter("cor", cor)
	mat.set_shader_parameter("abre", 0.0)
	faixa.material = mat
	_encher(faixa)

	var figura := _figura(quem.id)
	add_child(figura)

	var textos := VBoxContainer.new()
	textos.alignment = BoxContainer.ALIGNMENT_CENTER
	textos.add_theme_constant_override("separation", 14)
	add_child(textos)
	textos.set_anchors_and_offsets_preset(PRESET_CENTER)
	textos.offset_left = -70
	textos.offset_right = 600
	textos.offset_top = -190
	textos.offset_bottom = 190
	textos.add_child(_mensagem(quem.ficha.nome, fala, cor))
	var golpe := Interface._rotulo(76, HORIZONTAL_ALIGNMENT_LEFT)
	golpe.text = str(quem.ficha.ult).to_upper() + "!"
	golpe.autowrap_mode = TextServer.AUTOWRAP_WORD
	golpe.add_theme_constant_override("outline_size", 20)
	golpe.add_theme_constant_override("line_spacing", -14)
	golpe.modulate.a = 0.0
	textos.add_child(golpe)

	var clarao := ColorRect.new()
	clarao.color = Color(1, 1, 1, 0.9)
	_encher(clarao)

	ready.connect(func() -> void:
		var t := create_tween().set_ignore_time_scale().set_parallel()
		t.tween_property(clarao, "color:a", 0.0, 0.18)
		t.tween_method(func(v: float) -> void: mat.set_shader_parameter("tempo", v), 0.0, DURACAO, DURACAO)
		t.tween_method(func(v: float) -> void: mat.set_shader_parameter("abre", v), 0.0, 1.0, 0.14)
		t.tween_property(figura, "position:x", -40.0, 0.2).from(-800.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(figura, "position:x", 10.0, DURACAO - 0.36).set_delay(0.2)
		t.tween_property(textos, "modulate:a", 1.0, 0.1).from(0.0).set_delay(0.12)
		# O nome do golpe bate na tela depois da fala.
		t.tween_property(golpe, "modulate:a", 1.0, 0.05).set_delay(0.4)
		t.tween_method(func(v: float) -> void:
			golpe.pivot_offset = golpe.size / 2.0
			golpe.scale = Vector2.ONE * v, 2.2, 1.0, 0.13).set_delay(0.4)
		t.tween_property(figura, "position:x", 1400.0, 0.16).set_delay(DURACAO - 0.16).set_ease(Tween.EASE_IN)
		t.tween_property(textos, "modulate:a", 0.0, 0.12).set_delay(DURACAO - 0.16)
		t.tween_method(func(v: float) -> void: mat.set_shader_parameter("abre", v), 1.0, 0.0, 0.16).set_delay(DURACAO - 0.16)
		t.chain().tween_callback(func() -> void:
			acabou.emit()
			queue_free()))


func _encher(c: Control) -> void:
	c.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(c)
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func _mensagem(nome: String, fala: String, cor: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = SIZE_SHRINK_BEGIN
	var e := StyleBoxFlat.new()
	e.bg_color = Color("f4f1ff")
	e.border_color = Enfeites.ESCURO
	e.set_border_width_all(5)
	e.set_content_margin_all(16)
	e.anti_aliasing = false
	p.add_theme_stylebox_override("panel", e)
	var v := VBoxContainer.new()
	p.add_child(v)
	for par: Array in [[nome, 20, cor.darkened(0.35)], [fala, 28, Enfeites.ESCURO]]:
		var r := Interface._rotulo(par[1], HORIZONTAL_ALIGNMENT_LEFT)
		r.text = par[0]
		r.add_theme_color_override("font_color", par[2])
		r.add_theme_constant_override("outline_size", 0)
		v.add_child(r)
	return p


static func _figura(id: String) -> TextureRect:
	var v := SubViewport.new()
	v.size = Vector2i(330, 360)
	v.own_world_3d = true
	v.transparent_bg = true
	var m: Node3D = Bot.new() if id == Novela.ROBO else Modelo.new(id)
	v.add_child(m)
	if m is Bot:
		m.position.y = 1.5
		m.rotation.y = PI - 0.1
		m.scale = Vector3.ONE * 0.85
	elif Modelo.PEGADAS.has(id):
		m.ready.connect(m.erguer)
	else:
		# Bicho grande: encolhe para caber no mesmo quadro.
		m.scale = Vector3.ONE * 0.27
		m.position.y = 1.05
		m.rotation.y = 0.2
	var cam := Camera3D.new()
	cam.fov = 34
	cam.position = Vector3(0.9, 1.0, -3.3)
	cam.basis = Basis.looking_at(Vector3(0, 1.45, 0) - cam.position)
	var amb := Environment.new()
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = Color.WHITE
	amb.ambient_light_energy = 0.5
	cam.environment = amb
	v.add_child(cam)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-30, 145, 0)
	v.add_child(luz)
	var t := TextureRect.new()
	t.add_child(v)
	t.texture = v.get_texture()
	t.texture_filter = TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = MOUSE_FILTER_IGNORE
	t.set_anchors_preset(PRESET_LEFT_WIDE)
	t.custom_minimum_size = Vector2(660, 720)
	t.position.x = -800
	return t
