class_name Equipe
extends Node

signal patch(texto: String)

const PATCHES := {
	"arma": "dano da arma", "cadencia": "velocidade de ataque", "alcance": "alcance", "velocidade": "velocidade",
}

var membros: Array[Personagem] = []
var sala: Sala
## Segundos restantes de Topa tudo.
var euforia := 0.0
var nivel := 1
## Luta de teste: não dá notas de verdade.
var treino := false
var xp := 0
## Níveis ganhos que ainda não viraram poder.
var niveis_pendentes := 0

## Dinheiro ganho nesta partida. O total fica na Loja.
var notas := 0
## Usos comprados na loja que ainda restam nesta partida.
var voltas := roundi(ceilf(Loja.bonus("reviver")))
var banimentos := Loja.nivel("banir")
## Poderes que não aparecem mais nesta partida.
var banidos: Array = []

var _versao := 1
## Pedaços do bônus da loja que ainda não fecharam um inteiro.
var _sobra_xp := 0.0
var _sobra_notas := 0.0


## Abates seguidos aceleram o time inteiro. Parar de bater faz a contagem descer, nunca zerar de uma vez.
const JANELA_SEQUENCIA := 4.0
## Segundos para a contagem ir do topo a zero depois que a luta acaba.
const DESCIDA := 8.0
const DEGRAUS: Array[int] = [10, 40, 90, 150]
const GRITOS: Array[String] = ["", "ESQUENTOU", "FLOOD", "SEM FREIO", "NUKA!"]

signal subiu_degrau(degrau: int)

var etapa := 1
var sequencia := 0
var maior_sequencia := 0
var resta_sequencia := 0.0
## Entre um trecho e outro, e na luta do chefe, a contagem não desce.
var segurar_sequencia := false
var em_luta := true
## Maior contagem desde o último zero. Repassar por um degrau na volta não dá o presente de novo.
var _topo := 0
var _queda := 0.0


func _physics_process(delta: float) -> void:
	euforia = maxf(0.0, euforia - delta)
	if not segurar_sequencia and sequencia > 0:
		resta_sequencia = maxf(0.0, resta_sequencia - delta) if em_luta else 0.0
		if resta_sequencia <= 0.0:
			_queda += delta * (maxf(2.0, sequencia * 0.1) if em_luta else maxf(4.0, _topo / DESCIDA))
			sequencia = maxi(0, sequencia - int(_queda))
			_queda -= int(_queda)
			if sequencia == 0:
				_topo = 0


func somar_abate() -> void:
	sequencia += 1
	maior_sequencia = maxi(maior_sequencia, sequencia)
	manter_sequencia()
	if sequencia <= _topo:
		return
	_topo = sequencia
	# A cada 150, a bomba de novo.
	if sequencia in DEGRAUS or sequencia % DEGRAUS[-1] == 0:
		subiu_degrau.emit(degrau())


## Acertar qualquer bicho também segura a contagem.
func manter_sequencia() -> void:
	resta_sequencia = JANELA_SEQUENCIA


func degrau() -> int:
	var d := 0
	for minimo in DEGRAUS:
		d += int(sequencia >= minimo)
	return d


func pressa() -> float:
	return 1.0 + 0.05 * degrau()


func furor() -> float:
	return 1.0 + 0.08 * degrau()


func adicionar(novo: Personagem) -> void:
	novo.equipe = self
	for antigo in membros:
		for poder: Dictionary in Elenco.PODERES[antigo.id]:
			if poder.get("time", false):
				for n in antigo.nivel(poder.id):
					novo.somar_stat(poder.stat, poder.valor)
	membros.append(novo)


func carregar(dano: int) -> void:
	for m in membros:
		m.carregar_ult(dano)


func xp_do_nivel() -> int:
	return 155 + 100 * (nivel - 1)


func ganhar_xp(valor: int) -> void:
	_sobra_xp += valor * (1.0 + Loja.bonus("xp"))
	xp += int(_sobra_xp)
	_sobra_xp -= int(_sobra_xp)
	while xp >= xp_do_nivel():
		xp -= xp_do_nivel()
		nivel += 1
		niveis_pendentes += 1


func ganhar_notas(valor: int) -> void:
	if treino:
		return
	# O Naka tem contato: o grupo ganha mais com ele junto.
	var contato := 0.25 if membros.any(func(m: Personagem) -> bool: return m.id == "naka") else 0.0
	_sobra_notas += valor * (1.0 + Loja.bonus("dinheiro") + contato)
	var inteiras := int(_sobra_notas)
	_sobra_notas -= inteiras
	notas += inteiras
	Loja.notas += inteiras


func protagonista() -> Personagem:
	return membros[0] if membros else null


func vivos() -> Array[Personagem]:
	return membros.filter(func(m: Personagem) -> bool: return m.vida.atual > 0)


func mais_perto(pos: Vector3) -> Personagem:
	var melhor: Personagem = null
	for m in vivos():
		if melhor == null or m.global_position.distance_squared_to(pos) < melhor.global_position.distance_squared_to(pos):
			melhor = m
	return melhor


func aplicar_poder(dono: Personagem, poder: Dictionary) -> void:
	dono.poderes[poder.id] = dono.nivel(poder.id) + 1
	var alvos: Array[Personagem] = membros if poder.get("time", false) else ([dono] as Array[Personagem])
	for alvo in alvos:
		if poder.has("stat"):
			alvo.somar_stat(poder.stat, poder.valor)


## Poderes que o dono ainda pode oferecer. `so_melhorar` limita aos que ele já tem.
func ofertas(dono: Personagem, so_melhorar: bool) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for poder: Dictionary in Elenco.PODERES[dono.id] + ([Elenco.FOLEGO] if etapa >= Elenco.ETAPA_DO_FOLEGO else []):
		var n := dono.nivel(poder.id)
		if poder.id not in banidos and n < Elenco.NIVEL_MAXIMO and (n > 0 or not so_melhorar) \
				and (dono.controlado or not poder.get("so_jogador", false)):
			lista.append(poder)
	lista.shuffle()
	if Elenco.FOLEGO in lista and randf() < 0.35:
		lista.erase(Elenco.FOLEGO)
		lista.push_front(Elenco.FOLEGO)
	# Metade das vezes, a primeira carta ajuda uma fusão já começada.
	if randf() < 0.5:
		for poder in lista:
			var f := Elenco.fusao_com(dono.id, poder.id)
			if f and f.id not in banidos and dono.nivel(f.id) == 0 and _falta_para(dono, f, poder.id):
				lista.erase(poder)
				lista.push_front(poder)
				break
	for f: Dictionary in Elenco.FUSOES[dono.id]:
		if f.id not in banidos and dono.nivel(f.id) == 0 and dono.nivel(f.de[0]) >= Elenco.NIVEL_MAXIMO and dono.nivel(f.de[1]) > 0:
			lista.push_front(f)
	return lista


func _falta_para(dono: Personagem, f: Dictionary, carta: String) -> bool:
	if dono.nivel(f.de[0]) + dono.nivel(f.de[1]) == 0:
		return false
	return carta == f.de[0] or dono.nivel(carta) == 0


func ao_entrar_na_sala() -> void:
	for m in membros:
		if m.stats.escudo_sala > 0.0:
			m.vida.proteger(int(m.stats.escudo_sala))
		if m.id == "dantas":
			_aplicar_patch(m)
		Turma.ao_entrar(m)


func ao_limpar_sala() -> void:
	for m in membros:
		m.revolta = 0
		if m.vida.atual <= 0:
			m.levantar(int(m.vida.maxima * 0.3))
		m.vida.curar(int(m.stats.cura_sala))


func _aplicar_patch(dantas: Personagem) -> void:
	var chaves := PATCHES.keys()
	chaves.shuffle()
	dantas.somar_stat(chaves[0], 0.12)
	dantas.somar_stat(chaves[1], -0.05)
	patch.emit("Patch 1.%d do Dantas: +12%% %s, -5%% %s" % [_versao, PATCHES[chaves[0]], PATCHES[chaves[1]]])
	_versao += 1
