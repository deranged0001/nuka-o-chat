class_name Modelo
extends Node3D

## Boneco articulado. Todos usam as mesmas juntas, então as animações servem para qualquer um.

## Como cada um segura a arma parado, no espaço do tronco (frente = -Z, direita = +X).
## "mao": punho direito. "arma": para onde ela aponta. "face": para onde vira o lado de cima dela.
## "esq": punho esquerdo; sem isso, ele agarra o ponto Pega da arma. "dentro": quanto o braço fecha no golpe.
## "balanco": quanto o braço esquerdo balança na corrida. O escudo quase não mexe.
const PEGADAS := {
	"iuri": {"mao": Vector3(0.1, 0.36, -0.3), "arma": Vector3(0.5, 0.86, 0.0), "face": Vector3.FORWARD, "dentro": 25.0},
	"bampa": {"mao": Vector3(0.4, 0.14, -0.27), "arma": Vector3(0.25, 0.85, -0.45), "face": Vector3.BACK, "esq": Vector3(-0.36, 0.22, -0.3), "balanco": 0.15},
	"dantas": {"mao": Vector3(0.42, -0.02, -0.04), "arma": Vector3(-0.06, 1.0, -0.1), "face": Vector3.RIGHT, "esq": Vector3(-0.38, 0.03, -0.16)},
	"aboema": {"mao": Vector3(0.42, 0.36, -0.26), "arma": Vector3(-0.87, -0.5, 0.0), "face": Vector3.BACK, "dentro": 15.0},
	"mercador": {"mao": Vector3(0.42, 0.2, -0.28), "arma": Vector3(0.05, 1.0, -0.05), "face": Vector3.BACK, "esq": Vector3(-0.34, 0.0, -0.12)},
	"junin": {"mao": Vector3(0.2, 0.3, -0.27), "arma": Vector3(0.42, 0.7, 0.58), "face": Vector3.BACK, "esq": Vector3(-0.3, 0.02, -0.04)},
	"crusi": {"mao": Vector3(0.3, 0.14, -0.34), "arma": Vector3(-0.1, 0.9, -0.35), "face": Vector3.BACK, "esq": Vector3(-0.16, 0.12, -0.36)},
	"zurui": {"mao": Vector3(0.16, 0.42, -0.36), "arma": Vector3(-0.15, 0.85, 0.35), "face": Vector3.BACK, "esq": Vector3(-0.4, 0.05, -0.12)},
	"markin": {"mao": Vector3(0.36, 0.2, -0.28), "arma": Vector3(0.2, 0.9, -0.2), "face": Vector3.BACK, "esq": Vector3(-0.36, 0.02, -0.1)},
	"naka": {"mao": Vector3(0.34, 0.2, -0.32), "arma": Vector3(0.0, 1.0, -0.15), "face": Vector3.BACK, "esq": Vector3(-0.38, 0.0, -0.08)},
	"italos": {"mao": Vector3(0.34, 0.16, -0.34), "arma": Vector3(0.0, 0.95, -0.25), "face": Vector3.BACK, "esq": Vector3(-0.38, 0.0, -0.08)},
	"gian": {"mao": Vector3(0.2, 0.36, -0.34), "arma": Vector3(-0.1, 0.95, 0.1), "face": Vector3.BACK, "esq": Vector3(-0.38, -0.02, -0.06)},
	"nico": {"mao": Vector3(0.24, 0.0, -0.32), "arma": Vector3(0.5, 0.84, -0.1), "face": Vector3.BACK},
	"kaik": {"mao": Vector3(0.22, 0.34, -0.36), "arma": Vector3(0.0, 0.8, -0.5), "face": Vector3.BACK, "esq": Vector3(-0.24, 0.3, -0.4)},
}
const BRACO := 0.28
const ANTEBRACO := 0.32

static var _materiais := {}

var _desfeitos: Array[ShaderMaterial] = []
var _id := ""

## Velocidade no chão, em coordenadas do mundo. As pernas seguem ela, não a mira.
var mover := Vector3.ZERO
## Das cenas: "sentado", "parado" (sentado e imóvel), "caindo" ou "acenando".
var pose := ""
var rindo := 0.0

var _corpo: Node3D
var _tronco: Node3D
var _braco_d: Node3D
var _braco_e: Node3D
var _perna_d: Node3D
var _perna_e: Node3D
var _joelho_d: Node3D
var _joelho_e: Node3D
var _arma: Node3D
var _cotovelo_d: Node3D
var _cotovelo_e: Node3D
var _pega: Node3D
var _alto := 0.0
var _dentro := 0.0
var _balanco_e := 0.55
## Rotação de repouso de cada junta dos braços.
var _repouso := {}
var _fase := 0.0
var _vel := Vector3.ZERO
var _quadril := 0.0
var _de_costas := false
## Um golpe está mexendo no tronco e nos braços.
var _golpeando := false
var _solto := 1.0
var _tween: Tween
var _mola: Tween
var _cabeca: Node3D
var _cabelo: Node3D
## Quanto o cabelo está atrasado em relação ao corpo, e a velocidade disso.
var _atraso := Vector2.ZERO
var _atraso_vel := Vector2.ZERO
var _passada := 0.0
var _pe := 1.0
var _pulinho := 0.0
var _deslize := 0.0
var _agachado := false
## Cor das sombras que a arma deixa no golpe. Transparente: não deixa.
var rastro := Color.TRANSPARENT
var _riscando := 0.0
var _ate_sombra := 0.0
var _rolo := 0.0
var _tempo_rolo := 1.0
var _eixo_rolo := Vector3.LEFT
var _cor_rolo := Color.WHITE
var _palhetada := 1.0
## Uma cena manda em todas as juntas, quadro a quadro.
var _encenado := false


const _SILHUETA := "shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform vec4 cor : source_color = vec4(1.0);
float acaso(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 q = floor(FRAGCOORD.xy / 5.0);
	float grao = acaso(q + floor(TIME * 10.0));
	float faixa = step(0.93, fract(q.y / 34.0 - TIME * 0.35));
	ALBEDO = cor.rgb * (0.03 + grao * 0.13 + faixa * 0.4);
}"


func _init(arquivo: String) -> void:
	_id = arquivo
	var cena: Node3D = (load("res://modelos/%s.glb" % arquivo) as PackedScene).instantiate()
	add_child(cena)
	_corpo = cena
	_tronco = cena.find_child("Tronco", true, false)
	_braco_d = cena.find_child("BracoD", true, false)
	_braco_e = cena.find_child("BracoE", true, false)
	_perna_d = cena.find_child("PernaD", true, false)
	_perna_e = cena.find_child("PernaE", true, false)
	_joelho_d = cena.find_child("JoelhoD", true, false)
	_joelho_e = cena.find_child("JoelhoE", true, false)
	_arma = cena.find_child("Arma", true, false)
	_cabeca = cena.find_child("Cabeca", true, false)
	_cabelo = cena.find_child("Cabelo", true, false)
	for no: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		for i in no.mesh.get_surface_count():
			no.set_surface_override_material(i, _desenhado(no.mesh.surface_get_material(i)))
	if _tronco:
		_alto = _tronco.position.y
	if PEGADAS.has(arquivo):
		_cotovelo_d = cena.find_child("CotoveloD", true, false)
		_cotovelo_e = cena.find_child("CotoveloE", true, false)
		_pega = cena.find_child("Pega", true, false)
		_empunhar(PEGADAS[arquivo])


## Para o retrato: só a pessoa.
func esconder_arma() -> void:
	_arma.hide()


## Vira silhueta com chiado, na cor da pessoa. Só a arma aparece.
func apagar(cor: Color) -> void:
	var m := Tinta._material(_SILHUETA)
	m.set_shader_parameter("cor", cor)
	for no: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if no != _arma and not _arma.is_ancestor_of(no):
			no.material_override = m


## 0 inteiro, 1 desfeito em luz.
func desfazer(corte: float, brilho := Color.WHITE) -> void:
	if _desfeitos.is_empty():
		for no: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
			for i in no.mesh.get_surface_count():
				var antes := no.get_surface_override_material(i) as ShaderMaterial
				if antes:
					_desfeitos.append(Tinta.desfeito(antes, brilho))
					no.set_surface_override_material(i, _desfeitos[-1])
	for m in _desfeitos:
		m.set_shader_parameter("corte", corte)


func acender() -> void:
	for no: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		no.material_override = null


## Solta a arma do boneco, para usar sozinha num efeito.
func tirar_arma() -> Node3D:
	_arma.get_parent().remove_child(_arma)
	_arma.owner = null
	return _arma


func _empunhar(pegada: Dictionary) -> void:
	_dentro = deg_to_rad(pegada.get("dentro", 0.0))
	_balanco_e = pegada.get("balanco", 0.55)
	_alcancar(_braco_d, _cotovelo_d, pegada.mao)
	var y: Vector3 = -(pegada.arma as Vector3).normalized()
	var x := y.cross(pegada.face).normalized()
	var ante := _braco_d.basis * _cotovelo_d.basis
	_arma.basis = ante.inverse() * Basis(x, y, x.cross(y))
	if pegada.has("esq"):
		_alcancar(_braco_e, _cotovelo_e, pegada.esq)
	else:
		_agarrar()
	for no: Node3D in [_braco_d, _cotovelo_d, _braco_e, _cotovelo_e, _arma]:
		_repouso[no] = no.quaternion


## Dobra ombro e cotovelo para o punho chegar no alvo, com o cotovelo para baixo e para fora.
func _alcancar(ombro: Node3D, cotovelo: Node3D, alvo: Vector3) -> void:
	var ate := alvo - ombro.position
	var d := clampf(ate.length(), 0.1, BRACO + ANTEBRACO - 0.002)
	var rumo := ate.normalized()
	var fora := Vector3(0.7 * signf(ombro.position.x), -0.6, 0.6)
	fora = (fora - rumo * fora.dot(rumo)).normalized()
	var a := (BRACO * BRACO + d * d - ANTEBRACO * ANTEBRACO) / (2.0 * d)
	var dobra := rumo * a + fora * sqrt(maxf(0.0, BRACO * BRACO - a * a))
	var eixo := fora.cross(rumo).normalized()
	ombro.basis = _osso(dobra, eixo)
	cotovelo.basis = ombro.basis.inverse() * _osso(rumo * d - dobra, eixo)


static func _osso(rumo: Vector3, eixo: Vector3) -> Basis:
	var y := -rumo.normalized()
	return Basis(eixo, y, eixo.cross(y))


## A mão esquerda acompanha a arma em qualquer golpe.
func _agarrar() -> void:
	_alcancar(_braco_e, _cotovelo_e, _punho_na_arma())


func _punho_na_arma() -> Vector3:
	return _braco_d.transform * _cotovelo_d.transform * (_arma.get_parent() as Node3D).transform * _arma.transform * _pega.position


static func _desenhado(original: StandardMaterial3D) -> Material:
	if not _materiais.has(original):
		_materiais[original] = Tinta.pintar(original.albedo_color,
				original.emission_energy_multiplier if original.emission_enabled else 0.0, true)
	return _materiais[original]


## Prepara os tempos de `Apresentacao.GOLPES`: junta cada um com o anterior, a partir da pose parada.
func quadros_da_cena(tempos: Array) -> Array:
	var pegada: Dictionary = PEGADAS[_id]
	var atual := {"d": pegada.mao, "e": pegada.get("esq"), "a": pegada.arma, "f": pegada.face, "g": 0.0, "t": Vector3.ZERO,
		"y": 0.0, "c": 0.0, "v": 0.0, "s": Vector3.ZERO}
	var saida: Array = []
	for tempo: Array in [[0.45, {}]] + tempos:
		atual = atual.duplicate()
		atual.merge(tempo[1], true)
		atual.quando = tempo[0]
		atual.curva = tempo[2] if tempo.size() > 2 else -1.8
		var y: Vector3 = -(atual.a as Vector3).normalized()
		var x := y.cross(atual.f).normalized()
		atual.giro = Basis(x, y, x.cross(y)).get_rotation_quaternion()
		saida.append(atual)
	return saida


func encenar(quadros: Array, tempo: float) -> void:
	if not _encenado:
		_encenado = true
		if _tween:
			_tween.kill()
		_arma.set_meta("lugar", _arma.position)
	var i := 0
	while i < quadros.size() - 2 and tempo > quadros[i + 1].quando:
		i += 1
	var de: Dictionary = quadros[i]
	var ate: Dictionary = quadros[i + 1]
	var p := ease(clampf((tempo - de.quando) / (ate.quando - de.quando), 0.0, 1.0), ate.curva)
	var agacha := lerpf(de.c, ate.c, p)
	var respiro := sin(tempo * 5.0) * 0.012
	_corpo.position.y = lerpf(de.y, ate.y, p) - agacha * 0.13
	_corpo.rotation = Vector3(0, deg_to_rad(lerpf(de.v, ate.v, p)), 0)
	_quadril = 0.0
	_passo(_perna_d, _joelho_d, 0.0, 0.0, -0.16 - agacha * 0.1)
	_passo(_perna_e, _joelho_e, 0.0, 0.0, 0.16 + agacha * 0.75)
	_joelho_d.rotation.x = -0.06 - agacha * 0.8
	_joelho_e.rotation.x = -0.06 - agacha * 0.95
	var giro := (de.t as Vector3).lerp(ate.t, p)
	_tronco.position.y = _alto + respiro
	_tronco.rotation_degrees = giro
	_firmar_cabeca()
	_alcancar(_braco_d, _cotovelo_d, (de.d as Vector3).lerp(ate.d, p))
	var na_mao := (de.giro as Quaternion).slerp(ate.giro, p) * Quaternion(Vector3.BACK, lerpf(de.g, ate.g, p) * TAU)
	_arma.basis = (_braco_d.basis * _cotovelo_d.basis).inverse() * Basis(na_mao)
	_arma.position = _arma.get_meta("lugar")
	var solta := (de.s as Vector3).lerp(ate.s, p)
	if solta != Vector3.ZERO:
		_arma.global_position += global_basis * solta
	# Entre agarrar e soltar, a mão vai de um ponto ao outro.
	var agarra := _punho_na_arma() if _pega and (de.e == null or ate.e == null) else Vector3.ZERO
	_alcancar(_braco_e, _cotovelo_e, (agarra if de.e == null else de.e as Vector3).lerp(agarra if ate.e == null else ate.e as Vector3, p))


func pulo() -> float:
	return maxf(0.0, _corpo.position.y)


func ponta_da_arma() -> Vector3:
	return _arma.to_global(Vector3(0, -0.85, 0))


func _process(delta: float) -> void:
	if _encenado:
		return
	if _joelho_d == null:
		_fase += delta * 2.5
		if _tronco:
			_tronco.position.y = _alto + sin(_fase) * 0.015
		return
	if pose in ["sentado", "parado", "caindo"]:
		_posar(delta)
		return
	_vel = _vel.lerp(mover, 1.0 - exp(-14.0 * delta))
	var rapidez := _vel.length()
	var correndo := clampf(rapidez / 5.0, 0.0, 1.0)
	var rumo := global_basis.orthonormalized().inverse() * _vel
	if rapidez > 0.6:
		var angulo := atan2(-rumo.x, -rumo.z)
		# Folga entre os dois limites, para não ficar trocando ao andar de lado.
		_de_costas = absf(angulo) > deg_to_rad(80.0 if _de_costas else 110.0)
		if _de_costas:
			angulo = wrapf(angulo + PI, -PI, PI)
		_quadril = lerp_angle(_quadril, angulo, 1.0 - exp(-16.0 * delta))
	else:
		_quadril = lerp_angle(_quadril, 0.0, 1.0 - exp(-10.0 * delta))
	# O passo acompanha a velocidade, para o pé não patinar.
	_fase += delta * lerpf(2.5, 5.0 + rapidez * 1.5, correndo) * (-1.0 if _de_costas and correndo > 0.1 else 1.0)
	_passada = move_toward(_passada, 0.45 if _agachado else 0.0, delta * 3.2)
	_deslize = maxf(0.0, _deslize - delta)
	var firme := smoothstep(0.0, 1.0, _passada) * (1.0 - correndo * 0.75)
	_passo(_perna_d, _joelho_d, _fase, correndo, -0.16 + firme * (0.95 if _pe > 0.0 else -0.45), firme)
	_passo(_perna_e, _joelho_e, _fase + PI, correndo, 0.16 + firme * (0.65 if _pe < 0.0 else -0.75), firme)

	var peso := 1.0 - exp(-12.0 * delta)
	_corpo.position = Vector3(0, (absf(sin(_fase)) * 0.12 - 0.04) * correndo - firme * 0.11 + _pulinho, firme * -0.16)
	_corpo.rotation.x = lerpf(_corpo.rotation.x, clampf(rumo.z * 0.036, -0.26, 0.16) - (0.4 if _deslize > 0.0 else 0.0), peso)
	_corpo.rotation.z = lerpf(_corpo.rotation.z, clampf(-rumo.x * 0.024, -0.16, 0.16) + sin(_fase) * 0.035 * correndo, peso)
	var calmo := 1.0 - correndo
	_tronco.position.y = _alto + sin(_fase) * 0.018 * calmo
	_tronco.rotation.x = lerpf(_tronco.rotation.x, sin(_fase) * 0.018 * calmo, peso)
	_tronco.rotation.z = lerpf(_tronco.rotation.z, sin(_fase * 0.5) * 0.025 * calmo, peso)
	if not _golpeando:
		_solto = minf(1.0, _solto + delta * 6.0)
		var balanco := sin(_fase) * correndo * _solto
		_tronco.rotation.y = balanco * 0.27
		if not _repouso.is_empty():
			var respiro := sin(_fase - 0.6) * 0.045 * calmo
			_braco_d.quaternion = Quaternion(Vector3.RIGHT, respiro - balanco * 0.28) * _repouso[_braco_d]
			_braco_e.quaternion = Quaternion(Vector3.RIGHT, respiro + balanco * _balanco_e) * _repouso[_braco_e]
	_firmar_cabeca()
	_soltar_cabelo(delta, rumo)
	_riscar(delta)
	if _rolo > 0.0:
		_rolar(delta)
	if pose == "acenando":
		_alcancar(_braco_e, _cotovelo_e, Vector3(-0.42 + sin(_fase * 3.0) * 0.2, 1.05, -0.12))
	elif _pega:
		_agarrar()


## O tronco torce, o olhar continua no alvo.
func _firmar_cabeca() -> void:
	if _cabeca:
		_cabeca.rotation = Vector3(-_tronco.rotation.x * 0.55 - _corpo.rotation.x * 0.5,
				clampf(-_tronco.rotation.y * 0.75, -1.15, 1.15), -_tronco.rotation.z * 0.7)


## Mola: o cabelo comprido fica para trás na corrida e balança quando o corpo para.
func _soltar_cabelo(delta: float, rumo: Vector3) -> void:
	if _cabelo == null:
		return
	var passo := minf(delta, 0.033)
	var alvo := Vector2(clampf(rumo.z * 0.016, -0.13, 0.05) + sin(_fase * 2.0) * 0.012 * _vel.length() * 0.15,
			clampf(rumo.x * 0.014 + _tronco.rotation.y * 0.06, -0.1, 0.1))
	_atraso_vel += ((alvo - _atraso) * 150.0 - _atraso_vel * 11.0) * passo
	_atraso += _atraso_vel * passo
	_cabelo.rotation = Vector3(clampf(_atraso.x, -0.17, 0.08), 0, clampf(_atraso.y, -0.14, 0.14))


func _posar(delta: float) -> void:
	_fase += delta
	var caindo := pose == "caindo"
	if _cabeca:
		_cabeca.rotation = Vector3.ZERO
	var agito := sin(_fase * 11.0)
	for lado: float in [1.0, -1.0]:
		var perna := _perna_d if lado > 0.0 else _perna_e
		var joelho := _joelho_d if lado > 0.0 else _joelho_e
		_passo(perna, joelho, 0.0, 0.0, 0.3 + agito * lado * 0.7 if caindo else 1.45)
		joelho.rotation.x = -0.9 - agito * lado * 0.5 if caindo else -1.45
	_corpo.position.y = 0.0 if caindo else -0.3
	_corpo.rotation = Vector3.ZERO
	var riso := sin(_fase * 21.0) * rindo
	_tronco.position.y = _alto + riso * 0.018
	_tronco.rotation = Vector3(0.1 * rindo + riso * 0.05, sin(_fase * 2.3) * 0.12 * rindo, sin(_fase * 1.7) * 0.07 * rindo)
	var tecla := 0.04 if pose == "sentado" else 0.0
	for lado: float in [1.0, -1.0]:
		var mao := Vector3(lado * 0.62, 0.95 + agito * lado * 0.2, -0.1)
		if not caindo:
			mao = Vector3(lado * 0.17, 0.19 + maxf(0.0, sin(_fase * 17.0 + lado)) * tecla, -0.46)
		_alcancar(_braco_d if lado > 0.0 else _braco_e, _cotovelo_d if lado > 0.0 else _cotovelo_e, mao)


## Uma perna no ciclo: vai para trás esticada no chão e volta para a frente com o joelho dobrado.
func _passo(perna: Node3D, joelho: Node3D, fase: float, correndo: float, parado: float, dobra := 0.0) -> void:
	if not perna.has_meta("lugar"):
		perna.set_meta("lugar", perna.transform)
	var lugar: Transform3D = perna.get_meta("lugar")
	var giro := Basis(Vector3.UP, _quadril)
	var coxa := lerpf(parado, 0.12 + sin(fase) * 0.8, correndo)
	perna.position = giro * Vector3(lugar.origin.x, 0, lugar.origin.z) + Vector3(0, lugar.origin.y, 0)
	perna.basis = giro * lugar.basis * Basis(Vector3.RIGHT, coxa)
	joelho.rotation.x = -(lerpf(0.06 + maxf(0.0, parado) * dobra * 1.05, 0.2 + 1.25 * maxf(0.0, cos(fase)), correndo))


## `lado` 1 varre da direita para a esquerda, de cima para baixo; -1 volta subindo. O índice 2 gira o corpo inteiro.
func cortar(indice: int, duracao: float) -> void:
	_novo_tween()
	_riscando = 0.2
	if indice >= 2:
		_rodopiar(duracao, 0.32 if indice == 2 else 0.75)
		return
	var lado := -1.0 if indice == 1 else 1.0
	var t := minf(0.18, duracao * 0.6)
	_investir(0.9, lado)
	_tronco.rotation = Vector3(0.08, deg_to_rad(-100.0) * lado, 0.2 * lado)
	_esticar(118.0 if lado > 0.0 else 50.0)
	# O punho chega atrasado e passa do ponto, como chicote.
	_arma.rotation.z = 0.95 * lado
	_inchar(t)
	# O corpo inteiro entra no golpe, não só o braço.
	_corpo.rotation.y = deg_to_rad(-38.0) * lado
	_tween.parallel().tween_property(_corpo, "rotation:y", deg_to_rad(42.0) * lado, t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_rapido(_tween.parallel().tween_property(_tronco, "rotation", Vector3(-0.24, deg_to_rad(105.0) * lado, -0.16 * lado), t))
	_mover(_braco_d, _girado(55.0 if lado > 0.0 else 112.0), t)
	_rapido(_tween.parallel().tween_property(_arma, "rotation:z", -0.4 * lado, t))
	_voltar(duracao)


func _rodopiar(duracao: float, altura: float) -> void:
	var t := minf(0.32, duracao * 0.75)
	_riscando = t
	_investir(0.7, 1.0)
	_corpo.rotation.y = deg_to_rad(-70.0)
	_tronco.rotation = Vector3(-0.12, deg_to_rad(-50.0), 0.1)
	_esticar(86.0)
	_arma.rotation.z = 0.7
	_inchar(t)
	_rapido(_tween.parallel().tween_property(_corpo, "rotation:y", TAU, t))
	_tween.parallel().tween_property(_tronco, "rotation:y", deg_to_rad(40.0), t)
	_tween.parallel().tween_property(_arma, "rotation:z", -0.2, t)
	_tween.parallel().tween_method(func(k: float) -> void: _pulinho = sin(k * PI) * altura, 0.0, 1.0, t)
	_tween.tween_callback(func() -> void: _corpo.rotation.y = 0.0)
	_voltar(duracao)


## Arma para trás, enquanto a pessoa segura o golpe.
func preparar() -> void:
	_novo_tween()
	_agachado = true
	_tween.tween_property(_tronco, "rotation", Vector3(-0.1, deg_to_rad(-100), 0.14), 0.2)
	_mover(_braco_d, _girado(82), 0.2)
	_mover(_cotovelo_d, Quaternion.IDENTITY, 0.2)
	_mover(_arma, Quaternion.IDENTITY, 0.2)


func descansar() -> void:
	_novo_tween()
	_tween.tween_interval(0.0)
	_voltar(0.2)


func estocar(duracao: float) -> void:
	_novo_tween()
	_investir(1.0, -1.0)
	_tronco.rotation = Vector3(0.12, deg_to_rad(50), 0.0)
	_braco_e.rotation = Vector3(deg_to_rad(20), 0, 0)
	_cotovelo_e.rotation = Vector3.ZERO
	_rapido(_tween.tween_property(_tronco, "rotation", Vector3(-0.3, deg_to_rad(-55), 0.0), 0.09))
	_rapido(_tween.parallel().tween_property(_braco_e, "rotation:x", deg_to_rad(98), 0.09))
	_tween.tween_interval(minf(0.06, duracao * 0.2))
	_voltar(duracao)


## Um braço de cada vez, reto para a frente. O quadril empurra e o outro punho guarda o rosto.
func socar(lado: int, duracao: float) -> void:
	_novo_tween()
	var sinal := 1.0 if lado == 1 else -1.0
	var braco := _braco_e if lado == 1 else _braco_d
	var cotovelo := _cotovelo_e if lado == 1 else _cotovelo_d
	_investir(0.75, -sinal)
	_tronco.rotation = Vector3(0.04, deg_to_rad(55.0) * sinal, 0.0)
	cotovelo.rotation = Vector3.ZERO
	braco.rotation = Vector3(deg_to_rad(50), 0, 0)
	_rapido(_tween.tween_property(_tronco, "rotation", Vector3(-0.24, deg_to_rad(-52.0) * sinal, 0.1 * sinal), 0.06))
	_rapido(_tween.parallel().tween_property(braco, "rotation:x", deg_to_rad(96), 0.06))
	_voltar(maxf(0.1, duracao))


func arremessar(duracao: float) -> void:
	_novo_tween()
	_investir(0.7, -1.0)
	_tronco.rotation = Vector3(0.18, deg_to_rad(-55), 0.0)
	_esticar(175)
	_rapido(_tween.tween_property(_tronco, "rotation", Vector3(-0.3, deg_to_rad(40), 0.0), 0.12))
	_mover(_braco_d, _girado(48), 0.12)
	_voltar(duracao)


## De cima da cabeça até o chão, com o corpo inteiro atrás.
func esmagar(duracao: float) -> void:
	_novo_tween()
	_investir(1.25, 1.0)
	_tronco.rotation = Vector3(0.35, deg_to_rad(-20), 0.0)
	_esticar(205)
	_rapido(_tween.tween_property(_tronco, "rotation", Vector3(-0.65, deg_to_rad(12), 0.0), 0.1))
	_mover(_braco_d, _girado(52), 0.1)
	_tween.parallel().tween_property(_corpo, "scale", Vector3(1.12, 0.86, 1.12), 0.1)
	_tween.tween_property(_corpo, "scale", Vector3.ONE, 0.14)
	_voltar(duracao)


func tocar(duracao: float) -> void:
	_novo_tween()
	_palhetada = -_palhetada
	_investir(0.8, _palhetada)
	_tronco.rotation = Vector3(0.16, 0.25 * _palhetada, 0.0)
	_esticar(125)
	_mover(_braco_d, _girado(58), 0.09)
	_rapido(_tween.parallel().tween_property(_tronco, "rotation", Vector3(-0.4, -0.2 * _palhetada, 0.12 * _palhetada), 0.09))
	_voltar(duracao)


func erguer() -> void:
	_novo_tween()
	_tween.tween_property(_tronco, "rotation:x", 0.2, 0.1)
	_mover(_braco_d, _girado(170), 0.1)
	_mover(_cotovelo_d, Quaternion.IDENTITY, 0.1)
	_mover(_arma, Quaternion.IDENTITY, 0.1)
	_tween.tween_interval(0.3)
	_voltar(0.6)


## Esquiva: o corpo deita para a frente e estica, e assenta no fim.
## Cambalhota na direção do dash, com sombras da pessoa pelo caminho.
func deslizar(duracao: float, direcao := Vector3.ZERO, cor := Color.WHITE) -> void:
	_novo_tween()
	_tween.tween_interval(duracao)
	_voltar(0.16)
	_deslize = duracao
	_cor_rolo = cor
	_tempo_rolo = duracao + 0.07
	_rolo = _tempo_rolo
	_ate_sombra = 0.0
	var d := global_basis.orthonormalized().inverse() * direcao if direcao.length() > 0.1 else Vector3.FORWARD
	_eixo_rolo = Vector3.UP.cross(Vector3(d.x, 0, d.z)).normalized()


func _rolar(delta: float) -> void:
	_rolo = maxf(0.0, _rolo - delta)
	if _rolo <= 0.0:
		_parar_rolo()
		return
	var k := 1.0 - _rolo / _tempo_rolo
	var giro := Basis(_eixo_rolo, TAU * k)
	var meio := Vector3(0, 0.78, 0)
	# Encolhido no meio da volta, com os joelhos no peito.
	var dobra := sin(k * PI)
	_corpo.basis = giro.scaled_local(Vector3.ONE * (1.0 - 0.22 * dobra))
	_corpo.position = meio * (1.0 - 0.25 * dobra) - _corpo.basis * meio
	for perna: Node3D in [_perna_d, _perna_e]:
		perna.rotation.x = 1.5 * dobra
	for joelho: Node3D in [_joelho_d, _joelho_e]:
		joelho.rotation.x = -1.9 * dobra
	_ate_sombra -= delta
	if _ate_sombra <= 0.0:
		_ate_sombra = 0.035
		_sombra(self, _cor_rolo, 0.24)


func _parar_rolo() -> void:
	_rolo = 0.0
	_corpo.basis = Basis.IDENTITY
	_corpo.position = Vector3.ZERO
	if _mola:
		_mola.kill()
	_corpo.scale = Vector3(1.14, 0.84, 1.14)
	_mola = create_tween()
	_mola.tween_property(_corpo, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A arma cresce no golpe, para dar para ver de longe.
func _inchar(t: float) -> void:
	_arma.scale = Vector3.ONE * 1.4
	_tween.tween_property(_arma, "scale", Vector3.ONE, t + 0.12).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)


func _riscar(delta: float) -> void:
	if _riscando <= 0.0:
		return
	_riscando -= delta
	_ate_sombra -= delta
	if rastro.a > 0.0 and _ate_sombra <= 0.0:
		_ate_sombra = 0.02
		_sombra(_arma, rastro, 0.14)


## Cópia parada das peças, de uma cor só, que some no lugar.
func _sombra(de: Node3D, cor: Color, tempo: float) -> void:
	var lugar := get_parent().get_parent() if get_parent() else null
	if not lugar is Node3D:
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(cor, 0.5)
	var grupo := Node3D.new()
	lugar.add_child(grupo)
	for peca: MeshInstance3D in de.find_children("*", "MeshInstance3D", true, false):
		if not peca.is_visible_in_tree():
			continue
		var copia := MeshInstance3D.new()
		copia.mesh = peca.mesh
		copia.material_override = mat
		copia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		grupo.add_child(copia)
		copia.global_transform = peca.global_transform
	var t := grupo.create_tween()
	t.tween_property(mat, "albedo_color:a", 0.0, tempo)
	t.tween_callback(grupo.queue_free)


func cair(caido: bool) -> void:
	var t := create_tween().tween_property(self, "rotation:x", PI / 2.0 if caido else 0.0, 0.45 if caido else 0.3)
	if caido:
		t.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


## Passo à frente que vem com o golpe: `forca` some sozinha. Só aparece em quem está parado ou devagar.
func _investir(forca: float, lado: float) -> void:
	_passada = forca
	_pe = lado


func _rapido(t: PropertyTweener) -> void:
	t.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _novo_tween() -> void:
	if _tween:
		_tween.kill()
	if _rolo > 0.0:
		_parar_rolo()
	_riscando = 0.0
	_agachado = false
	_descansar()
	_golpeando = true
	_solto = 0.0
	_tween = create_tween()


func _voltar(duracao: float) -> void:
	_tween.tween_property(_tronco, "rotation:y", 0.0, duracao * 0.5).set_trans(Tween.TRANS_SINE)
	if absf(_corpo.rotation.y) > 0.01:
		_tween.parallel().tween_property(_corpo, "rotation:y", 0.0, duracao * 0.5).set_trans(Tween.TRANS_SINE)
	for no: Node3D in _repouso:
		_mover(no, _repouso[no], duracao * 0.5)
	_tween.tween_callback(func() -> void: _golpeando = false)


func _descansar() -> void:
	if _tronco:
		_tronco.rotation.y = 0.0
	_corpo.rotation.y = 0.0
	if _mola == null or not _mola.is_running():
		_corpo.scale = Vector3.ONE
	if _arma:
		_arma.scale = Vector3.ONE
	_pulinho = 0.0
	for no: Node3D in _repouso:
		no.quaternion = _repouso[no]


## Braço reto e arma no prolongamento dele, para o golpe ter alcance.
func _esticar(graus: float) -> void:
	_braco_d.quaternion = _girado(graus)
	_cotovelo_d.rotation = Vector3.ZERO
	_arma.rotation = Vector3.ZERO


func _girado(graus: float) -> Quaternion:
	return Quaternion(Vector3.UP, _dentro) * Quaternion(Vector3.RIGHT, deg_to_rad(graus))


func _mover(no: Node3D, fim: Quaternion, tempo: float) -> void:
	_tween.parallel().tween_property(no, "quaternion", fim, tempo).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
