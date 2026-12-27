class_name Vitrine
extends Node3D

## Fundo da seleção: parede de telas com as fotos perdidas do canal, na cor de quem está escolhido.

const _PAREDE := "shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 cor : source_color = vec4(0.3, 0.7, 0.5, 1.0);
uniform sampler2D fotos : source_color, filter_nearest;
uniform float quantas = 1.0;
const vec2 GRADE = vec2(15.0, 8.0);
float acaso(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 g = UV * GRADE;
	vec2 tela = floor(g);
	vec2 p = (fract(g) - 0.5) / vec2(0.88, 0.84) + 0.5;
	vec3 c = cor.rgb * 0.05;
	if (p.x > 0.0 && p.x < 1.0 && p.y > 0.0 && p.y < 1.0) {
		// Cada tela troca de vez em quando entre foto, chiado e desligada.
		float vez = floor(TIME * 0.35 + acaso(tela) * 9.0);
		float tipo = acaso(tela + vez * 3.7);
		vec2 q = floor(p * vec2(32.0, 18.0));
		if (tipo < 0.42) {
			float qual = floor(acaso(tela * 1.7 + vez) * quantas);
			vec3 f = texture(fotos, vec2((qual + p.x) / quantas, p.y)).rgb;
			c = dot(f, vec3(0.35, 0.5, 0.15)) * mix(cor.rgb, vec3(1.0), 0.15) * 0.55;
		} else if (tipo < 0.62) {
			c = cor.rgb * acaso(q + floor(TIME * 9.0)) * 0.3;
		} else {
			c = cor.rgb * 0.09;
		}
		c *= mod(q.y, 2.0) < 1.0 ? 1.0 : 0.78;
	}
	// Escurece nas pontas e atrás da ficha, para a leitura vencer o fundo.
	c *= smoothstep(0.75, 0.15, distance(UV, vec2(0.36, 0.5)));
	ALBEDO = c;
}"

const FOTOS: Array[String] = ["foto_canoa", "foto_caranguejo", "foto_cavalo_1", "foto_museu", "foto_gato", "foto_danca_1",
	"foto_olhos", "foto_desenho", "foto_grafico", "foto_bomba_1", "foto_lapide", "foto_erro"]

var _parede := Tinta._material(_PAREDE)
var _luz := OmniLight3D.new()
var _anel: MeshInstance3D
var _muda: Tween


func _ready() -> void:
	var tira := Image.create(64 * FOTOS.size(), 36, false, Image.FORMAT_RGBA8)
	for i in FOTOS.size():
		var foto := (load("res://cartas/%s.png" % FOTOS[i]) as Texture2D).get_image()
		foto.convert(Image.FORMAT_RGBA8)
		tira.blit_rect(foto, Rect2i(0, 0, 64, 36), Vector2i(64 * i, 0))
	_parede.set_shader_parameter("fotos", ImageTexture.create_from_image(tira))
	_parede.set_shader_parameter("quantas", float(FOTOS.size()))
	var plano := QuadMesh.new()
	plano.size = Vector2(24, 13)
	Formas.peca(self, plano, Vector3(0, 2.2, -6), _parede)
	# A câmera da apresentação gira e olha para este lado.
	Formas.peca(self, plano, Vector3(-9, 2.2, 6), _parede).rotation.y = -PI / 2.0
	var chao := PlaneMesh.new()
	chao.size = Vector2(40, 16)
	Formas.peca(self, chao, Vector3(0, -0.22, 0), Tinta.pintar(Color("1a1626")))
	var palco := CylinderMesh.new()
	palco.top_radius = 1.15
	palco.bottom_radius = 1.3
	palco.height = 0.22
	palco.radial_segments = 20
	Formas.peca(self, palco, Vector3(-1.85, -0.11, 0), Tinta.pintar(Color("3a3350")))
	_anel = Tinta.anel(self, 1.1, 0.16, Color.WHITE, 0.02, 12.0)
	_anel.position.x = -1.85
	_luz.light_energy = 2.2
	_luz.omni_range = 7.0
	_luz.position = Vector3(-3.2, 2.4, -1.6)
	add_child(_luz)
	var frente := OmniLight3D.new()
	frente.light_color = Color(1.0, 0.9, 0.78)
	frente.light_energy = 1.3
	frente.omni_range = 9.0
	frente.position = Vector3(0, 3.2, 4)
	add_child(frente)


func vestir(cor: Color) -> void:
	if _muda:
		_muda.kill()
	_muda = create_tween()
	_muda.tween_method(_pintar, _luz.light_color, cor, 0.25)


func _pintar(cor: Color) -> void:
	_luz.light_color = cor
	_parede.set_shader_parameter("cor", cor)
	(_anel.material_override as ShaderMaterial).set_shader_parameter("cor", cor)
