class_name Tinta

## Visual retrô: tela em pixels com poucas cores, contorno escuro e golpes em pincelada.

const _RUIDO := "
float sorte(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float ruido(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(sorte(i), sorte(i + vec2(1, 0)), f.x), mix(sorte(i + vec2(0, 1)), sorte(i + vec2(1, 1)), f.x), f.y);
}
"

const _PINTURA := "shader_type spatial;
render_mode specular_disabled;
uniform vec4 cor : source_color;
uniform float forca_brilho = 0.0;
uniform float figura = 0.0;
void fragment() {
	// A pele dos bichos traz a cor em cada vértice; no resto COLOR é branco.
	vec3 c = pow(cor.rgb * COLOR.rgb, vec3(1.0 / 2.2));
	// Cor mais viva: a tela reduz a paleta e o tom fraco viraria cinza.
	float maior = max(c.r, max(c.g, c.b));
	c = max(mix(vec3(maior), c, 1.25), vec3(0.0));
	// Boneco clareia, senão a roupa preta some no chão escuro.
	c *= mix(1.0, (maior * 1.25 + 0.1) / max(maior, 0.001), figura);
	ALBEDO = pow(min(c, vec3(1.0)), vec3(2.2));
	// O contorno da tela usa a aspereza para separar boneco de cenário.
	ROUGHNESS = mix(1.0, 0.4, figura);
	EMISSION = cor.rgb * forca_brilho * 0.7;
}
void light() {
	float a = ATTENUATION * (LIGHT_IS_DIRECTIONAL ? 1.0 : 0.6);
	DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * a * LIGHT_COLOR / PI;
}"

const _TELA := "shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, fog_disabled;
uniform sampler2D tela : hint_screen_texture, filter_linear;
uniform sampler2D fundo : hint_depth_texture, filter_nearest;
uniform sampler2D normais : hint_normal_roughness_texture, filter_nearest;
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
void fragment() {
	// 360 linhas em qualquer monitor: pixel de 2 em 720p, 3 em 1080p, 4 em 1440p.
	float tam = max(1.0, round(VIEWPORT_SIZE.y / 360.0));
	vec2 grade = floor(VIEWPORT_SIZE / tam);
	vec2 celula = floor(SCREEN_UV * grade);
	vec2 uv = (celula + 0.5) / grade;
	vec2 passo = 1.0 / grade;
	float z = max(texture(fundo, uv).r, 0.000001);
	vec4 v = INV_PROJECTION_MATRIX * vec4(uv * 2.0 - 1.0, z, 1.0);
	float d = -v.z / v.w;
	vec4 nr = texture(normais, uv);
	vec3 n = normalize(nr.xyz * 2.0 - 1.0);
	float quina = step(0.7, nr.a) * step(d, 32.0) * 0.85;
	float traco = 0.0;
	vec2 eixos[2] = { vec2(1, 0), vec2(0, 1) };
	for (int i = 0; i < 2; i++) {
		vec2 u1 = uv + eixos[i] * passo;
		vec2 u2 = uv - eixos[i] * passo;
		// Num plano a profundidade da tela é linear: a soma zera e o chão de lado não vira traço.
		float salto = (2.0 * z - texture(fundo, u1).r - texture(fundo, u2).r) / z * d;
		traco = max(traco, step(0.22, salto));
		float dobra = min(dot(n, normalize(texture(normais, u1).xyz * 2.0 - 1.0)), dot(n, normalize(texture(normais, u2).xyz * 2.0 - 1.0)));
		traco = max(traco, step(dobra, 0.25) * quina);
	}
	vec3 c = texture(tela, uv).rgb;
	c *= mix(1.0, 0.3, traco * 0.8);
	// Poucas cores, com a trama de pontos dos jogos antigos entre um tom e outro.
	int trama[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
	ivec2 q = ivec2(celula) % 4;
	float ponto = (float(trama[q.y * 4 + q.x]) + 0.5) / 16.0 - 0.5;
	vec3 tom = pow(max(c, vec3(0.0)), vec3(1.0 / 2.2));
	tom = floor(tom * 9.0 + 0.5 + ponto * 0.55) / 9.0;
	ALBEDO = pow(clamp(tom, 0.0, 1.0), vec3(2.2));
}"

const _PINCELADA := "shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 cor : source_color;
uniform float raio;
uniform float grossura;
uniform float abertura;
uniform float sentido = 1.0;
uniform float ponta = 1.0;
uniform float claro = 1.0;
uniform float progresso = 0.0;
varying vec3 l;
" + _RUIDO + "
void vertex() { l = VERTEX; }
void fragment() {
	float r = length(l.xz);
	float t = atan(l.x, -l.z) / abertura * sentido + 0.5;
	float cabeca = mix(1.0, smoothstep(0.0, 0.3, progresso) * 1.05, ponta);
	float some = smoothstep(0.3, 1.0, progresso);
	float fino = mix(1.0, pow(clamp(t, 0.0, 1.0), 0.8) * smoothstep(1.0, 0.93, t), ponta);
	float g = grossura * fino * (1.0 - some * 0.6);
	float k = (raio - 0.12 * ruido(vec2(t * 20.0, 1.0)) - r) / max(g, 0.001);
	float seco = ruido(vec2(r * 15.0 / max(raio * 0.24, 1.0), t * 7.0));
	if (t > cabeca || k < 0.0 || k > 1.0 || seco < k * 0.75 - 0.1 + (1.0 - t) * 0.3 * ponta + some) discard;
	vec3 miolo = mix(cor.rgb * 1.3, vec3(1.3, 1.35, 1.2), claro);
	ALBEDO = k < 0.07 ? vec3(0.01, 0.01, 0.02) : (k < 0.36 ? miolo : (k < 0.68 ? cor.rgb * 1.3 : cor.rgb * 0.45));
}"

## Anel de pixels no chão: borda escura, gomos que giram e miolo pontilhado.
const _ANEL := "shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 cor : source_color;
uniform float raio = 1.0;
uniform float grossura = 0.2;
uniform float gomos = 0.0;
uniform float preenchido = 0.0;
varying vec2 l;
void vertex() { VERTEX.xz *= raio; l = VERTEX.xz; }
void fragment() {
	// Quadradinhos do chão, para a borda sair em degraus.
	vec2 q = (floor(l * 14.0) + 0.5) / 14.0;
	float r = length(q);
	float k = (raio - r) / grossura;
	if (k < 0.0) discard;
	if (k <= 1.0) {
		if (gomos > 0.0 && fract(atan(q.x, -q.y) / TAU * gomos + TIME * 0.6) < 0.28) discard;
		ALBEDO = k < 0.28 || k > 0.8 ? cor.rgb * 0.12 : cor.rgb * 1.25;
	} else {
		vec2 c = floor(l * 4.0);
		if (r < raio * (1.0 - preenchido) || mod(c.x + c.y, 2.0) > 0.5 || mod(c.x, 2.0) > 0.5) discard;
		ALBEDO = cor.rgb * 0.55;
	}
}"

const _VIDA := "shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
instance uniform float vida = 1.0;
instance uniform float rastro = 0.0;
instance uniform vec3 cor : source_color = vec3(0.95, 0.27, 0.25);
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	bool borda = UV.x < 0.05 || UV.x > 0.95 || UV.y < 0.25 || UV.y > 0.75;
	ALBEDO = borda ? vec3(0.01, 0.01, 0.02) : (UV.x < vida ? cor : (UV.x < rastro ? vec3(1.0) : vec3(0.12, 0.02, 0.04)));
}"

static var _barrinha: ShaderMaterial
static var _barrinha_na_frente: ShaderMaterial
static var _shaders := {}


static func _material(codigo: String) -> ShaderMaterial:
	if not _shaders.has(codigo):
		var s := Shader.new()
		s.code = codigo
		_shaders[codigo] = s
	var m := ShaderMaterial.new()
	m.shader = _shaders[codigo]
	return m


static func pintar(cor: Color, brilho := 0.0, figura := false) -> ShaderMaterial:
	var m := _material(_PINTURA)
	m.set_shader_parameter("cor", cor)
	m.set_shader_parameter("forca_brilho", minf(brilho, 1.4))
	m.set_shader_parameter("figura", 1.0 if figura else 0.0)
	return m


## A mesma tinta, que some aos quadradinhos conforme "corte" vai de 0 a 1.
static func desfeito(original: ShaderMaterial, brilho: Color) -> ShaderMaterial:
	var m := _material(_PINTURA.replace("void fragment() {", "uniform float corte = 0.0;
uniform vec4 luz : source_color;
varying vec3 l;
void vertex() { l = VERTEX; }
void fragment() {
	float grao = fract(sin(dot(floor(l * 15.0), vec3(127.1, 311.7, 74.7))) * 43758.5453);
	if (grao < corte) discard;").replace("forca_brilho * 0.7;", "forca_brilho * 0.7 + (luz.rgb + 0.4) * 1.6 * step(grao, corte + 0.18) * step(0.001, corte);"))
	for nome in ["cor", "forca_brilho", "figura"]:
		m.set_shader_parameter(nome, original.get_shader_parameter(nome))
	m.set_shader_parameter("luz", brilho)
	return m


## Pixels, contorno e paleta da tela toda. Vem antes dos transparentes: anéis e textos ficam por cima.
static func na_camera(camera: Camera3D) -> void:
	var mat := _material(_TELA)
	mat.render_priority = Material.RENDER_PRIORITY_MIN
	var quadro := QuadMesh.new()
	quadro.size = Vector2(2, 2)
	var no := Formas.peca(camera, quadro, Vector3(0, 0, -1), mat)
	no.extra_cull_margin = 16000.0
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func anel(pai: Node3D, raio: float, grossura: float, cor: Color, altura := 0.04, gomos := 0.0, preenchido := 0.0) -> MeshInstance3D:
	var mat := _material(_ANEL)
	for par: Array in [["cor", cor], ["raio", raio], ["grossura", grossura], ["gomos", gomos], ["preenchido", preenchido]]:
		mat.set_shader_parameter(par[0], par[1])
	var plano := PlaneMesh.new()
	plano.size = Vector2(2, 2)
	var no := Formas.peca(pai, plano, Vector3(0, altura, 0), mat)
	no.extra_cull_margin = 8.0
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return no


## Vida em cima da cabeça. O valor vai em `set_instance_shader_parameter("vida", ...)`.
## Com `na_frente`, nada tapa.
static func barrinha(pai: Node3D, altura: float, na_frente := Vector2.ZERO) -> MeshInstance3D:
	if _barrinha == null:
		_barrinha = _material(_VIDA)
		_barrinha_na_frente = _material(_VIDA.replace("shadows_disabled", "shadows_disabled, depth_test_disabled"))
	var livre := na_frente != Vector2.ZERO
	var quadro := QuadMesh.new()
	quadro.size = na_frente if livre else Vector2(1.1, 0.26)
	var no := Formas.peca(pai, quadro, Vector3(0, altura, 0), _barrinha_na_frente if livre else _barrinha)
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return no


## Rastro de pincel no chão, aberto para -Z, que some sozinho.
## `ponta`: 1 é lâmina que varre, 0 é faixa inteira. `sentido`: 1 varre para a direita, -1 para a esquerda.
static func pincelada(pai: Node3D, raio: float, grossura: float, graus: float, pos: Vector3, cor: Color,
		duracao: float, ponta := 1.0, sentido := 1.0, claro := 1.0) -> MeshInstance3D:
	var mat := _material(_PINCELADA)
	cor.a = 1.0
	mat.set_shader_parameter("cor", cor)
	mat.set_shader_parameter("raio", raio)
	mat.set_shader_parameter("grossura", grossura)
	mat.set_shader_parameter("abertura", deg_to_rad(graus))
	mat.set_shader_parameter("sentido", sentido)
	mat.set_shader_parameter("ponta", ponta)
	mat.set_shader_parameter("claro", claro)
	var no := Formas.peca(pai, Formas.arco(maxf(0.0, raio - grossura), raio, graus), pos, mat)
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var t := no.create_tween()
	t.tween_method(func(v: float) -> void: mat.set_shader_parameter("progresso", v), 0.0, 1.0, duracao)
	t.tween_callback(no.queue_free)
	return no
