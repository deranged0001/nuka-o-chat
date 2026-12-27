class_name Lobby
extends Sala

## O Cache: ilha redonda e digital flutuando no vazio, para onde o bot puxa quem morreu.

const RAIO := 18.0
## Um de cada lado do bot, virados para quem chega.
const PORTAIS := [Vector3(-7.8, 0, -10.0), Vector3(7.8, 0, -10.0)]
const CIANO := Color("4fe3ff")
const ROSA := Color("ff5fc8")
const _PISO := "shader_type spatial;
render_mode specular_disabled;
varying vec3 m;
void vertex() { m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 c = floor(m.xz / 2.0);
	vec2 f = abs(fract(m.xz / 2.0) - 0.5) * 2.0;
	float linha = step(0.93, max(f.x, f.y));
	float longe = length(m.xz);
	// Caminho reto até o bot, com setas correndo para a frente.
	float caminho = step(abs(m.x), 1.5) * step(-7.5, m.z);
	float setas = caminho * step(0.72, fract((m.z + abs(m.x)) * 0.35 + TIME * 0.7));
	float borda = step(16.9, longe) * step(longe, 17.2);
	// Pulsos de dado correndo pelas linhas.
	float pulso = step(0.93, f.y) * step(0.86, fract(m.x * 0.06 - TIME * 0.35 + c.y * 0.37))
			+ step(0.93, f.x) * step(0.86, fract(m.z * 0.06 + TIME * 0.3 + c.x * 0.61));
	ALBEDO = mix(vec3(0.035, 0.03, 0.1), vec3(0.05, 0.05, 0.16), mod(c.x + c.y, 2.0));
	ROUGHNESS = 1.0;
	EMISSION = mix(vec3(0.03, 0.2, 0.34) * linha + vec3(0.25, 0.75, 0.9) * min(pulso, 1.0), vec3(0.03, 0.1, 0.2), caminho)
			+ vec3(0.12, 0.6, 0.75) * setas + vec3(0.8, 0.2, 0.55) * borda;
}"
const _CEU := "shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
float acaso(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 q = floor(UV * vec2(260.0, 90.0));
	float queda = fract(q.y / 90.0 - TIME * (0.03 + acaso(vec2(q.x, 3.0)) * 0.07) + acaso(vec2(q.x, 7.0)));
	float dado = step(0.62, acaso(vec2(q.x, 1.0))) * smoothstep(0.86, 1.0, queda) * step(0.3, acaso(q));
	// Clareia no horizonte.
	float faixa = 1.0 - smoothstep(0.0, 0.3, abs(UV.y - 0.5));
	ALBEDO = mix(vec3(0.012, 0.01, 0.045), vec3(0.09, 0.03, 0.2), faixa) + mix(vec3(0.05, 0.35, 0.45), vec3(0.45, 0.1, 0.35), acaso(vec2(q.x, 9.0))) * dado;
}"


func _init() -> void:
	_sorteio.seed = 7
	trechos.append(Rect2(-RAIO, -RAIO, RAIO * 2.0, RAIO * 2.0))


func _ready() -> void:
	for i in 4:
		_tabuas.append(Formas.fixo(Color("34305e")))
	_ilha()
	_cerca()
	for i in 4:
		var angulo := PI / 4.0 + i * PI / 2.0
		var luz := OmniLight3D.new()
		luz.light_color = CIANO if i % 2 else ROSA
		luz.light_energy = 2.2
		luz.omni_range = 16.0
		luz.position = Vector3(cos(angulo) * 12.0, 4.5, sin(angulo) * 12.0)
		add_child(luz)
	var bola := Formas.esfera(48.0)
	bola.radial_segments = 32
	bola.rings = 16
	Formas.peca(self, bola, Vector3.ZERO, Tinta._material(_CEU)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_telas_soltas()
	# Blocos de dado boiando em volta, mais densos perto da borda.
	for i in 90:
		var angulo := _sorteio.randf() * TAU
		var longe := _sorteio.randf_range(24.0, 40.0)
		var lado := _sorteio.randf_range(0.4, 1.9)
		var cor: Color = [Color("2c2a66"), Color("3b2a6e"), Color("1f3f6e")][i % 3]
		_lote(Formas.caixa(Vector3.ONE), Formas.fixo(cor), Transform3D(Basis().scaled(Vector3.ONE * lado),
				Vector3(cos(angulo) * longe, _sorteio.randf_range(-7.0, 7.0), sin(angulo) * longe)))
	_fechar_lotes()
	for onde: Vector3 in PORTAIS:
		var portal := Portal.new()
		portal.position = onde
		portal.rotation.y = atan2(-onde.x, -onde.z) * 0.6
		add_child(portal)
		_portoes.append(portal)


## Tampo com a grade e, embaixo, a rocha que afina até a ponta.
func _ilha() -> void:
	var tampo := Formas.cilindro(RAIO + 0.6, 0.8)
	tampo.radial_segments = 48
	Formas.peca(self, tampo, Vector3(0, -0.4, 0), Tinta._material(_PISO))
	var aro := TorusMesh.new()
	aro.inner_radius = RAIO + 0.45
	aro.outer_radius = RAIO + 0.75
	aro.rings = 48
	aro.ring_segments = 6
	Formas.peca(self, aro, Vector3(0, 0.02, 0), Formas.fixo(CIANO, 1.4))
	var topo := RAIO + 0.2
	for i in 5:
		var base: float = topo * [0.86, 0.74, 0.6, 0.42, 0.1][i]
		var camada := Formas.cilindro(base, 2.4, topo)
		camada.radial_segments = 11
		Formas.peca(self, camada, Vector3(0, -2.0 - i * 2.4, 0), Formas.fixo(Color("2a2654") if i % 2 else Color("37306c"))).rotation.y = i * 0.7
		topo = base


## Parede invisível em volta: planos virados para dentro, que juntos fecham um círculo.
func _cerca() -> void:
	var corpo := StaticBody3D.new()
	add_child(corpo)
	for i in 24:
		var plano := WorldBoundaryShape3D.new()
		plano.plane = Plane(Vector3(-cos(i * TAU / 24.0), 0, -sin(i * TAU / 24.0)), -RAIO)
		Formas.colisao(corpo, plano, Vector3.ZERO)


## As fotos do canal, quebradas em telas em volta da plataforma.
func _telas_soltas() -> void:
	for i in Telas.FOTOS.size():
		# Deixa livre o lado de quem chega, para não entrar na câmera.
		var angulo := lerpf(-PI * 1.12, PI * 0.12, float(i) / (Telas.FOTOS.size() - 1))
		var tela := Node3D.new()
		tela.position = Vector3(cos(angulo) * (RAIO + 5.0), 3.4 + (i % 3) * 1.8, sin(angulo) * (RAIO + 5.0))
		tela.rotation = Vector3(0, atan2(-cos(angulo), -sin(angulo)), 0.08 - (i % 2) * 0.16)
		add_child(tela)
		Formas.peca(tela, Formas.caixa(Vector3(4.0, 2.4, 0.2)), Vector3.ZERO, Formas.fixo(CIANO if i % 4 < 2 else ROSA, 0.7))
		var foto := StandardMaterial3D.new()
		foto.albedo_texture = load("res://cartas/%s.png" % Telas.FOTOS[i])
		foto.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		foto.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var plano := QuadMesh.new()
		plano.size = Vector2(3.7, 2.1)
		Formas.peca(tela, plano, Vector3(0, 0, 0.12), foto)
