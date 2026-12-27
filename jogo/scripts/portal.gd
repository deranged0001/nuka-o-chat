class_name Portal
extends Porta

## Portal do lobby: um aro de luz com redemoinho dentro. Apagado até alguém abrir.

const _DISCO := "shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 cor : source_color;
uniform float aberto = 0.0;
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	if (r > 1.0) discard;
	float a = atan(p.y, p.x);
	float braco = sin(a * 4.0 + r * 9.0 - TIME * 4.0);
	vec3 c = mix(cor.rgb * 0.15, cor.rgb, smoothstep(-0.2, 0.7, braco));
	c = mix(c, vec3(1.0), smoothstep(0.5, 0.0, r + braco * 0.1));
	c = mix(vec3(0.03, 0.03, 0.09), c, step(r, aberto));
	ALBEDO = floor(c * 10.0) / 10.0;
}"
const RAIO := 2.3
const ALTURA := 2.75

var _aro := Node3D.new()
var _disco: ShaderMaterial
var _abriu := false


func _ready() -> void:
	var casco := Formas.fixo(Color("34305e"))
	Formas.peca(self, Formas.cilindro(2.3, 0.2), Vector3(0, 0.1, 0), casco)
	Formas.peca(self, Formas.cilindro(1.7, 0.2), Vector3(0, 0.25, 0), Formas.fixo(Color("4d4788")))
	_aro.position.y = ALTURA
	add_child(_aro)
	_pintar_aro(Formas.fixo(Color("4d4788")))
	_disco = Tinta._material(_DISCO)
	_disco.set_shader_parameter("aberto", 0.0)
	var quadro := QuadMesh.new()
	quadro.size = Vector2.ONE * RAIO * 2.0
	Formas.peca(self, quadro, Vector3(0, ALTURA, 0), _disco)


func _pintar_aro(mat: Material) -> void:
	for no in _aro.get_children():
		no.queue_free()
	for i in 16:
		var angulo := i * TAU / 16.0
		var grande := i % 4 == 0
		var bloco := Formas.peca(_aro, Formas.caixa(Vector3(0.6 if grande else 0.36, 0.95, 0.6 if grande else 0.4)),
				Vector3(cos(angulo), sin(angulo), 0) * RAIO, mat)
		bloco.rotation.z = angulo


func _process(delta: float) -> void:
	if _abriu:
		_aro.rotation.z += delta * 0.5


func abrir(_premio: String, nome: String, cor: Color) -> void:
	_abriu = true
	_pintar_aro(Formas.fixo(cor, 1.3))
	_disco.set_shader_parameter("cor", cor)
	create_tween().tween_property(_disco, "shader_parameter/aberto", 1.0, 0.7).from(0.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_enfeitar(nome, cor)
