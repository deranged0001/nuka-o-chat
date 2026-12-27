class_name Exploracao
extends Node3D

## O que acontece no mapa aberto: bichos rondando, acampamentos que acordam, baús, chaves e a ponte do chefe.

const VER := 44.0
const ACORDAR := 14.0
const LARGAR := 36.0
## Bicho solto mais longe que isso some, e outro nasce perto.
const RECICLAR := 40.0
const TETO := 72
const NOTAS_DO_BAU := 5
const MARMITA_DO_BAU := 3
const XP_DO_BAU := 12

var partida: Partida
var mapa: Pantanal
var postos: Array[Posto] = []
var ativo: Posto
var chaves := 0
var ponte_aberta := false
var no_chefe := false
## Baús soltos: {no, pos, aberto}.
var soltos: Array[Dictionary] = []
## Para onde a partida salva volta: o começo ou o último acampamento vencido.
var seguro := Vector3.ZERO

var _ate_reforco := 0.0
var _ate_ronda := 4.0
var _ate_limpeza := 1.0
var _alvo_da_seta: Variant = null


func _init(p: Partida, m: Pantanal) -> void:
	partida = p
	mapa = m
	seguro = m.entrada()
	for dados in m.lugares:
		var posto := Posto.new(dados)
		postos.append(posto)
		add_child(posto)
	for pos in m.baus:
		soltos.append({"no": Posto.bau_em(self, pos, Color("c9a15a")), "pos": pos, "aberto": false})


## Um quadro de exploração, com a luta correndo.
func passo(delta: float, pos: Vector3) -> void:
	if no_chefe:
		return
	for posto in postos:
		var longe := posto.position.distance_to(pos)
		if longe < VER * 0.6:
			posto.visto = true
		match posto.estado:
			Posto.Estado.DORMINDO:
				if posto.vivos.is_empty() and longe < VER:
					_povoar(posto)
				elif posto.vivos and longe > VER + 14.0:
					_despovoar(posto)
				elif (ativo == null and longe < LARGAR and _incomodado(posto)) \
						or (longe < ACORDAR and (ativo == null or longe < ativo.position.distance_to(pos))):
					_acordar(posto)
			Posto.Estado.LUTANDO:
				_lutar(posto, delta, longe)
			Posto.Estado.LIMPO:
				if posto.premio != "" and longe < Posto.ALCANCE_BAU:
					_abrir(posto)
					return
	for b in soltos:
		if not b.aberto and b.pos.distance_to(pos) < Posto.ALCANCE_BAU:
			_abrir_solto(b)
	_rondar(delta, pos)
	_mostrar_rumo()
	if ponte_aberta and mapa.trechos[1].grow(-1.5).has_point(Vector2(pos.x, pos.z)):
		no_chefe = true
		partida.entrar_na_arena()


## Bichos soltos, sem contar os que dormem nem os do acampamento em luta.
func rondando() -> int:
	var total := partida.inimigos_vivos
	for posto in postos:
		total -= posto.vivos.size()
	return total


func morreu(ini: Inimigo) -> void:
	for posto in postos:
		posto.vivos.erase(ini)
		if posto.elite == ini and ini != null:
			posto.elite = null
			posto.tem_chave = false
			chaves += 1
			partida.pegou_chave(ini.position, chaves)
			if chaves == Pantanal.CHAVES:
				_abrir_ponte()


func _incomodado(posto: Posto) -> bool:
	return posto.vivos.any(func(ini: Inimigo) -> bool: return ini.vida.atual < ini.vida.maxima)


func _povoar(posto: Posto) -> void:
	if posto.tem_chave and posto.elite == null:
		posto.elite = partida.criar_inimigo(["sapo", "mosquito", "jacare"][posto.nivel % 3], posto.position + Vector3(0, 0, -2.5), true, posto.nivel)
		_dormir(posto, posto.elite)
	for i in mini(8 + 2 * posto.nivel, posto.cota):
		posto.cota -= 1
		_dormir(posto, partida.nascer(mapa.perto_de(posto.position, 2.5, 8.0), posto.nivel))


func _dormir(posto: Posto, ini: Inimigo) -> void:
	ini.set_physics_process(false)
	posto.vivos.append(ini)


func _despovoar(posto: Posto) -> void:
	for ini in posto.vivos:
		if ini != posto.elite:
			posto.cota += 1
		partida.sumir(ini)
	posto.vivos.clear()
	posto.elite = null


func _acordar(posto: Posto) -> void:
	if ativo:
		_deixar(ativo)
	ativo = posto
	posto.mudar(Posto.Estado.LUTANDO)
	_ate_reforco = 1.0
	for ini in posto.vivos:
		ini.set_physics_process(true)
	if posto.elite:
		partida.campeao = posto.elite
		partida.avisar("%s guarda uma chave!" % Inimigo.NOMES[posto.elite.tipo])
	else:
		partida.avisar("Horda! Aguente até o fim." if posto.tipo == "horda" else "O acampamento acordou!")
	Som.tocar("habilidade")


## Quem estava lutando vem atrás. O resto fica, e volta a dormir.
func _deixar(posto: Posto) -> void:
	if posto.elite:
		posto.vivos.erase(posto.elite)
		partida.sumir(posto.elite)
		posto.elite = null
		partida.campeao = null
	posto.vivos.clear()
	posto.mudar(Posto.Estado.DORMINDO)
	ativo = null
	partida.avisar("Você deixou o acampamento. Quem ficou espera.")


func _lutar(posto: Posto, delta: float, longe: float) -> void:
	if longe > LARGAR:
		_deixar(posto)
		return
	_ate_reforco -= delta
	var horda := posto.tipo == "horda"
	var teto := mini(TETO - 8, (26 if horda else 18) + 7 * posto.nivel)
	if posto.cota > 0 and _ate_reforco <= 0.0 and posto.vivos.size() < teto:
		_ate_reforco = maxf(0.35, 1.2 - 0.14 * posto.nivel) * (0.7 if horda else 1.0)
		for i in mini(5 + posto.nivel, posto.cota):
			posto.cota -= 1
			posto.vivos.append(partida.nascer(_canto(posto), posto.nivel))
	if posto.restam() == 0:
		_vencer(posto)


## Na beira do acampamento, longe de quem joga.
func _canto(posto: Posto) -> Vector3:
	var pos := partida.equipe.protagonista().global_position
	var p := Vector3.ZERO
	for tentativa in 6:
		p = mapa.perto_de(posto.position, 7.0, 15.0)
		if p.distance_to(pos) > 8.0:
			break
	return p


func _vencer(posto: Posto) -> void:
	ativo = null
	posto.mudar(Posto.Estado.LIMPO if posto.premio != "" or posto.tipo == "recruta" else Posto.Estado.ABERTO)
	posto.visto = true
	seguro = mapa.ajustar(posto.position + Vector3(0, 0, 4.0))
	partida.venceu_acampamento(posto)


func _abrir(posto: Posto) -> void:
	posto.mudar(Posto.Estado.ABERTO)
	Som.tocar("porta")
	partida.dar_premio(posto.premio)


func _abrir_solto(b: Dictionary) -> void:
	b.aberto = true
	b.no.get_node("tampa").rotation.x = -1.9
	Som.tocar("porta")
	var tipo: String = ["nota", "vida", "xp"].pick_random()
	for i: int in {"nota": NOTAS_DO_BAU, "vida": MARMITA_DO_BAU, "xp": XP_DO_BAU}[tipo]:
		partida.largar(tipo, b.pos + Vector3.BACK.rotated(Vector3.UP, i * 2.4) * (1.6 + 0.08 * i))


## Sempre tem bicho chegando de fora da tela, para o caminho nunca ficar vazio.
func _rondar(delta: float, pos: Vector3) -> void:
	_ate_ronda -= delta
	_ate_limpeza -= delta
	if _ate_limpeza <= 0.0:
		_ate_limpeza = 1.0
		var de_posto := {}
		for posto in postos:
			for ini in posto.vivos:
				de_posto[ini] = true
		for ini in partida.lista_inimigos():
			if not de_posto.has(ini) and ini.global_position.distance_to(pos) > RECICLAR:
				partida.sumir(ini)
	if _ate_ronda > 0.0:
		return
	var nivel := mapa.nivel_em(pos)
	_ate_ronda = 3.4 - 0.3 * nivel
	# Durante um acampamento a ronda quase para: a luta é lá.
	var teto := 4 if ativo else 5 + 2 * nivel
	for i in mini(2 + nivel / 2, mini(teto - rondando(), TETO - partida.inimigos_vivos)):
		partida.nascer(mapa.perto_de(pos, 17.0, 23.0), nivel)


func _abrir_ponte() -> void:
	ponte_aberta = true
	mapa.abrir_caminho()
	partida.abriu_a_ponte()


## Seta no chão para a chave mais perto, e para a ponte quando ela abre.
func _mostrar_rumo() -> void:
	var alvo: Variant = objetivo()
	if ativo:
		alvo = null
	if alvo != _alvo_da_seta:
		_alvo_da_seta = alvo
		partida.apontar_para(alvo, Color("ffe08a"))


func objetivo() -> Variant:
	if ponte_aberta:
		return mapa.boca(1)
	var pos := partida.equipe.protagonista().global_position
	var melhor: Variant = null
	for posto in postos:
		if posto.tem_chave and (melhor == null or posto.position.distance_to(pos) < melhor.distance_to(pos)):
			melhor = posto.position
	return melhor


func retrato() -> Dictionary:
	return {"postos": postos.map(func(p: Posto) -> Dictionary:
			# Quem estava em pé volta para a fila, e a luta recomeça de onde parou.
			return {"estado": p.estado if p.vencido() else Posto.Estado.DORMINDO, "visto": p.visto, "chave": p.tem_chave,
				"cota": p.cota + p.vivos.filter(func(i: Inimigo) -> bool: return i != p.elite).size()}),
		"soltos": soltos.map(func(b: Dictionary) -> bool: return b.aberto), "chaves": chaves, "lugar": seguro}


func restaurar(d: Dictionary) -> void:
	for i in postos.size():
		postos[i].cota = d.postos[i].cota
		postos[i].visto = d.postos[i].visto
		postos[i].tem_chave = d.postos[i].chave
		postos[i].mudar(d.postos[i].estado)
	for i in mini(soltos.size(), d.soltos.size()):
		if d.soltos[i]:
			soltos[i].aberto = true
			soltos[i].no.get_node("tampa").rotation.x = -1.9
	chaves = d.chaves
	seguro = d.lugar
	if chaves >= Pantanal.CHAVES:
		_abrir_ponte()
