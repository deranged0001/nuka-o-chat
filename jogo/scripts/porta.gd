class_name Porta
extends Node3D

## Portão da saída: duas folhas acorrentadas que se abrem para um redemoinho na cor do prêmio.

const DESENHOS := {
	"poder": ["0001000", "0001000", "0011100", "1111111", "0011100", "0001000", "0001000"],
	"melhorar": ["0001000", "0011100", "0111110", "1111111", "0011100", "0011100", "0011100"],
	"partir": ["0001000", "0011100", "0111110", "1101011", "0001000", "0001000", "0001000"],
	"vida": ["0110110", "1111111", "1111111", "1111111", "0111110", "0011100", "0001000"],
	"fechada": ["0011100", "0100010", "0100010", "1111111", "1110111", "1110111", "1111111"],
}
const _REDEMOINHO := "shader_type spatial;
render_mode unshaded;
uniform vec4 cor : source_color;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(3.0, 3.6);
	float r = length(p);
	float a = atan(p.y, p.x);
	float braco = sin(a * 3.0 + r * 5.0 - TIME * 4.0);
	vec3 c = mix(cor.rgb * 0.12, cor.rgb, smoothstep(-0.2, 0.7, braco));
	c = mix(c, vec3(1.0), smoothstep(0.55, 0.05, r + braco * 0.12));
	ALBEDO = floor(c * 10.0) / 10.0;
}"

var _folhas: Array[Node3D] = []
var _cadeado := Node3D.new()
var _placa := Node3D.new()
var _icone: MeshInstance3D
var _fundo: MeshInstance3D


func _ready() -> void:
	var pedra := Formas.fixo(Color("5b5670"))
	var clara := Formas.fixo(Color("7d7896"))
	var ferro := Formas.fixo(Color("2b2838"))
	var ouro := Formas.fixo(Color("d9a23c"))
	var madeira := Formas.fixo(Color("7a4a2c"))
	var escura := Formas.fixo(Color("5a3420"))
	for lado: float in [-1.0, 1.0]:
		var x := lado * 2.05
		Formas.peca(self, Formas.caixa(Vector3(1.4, 0.5, 1.3)), Vector3(x, 0.25, -0.5), clara)
		for i in 4:
			var bloco := Formas.peca(self, Formas.caixa(Vector3(1.05 - 0.08 * (i % 2), 0.82, 0.95)), Vector3(x, 0.9 + i * 0.84, -0.5), pedra if i % 2 == 0 else clara)
			bloco.rotation.y = 0.05 * lado * (i % 2)
		Formas.peca(self, Formas.caixa(Vector3(1.4, 0.35, 1.3)), Vector3(x, 4.35, -0.5), ouro)
		Formas.peca(self, Formas.caixa(Vector3(0.55, 0.6, 0.55)), Vector3(x, 4.8, -0.5), Formas.fixo(Color(1.0, 0.7, 0.3), 1.4))
		Formas.peca(self, Formas.cilindro(0.5, 0.45, 0.0), Vector3(x, 5.3, -0.5), ferro)
		# Folha presa na dobradiça, para girar em volta dela.
		var folha := Node3D.new()
		folha.position = Vector3(lado * 1.5, 0, -0.35)
		add_child(folha)
		_folhas.append(folha)
		for i in 3:
			Formas.peca(folha, Formas.caixa(Vector3(0.47, 3.5 - 0.12 * (2 - i), 0.2)), Vector3(-lado * (0.25 + i * 0.5), 1.8, 0), madeira if i % 2 == 0 else escura)
		for y: float in [0.7, 2.7]:
			Formas.peca(folha, Formas.caixa(Vector3(1.45, 0.2, 0.28)), Vector3(-lado * 0.74, y, 0), ferro)
			for i in 3:
				Formas.peca(folha, Formas.caixa(Vector3.ONE * 0.13), Vector3(-lado * (0.25 + i * 0.5), y, 0.16), ouro)
	Formas.peca(self, Formas.caixa(Vector3(5.4, 0.55, 1.0)), Vector3(0, 3.95, -0.55), pedra)
	Formas.peca(self, Formas.caixa(Vector3(5.6, 0.16, 1.15)), Vector3(0, 4.28, -0.55), ouro)
	Formas.peca(self, Formas.caixa(Vector3(3.6, 0.08, 1.2)), Vector3(0, 0.04, 0.55), clara)
	Formas.peca(self, Formas.caixa(Vector3(3.2, 0.16, 0.7)), Vector3(0, 0.08, 0.25), pedra)

	add_child(_cadeado)
	_cadeado.position = Vector3(0, 1.75, -0.12)
	for lado: float in [-1.0, 1.0]:
		for i in 7:
			var elo := Formas.peca(_cadeado, Formas.caixa(Vector3(0.36, 0.17, 0.12)), Vector3((i - 3) * 0.42, (i - 3) * 0.36 * lado, 0), clara)
			elo.rotation.z = lado * 0.7
	Formas.peca(_cadeado, Formas.caixa(Vector3(0.75, 0.65, 0.3)), Vector3(0, 0, 0.12), ouro)
	Formas.peca(_cadeado, Formas.caixa(Vector3(0.14, 0.28, 0.1)), Vector3(0, 0, 0.29), ferro)

	# Balão de chat em cima, com o desenho do prêmio.
	add_child(_placa)
	_placa.position = Vector3(0, 5.6, -0.35)
	_placa.rotation_degrees.x = -22.0
	Formas.peca(_placa, Formas.caixa(Vector3(2.7, 2.1, 0.3)), Vector3.ZERO, Formas.fixo(Color("f4f1ff")))
	Formas.peca(_placa, Formas.caixa(Vector3(2.4, 1.8, 0.34)), Vector3.ZERO, ferro)
	var bico := Formas.peca(_placa, Formas.caixa(Vector3(0.5, 0.5, 0.3)), Vector3(-0.7, -1.1, 0), Formas.fixo(Color("f4f1ff")))
	bico.rotation.z = PI / 4.0
	_trocar_icone("fechada", Color("8a86a0"), 0.0)

	var mat := Tinta._material(_REDEMOINHO)
	var quadro := QuadMesh.new()
	quadro.size = Vector2(3.1, 3.7)
	_fundo = Formas.peca(self, quadro, Vector3(0, 1.85, -0.75), mat)
	_fundo.hide()


func abrir(premio: String, nome: String, cor: Color) -> void:
	_trocar_icone(premio, cor, 1.2)
	(_fundo.material_override as ShaderMaterial).set_shader_parameter("cor", cor)
	_fundo.show()
	var t := create_tween().set_parallel()
	t.tween_property(_cadeado, "position:y", -1.2, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(_cadeado, "rotation:z", 1.2, 0.35)
	for i in 2:
		var lado := -1.0 if i == 0 else 1.0
		t.tween_property(_folhas[i], "rotation:y", lado * 1.9, 0.7).set_delay(0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.tween_property(_placa, "scale", Vector3.ONE, 0.4).from(Vector3.ONE * 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.chain().tween_callback(_cadeado.hide)
	_enfeitar(nome, cor)


## Luz, partículas, anel no chão e nome da saída aberta.
func _enfeitar(nome: String, cor: Color) -> void:
	var luz := OmniLight3D.new()
	luz.light_color = cor
	luz.light_energy = 3.5
	luz.omni_range = 9.0
	luz.position = Vector3(0, 2, 1.4)
	add_child(luz)
	var brilho := CPUParticles3D.new()
	brilho.mesh = Formas.caixa(Vector3.ONE * 0.13)
	brilho.material_override = Formas.material(cor.lightened(0.3), 1.5)
	brilho.amount = 22
	brilho.lifetime = 1.6
	brilho.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	brilho.emission_box_extents = Vector3(1.4, 0.1, 0.5)
	brilho.direction = Vector3.UP
	brilho.spread = 12.0
	brilho.gravity = Vector3.ZERO
	brilho.initial_velocity_min = 1.0
	brilho.initial_velocity_max = 2.6
	brilho.position = Vector3(0, 0.2, 0.5)
	add_child(brilho)
	Tinta.anel(self, 1.5, 0.25, cor, 0.2, 10.0).position.z = 1.3
	var texto := Label3D.new()
	texto.text = nome
	texto.font = Enfeites.LETRA
	texto.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	texto.no_depth_test = true
	texto.font_size = 64
	texto.outline_size = 20
	texto.pixel_size = 0.01
	texto.modulate = cor.lightened(0.4)
	texto.outline_modulate = Enfeites.ESCURO
	texto.render_priority = 11
	texto.outline_render_priority = 10
	texto.position = Vector3(0, 0.3, 3.0)
	add_child(texto)


func _trocar_icone(qual: String, cor: Color, brilho: float) -> void:
	if _icone:
		_icone.queue_free()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cubo := Formas.caixa(Vector3(0.215, 0.215, 0.24))
	var desenho: Array = DESENHOS[qual]
	for y in 7:
		for x in 7:
			if desenho[y][x] == "1":
				st.append_from(cubo, 0, Transform3D(Basis(), Vector3((x - 3) * 0.21, (3 - y) * 0.21, 0)))
	_icone = Formas.peca(_placa, st.commit(), Vector3(0, 0, 0.26), Formas.fixo(cor, brilho))
