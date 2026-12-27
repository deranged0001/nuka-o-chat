class_name Pantanal
extends Sala

## O Pantanal aberto: uma terra só, com acampamentos espalhados, e a arena do chefe do outro lado da ponte trancada.

const MEIO_X := 95.0
const MEIO_Z := 72.0
const ARENA := Vector2(36.4, 30.8)
const COMECO := Vector3(0, 0, 59)
const VAO := 10.0
## Lado do quadrado em que os obstáculos ficam guardados, para cada bicho só olhar os de perto.
const CELULA := 12.0
## Onde pode ter acampamento, com a dificuldade de cada lugar. Quem manda no que tem em cada um é o sorteio.
const LUGARES: Array[Vector3] = [
	Vector3(-32, 42, 1), Vector3(34, 40, 1),
	Vector3(-66, 20, 2), Vector3(0, 20, 2), Vector3(66, 20, 2),
	Vector3(-38, -3, 3), Vector3(38, -4, 3),
	Vector3(-72, -20, 4), Vector3(70, -22, 4),
	Vector3(-36, -38, 5), Vector3(36, -39, 5),
]
const CHAVES := 3
const BAUS := 7
const _CHAO := "shader_type spatial;
render_mode specular_disabled;
uniform vec4 trilhas[24];
uniform int quantas = 0;
uniform vec3 clareiras[32];
uniform int abertas = 0;
varying vec3 m;
float acaso(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float mancha(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(acaso(i), acaso(i + vec2(1.0, 0.0)), f.x), mix(acaso(i + vec2(0.0, 1.0)), acaso(i + vec2(1.0)), f.x), f.y);
}
void vertex() { m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = floor(m.xz * 5.0) / 5.0;
	float ruido = mancha(q * 0.55) - 0.5;
	float terra = 0.0;
	for (int i = 0; i < quantas; i++) {
		vec2 a = trilhas[i].xy;
		vec2 ab = trilhas[i].zw - a;
		float t = clamp(dot(q - a, ab) / dot(ab, ab), 0.0, 1.0);
		float d = distance(q, a + ab * t + vec2(sin(t * 9.0 + float(i)), cos(t * 7.0 + float(i))) * 1.3 * sin(t * 3.1416));
		terra = max(terra, 1.0 - smoothstep(1.5, 2.6, d + ruido * 2.2));
	}
	for (int i = 0; i < abertas; i++) {
		terra = max(terra, 1.0 - smoothstep(clareiras[i].z - 1.0, clareiras[i].z + 0.6, distance(q, clareiras[i].xy) + ruido * 3.0));
	}
	float grande = mancha(q * 0.07) * 0.65 + mancha(q * 0.21) * 0.35;
	vec3 mato = mix(vec3(0.075, 0.15, 0.075), vec3(0.15, 0.24, 0.1), step(0.42, grande) * 0.5 + step(0.58, grande) * 0.5);
	mato *= 0.86 + 0.28 * step(0.72, acaso(q)) - 0.16 * step(0.88, acaso(q + 7.0));
	vec3 barro = vec3(0.25, 0.165, 0.095) * (0.86 + 0.22 * step(0.6, mancha(q * 0.9)) + 0.18 * step(0.93, acaso(q + 3.0)));
	ALBEDO = mix(mato, barro, step(0.5, terra));
	ROUGHNESS = 1.0;
}"

## Um por acampamento: pos, nivel, tipo ("chave", "recruta", "horda" ou "bando") e premio.
var lugares: Array[Dictionary] = []
## Baús soltos fora dos acampamentos.
var baus: Array[Vector3] = []
var borda := PackedVector2Array()

var _fases: Array[float] = []
var _trilhas: Array[Vector4] = []
var _clareiras: Array[Vector3] = []
var _celulas := {}


func _init(semente: int) -> void:
	_sorteio.seed = semente
	for i in 3:
		_fases.append(_sorteio.randf() * TAU)
	trechos.append(Rect2(-MEIO_X, -MEIO_Z, MEIO_X * 2.0, MEIO_Z * 2.0))
	trechos.append(Rect2(-ARENA.x / 2.0, -MEIO_Z - VAO - ARENA.y, ARENA.x, ARENA.y))
	pontes.append(_ligar(trechos[0], trechos[1]))
	_sortear_lugares()
	_tracar_trilhas()
	# A borda começa e termina na ponte, dando a volta inteira.
	var folga := asin(PASSARELA / 2.0 / MEIO_X)
	borda.append(Vector2(PASSARELA / 2.0, -MEIO_Z))
	for i in range(1, 110):
		var a := lerpf(-PI / 2.0 + folga, 1.5 * PI - folga, i / 110.0)
		borda.append(Vector2(cos(a) * MEIO_X, sin(a) * MEIO_Z) * _alcance(a))
	borda.append(Vector2(-PASSARELA / 2.0, -MEIO_Z))


func _ready() -> void:
	for cor: Color in [Color("6b4a30"), Color("5f412a"), Color("775437"), Color("664933")]:
		_tabuas.append(Formas.fixo(cor))
	_terra()
	for i in borda.size() - 1:
		_margem(borda[i], borda[i + 1])
	_passarela(0)
	_chao(trechos[1])
	_paredes(trechos[1])
	var arena := centro()
	for lado: float in [-1.0, 1.0]:
		_pilha(Vector3(arena.x + lado * 14.7, arena.z + 11.9, 1.4))
		_lampiao(arena + Vector3(lado * (ARENA.x / 2.0 - 0.6), 0, -ARENA.y * 0.4))
		_lampiao(Vector3(lado * 4.4, 0, -MEIO_Z + 1.6))
		_lampiao(COMECO + Vector3(lado * 5.0, 0, 3.0))
	for l in lugares:
		var a := _sorteio.randf() * TAU
		for i in 2:
			_pilha(Vector3(l.pos.x + cos(a + i * 2.4) * 11.5, l.pos.z + sin(a + i * 2.4) * 11.5, _sorteio.randf_range(1.2, 1.6)))
		_lampiao(l.pos + Vector3(-7.5, 0, -7.0))
	_espalhar()
	_plantar()
	_fechar_lotes()
	for o in _obstaculos:
		var alcance := ceili((o.z + 12.0) / CELULA)
		var meio := _celula(Vector3(o.x, 0, o.y))
		for x in range(-alcance, alcance + 1):
			for z in range(-alcance, alcance + 1):
				var c := meio + Vector2i(x, z)
				if not _celulas.has(c):
					_celulas[c] = [] as Array[Vector3]
				_celulas[c].append(o)


func entrada() -> Vector3:
	return COMECO


## Dificuldade do lugar, de 1 a 5: quanto mais longe do começo, pior.
func nivel_em(ponto: Vector3) -> int:
	return clampi(1 + int(ponto.distance_to(COMECO) / 28.0), 1, 5)


func na_terra(ponto: Vector3, folga := 0.0) -> bool:
	var a := atan2(ponto.z / MEIO_Z, ponto.x / MEIO_X)
	return Vector2(ponto.x / MEIO_X, ponto.z / MEIO_Z).length() <= _alcance(a) - folga / MEIO_Z


## Lugar livre em volta de um ponto, entre as duas distâncias.
func perto_de(ponto: Vector3, de: float, ate: float) -> Vector3:
	for tentativa in 40:
		var a := randf() * TAU
		var p := ponto + Vector3(cos(a), 0, sin(a)) * randf_range(de, ate)
		if na_terra(p, 2.0) and livre(p):
			return p
	return ajustar(ponto + Vector3(0, 0, de))


func ponto_livre(longe_de: Vector3, minimo: float, trecho := 0) -> Vector3:
	return super(longe_de, minimo, trecho) if trecho == 1 else perto_de(longe_de, minimo, 23.0)


func ajustar(ponto: Vector3) -> Vector3:
	ponto.y = 0.0
	for volta in 2:
		var p := Vector2(ponto.x, ponto.z)
		var melhor := Vector2.INF
		if _de == 0:
			melhor = p
			if not na_terra(ponto, 1.6):
				var a := atan2(p.y / MEIO_Z, p.x / MEIO_X)
				melhor = Vector2(cos(a) * MEIO_X, sin(a) * MEIO_Z) * (_alcance(a) - 1.6 / MEIO_Z)
		if _ate == 1:
			for r: Rect2 in [trechos[1].grow(-1.5)] + ([pontes[0].grow_individual(-1, 2, -1, 3)] if _de == 0 else []):
				var dentro := p.clamp(r.position, r.end)
				if melhor == Vector2.INF or dentro.distance_to(p) < melhor.distance_to(p):
					melhor = dentro
		ponto = Vector3(melhor.x, 0, melhor.y)
		for o in _perto(ponto):
			var d := Vector2(ponto.x - o.x, ponto.z - o.y)
			if d.length() < o.z + 1.0:
				var fora := (d.normalized() if d.length() > 0.01 else Vector2.DOWN) * (o.z + 1.05)
				ponto = Vector3(o.x + fora.x, 0, o.y + fora.y)
	return ponto


func livre(ponto: Vector3) -> bool:
	for o in _perto(ponto):
		if Vector2(ponto.x - o.x, ponto.z - o.y).length() < o.z + 1.0:
			return false
	return true


## Vai pela ponte entre as duas terras, e contorna o obstáculo mais próximo que estiver na reta.
func rumo(de: Vector3, para: Vector3) -> Vector3:
	para = super(de, para)
	var a := Vector2(de.x, de.z)
	var reta := Vector2(para.x, para.z) - a
	var longe := reta.length()
	if longe < 0.1:
		return para
	var frente := reta / longe
	var melhor := INF
	var desvio := para
	for o in _perto(de):
		var ate := Vector2(o.x, o.y) - a
		var t := ate.dot(frente)
		var lado := ate.cross(frente)
		if t > 0.0 and t < longe and t < melhor and absf(lado) < o.z + 1.0:
			melhor = t
			var fora := Vector2(-frente.y, frente.x) * (1.0 if lado > 0.0 else -1.0) * (o.z + 1.7)
			desvio = Vector3(o.x + fora.x, 0, o.y + fora.y)
	return desvio


static func _celula(ponto: Vector3) -> Vector2i:
	return Vector2i(floori(ponto.x / CELULA), floori(ponto.z / CELULA))


func _perto(ponto: Vector3) -> Array[Vector3]:
	return _celulas.get(_celula(ponto), [] as Array[Vector3])


## Quanto a terra vai naquele ângulo, com 1 na elipse. Perto da ponte é liso.
func _alcance(a: float) -> float:
	var solto := smoothstep(0.12, 0.5, absf(angle_difference(a, -PI / 2.0)))
	return 1.0 + solto * (0.06 * sin(3.0 * a + _fases[0]) + 0.045 * sin(5.0 * a + _fases[1]) + 0.025 * sin(11.0 * a + _fases[2]))


func _sortear(lista: Array) -> Variant:
	return lista.pop_at(_sorteio.randi() % lista.size())


## Uma chave perto, uma no meio e uma longe; o recruta cedo; o resto é bando e horda.
func _sortear_lugares() -> void:
	for l in LUGARES:
		lugares.append({"pos": Vector3(l.x + _sorteio.randf_range(-4, 4), 0, l.y + _sorteio.randf_range(-3, 3)), "nivel": int(l.z), "tipo": "bando", "premio": ""})
	var livres := {1: [0, 1], 2: [2, 3, 4], 3: [5, 6], 4: [7, 8], 5: [9, 10]}
	lugares[_sortear(livres[1])].tipo = "chave"
	lugares[_sortear(livres[3])].tipo = "chave"
	lugares[_sortear(livres[4 + _sorteio.randi() % 2])].tipo = "chave"
	lugares[_sortear(livres[2])].tipo = "recruta"
	lugares[_sortear(livres[2])].tipo = "horda"
	lugares[_sortear(livres[5])].tipo = "horda"
	var premios := ["poder", "melhorar", "vida", "poder", "melhorar", "poder", "melhorar"]
	for l in lugares:
		if l.tipo in ["bando", "horda"]:
			l.premio = premios.pop_front()


func _tracar_trilhas() -> void:
	var pontos: Array[Vector3] = [COMECO]
	_clareiras.append(Vector3(COMECO.x, COMECO.z, 6.0))
	for l in lugares:
		pontos.append(l.pos)
		_clareiras.append(Vector3(l.pos.x, l.pos.z, 9.5))
	pontos.append(Vector3(0, 0, -MEIO_Z + 2.0))
	_clareiras.append(Vector3(0, -MEIO_Z + 3.0, 6.0))
	# Cada lugar liga nos dois mais perto dele que ficam mais perto do começo.
	for i in range(1, pontos.size()):
		var antes := range(i)
		antes.sort_custom(func(a: int, b: int) -> bool: return pontos[a].distance_to(pontos[i]) < pontos[b].distance_to(pontos[i]))
		for k: int in antes.slice(0, 1 if i < 3 else 2):
			_trilhas.append(Vector4(pontos[k].x, pontos[k].z, pontos[i].x, pontos[i].z))


func _terra() -> void:
	var pontos := PackedVector3Array()
	for p in borda:
		pontos.append(Vector3(p.x, 0, p.y))
	var normais := PackedVector3Array()
	normais.resize(pontos.size())
	normais.fill(Vector3.UP)
	var dados := []
	dados.resize(Mesh.ARRAY_MAX)
	dados[Mesh.ARRAY_VERTEX] = pontos
	dados[Mesh.ARRAY_NORMAL] = normais
	dados[Mesh.ARRAY_INDEX] = Geometry2D.triangulate_polygon(borda)
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dados)
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = _CHAO.replace("render_mode specular_disabled", "render_mode specular_disabled, cull_disabled")
	mat.set_shader_parameter("trilhas", _trilhas)
	mat.set_shader_parameter("quantas", _trilhas.size())
	mat.set_shader_parameter("clareiras", _clareiras)
	mat.set_shader_parameter("abertas", _clareiras.size())
	Formas.peca(self, malha, Vector3.ZERO, mat)


## Barranco e parede invisível entre dois pontos da borda.
func _margem(a: Vector2, b: Vector2) -> void:
	var meio := (a + b) / 2.0
	var longo := a.distance_to(b)
	var fora := (b - a).orthogonal().normalized()
	if fora.dot(meio) < 0.0:
		fora = -fora
	var corpo := StaticBody3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(longo + 0.6, 4, 2)
	corpo.position = Vector3(meio.x + fora.x, 1, meio.y + fora.y)
	corpo.rotation.y = -(b - a).angle()
	Formas.colisao(corpo, forma, Vector3.ZERO)
	add_child(corpo)
	var giro := Basis(Vector3.UP, corpo.rotation.y)
	_lote(Formas.caixa(Vector3(1, 1, 1)), Formas.fixo(Color("3b2a1a")), Transform3D(giro * Basis.from_scale(Vector3(longo + 0.3, 1.8, 0.5)), Vector3(meio.x, -0.93, meio.y)))


## Lagoas e capões de mato, sempre com passagem em volta e fora das trilhas.
func _espalhar() -> void:
	var folhas: Array[Material] = [Formas.fixo(Color("2f6a3c")), Formas.fixo(Color("3a7a40")), Formas.fixo(Color("24552f"))]
	var bola := _copa()
	var tronco := _tronco(1.0, 1.0, 0.53)
	var lagoas := 0
	var capoes := 0
	for tentativa in 900:
		var lagoa := lagoas < 14
		var raio := _sorteio.randf_range(4.0, 7.0) if lagoa else _sorteio.randf_range(1.8, 3.2)
		var p := Vector3(_sorteio.randf_range(-MEIO_X, MEIO_X), 0, _sorteio.randf_range(-MEIO_Z, MEIO_Z))
		if not na_terra(p, raio + 4.0) or not _sobra(p, raio):
			continue
		if lagoa:
			lagoas += 1
			_lagoa(p, raio)
			continue
		capoes += 1
		_coluna(p, raio)
		for i in 3 + int(raio * 1.5):
			var a := _sorteio.randf() * TAU
			var onde := p + Vector3(cos(a), 0, sin(a)) * _sorteio.randf_range(0.0, raio - 0.7)
			var altura := _sorteio.randf_range(2.2, 3.4)
			_lote(tronco, _tabuas[1], Transform3D(Basis.from_scale(Vector3(0.24, altura, 0.24)), onde + Vector3(0, altura / 2.0, 0)))
			for k in 2:
				_lote(bola, folhas[_sorteio.randi() % 3], Transform3D(Basis.from_scale(Vector3(1, 0.7, 1) * _sorteio.randf_range(0.9, 1.4)),
						onde + Vector3(_sorteio.randf_range(-0.6, 0.6), altura + k * 0.5, _sorteio.randf_range(-0.6, 0.6))))
		if capoes >= 34:
			break
	for tentativa in 200:
		var p := Vector3(_sorteio.randf_range(-MEIO_X, MEIO_X), 0, _sorteio.randf_range(-MEIO_Z, MEIO_Z))
		if na_terra(p, 5.0) and _sobra(p, 0.5) and p.distance_to(COMECO) > 18.0 and baus.all(func(b: Vector3) -> bool: return b.distance_to(p) > 25.0):
			baus.append(p)
			if baus.size() == BAUS:
				break


## Cabe ali sem tapar acampamento, trilha, nem a passagem ao lado de outro obstáculo?
func _sobra(p: Vector3, raio: float) -> bool:
	var q := Vector2(p.x, p.z)
	for c in _clareiras:
		if q.distance_to(Vector2(c.x, c.y)) < c.z + raio + 4.0:
			return false
	for t in _trilhas:
		if Geometry2D.get_closest_point_to_segment(q, Vector2(t.x, t.y), Vector2(t.z, t.w)).distance_to(q) < raio + 3.2:
			return false
	for o in _obstaculos:
		if q.distance_to(Vector2(o.x, o.y)) < o.z + raio + 4.0:
			return false
	return true


func _lagoa(p: Vector3, raio: float) -> void:
	_coluna(p, raio)
	Formas.peca(self, Formas.cilindro(raio + 0.35, 0.05), p + Vector3(0, 0.0, 0), Formas.fixo(Color("33241a")))
	Formas.peca(self, Formas.cilindro(raio, 0.06), p + Vector3(0, 0.02, 0), Formas.fixo(Color("123634")))
	var talo := _tronco(1.0, 1.0, 0.0)
	var vitoria := Formas.cilindro(1.0, 0.05)
	for i in int(raio * 5.0):
		var a := _sorteio.randf() * TAU
		_lote(talo, Formas.fixo(Color("4a7a3c")), Transform3D(Basis.from_euler(Vector3(_sorteio.randf_range(-0.25, 0.25), 0, _sorteio.randf_range(-0.25, 0.25)))
				* Basis.from_scale(Vector3(0.08, _sorteio.randf_range(0.8, 1.7), 0.08)), p + Vector3(cos(a), 0, sin(a)) * (raio - _sorteio.randf() * 0.7) + Vector3(0, 0.5, 0)))
	for i in int(raio * 1.6):
		var a := _sorteio.randf() * TAU
		var largo := _sorteio.randf_range(0.4, 0.9)
		_lote(vitoria, Formas.fixo(Color("4f9a45")), Transform3D(Basis.from_scale(Vector3(largo, 1, largo)), p + Vector3(cos(a), 0, sin(a)) * _sorteio.randf_range(0.5, raio - 1.2) + Vector3(0, 0.07, 0)))


## Capim pela terra, mato alto e palafitas na água em volta.
func _plantar() -> void:
	var capim := _tronco(1.0, 1.0, 0.0)
	var verdes: Array[Material] = [Formas.fixo(Color("3f7a38")), Formas.fixo(Color("2f6231")), Formas.fixo(Color("6d8040"))]
	for i in 1500:
		var p := Vector3(_sorteio.randf_range(-MEIO_X, MEIO_X), 0, _sorteio.randf_range(-MEIO_Z, MEIO_Z))
		if not na_terra(p, 0.5):
			continue
		var mat := verdes[_sorteio.randi() % 3]
		for k in 3:
			var giro := Basis.from_euler(Vector3(_sorteio.randf_range(-0.5, 0.5), 0, _sorteio.randf_range(-0.5, 0.5)))
			_lote(capim, mat, Transform3D(giro * Basis.from_scale(Vector3(0.06, _sorteio.randf_range(0.35, 0.8), 0.06)), p + Vector3(k * 0.12, 0.2, (k % 2) * 0.14)))
	var bola := _copa()
	var tronco := _tronco(1.0, 1.0, 0.53)
	var casas := 0
	for i in 520:
		var a := _sorteio.randf() * TAU
		var longe := _sorteio.randf_range(3.0, 24.0)
		var p := Vector3(cos(a) * MEIO_X, 0, sin(a) * MEIO_Z) * _alcance(a)
		p += p.normalized() * longe
		# Na beira de baixo as copas tapariam a luta.
		if (p.z > 0.0 and longe < 9.0) or trechos[1].grow(3.0).has_point(Vector2(p.x, p.z)) or pontes[0].grow(3.0).has_point(Vector2(p.x, p.z)) \
				or (absf(p.x) < ARENA.x / 2.0 + 3.0 and p.z < -MEIO_Z):
			continue
		if casas < 12 and longe > 6.0 and longe < 9.0:
			casas += 1
			_palafita(p + Vector3(0, -0.2, 0), 1.0)
			continue
		var altura := _sorteio.randf_range(3.5, 6.0)
		_lote(tronco, _tabuas[1], Transform3D(Basis.from_scale(Vector3(0.3, altura, 0.3)), p + Vector3(0, altura / 2.0 - 1.6, 0)))
		for k in 3:
			_lote(bola, verdes[_sorteio.randi() % 2], Transform3D(Basis.from_scale(Vector3(1, 0.75, 1) * _sorteio.randf_range(1.0, 1.7)),
					p + Vector3(_sorteio.randf_range(-0.9, 0.9), altura - 1.4 + k * 0.5, _sorteio.randf_range(-0.9, 0.9))))


static func _copa() -> SphereMesh:
	var bola := SphereMesh.new()
	bola.radius = 1.0
	bola.height = 2.0
	bola.radial_segments = 10
	bola.rings = 5
	return bola
