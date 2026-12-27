class_name Sala
extends Node3D

## Base dos mapas: clareiras ligadas por passarelas, com limites, obstáculos e enfeites.

const PREMIOS := {
	"poder": {"nome": "Nível extra", "cor": Color(1.0, 0.8, 0.25)},
	"melhorar": {"nome": "Melhorar poder", "cor": Color(0.7, 0.45, 1.0)},
	"partir": {"nome": "Tentar de novo", "cor": Color(0.35, 0.95, 0.6)},
	"vida": {"nome": "Vida", "cor": Color(1.0, 0.35, 0.4)},
}

const PASSARELA := 6.0
const PORTAS_NO_FIM := 2
## Quanto o mapa cresce em cima das medidas dos formatos.
const ESCALA := 1.4

## Clareiras na ordem do caminho: retângulo em x e z, e obstáculos (x, z, raio) a partir do centro.
## A primeira fica na origem, que é o palco do menu.
const FORMATO: Array[Dictionary] = [
	{"area": Rect2(-12, -10, 24, 20), "pilhas": [Vector3(-9, -6, 1.4), Vector3(9, 5, 1.4)]},
	{"area": Rect2(-9, -35, 26, 18), "pilhas": [Vector3(-7, -3, 1.6), Vector3(5, 5, 1.3)]},
	{"area": Rect2(24, -39, 26, 22), "pilhas": [Vector3(10.5, 8.5, 1.3), Vector3(-10.5, 8.5, 1.2)]},
]

var trechos: Array[Rect2] = []
var pontes: Array[Rect2] = []
## Só as portas abertas: posição e prêmio.
var portas: Array[Dictionary] = []

var _dados: Array[Dictionary] = []
var _de := 0
var _ate := 0
var _portoes: Array[Porta] = []
## Uma na saída de cada clareira e outra na chegada da próxima.
var _saidas: Array[Barreira] = []
var _chegadas: Array[Barreira] = []
var _obstaculos: Array[Vector3] = []
## As pilhas de entulho, para a cutscene do chefe tirar da frente.
var entulho: Array[Node3D] = []
var _sorteio := RandomNumberGenerator.new()
var _tabuas: Array[Material] = []


var _lotes := {}
var _sucata: Array[Mesh] = []


func _init(semente: int, quantos := 3) -> void:
	_sorteio.seed = semente
	for dados: Dictionary in FORMATO.slice(0, quantos):
		_dados.append(dados)
		trechos.append(Rect2(dados.area.position * ESCALA, dados.area.size * ESCALA))
	for i in trechos.size() - 1:
		pontes.append(_ligar(trechos[i], trechos[i + 1]))


func _ready() -> void:
	for cor: Color in [Color("6b4a30"), Color("5f412a"), Color("775437"), Color("664933")]:
		_tabuas.append(Formas.fixo(cor))
	for i in trechos.size():
		var meio := _meio(trechos[i])
		_chao(trechos[i])
		_paredes(trechos[i])
		for canto: Vector2 in [Vector2(-1, -0.8), Vector2(1, 0.7)]:
			_lampiao(meio + Vector3(canto.x * (trechos[i].size.x / 2.0 - 0.6), 0, canto.y * trechos[i].size.y / 2.0))
		for p: Vector3 in _dados[i].pilhas:
			_pilha(Vector3(p.x * ESCALA + meio.x, p.y * ESCALA + meio.z, p.z * 1.15))
	for i in pontes.size():
		_passarela(i)
	var fim: Rect2 = trechos[-1]
	for i in PORTAS_NO_FIM:
		var porta := Porta.new()
		porta.position = Vector3(centro().x + (i - (PORTAS_NO_FIM - 1) / 2.0) * 9.0, 0, fim.position.y + 0.3)
		add_child(porta)
		_portoes.append(porta)
	_arredores()


static func _ligar(a: Rect2, b: Rect2) -> Rect2:
	if b.end.y <= a.position.y:
		var x := floorf((maxf(a.position.x, b.position.x) + minf(a.end.x, b.end.x)) / 2.0)
		return Rect2(x - PASSARELA / 2.0, b.end.y, PASSARELA, a.position.y - b.end.y)
	var z := floorf((maxf(a.position.y, b.position.y) + minf(a.end.y, b.end.y)) / 2.0)
	var de := minf(a.end.x, b.end.x)
	return Rect2(de, z - PASSARELA / 2.0, maxf(a.position.x, b.position.x) - de, PASSARELA)


static func _meio(r: Rect2) -> Vector3:
	return Vector3(r.get_center().x, 0, r.get_center().y)


static func _distancia(r: Rect2, ponto: Vector3) -> float:
	var p := Vector2(ponto.x, ponto.z)
	return p.distance_to(p.clamp(r.position, r.end))


## Onde o time começa: no sul da clareira atual.
func entrada() -> Vector3:
	return _meio(trechos[_ate]) + Vector3(0, 0, trechos[_ate].size.y / 2.0 - 3.0)


## Centro da última clareira.
func centro() -> Vector3:
	return _meio(trechos[-1])


## Meio da borda por onde se chega na clareira.
func boca(trecho: int) -> Vector3:
	var p := _meio(pontes[trecho - 1])
	var r := trechos[trecho]
	return Vector3(clampf(p.x, r.position.x, r.end.x), 0, clampf(p.z, r.position.y, r.end.y))


## Libera a passarela para a próxima clareira.
func abrir_caminho() -> void:
	_saidas[_ate].abrir()
	_ate += 1


## Quem chegou não volta: tranca a passarela atrás.
func fechar_atras() -> void:
	_de = _ate
	_chegadas[_ate - 1].fechar()


func ir_ao_fim() -> void:
	_de = trechos.size() - 1
	_ate = _de


## Clareira i é 2i, e a passarela depois dela é 2i + 1.
func regiao(ponto: Vector3) -> int:
	var melhor := 0
	var perto := INF
	for i in trechos.size() + pontes.size():
		var d := _distancia(trechos[i / 2] if i % 2 == 0 else pontes[i / 2], ponto)
		if d < perto:
			perto = d
			melhor = i
	return melhor


## Próximo ponto do caminho entre os dois lugares, passando pelas passarelas.
func rumo(de: Vector3, para: Vector3) -> Vector3:
	var a := regiao(de)
	var b := regiao(para)
	if absi(a - b) == 0 or (absi(a - b) == 1 and a % 2 == 1):
		return para
	var proxima := a + signi(b - a)
	return _meio(trechos[proxima / 2] if proxima % 2 == 0 else pontes[proxima / 2])


func ponto_livre(longe_de: Vector3, minimo: float, trecho := 0) -> Vector3:
	var r := trechos[trecho].grow(-2.0)
	var ponto := _meio(r)
	for tentativa in 60:
		ponto = Vector3(randf_range(r.position.x, r.end.x), 0, randf_range(r.position.y, r.end.y))
		if ponto.distance_to(longe_de) > minimo and ponto.distance_to(longe_de) < 23.0 and livre(ponto):
			break
	return ponto


## Ponto válido mais próximo: no pedaço liberado do caminho e fora dos obstáculos.
func ajustar(ponto: Vector3) -> Vector3:
	ponto.y = 0.0
	for volta in 2:
		var p := Vector2(ponto.x, ponto.z)
		var melhor := Vector2.INF
		for r in _liberados():
			var dentro := p.clamp(r.position, r.end)
			if melhor == Vector2.INF or dentro.distance_to(p) < melhor.distance_to(p):
				melhor = dentro
		ponto = Vector3(melhor.x, 0, melhor.y)
		for o in _obstaculos:
			var d := Vector2(ponto.x - o.x, ponto.z - o.y)
			if d.length() < o.z + 1.0:
				var fora := (d.normalized() if d.length() > 0.01 else Vector2.DOWN) * (o.z + 1.05)
				ponto = Vector3(o.x + fora.x, 0, o.y + fora.y)
	return ponto


func _liberados() -> Array[Rect2]:
	var lista: Array[Rect2] = []
	for i in range(_de, _ate + 1):
		lista.append(trechos[i].grow(-1.5))
		if i < _ate:
			# Entra um pouco nas duas clareiras, para o caminho não ter vão.
			lista.append(pontes[i].grow_individual(2, -1, 2, -1) if _deitada(i) else pontes[i].grow_individual(-1, 2, -1, 2))
	return lista


func _deitada(i: int) -> bool:
	return trechos[i + 1].end.y > trechos[i].position.y


func livre(ponto: Vector3) -> bool:
	for o in _obstaculos:
		if Vector2(ponto.x - o.x, ponto.z - o.y).length() < o.z + 1.0:
			return false
	return true


func abrir_portas(premios: Array[String]) -> void:
	for i in premios.size():
		var info: Dictionary = PREMIOS[premios[i]]
		portas.append({"pos": _portoes[i].position, "premio": premios[i]})
		_portoes[i].abrir(premios[i], info.nome, info.cor)
	Som.tocar("porta")


## Prêmio da porta em que o ponto está, ou vazio.
func porta_em(ponto: Vector3) -> String:
	for p in portas:
		if ponto.distance_to(p.pos) < 1.7:
			return p.premio
	return ""


func _chao(r: Rect2) -> void:
	for z in int(r.size.y):
		var x := r.position.x
		while x < r.end.x - 0.1:
			var comprimento := minf(_sorteio.randf_range(5.0, 11.0), r.end.x - x)
			Formas.peca(self, Formas.caixa(Vector3(comprimento - 0.06, 0.2, 0.93)),
					Vector3(x + comprimento / 2.0, -0.1 - _sorteio.randf() * 0.035, r.position.y + z + 0.5),
					_tabuas[_sorteio.randi() % 4])
			x += comprimento
	Formas.peca(self, Formas.caixa(Vector3(r.size.x - 0.2, 0.1, r.size.y - 0.2)), _meio(r) + Vector3(0, -0.24, 0), Formas.fixo(Color("241910")))
	for x in range(int(r.position.x), int(r.end.x) + 1, 4):
		for z: float in [r.position.y - 0.1, r.end.y + 0.1]:
			Formas.peca(self, Formas.cilindro(0.2, 3.0), Vector3(x, -0.8, z), _tabuas[1])


func _passarela(i: int) -> void:
	var r := pontes[i]
	var meio := _meio(r)
	var deitada := _deitada(i)
	_chao(r)
	# Corrimão e parede dos dois lados.
	var longo := r.size.x if deitada else r.size.y
	for lado: float in [-1.0, 1.0]:
		var borda := meio + (Vector3(0, 0, lado * PASSARELA / 2.0) if deitada else Vector3(lado * PASSARELA / 2.0, 0, 0))
		var fora := Vector3(0, 0, lado) if deitada else Vector3(lado, 0, 0)
		_bloco(borda + fora * 0.5 + Vector3(0, 1, 0), Vector3(longo, 4, 1) if deitada else Vector3(1, 4, longo))
		Formas.peca(self, Formas.caixa(Vector3(longo, 0.12, 0.14) if deitada else Vector3(0.14, 0.12, longo)), borda + Vector3(0, 0.95, 0), _tabuas[2])
		for k in 4:
			var passo := (k / 3.0 - 0.5) * longo
			Formas.peca(self, Formas.caixa(Vector3(0.24, 1.3, 0.24)), borda + (Vector3(passo, 0.5, 0) if deitada else Vector3(0, 0.5, passo)), _tabuas[1])
	# Rente à borda de cada clareira.
	for par: Array in [[boca(i + 1), i + 1, false], [_borda(i), i, true]]:
		var b := Barreira.new(PASSARELA, not deitada, par[2])
		b.position = par[0] + (meio - par[0]).normalized() * 0.4
		add_child(b)
		(_saidas if par[2] else _chegadas).append(b)


## Meio da borda por onde se sai da clareira.
func _borda(i: int) -> Vector3:
	var p := _meio(pontes[i])
	var r := trechos[i]
	return Vector3(clampf(p.x, r.position.x, r.end.x), 0, clampf(p.z, r.position.y, r.end.y))


func _lampiao(pos: Vector3) -> void:
	Formas.peca(self, Formas.cilindro(0.09, 3.2), pos + Vector3(0, 1.6, 0), _tabuas[1])
	Formas.peca(self, Formas.esfera(0.24), pos + Vector3(0, 3.2, 0), Formas.fixo(Color(1.0, 0.75, 0.35), 3.0))
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.7, 0.35)
	luz.light_energy = 2.4
	luz.omni_range = 11.0
	luz.position = pos + Vector3(0, 3.0, 0)
	add_child(luz)


## Parede em volta da clareira, com vão onde encosta uma passarela.
func _paredes(r: Rect2) -> void:
	for lado: float in [-1.0, 1.0]:
		for deitada: bool in [true, false]:
			var a := (r.position.x if deitada else r.position.y) - 2.0
			var b := (r.end.x if deitada else r.end.y) + 2.0
			var fixo := (r.get_center().y + lado * (r.size.y / 2.0 + 1.0)) if deitada else (r.get_center().x + lado * (r.size.x / 2.0 + 1.0))
			var inicio := a
			for p in pontes:
				var toca := p.has_point(Vector2(p.get_center().x, fixo) if deitada else Vector2(fixo, p.get_center().y))
				var de := p.position.x if deitada else p.position.y
				if toca and de > a and de + PASSARELA < b:
					_parede(inicio, de, fixo, deitada)
					inicio = de + PASSARELA
			_parede(inicio, b, fixo, deitada)


func _parede(a: float, b: float, fixo: float, deitada: bool) -> void:
	var meio := (a + b) / 2.0
	_bloco(Vector3(meio, 1, fixo) if deitada else Vector3(fixo, 1, meio), Vector3(b - a, 4, 2) if deitada else Vector3(2, 4, b - a))


func _bloco(pos: Vector3, medida: Vector3) -> void:
	var forma := BoxShape3D.new()
	forma.size = medida
	_corpo(pos, forma)


func _coluna(pos: Vector3, raio: float) -> void:
	var forma := CylinderShape3D.new()
	forma.radius = raio
	forma.height = 4.0
	_corpo(pos + Vector3(0, 1, 0), forma)
	_obstaculos.append(Vector3(pos.x, pos.z, raio))


func _corpo(pos: Vector3, forma: Shape3D) -> void:
	var corpo := StaticBody3D.new()
	corpo.position = pos
	Formas.colisao(corpo, forma, Vector3.ZERO)
	add_child(corpo)


## Pilha de entulho: geladeira velha, pneus e sacos.
func _pilha(dados: Vector3) -> void:
	var pos := Vector3(dados.x, 0, dados.y)
	var raio := dados.z
	_coluna(pos, raio)
	var no := Node3D.new()
	no.position = pos
	no.rotation.y = _sorteio.randf() * TAU
	add_child(no)
	entulho.append(no)
	var geladeira := Formas.peca(no, Formas.caixa(Vector3(1.0, 2.1, 0.9)), Vector3(raio * 0.2, 0.95, -raio * 0.15), Formas.fixo(Color("c9d3cf")))
	geladeira.rotation_degrees = Vector3(0, 20, 9)
	Formas.peca(geladeira, Formas.caixa(Vector3(0.94, 0.04, 0.93)), Vector3(0, 0.35, 0.0), Formas.fixo(Color("59635f")))
	Formas.peca(geladeira, Formas.caixa(Vector3(0.05, 0.4, 0.08)), Vector3(0.36, 0.05, 0.48), Formas.fixo(Color("59635f")))
	var borracha := Formas.fixo(Color("201f26"))
	for i in 3:
		var pneu := TorusMesh.new()
		pneu.inner_radius = 0.28
		pneu.outer_radius = 0.62
		var malha := Formas.peca(no, pneu, Vector3(-raio * 0.55, 0.17 + i * 0.32, raio * 0.25), borracha)
		malha.position.x += _sorteio.randf_range(-0.1, 0.1)
	var saco := Formas.fixo(Color("2c2b38"))
	for i in 5:
		var a := i * TAU / 5.0 + 0.5
		Formas.peca(no, Formas.esfera(_sorteio.randf_range(0.4, 0.6)), Vector3(cos(a), 0, sin(a)) * raio * 0.75 + Vector3(0, 0.3, 0), saco)
	_lixo_solto(pos, raio + 0.7, 7)


func _arredores() -> void:
	for r in trechos:
		var meio := _meio(r)
		for p: Vector3 in [Vector3(-9, 0, -r.size.y / 2.0 - 6.5), Vector3(9, 0, -r.size.y / 2.0 - 6.5), Vector3(-r.size.x / 2.0 - 5.0, 0, -3), Vector3(r.size.x / 2.0 + 5.0, 0, -3)]:
			var onde := meio + p + Vector3(_sorteio.randf_range(-1.5, 1.5), -0.2, 0)
			if _afastado(onde, 3.4) and not _na_frente(onde):
				_palafita(onde, 1.0)
	var folhas: Array[Material] = [Formas.fixo(Color("2f7a3c")), Formas.fixo(Color("3f9148")), Formas.fixo(Color("24612f"))]
	# Poucas faces: de longe e em pixel não muda nada, e são centenas.
	var bola := SphereMesh.new()
	bola.radius = 1.0
	bola.height = 2.0
	bola.radial_segments = 10
	bola.rings = 5
	var tronco := _tronco(1.0, 1.0, 0.53)
	var talo := _tronco(1.0, 1.0, 0.0)
	var vitoria := Formas.cilindro(1.0, 0.05)
	for i in 60 * trechos.size():
		var p := _fora(3.0, 20.0)
		if _na_frente(p):
			continue
		var altura := _sorteio.randf_range(3.5, 6.0)
		_lote(tronco, _tabuas[1], Transform3D(Basis.from_scale(Vector3(0.3, altura, 0.3)), p + Vector3(0, altura / 2.0 - 1.6, 0)))
		for k in 3:
			_lote(bola, folhas[_sorteio.randi() % 3], Transform3D(Basis.from_scale(Vector3(1, 0.75, 1) * _sorteio.randf_range(1.0, 1.7)),
					p + Vector3(_sorteio.randf_range(-0.9, 0.9), altura - 1.4 + k * 0.5, _sorteio.randf_range(-0.9, 0.9))))
	for i in 65 * trechos.size():
		var giro := Basis.from_euler(Vector3(_sorteio.randf_range(-0.25, 0.25), 0, _sorteio.randf_range(-0.25, 0.25)))
		_lote(talo, folhas[_sorteio.randi() % 3], Transform3D(giro * Basis.from_scale(Vector3(0.07, _sorteio.randf_range(1.2, 2.4), 0.07)), _fora(0.6, 8.0) + Vector3(0, -0.8, 0)))
	for i in 24 * trechos.size():
		var largo := _sorteio.randf_range(0.4, 0.9)
		_lote(vitoria, folhas[1], Transform3D(Basis.from_scale(Vector3(largo, 1, largo)), _fora(0.8, 10.0) + Vector3(0, -1.5, 0)))
	for i in 36 * trechos.size():
		_lixo(_fora(0.5, 8.0) + Vector3(0, -1.45, 0))
	for r in trechos:
		for i in 10:
			_lixo(_meio(r) + Vector3(_sorteio.randf_range(-0.48, 0.48) * r.size.x, 0.12, (r.size.y / 2.0 - 0.4) * (1 if i % 2 else -1)))
	_fechar_lotes()


## Guarda para desenhar tudo que é igual de uma vez só.
func _lote(malha: Mesh, mat: Material, onde: Transform3D) -> void:
	# Em quadrados, para a câmera não desenhar o mapa todo.
	var chave := [malha, mat, Vector2i(floori(onde.origin.x / 40.0), floori(onde.origin.z / 40.0))]
	if not _lotes.has(chave):
		_lotes[chave] = []
	_lotes[chave].append(onde)


func _fechar_lotes() -> void:
	for chave: Array in _lotes:
		var m := MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.mesh = chave[0]
		m.instance_count = _lotes[chave].size()
		for i in m.instance_count:
			m.set_instance_transform(i, _lotes[chave][i])
		var no := MultiMeshInstance3D.new()
		no.multimesh = m
		no.material_override = chave[1]
		add_child(no)
	_lotes.clear()


static func _tronco(raio: float, altura: float, topo: float) -> CylinderMesh:
	var m := Formas.cilindro(raio, altura, topo)
	m.radial_segments = 7
	m.rings = 1
	return m


## Lugar na água, a pelo menos `perto` de todo o caminho.
func _fora(perto: float, longe: float) -> Vector3:
	for tentativa in 40:
		var r := trechos[_sorteio.randi() % trechos.size()].grow(longe)
		var p := Vector3(_sorteio.randf_range(r.position.x, r.end.x), 0, _sorteio.randf_range(r.position.y, r.end.y))
		if _afastado(p, perto):
			return p
	return Vector3(0, 0, 40)


func _afastado(p: Vector3, minimo: float) -> bool:
	return (trechos + pontes).all(func(r: Rect2) -> bool: return _distancia(r, p) >= minimo)


## Entre a câmera e o caminho, onde taparia a luta.
func _na_frente(p: Vector3) -> bool:
	return (trechos + pontes).any(func(r: Rect2) -> bool:
		return p.x > r.position.x - 3.0 and p.x < r.end.x + 3.0 and p.z > r.position.y and p.z < r.end.y + 7.0)


func _lixo_solto(centro: Vector3, raio: float, quantos: int) -> void:
	for i in quantos:
		var a := _sorteio.randf() * TAU
		_lixo(centro + Vector3(cos(a) * raio, 0.1, sin(a) * raio))


func _lixo(pos: Vector3) -> void:
	var cores: Array[Color] = [Color("c8453d"), Color("3f73b8"), Color("d9d2bd"), Color("e0a93b"), Color("2c2b38")]
	if _sucata.is_empty():
		_sucata = [Formas.caixa(Vector3(0.4, 0.25, 0.3)), Formas.cilindro(0.1, 0.4), Formas.esfera(0.24)]
	var giro := Basis.from_euler(Vector3(_sorteio.randf(), _sorteio.randf() * TAU, _sorteio.randf()))
	_lote(_sucata[_sorteio.randi() % 3], Formas.fixo(cores[_sorteio.randi() % cores.size()]), Transform3D(giro, pos))


func _palafita(pos: Vector3, escala: float) -> void:
	var casa := Node3D.new()
	casa.position = pos
	casa.scale = Vector3.ONE * escala
	add_child(casa)
	var cores: Array[Color] = [Color("4c8f96"), Color("c07a4c"), Color("a9a565"), Color("b8596b")]
	var parede := Formas.fixo(cores[_sorteio.randi() % 4])
	Formas.peca(casa, Formas.caixa(Vector3(6.0, 0.2, 5.4)), Vector3(0, 0.3, 0), _tabuas[0])
	Formas.peca(casa, Formas.caixa(Vector3(4.4, 2.5, 3.4)), Vector3(0, 1.6, -0.4), parede)
	for x in range(-2, 3):
		Formas.peca(casa, Formas.caixa(Vector3(0.07, 2.5, 0.06)), Vector3(x * 1.05, 1.6, 1.33), _tabuas[1])
	for lado: float in [-1.0, 1.0]:
		var agua := Formas.peca(casa, Formas.caixa(Vector3(5.4, 0.16, 2.7)), Vector3(0, 3.3, -0.4 + lado * 1.15), Formas.fixo(Color("80503f")))
		agua.rotation_degrees.x = lado * 24.0
	Formas.peca(casa, Formas.caixa(Vector3(0.95, 1.75, 0.1)), Vector3(-1.05, 1.25, 1.34), _tabuas[2])
	Formas.peca(casa, Formas.caixa(Vector3(1.0, 0.85, 0.1)), Vector3(1.05, 1.8, 1.34), Formas.fixo(Color(1.0, 0.78, 0.4), 1.6))
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.55, 0.2)
	luz.light_energy = 3.0
	luz.omni_range = 8.0
	luz.position = Vector3(1.0, 2.6, 3.4)
	casa.add_child(luz)
	for x: float in [-2.7, 2.7]:
		for z: float in [-2.3, 2.3]:
			Formas.peca(casa, Formas.cilindro(0.14, 2.6), Vector3(x, -0.9, z), _tabuas[1])
