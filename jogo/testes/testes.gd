extends SceneTree

## Roda tudo, ou só um grupo: -- combate | -- ults | -- partida | -- jogada

var falhas := 0
var total := 0


func _initialize() -> void:
	await process_frame
	# As conversas têm teste próprio.
	Novela.ligada = false
	MorteDoChefe.ligada = false
	# Não lê nem muda as preferências de quem joga.
	Config.arquivo = "user://config-teste-%s.cfg" % "-".join(OS.get_cmdline_user_args())
	DirAccess.remove_absolute(Loja.arquivo())
	# Todos liberados e tutorial visto; testar_desbloqueio começa do zero.
	Loja.carregar()
	Loja.liberados.assign(Elenco.ORDEM)
	Loja.ensinou = true
	Loja.salvar()
	var grupo := OS.get_cmdline_user_args()
	if grupo.is_empty() or "combate" in grupo:
		testar_vida()
		testar_fichas()
		testar_letra_e_classes()
		await testar_tinta()
		await testar_movimento()
		await testar_armas()
		await testar_habilidades()
		await testar_inimigos()
		await testar_poderes()
	if grupo.is_empty() or "extras" in grupo:
		await testar_extras()
		await testar_fusoes()
	if grupo.is_empty() or "chefe" in grupo:
		await testar_chefe()
		await testar_destaques()
		await testar_atalho_do_chefe()
		testar_cacos()
		await testar_morte_do_chefe()
		testar_zoom()
	if grupo.is_empty() or "turma" in grupo:
		await testar_turma()
	if grupo.is_empty() or "ults" in grupo:
		await testar_ults()
	if grupo.is_empty() or "horda" in grupo:
		await testar_ult_automatica()
		await testar_ult_de_quem_joga()
		testar_andar()
		await testar_drops()
		await testar_horda()
	if grupo.is_empty() or "partida" in grupo:
		await testar_menu()
		await testar_loja()
		await testar_pausa_e_salvo()
		await testar_salas()
		await testar_caminho()
		await testar_novela()
	if grupo.is_empty() or "jogada" in grupo:
		await testar_partida()
		await testar_derrota()
	if grupo.is_empty() or "abertura" in grupo:
		await testar_abertura()
		await testar_desbloqueio()
	DirAccess.remove_absolute(Loja.arquivo())
	print("%d testes, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)


func assert_eq(nome: String, recebido: Variant, esperado: Variant) -> void:
	total += 1
	var ok: bool = is_equal_approx(recebido, esperado) if recebido is float else recebido == esperado
	if not ok:
		falhas += 1
		printerr("FALHOU %s: recebido %s, esperado %s" % [nome, recebido, esperado])


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


func esperar(t: float) -> void:
	await create_timer(t, true, false, true).timeout


## Espera a condição. `jogo`: escolhe sozinho os poderes de nível que aparecerem.
func ate(condicao: Callable, limite := 6.0, jogo: Partida = null) -> void:
	while limite > 0.0:
		if jogo and jogo.estado == Partida.Estado.PODER:
			jogo.escolher_poder(0)
		if condicao.call():
			return
		await esperar(0.05)
		limite -= 0.05


func nova_partida() -> Partida:
	var p: Partida = load("res://cenas/partida.tscn").instantiate()
	root.add_child(p)
	return p


## Partida sem bichos, com o personagem no centro da sala livre.
func arena(id: String) -> Partida:
	var p := nova_partida()
	p.comecar(id)
	p.entrar_no_mapa(Sala.new(5, 4))
	p.equipe.ao_entrar_na_sala()
	p.set_process(false)
	p.equipe.protagonista().global_position = Vector3.ZERO
	p.equipe.protagonista().usando_controle = true
	return p


func parado(p: Partida, tipo: String, pos: Vector3) -> Inimigo:
	var ini := p.criar_inimigo(tipo, pos)
	ini.set_physics_process(false)
	return ini


func testar_vida() -> void:
	var v := Vida.new(100)
	var mortes := [0]
	v.morreu.connect(func() -> void: mortes[0] += 1)
	v.ferir(30)
	assert_eq("ferir", v.atual, 70)
	v.proteger(20)
	v.ferir(30)
	assert_eq("escudo absorve antes", [v.escudo, v.atual], [0, 60])
	v.proteger(999)
	assert_eq("escudo tem limite", v.escudo, Vida.ESCUDO_MAXIMO)
	v.escudo = 0
	v.curar(999)
	assert_eq("cura tem limite", v.atual, 100)
	v.ferir(500)
	assert_eq("morto ignora dano", v.ferir(10), false)
	v.curar(50)
	assert_eq("cura nao levanta morto", v.atual, 0)
	assert_eq("morre uma vez", mortes[0], 1)
	v.reviver(30)
	assert_eq("reviver", v.atual, 30)
	v.free()


func testar_fichas() -> void:
	for id in Elenco.ORDEM:
		assert_eq(id + " tem ult e fala", [Elenco.FICHAS[id].ult != "", Elenco.FICHAS[id].falas_ult.size() > 0], [true, true])
		var tipos := {}
		var ids := {}
		for poder: Dictionary in Elenco.PODERES[id]:
			tipos[poder.tipo] = tipos.get(poder.tipo, 0) + 1
			ids[poder.id] = true
			assert_eq(poder.id + " tem classe e arte", [Elenco.CLASSES.has(poder.classe), ResourceLoader.exists("res://cartas/%s.png" % poder.id)], [true, true])
			assert_eq(poder.id + " usa stat valido", poder.stat == "vida" or Elenco.stats_iniciais().has(poder.stat), true)
			assert_eq(poder.id + " alvo combina com o tipo", poder.get("time", false), poder.tipo == "Time")
		assert_eq(id + " tem 2 de habilidade", [tipos.Habilidade, tipos.Arma >= 4, tipos.Time >= 3], [2, true, true])
		assert_eq(id + " poderes sem repetir", ids.size(), 13)
		for f: Dictionary in Elenco.FUSOES[id]:
			assert_eq(f.id + " usa cartas que existem", [ids.has(f.de[0]), ids.has(f.de[1]), ids.has(f.id), ResourceLoader.exists("res://cartas/%s.png" % f.id)], [true, true, false, true])
			for carta: String in f.de:
				assert_eq(carta + " entra em uma fusao", Elenco.fusao_com(id, carta).id, f.id)


func testar_tinta() -> void:
	assert_eq("cenário opaco é pintado", Formas.fixo(Color.RED) is ShaderMaterial, true)
	assert_eq("vidro continua transparente", Formas.fixo(Color(1, 0, 0, 0.5)) is StandardMaterial3D, true)
	var pai := Node3D.new()
	root.add_child(pai)
	Tinta.pincelada(pai, 3.0, 1.0, 95, Vector3.ZERO, Color.RED, 0.1)
	assert_eq("pincelada aparece", pai.get_child_count(), 1)
	await ate(func() -> bool: return pai.get_child_count() == 0)
	assert_eq("pincelada some", pai.get_child_count(), 0)
	pai.free()


func testar_movimento() -> void:
	var p := arena("iuri")
	var j := p.equipe.protagonista()
	assert_eq("diagonal na mesma velocidade", snappedf(j.velocidade_para(Vector2(1, 1)).length(), 0.01), 6.8)
	assert_eq("dash comeca", j.iniciar_dash(Vector3.RIGHT), true)
	assert_eq("dash em recarga", j.iniciar_dash(Vector3.RIGHT), false)
	assert_eq("invulneravel no dash", j.vida.invulneravel, true)
	await quadros(20)
	assert_eq("vulneravel depois", j.vida.invulneravel, false)
	j.global_position = Vector3(15.6, 0, 0)
	await quadros(40)
	j.iniciar_dash(Vector3.RIGHT)
	await quadros(20)
	assert_eq("parede segura o dash", j.global_position.x < 16.8, true)
	p.free()

	p = arena("iuri")
	j = p.equipe.protagonista()
	j.iniciar_dash(Vector3.RIGHT)
	await quadros(14)
	assert_eq("sem folego so um dash", j.iniciar_dash(Vector3.LEFT), false)
	await quadros(100)
	assert_eq("dash simples volta", [j.dashes, j.espera_dash], [1, 0.0])
	j.devolver_dash()
	for i in 3:
		p.equipe.aplicar_poder(j, Elenco.FOLEGO)
	await quadros(2)
	assert_eq("folego da dois", j.dashes, 2)
	j.iniciar_dash(Vector3.RIGHT)
	await quadros(14)
	assert_eq("emenda o segundo", [j.iniciar_dash(Vector3.LEFT), j.dashes], [true, 0])
	await quadros(14)
	assert_eq("terceiro nao sai", j.iniciar_dash(Vector3.LEFT), false)
	await quadros(130)
	assert_eq("os dois voltam", [j.dashes, j.espera_dash], [2, 0.0])
	assert_eq("cambalhota acaba em pe", [j.modelo._corpo.basis.is_equal_approx(Basis.from_scale(j.modelo._corpo.scale)), j.modelo._rolo], [true, 0.0])
	j.iniciar_dash(Vector3.RIGHT)
	var antes := j.vida.atual
	j.receber(20, Vector3.ZERO)
	assert_eq("escapar devolve o dash", [j.vida.atual, j.dashes], [antes, 2])
	await esperar(0.3)
	assert_eq("camera lenta passa", Engine.time_scale, 1.0)
	p.free()

	p = arena("iuri")
	j = p.equipe.protagonista()
	var duro := parado(p, "siri", Vector3(0, 0, -1.8))
	duro.vida.maxima = 100000
	duro.vida.atual = 100000
	j.global_position = Vector3.ZERO
	j.olhar = Vector3.FORWARD
	j._investida = 0.3
	j.atacar()
	await quadros(3)
	assert_eq("golpe depois do dash bate mais", 100000 - duro.vida.atual, 41)
	assert_eq("investida so vale um golpe", j._investida, 0.0)
	duro.vida.atual = 1
	j.poderes.folego = 3
	j.dashes = 0
	j.espera_dash = 1.0
	j._espera_ataque = 0.0
	j._investida = 0.3
	j.atacar()
	await quadros(3)
	assert_eq("abate na investida devolve o dash", j.dashes, 1)

	var time := p.equipe
	time.sequencia = 0
	for i in 9:
		time.somar_abate()
	assert_eq("nove ainda nao acelera", [time.degrau(), time.pressa()], [0, 1.0])
	time.somar_abate()
	assert_eq("dez acelera", [time.degrau(), time.pressa(), time.furor(), time.resta_sequencia], [1, 1.05, 1.08, 4.0])
	time.set_physics_process(false)
	var subidas := []
	time.subiu_degrau.connect(func(d: int) -> void: subidas.append(d))
	while time.sequencia < 100:
		time.somar_abate()
	assert_eq("avisa cada degrau", subidas, [2, 3])
	time.segurar_sequencia = true
	time._physics_process(20.0)
	assert_eq("chefe e caminho seguram a contagem", time.sequencia, 100)
	time.segurar_sequencia = false
	time.em_luta = true
	time._physics_process(3.9)
	assert_eq("quatro segundos de folga", time.sequencia, 100)
	for i in 60:
		time._physics_process(1.0 / 60.0)
	assert_eq("na luta desce aos poucos", time.sequencia > 85 and time.sequencia < 100, true)
	parado(p, "siri", j.position + Vector3(0, 0, 9)).receber(1, Vector3.ZERO)
	assert_eq("acertar segura a contagem", time.resta_sequencia, 4.0)
	while time.sequencia < 100:
		time.somar_abate()
	assert_eq("degrau repetido nao da presente", subidas, [2, 3])
	time.em_luta = false
	for i in 240:
		time._physics_process(1.0 / 60.0)
	assert_eq("depois da luta desce pela metade em 4 s", absi(time.sequencia - 50) <= 2, true)
	for i in 270:
		time._physics_process(1.0 / 60.0)
	assert_eq("ate zerar", [time.sequencia, time._topo], [0, 0])
	p.free()

	assert_eq("vida cresce por grau", [Partida.vida_do_grau(1), snappedf(Partida.vida_do_grau(6), 0.01)], [1.9, 4.73])
	assert_eq("siri aguenta um corte do iuri na primeira sala", int(19 * Partida.vida_do_grau(1)) > Elenco.FICHAS.iuri.golpes[0].dano, true)
	var c := Inimigo.new("siri")
	c.engrossar()
	assert_eq("cascudo tem o triplo", [c.vida.atual, c.vida.maxima, c.cascudo], [57, 57, true])
	c.free()


## Arena com um alvo que não morre na frente.
func arena_com_alvo(id: String, distancia := 1.8) -> Array:
	var p := arena(id)
	var j := p.equipe.protagonista()
	# O patch do Dantas muda o dano a cada sala.
	j.stats = Elenco.stats_iniciais()
	var ini := parado(p, "siri", Vector3(0, 0, -distancia))
	ini.vida.maxima = 100000
	ini.vida.atual = 100000
	await quadros(3)
	return [p, j, ini]


func testar_armas() -> void:
	# Um nome de som errado só ficaria mudo: aqui ele falha.
	for id: String in Elenco.ORDEM:
		var materiais := {}
		var procurar := func(valor: Variant, refazer: Callable) -> void:
			if valor is Dictionary:
				if valor.has("bate"):
					materiais[valor["bate"]] = true
				if valor.has("som"):
					assert_eq("%s som %s" % [id, valor["som"]], ResourceLoader.exists("res://sons/%s.wav" % valor["som"]), true)
				for v: Variant in valor.values():
					refazer.call(v, refazer)
			elif valor is Array:
				for v: Variant in valor:
					refazer.call(v, refazer)
		procurar.call(Elenco.FICHAS[id], procurar)
		assert_eq(id + " tem batida", materiais.is_empty(), false)
		for m: String in materiais:
			for n in [1, 2, 3]:
				assert_eq("batida %s%d" % [m, n], ResourceLoader.exists("res://sons/bate_%s%d.wav" % [m, n]), true)
	# Bampa: combo de 3.
	var a: Array = await arena_com_alvo("bampa")
	var p: Partida = a[0]
	var j: Personagem = a[1]
	var ini: Inimigo = a[2]
	for dano: int in [12, 12, 20, 12]:
		var antes := ini.vida.atual
		j._espera_ataque = 0.0
		j.atacar()
		await quadros(16)
		assert_eq("bampa combo", antes - ini.vida.atual, dano)
	var atras := parado(p, "siri", Vector3(0, 0, 1.8))
	j._espera_ataque = 0.0
	j.atacar()
	await quadros(16)
	assert_eq("espada nao acerta atras", atras.vida.atual, atras.vida.maxima)
	p.free()

	# Iuri: clique corta, segurar e soltar gira. Usa o botão de verdade.
	a = await arena_com_alvo("iuri")
	p = a[0]; j = a[1]; ini = a[2]
	Input.action_press("ataque")
	await quadros(4)
	Input.action_release("ataque")
	await quadros(30)
	assert_eq("iuri toque corta uma vez", 100000 - ini.vida.atual, 27)
	Input.action_press("ataque")
	await quadros(90)
	assert_eq("iuri segurando nao repete", 100000 - ini.vida.atual, 54)
	assert_eq("iuri carga cheia", j.carga >= Personagem.CARGA_CHEIA, true)
	Input.action_release("ataque")
	await quadros(20)
	assert_eq("iuri giro cheio", 100000 - ini.vida.atual, 54 + 92)
	assert_eq("iuri zera a carga", j.carga, 0.0)
	p.free()

	# Dantas: 8 páginas, livro, espera voltar.
	a = await arena_com_alvo("dantas", 3.0)
	p = a[0]; j = a[1]; ini = a[2]
	for i in 8:
		j._espera_ataque = 0.0
		assert_eq("dantas pagina", j.atacar(), true)
	await quadros(40)
	assert_eq("dantas 8 paginas", 100000 - ini.vida.atual, 96)
	j._espera_ataque = 0.0
	j.atacar()
	j._espera_ataque = 0.0
	assert_eq("sem livro nao atira", j.atacar(), false)
	await quadros(100)
	assert_eq("livro acerta ida e volta", 100000 - ini.vida.atual, 172)
	assert_eq("livro volta recarregado", [j.atacar(), j.paginas], [true, 7])
	p.free()

	# Aboema: no tempo o volume sobe, fora ele desce um.
	a = await arena_com_alvo("aboema")
	p = a[0]; j = a[1]; ini = a[2]
	j.vida.ferir(50)
	var volumes: Array[int] = []
	for i in 5:
		j._espera_ataque = 0.0
		if i > 0:
			j._desde_ataque = Personagem.BATIDA
		j.atacar()
		volumes.append(j.volume)
		await quadros(10)
	assert_eq("aboema no tempo", volumes, [0, 1, 2, 3, 3] as Array[int])
	assert_eq("aboema dano por volume", 100000 - ini.vida.atual, 17 + 22 + 27 + 34 + 34)
	assert_eq("aboema cura uma vez por acorde", j.vida.atual, 57)
	j._espera_ataque = 0.0
	j._desde_ataque = 0.32
	j.atacar()
	assert_eq("aboema fora do tempo desce um", j.volume, 2)
	p.free()

	# Junin: pula até o alvo e bate ao cair.
	a = await arena_com_alvo("junin", 3.5)
	p = a[0]; j = a[1]; ini = a[2]
	assert_eq("junin pula", j.atacar(), true)
	await quadros(8)
	assert_eq("junin no ar ainda nao bateu", [j._pulo > 0.0, ini.vida.atual], [true, 100000])
	await quadros(24)
	assert_eq("junin cai e bate uma vez", 100000 - ini.vida.atual, 50)
	assert_eq("junin chegou perto", j.global_position.distance_to(ini.global_position) < 2.6, true)
	j._espera_ataque = 0.0
	j.dashes = 1
	j.atacar()
	await quadros(3)
	assert_eq("dash cancela o pulo", [j.iniciar_dash(Vector3.BACK), j._pulo, j.modelo.position.y], [true, 0.0, 0.0])
	await quadros(30)
	assert_eq("pulo cancelado nao bate", 100000 - ini.vida.atual, 50)
	j.global_position = Vector3(15.6, 0, 0)
	j._espera_ataque = 0.0
	j.usando_controle = false
	j._velocidade_pulo = Vector3.RIGHT * 13.0
	j._pulo = Personagem.TEMPO_PULO
	await quadros(24)
	assert_eq("parede segura o pulo", j.global_position.x < 16.8, true)
	p.free()


func testar_turma() -> void:
	# Cada um dos oito acerta com o próprio golpe, e a mecânica dele aparece.
	for caso: Array in [["crusi", 3.0, 5], ["zurui", 2.0, 6], ["markin", 1.6, 4], ["naka", 3.0, 4],
			["italos", 3.0, 1], ["gian", 2.5, 11], ["nico", 2.0, 3], ["kaik", 1.5, 7]]:
		var id: String = caso[0]
		var a := await arena_com_alvo(id, caso[1])
		var p: Partida = a[0]
		var j: Personagem = a[1]
		var ini: Inimigo = a[2]
		var danos: Array[int] = []
		for i: int in caso[2]:
			var antes := ini.vida.atual
			j._espera_ataque = 0.0
			assert_eq("%s ataca %d" % [id, i], j.atacar(), true)
			await quadros(18)
			danos.append(antes - ini.vida.atual)
		if id == "gian":
			assert_eq("gian puxa no lugar do tiro 11", [danos[0] > 0, danos[10], j.conta], [true, 0, 0])
		else:
			assert_eq(id + " todo golpe acerta", danos.min() > 0, true)
		if id in ["crusi", "zurui", "kaik"]:
			assert_eq(id + " ultimo golpe e o mais forte", danos[-1] == danos.max() and danos[-1] > danos[0], true)
		j.global_position = Vector3.ZERO
		var vida := ini.vida.atual
		ini.global_position = Vector3(0, 0, -3)
		j.olhar = Vector3.FORWARD
		Turma.habilidade(j)
		await quadros(40)
		match id:
			"crusi", "markin", "gian", "italos":
				assert_eq(id + " habilidade fere", ini.vida.atual < vida, true)
			"zurui":
				assert_eq("zurui trava", ini.vida.atual == vida and ini._travado > 0.0, true)
			"nico":
				assert_eq("nico protege", j.vida.escudo > 0, true)
			"kaik":
				assert_eq("kaik acelera", j.animo > 0.0, true)
		p.free()


func testar_ults() -> void:
	for id in Elenco.ORDEM:
		var p := arena("bampa" if id != "bampa" else "iuri")
		p.recrutar(id)
		p.estado = Partida.Estado.LUTA
		var j := p.equipe.protagonista()
		var r := p.equipe.membros[1]
		j.global_position = Vector3(0, 0, 6)
		j.olhar = Vector3.FORWARD
		var ini := p.criar_inimigo("siri", Vector3(4, 0, -4))
		var alvo := p.criar_inimigo("siri", Vector3(0, 0, -4))
		for x: Inimigo in [ini, alvo]:
			x.vida.maxima = 5000
			x.vida.atual = 5000
			x._dados = x._dados.duplicate()
			x._dados.velocidade = 0.0
		r.global_position = Vector3(0, 0, 8)
		assert_eq(id + " ult comeca vazia", p.soltar_ult(1), false)
		alvo.receber(ceili(r.carga_ult_total()) - 1, Vector3.ZERO)
		assert_eq(id + " ult quase", r.pode_ult(), false)
		alvo.receber(1, Vector3.ZERO)
		assert_eq(id + " ult enche com dano", r.pode_ult(), true)
		var antes := alvo.vida.atual
		assert_eq(id + " solta a ult", p.soltar_ult(1), true)
		assert_eq(id + " recruta sem entrada na tela", [paused, p._interface.find_children("*", "Entrada", true, false).size()], [false, 0])
		assert_eq(id + " ult gasta a carga", [r.carga_ult, p.soltar_ult(1)], [0.0, false])
		await ate(func() -> bool: return r._salto <= 0.0)
		assert_eq(id + " luta volta", paused, false)
		if id == "bampa":
			assert_eq("voadora atravessa o alvo", r.global_position.z < -6.0, true)
			assert_eq("voadora so pega o caminho", ini.vida.atual, 5000)
		if id in ["aboema", "junin"]:
			assert_eq(id + " cai no ponto", r.global_position.distance_to(alvo.global_position) < 1.5, true)
		await quadros(50)
		assert_eq(id + " ult fere", alvo.vida.atual < antes, true)
		match id:
			"iuri":
				assert_eq("foice vai sozinha, Iuri fica livre", [r.em_ult(), r._salto, r.global_position.distance_to(Vector3(0, 0, -4)) > 4.0], [true, 0.0, true])
				await quadros(110)
				assert_eq("redemoinho acaba", r.em_ult(), false)
				assert_eq("ult junta os inimigos", ini.position.distance_to(alvo.position) < 3.2, true)
				assert_eq("ult trava", ini.travado(), true)
			"bampa":
				assert_eq("ult da escudo", j.vida.escudo, 20)
			"dantas":
				antes = ini.vida.atual
				ini.receber(100, Vector3.ZERO)
				assert_eq("nerf aumenta o dano", antes - ini.vida.atual, 150)
				assert_eq("martelo bate uma vez em cada", [5000 - alvo.vida.atual, 5000 - antes], [68 + ceili(r.carga_ult_total()), 68])
			"junin":
				assert_eq("entrada trava", alvo.travado(), true)
			"aboema":
				assert_eq("show continua", r.em_ult(), true)
				await quadros(260)
				assert_eq("show acaba", [r.em_ult(), antes - alvo.vida.atual >= 110], [false, true])
		p.free()


func testar_ult_de_quem_joga() -> void:
	var icones := {}
	for id in Elenco.ORDEM:
		icones[(load("res://cartas/ult_%s.png" % id) as Texture2D).get_image().get_data()] = true
	assert_eq("um icone por ult", icones.size(), Elenco.ORDEM.size())
	for id in Elenco.ORDEM:
		var p := arena(id)
		p.estado = Partida.Estado.LUTA
		var j := p.equipe.protagonista()
		var alvo := parado(p, "siri", Vector3(0, 0, -4))
		alvo.vida.maxima = 5000
		alvo.vida.atual = 5000
		alvo.receber(ceili(j.carga_ult_total()), Vector3.ZERO)
		assert_eq(id + " enche a propria ult", j.pode_ult(), true)
		await quadros(3)
		assert_eq(id + " nao solta sozinho", j.pode_ult(), true)
		var antes := alvo.vida.atual
		assert_eq(id + " solta no R", p.soltar_ult(0, alvo.global_position), true)
		assert_eq(id + " entrada pausa a luta", [paused, p._interface.find_children("*", "Entrada", true, false).size()], [true, 1])
		await ate(func() -> bool: return j._salto <= 0.0)
		await quadros(40)
		assert_eq(id + " ult propria fere", [paused, alvo.vida.atual < antes], [false, true])
		p.free()


func testar_andar() -> void:
	var m := Modelo.new("iuri")
	root.add_child(m)
	m.mover = Vector3(0, 0, -6.8)
	var dobra := 0.0
	for i in 60:
		m._process(1.0 / 60.0)
		dobra = minf(dobra, m._joelho_d.rotation.x)
	assert_eq("joelho dobra na corrida", dobra < -1.0, true)
	assert_eq("corpo inclina para a frente", m._corpo.rotation.x < -0.1, true)
	m.mover = Vector3(6.8, 0, 0)
	for i in 60:
		m._process(1.0 / 60.0)
	assert_eq("pernas viram para o lado do passo", m._quadril < -1.2, true)
	m.mover = Vector3(0, 0, 6.8)
	for i in 60:
		m._process(1.0 / 60.0)
	assert_eq("de costas as pernas nao viram", [m._de_costas, absf(m._quadril) < 0.2], [true, true])
	m.free()


func testar_ult_automatica() -> void:
	var p := arena("iuri")
	p.recrutar("junin")
	p.estado = Partida.Estado.LUTA
	var r := p.equipe.membros[1]
	r.carga_ult = Personagem.CARGA_ULT
	p.ults_automaticas()
	assert_eq("sem inimigo, guarda a ult", r.pode_ult(), true)
	parado(p, "siri", Vector3(-8, 0, 0))
	parado(p, "siri", Vector3(6, 0, 0))
	parado(p, "siri", Vector3(7, 0, 0))
	var j := p.equipe.protagonista()
	j.carga_ult = Personagem.CARGA_ULT
	p.ults_automaticas()
	assert_eq("recruta solta sozinho, quem joga espera", [r.carga_ult, j.pode_ult()], [0.0, true])
	Config.ult_automatica = true
	p.ults_automaticas()
	assert_eq("solta sem entrada na tela", [j.carga_ult, paused, p._interface.find_children("*", "Entrada", true, false).size()], [0.0, false, 0])
	await ate(func() -> bool: return r._salto <= 0.0)
	assert_eq("mira no bolo maior", r.global_position.distance_to(Vector3(6.5, 0, 0)) < 1.5, true)
	Config.salvar()
	Config.ult_automatica = false
	Config.carregar()
	assert_eq("automatica fica salva", Config.ult_automatica, true)
	Config.ult_automatica = false
	DirAccess.remove_absolute(Config.arquivo)
	p.free()


func testar_drops() -> void:
	var p := arena("iuri")
	var j := p.equipe.protagonista()
	var longe := p.criar_inimigo("siri", Vector3(10, 0, 0))
	p.criar_inimigo("siri", Vector3(-10, 0, 0))
	longe.vida.ferir(999)
	var soltos := get_nodes_in_group("coletas")
	assert_eq("inimigo larga xp", soltos.any(func(c: Coleta) -> bool: return c.tipo == "xp"), true)
	await quadros(30)
	assert_eq("longe nao coleta", p.equipe.xp, 0)
	j.global_position = Vector3(8, 0, 0)
	await quadros(60)
	assert_eq("perto o ima puxa", p.equipe.xp, 1)
	p.equipe.ganhar_xp(154 + 255)
	assert_eq("sobe dois niveis", [p.equipe.nivel, p.equipe.xp, p.equipe.niveis_pendentes], [3, 0, 2])
	p.set_process(true)
	for i in 2:
		await ate(func() -> bool: return p.estado == Partida.Estado.PODER)
		assert_eq("nivel oferece poder no meio da luta", [p.opcoes.size(), paused], [3, true])
		p.escolher_poder(0)
	await process_frame
	assert_eq("volta para a luta", [p.estado, paused, p.equipe.niveis_pendentes], [Partida.Estado.LUTA, false, 0])
	p.free()


func testar_habilidades() -> void:
	var p := arena("iuri")
	var j := p.equipe.protagonista()
	var perto := p.criar_inimigo("siri", Vector3(0, 0, -5))
	perto.vida.maxima = 500
	perto.vida.atual = 500
	await quadros(2)
	assert_eq("porteiro usa", j.usar_habilidade(), true)
	assert_eq("porteiro recarrega", j.usar_habilidade(), false)
	assert_eq("porteiro trava e fere", [perto.travado(), perto.vida.atual], [true, 475])
	var z := perto.position.z
	await quadros(60)
	assert_eq("travado nao anda", is_equal_approx(perto.position.z, z), true)
	j.vida.invulneravel = false
	j.receber(20, Vector3.ZERO)
	assert_eq("iuri ganha escudo", [j.vida.atual, j.vida.escudo], [60, 6])
	p.free()

	p = arena("bampa")
	j = p.equipe.protagonista()
	j.olhar = Vector3.FORWARD
	j.receber(20, Vector3.BACK * 7.0)
	assert_eq("escudo de frente", j.vida.atual, 115)
	j.vida.invulneravel = false
	j.receber(20, Vector3.FORWARD * 7.0)
	assert_eq("sem escudo nas costas", j.vida.atual, 95)
	var por_segundo := func(id: String, quais: Array) -> float:
		var dano := 0.0
		var tempo := 0.0
		for i: int in quais:
			dano += Elenco.FICHAS[id].golpes[i].dano
			tempo += Elenco.FICHAS[id].golpes[i].espera
		return dano / tempo
	assert_eq("bampa aguenta mais e bate menos que iuri", [Elenco.FICHAS.bampa.vida > Elenco.FICHAS.iuri.vida, por_segundo.call("bampa", [0, 1, 2]) < por_segundo.call("iuri", [0])], [true, true])
	assert_eq("dano normal", j.dano_final(10), 10)
	j.usar_habilidade()
	assert_eq("topa tudo dobra o dano", j.dano_final(10), 20)
	j.vida.invulneravel = false
	j.receber(20, Vector3.FORWARD * 7.0)
	assert_eq("topa tudo dobra o recebido", j.vida.atual, 55)
	p.free()

	p = arena("dantas")
	j = p.equipe.protagonista()
	var soma := 0.0
	for chave: String in Equipe.PATCHES:
		soma += j.stats[chave]
	assert_eq("patch buffa e nerfa", snappedf(soma, 0.01), 4.14)
	j.usar_habilidade()
	await quadros(60)
	assert_eq("habeas corpus protege", j.receber(20, Vector3.ZERO), false)
	await quadros(140)
	assert_eq("habeas corpus acaba", j.receber(20, Vector3.ZERO), true)
	p.free()

	p = arena("aboema")
	j = p.equipe.protagonista()
	j.vida.ferir(50)
	j.usar_habilidade()
	assert_eq("solo cura", j.vida.atual, 80)
	p.free()

	p = arena("junin")
	j = p.equipe.protagonista()
	assert_eq("junin cheio sem bonus", j.dano_final(100), 100)
	for i in 3:
		j.vida.invulneravel = false
		j.receber(19, Vector3.ZERO)
		if i == 1:
			assert_eq("junin ferido bate mais", j.dano_final(100), 142)
	assert_eq("jorge tira o bonus", j.dano_final(100), 100)
	j.usar_habilidade()
	assert_eq("hora do protagonista", j.dano_final(100), 200)
	j._destaque = 0.0
	assert_eq("volta ao bonus da vida", j.dano_final(100), 163)
	p.free()


func testar_inimigos() -> void:
	var p := arena("dantas")
	var j := p.equipe.protagonista()
	var pos: Dictionary = {"siri": 1.2, "piranha": 4.5, "mosquito": 7.0, "sapo": 7.0, "jacare": 5.0}
	for tipo: String in pos:
		j.vida.reviver(85)
		j.global_position = Vector3.ZERO
		await quadros(35)
		var ini := p.criar_inimigo(tipo, Vector3(pos[tipo], 0, 0))
		await quadros(150)
		assert_eq(tipo + " fere", j.vida.atual < 85, true)
		ini.free()
	j.global_position = Vector3(-13, 0, -11)
	var preso := p.criar_inimigo("siri", Vector3(-13, 0, -3))
	await quadros(200)
	assert_eq("inimigo contorna a pilha", preso.position.distance_to(j.position) < 3.5, true)
	p.free()


## Nenhum texto de poder pode vazar da carta, nem o de recruta.
func testar_cartas(p: Partida) -> void:
	var vazou: Array[String] = []
	for id: String in Elenco.PODERES:
		var quem := Personagem.new(id)
		for chave: String in ["texto", "texto_ult"]:
			var lista: Array[Dictionary] = []
			for poder: Dictionary in Elenco.PODERES[id]:
				var copia := poder.duplicate()
				copia.texto = poder.get(chave, poder.texto)
				copia.erase("texto_ult")
				lista.append(copia)
			for f: Dictionary in Elenco.FUSOES[id]:
				lista.append(f)
			lista.append(Elenco.FOLEGO)
			p._interface.tela_poderes("Teste", quem, lista)
			await process_frame
			await process_frame
			for arte: TextureRect in p._interface.find_children("*", "TextureRect", true, false):
				if arte.texture and arte.texture.resource_path.begins_with("res://cartas/") and arte.get_parent() is VBoxContainer:
					var v: VBoxContainer = arte.get_parent()
					if v.get_combined_minimum_size().y > (v.get_parent() as Control).size.y - 20:
						vazou.append(arte.texture.resource_path.get_file())
		p._interface.limpar_tela()
		quem.free()
	p._interface.limpar_tela()
	assert_eq("texto cabe na carta", vazou, [] as Array[String])


func pegar(p: Partida, dono: Personagem, id: String) -> void:
	for poder: Dictionary in Elenco.PODERES[dono.id]:
		if poder.id == id:
			p.equipe.aplicar_poder(dono, poder)


## Os poderes que fazem algo além de somar número.
func testar_extras() -> void:
	var p := arena("bampa")
	await quadros(3)
	var j := p.equipe.protagonista()
	p.inimigos_vivos = 0
	var novo := func(onde: Vector3) -> Inimigo:
		var i := p.criar_inimigo("jacare", onde)
		i.set_physics_process(false)
		return i
	j.global_position = Vector3.ZERO
	var a: Inimigo = novo.call(Vector3(1.5, 0, 0))
	var b: Inimigo = novo.call(Vector3(2.5, 0, 0))
	var longe: Inimigo = novo.call(Vector3(12, 0, 0))

	pegar(p, j, "prego")
	j.vida.invulneravel = false
	j.receber(5, Vector3.ZERO)
	assert_eq("prego devolve em quem ta perto", [a.vida.maxima - a.vida.atual, b.vida.maxima - b.vida.atual, longe.vida.maxima - longe.vida.atual], [20, 20, 0])

	pegar(p, j, "churrasco")
	j._registrar_acerto(a, false)
	var antes := a.vida.atual
	for i in 200:
		a._arder(1.0 / 60.0)
	assert_eq("brasa causa 18 e apaga", [antes - a.vida.atual, a._brasa], [18, 0.0])

	pegar(p, j, "cartao")
	a.vida.atual = 1
	antes = b.vida.atual
	a.receber(1, Vector3.ZERO)
	j._registrar_acerto(a, false)
	assert_eq("abate explode em volta", [antes - b.vida.atual, longe.vida.atual], [14, longe.vida.maxima])

	pegar(p, j, "barrigada")
	b.global_position = j.global_position + Vector3(1, 0, 0)
	antes = b.vida.atual
	j.iniciar_dash(Vector3.RIGHT)
	j._extras.no_dash()
	j._extras.no_dash()
	assert_eq("barrigada acerta uma vez por esquiva", antes - b.vida.atual, 20)
	p.recrutar("aboema")
	assert_eq("recruta nao oferece poder de esquiva", p.equipe.ofertas(p.equipe.membros[1], false).any(func(x: Dictionary) -> bool: return x.id == "chifrada"), false)

	j.stats.critico = 1.0
	j._espera_ataque = 0.0
	j._investida = 0.0
	j._golpear(0)
	assert_eq("critico dobra", j._golpes[-1]._dano, j.dano_final(j.ficha.golpes[0].dano * 2.0))
	j.stats.critico = 0.0
	j.stats.execucao = 0.08
	b.vida.atual = int(b.vida.maxima * 0.05)
	j._registrar_acerto(b, false)
	assert_eq("fora da lista elimina", b.vida.atual <= 0, true)
	j.stats.lentidao = 0.9
	j._registrar_acerto(longe, false)
	assert_eq("lentidao tem limite", longe._atraso, 0.6)

	j.stats.esquiva = 1.0
	j.vida.invulneravel = false
	antes = j.vida.atual
	assert_eq("esquiva total", [j.receber(30, Vector3.ZERO), j.vida.atual], [false, antes])
	j.stats.furia = 0.5
	j.vida.atual = j.vida.maxima
	var cheio := j.dano_final(100)
	j.vida.atual = int(j.vida.maxima * 0.5)
	assert_eq("furia cresce com pouca vida", j.dano_final(100) > cheio, true)
	j.stats.escudo_sala = 10.0
	j.vida.escudo = 0
	p.equipe.ao_entrar_na_sala()
	assert_eq("escudo ao entrar no mapa", j.vida.escudo, 10)

	j.stats.raio = 25.0
	j.stats.explosao = 0.0
	longe.global_position = j.global_position + Vector3(4, 0, 0)
	longe._brasa = 0.0
	antes = longe.vida.atual
	for i in Extras.ACERTOS_DO_RAIO:
		j._extras.no_acerto(longe)
	assert_eq("raio a cada 8 acertos", antes - longe.vida.atual, 25)
	j.stats.orbita = 2.0
	longe.global_position = j.global_position + Vector3(Extras.RAIO_ORBITA, 0, 0)
	antes = longe.vida.atual
	await esperar(1.5)
	assert_eq("armas giram e batem", [j._extras._pecas.size(), longe.vida.atual < antes], [2, true])
	p.free()


func testar_fusoes() -> void:
	var p := arena("iuri")
	var j := p.equipe.protagonista()
	p.inimigos_vivos = 0
	j.global_position = Vector3.ZERO
	var novo := func(onde: Vector3) -> Inimigo:
		var i := p.criar_inimigo("jacare", onde)
		i.set_physics_process(false)
		return i
	var tem := func(dono: Personagem, id: String) -> bool:
		return p.equipe.ofertas(dono, false).any(func(x: Dictionary) -> bool: return x.id == id)
	pegar(p, j, "foguinho")
	pegar(p, j, "foguinho")
	pegar(p, j, "afiada")
	assert_eq("fusao espera o nivel maximo", tem.call(j, "inferno"), false)
	pegar(p, j, "foguinho")
	var tem_folego := func(sala: int) -> bool:
		p.equipe.etapa = sala
		return Elenco.FOLEGO in p.equipe.ofertas(j, false)
	assert_eq("folego so do meio em diante", [tem_folego.call(1), tem_folego.call(2), tem_folego.call(3)], [false, false, true])
	p.equipe.etapa = 1
	assert_eq("musica sobe com o combo", [Trilha.volume(0), Trilha.volume(10) < 0.25, Trilha.volume(40) > Trilha.volume(10), Trilha.volume(90) > Trilha.volume(40), Trilha.volume(150), Trilha.volume(300)], [0.0, true, true, true, 1.0, 1.0])
	var musica := Trilha.new()
	root.add_child(musica)
	musica.set_process(false)
	var ouvir := func(conta: int, s: float) -> void:
		for i in roundi(s * 60.0):
			musica.acompanhar(conta, 1.0 / 60.0)
			await physics_frame
	await ouvir.call(9, 0.2)
	assert_eq("nove ainda nao toca", musica.playing, false)
	await ouvir.call(10, 0.6)
	assert_eq("dez comeca baixinho no trecho pesado", [musica.playing, is_equal_approx(musica._ganho, Trilha.volume(10)), absf(musica.get_playback_position() - Trilha.TRECHOS[0].x) < 1.0], [true, true, true])
	await ouvir.call(150, 0.6)
	assert_eq("combo cheio toca cheio", musica._ganho, 1.0)
	await ouvir.call(5, 1.6)
	assert_eq("descendo ainda toca", [musica.playing, is_equal_approx(musica._ganho, Trilha.volume(5))], [true, true])
	await ouvir.call(0, 0.4)
	assert_eq("zerou, silencia", musica.playing, false)
	await ouvir.call(150, 0.6)
	assert_eq("outro combo pega outro trecho", absf(musica.get_playback_position() - Trilha.TRECHOS[1].x) < 1.0, true)
	musica.seek(Trilha.TRECHOS[1].y - 1.0)
	await ouvir.call(150, 2.2)
	assert_eq("antes de acalmar pula de trecho", [musica.playing, absf(musica.get_playback_position() - Trilha.TRECHOS[2].x) < 2.5], [true, true])
	musica.free()
	assert_eq("fusao pronta e a primeira carta", p.equipe.ofertas(j, false)[0].id, "inferno")
	var a: Inimigo = novo.call(Vector3(3.5, 0, 0))
	j._espera_ataque = 0.0
	j.girar(1.0)
	assert_eq("sem fusao nao tem chama", p.find_children("*", "Zona", true, false).size(), 0)
	p.equipe.aplicar_poder(j, Elenco.FUSOES.iuri[0])
	assert_eq("fusao so uma vez", tem.call(j, "inferno"), false)
	j._espera_ataque = 0.0
	j.girar(0.6)
	assert_eq("giro fraco nao solta chama", p.find_children("*", "Zona", true, false).size(), 0)
	j._espera_ataque = 0.0
	j.girar(1.0)
	j._golpes.clear()
	a._brasa = 0.0
	await quadros(3)
	assert_eq("giro cheio queima a area", [p.find_children("*", "Zona", true, false).size(), a._brasa > 0.0], [1, true])
	assert_eq("fusao volta do salvo", j.retrato().poderes.inferno, 1)

	# Status.
	var b: Inimigo = novo.call(Vector3(9, 0, 9))
	var antes := b.vida.atual
	for i in 7:
		b.envenenar(2.0)
	assert_eq("veneno tem limite", b._doses, 5)
	for i in 300:
		b._arder(1.0 / 60.0)
	assert_eq("veneno causa 40 e acaba", [antes - b.vida.atual, b._veneno], [40, 0.0])
	b.esfriar(0.5)
	assert_eq("frio so atrasa", [b.travado(), b._atraso], [false, 0.25])
	b.esfriar(0.5)
	assert_eq("frio cheio congela", [b.travado(), b._gelado > 0.0], [true, true])
	b._travado = 0.0
	b.esfriar(1.0)
	assert_eq("nao congela sem parar", b.travado(), false)
	b._marcar_status()
	assert_eq("status aparece na cabeca", b._marcas.gelo.visible, true)

	# Hipnotizado bate nos outros, e não no time.
	var c: Inimigo = novo.call(Vector3(-14, 0, 9))
	var d := p.criar_inimigo("siri", Vector3(-12.5, 0, 9))
	antes = c.vida.atual
	d.hipnotizar(4.0)
	await esperar(2.5)
	assert_eq("hipnotizado ataca bicho", c.vida.atual < antes, true)
	var m := p.criar_inimigo("mosquito", Vector3(-14, 0, 13))
	antes = c.vida.atual
	d.receber(9999, Vector3.ZERO)
	m.hipnotizar(4.0)
	var vida_m := m.vida.atual
	await esperar(3.0)
	assert_eq("tiro hipnotizado acerta bicho e nao quem atirou", [c.vida.atual < antes, m.vida.atual], [true, vida_m])

	# Veneno que passa para os outros.
	var u := Personagem.new("junin", false)
	p.equipe.adicionar(u)
	p._mundo.add_child(u)
	u.set_physics_process(false)
	pegar(p, u, "mofo")
	p.equipe.aplicar_poder(u, Elenco.FUSOES.junin[1])
	var e: Inimigo = novo.call(Vector3(12, 0, -10))
	var f: Inimigo = novo.call(Vector3(14, 0, -10))
	u._extras.no_acerto(e)
	e.receber(9999, Vector3.ZERO)
	assert_eq("veneno passa quando morre", f._doses, 1)
	p.free()


func testar_poderes() -> void:
	var p := arena("iuri")
	var j := p.equipe.protagonista()
	var poderes: Array = Elenco.PODERES.iuri
	await testar_cartas(p)
	p.equipe.aplicar_poder(j, poderes[0])
	assert_eq("poder de arma", j.dano_final(100), 130)
	p.equipe.aplicar_poder(j, poderes[4])
	assert_eq("poder de vida do time", [j.vida.maxima, j.vida.atual], [100, 100])
	p.recrutar("bampa")
	var b := p.equipe.membros[1]
	assert_eq("recruta herda poder do time", b.vida.maxima, 145)
	assert_eq("recruta nao herda poder pessoal", b.stats.arma, 1.0)
	assert_eq("recruta causa metade", b.dano_final(100), 50)
	p.equipe.aplicar_poder(j, poderes[0])
	p.equipe.aplicar_poder(j, poderes[0])
	assert_eq("nivel maximo sai das ofertas", poderes[0] in p.equipe.ofertas(j, false), false)
	assert_eq("melhorar so mostra os que tem", p.equipe.ofertas(j, true).size(), 1)

	p.inimigos_vivos = 0
	var ini := p.criar_inimigo("siri", Vector3(4, 0, 0))
	await quadros(150)
	assert_eq("recruta luta sozinho", not is_instance_valid(ini) or ini.vida.atual < ini.vida.maxima, true)
	b.vida.invulneravel = false
	b.vida.ferir(9999)
	assert_eq("recruta caido nao perde a partida", p.morte != null, false)
	p.equipe.ao_limpar_sala()
	assert_eq("recruta levanta com 30%", b.vida.atual, 43)
	p.free()


func testar_salas() -> void:
	for semente: int in [1, 7, 42, 1234]:
		var s := Pantanal.new(semente)
		root.add_child(s)
		await quadros(1)
		var tipos := s.lugares.map(func(l: Dictionary) -> String: return l.tipo)
		assert_eq("mapa %d tem de tudo" % semente, [tipos.count("chave"), tipos.count("recruta"), tipos.count("horda"), tipos.count("bando"), s.baus.size()],
				[Pantanal.CHAVES, 1, 2, 5, Pantanal.BAUS])
		assert_eq("lugares pisaveis %d" % semente, [s.livre(s.entrada()), s.lugares.all(func(l: Dictionary) -> bool: return s.na_terra(l.pos, 2.0)),
				s.baus.all(func(b: Vector3) -> bool: return s.na_terra(b, 1.0))], [true, true, true])
		var ruins := 0
		for l in s.lugares:
			for k in 20:
				var ponto := s.perto_de(l.pos, 7.0, 15.0)
				if not s.na_terra(ponto, 0.0) or not s.livre(ponto):
					ruins += 1
		assert_eq("bicho nasce em terra firme %d" % semente, ruins, 0)
		var igual := Pantanal.new(semente)
		root.add_child(igual)
		assert_eq("mesma semente, mesmo mapa", [igual.lugares, igual.baus], [s.lugares, s.baus])
		igual.free()
		s.free()


## Anda de verdade da entrada até o fim, com um recruta atrás.
func testar_caminho() -> void:
	for semente: int in [2, 9]:
		var p := nova_partida()
		p.comecar("bampa")
		p.entrar_no_mapa(Pantanal.new(semente))
		var r := p._adicionar("aboema", false)
		var j := p.equipe.protagonista()
		r.global_position = j.global_position + Vector3(1.5, 0, 0)
		p.set_process(false)
		Engine.physics_ticks_per_second = 240
		Engine.time_scale = 4.0
		var fim: Vector3 = p.exploracao.postos[4].position + Vector3(0, 0, 4)
		var limite := Time.get_ticks_msec() + 9000
		while j.global_position.distance_to(fim) > 2.0 and Time.get_ticks_msec() < limite:
			var d := Desvio.ajustar(j, j.global_position.direction_to(p.sala.rumo(j.global_position, fim)))
			for eixo: Array in [["direita", d.x], ["esquerda", -d.x], ["baixo", d.z], ["cima", -d.z]]:
				Input.action_press(eixo[0], maxf(0.0, eixo[1]))
			await physics_frame
		for a: String in ["cima", "baixo", "esquerda", "direita"]:
			Input.action_release(a)
		assert_eq("chega andando ao acampamento %d" % semente, j.global_position.distance_to(fim) <= 2.0, true)
		await esperar(0.6)
		assert_eq("recruta acompanha %d" % semente, r.global_position.distance_to(j.global_position) < 8.0, true)
		Engine.physics_ticks_per_second = 60
		Engine.time_scale = 1.0
		p.free()


func testar_desbloqueio() -> void:
	DirAccess.remove_absolute(Loja.arquivo())
	var p := nova_partida()
	assert_eq("comeca tudo bloqueado", [Loja.liberados.size(), Loja.ensinou], [0, false])
	p.tela_escolha()
	await quadros(2)
	var abertos := func() -> Array:
		return p._interface._tela.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.disabled and b.text != "Voltar" and not b.is_queued_for_deletion())
	assert_eq("a primeira escolha e livre", abertos.call().size(), Elenco.ORDEM.size())
	var textos := func() -> String:
		return " ".join(p._interface._tela.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return not l.is_queued_for_deletion()).map(func(l: Label) -> String: return l.text))
	for i in Elenco.ORDEM.size():
		var id: String = Elenco.ORDEM[i]
		abertos.call()[i].grab_focus()
		var tudo: String = textos.call()
		assert_eq(id + " mostra classe e dano antes da escolha", [Elenco.FICHAS[id].papel in tudo, Elenco.CLASSES[Elenco.FICHAS[id].fere].nome in tudo], [true, true])
		assert_eq(id + " so mostra a pista", [Elenco.PISTAS[id] in tudo, Elenco.FICHAS[id].ult in tudo, Elenco.FICHAS[id].resumo in tudo], [true, false, false])
	var escolhido: Button = abertos.call()[2]
	escolhido.grab_focus()
	escolhido.pressed.emit()
	assert_eq("escolher revela a ficha", [Elenco.FICHAS.dantas.resumo in textos.call(), p.estado], [true, Partida.Estado.ESCOLHA])
	await mouse(p._interface._tela.find_children("*", "Button", true, false)[5], false)
	assert_eq("mouse nao revela outro", [Elenco.FICHAS.crusi.resumo in textos.call(), Elenco.FICHAS.dantas.resumo in textos.call()], [false, true])
	await ate(func() -> bool: return p.estado == Partida.Estado.LUTA)
	Loja.carregar()
	assert_eq("escolhido fica liberado no arquivo", Loja.liberados, ["dantas"] as Array[String])
	p.tela_escolha()
	await quadros(2)
	assert_eq("depois so o liberado abre", [abertos.call().size(), abertos.call()[0].has_focus()], [1, true])
	p.comecar("dantas")
	Loja.liberar("bampa")
	for i in 8:
		p._por_carrossel(p.exploracao.postos.filter(func(q: Posto) -> bool: return q.tipo == "recruta")[0])
		if "bampa" in p.carrossel._ids:
			assert_eq("carrossel mostra bloqueado primeiro", p.carrossel._ids, [])
		p.carrossel.free()
	p.recrutar("junin")
	Loja.carregar()
	assert_eq("recrutar libera", "junin" in Loja.liberados, true)
	p.tela_menu()
	p.comecar("dantas")
	Novela.ligada = true
	Loja.notas = 0
	p.equipe.voltas = 0
	p.equipe.protagonista().vida.invulneravel = false
	p.equipe.protagonista().vida.ferir(9999)
	assert_eq("morrer filma o corpo na hora", [p.estado, p.morte != null, p.refugio == null], [Partida.Estado.CENA, true, true])
	await apertar(KEY_ESCAPE)
	await quadros(2)
	assert_eq("esc da luta nao pula a morte", p.refugio == null, true)
	p.morte._process(9.0)
	assert_eq("travada nao engole a cena", p.morte._tempo < 1.0, true)
	p.morte._tempo = Morte.FIM - 0.05
	assert_eq("primeira morte nao tem botao de pular", [p.morte.pode_pular(), p.morte.find_children("*", "Button", true, false).size()], [false, 0])
	await ate(func() -> bool: return p.refugio != null)
	assert_eq("primeira derrota sempre cai no refugio", [p.estado, p.refugio != null, p._interface._hud.visible], [Partida.Estado.CENA, true, false])
	await apertar(KEY_ESCAPE)
	await quadros(3)
	assert_eq("primeira visita nao pula", [p.estado, p.refugio.find_children("*", "Button", true, false).size()], [Partida.Estado.CENA, 0])
	await ate(func() -> bool: return p.refugio._fala == 0)
	for i in Refugio.FALAS.size():
		p.refugio._proxima()
	await ate(func() -> bool: return p.estado == Partida.Estado.REFUGIO)
	var j := p.equipe.protagonista()
	j.position = p.sala.portas[0].pos
	await quadros(3)
	assert_eq("portal so abre depois da compra", [p.estado, p.refugio._placa_bot.visible], [Partida.Estado.REFUGIO, true])
	j.position = Refugio.PARADA
	await quadros(2)
	assert_eq("fim da conversa devolve o controle", [p.estado, j.is_physics_processing(), j.position.distance_to(Refugio.PARADA) < 0.5, p.sala.portas.size(), paused],
			[Partida.Estado.REFUGIO, true, true, 2, false])
	assert_eq("setas so ate o mercador", [p.refugio._setas.size(), p._setas.size(), p.refugio._placa.visible], [8, 1, true])
	j.position = Refugio.BALCAO
	await quadros(3)
	assert_eq("setas somem no balcao", p.refugio._trilha == null, true)
	var falas := p._interface.find_children("*", "Novela", true, false)
	assert_eq("mercador fala primeiro", [paused, falas[-1]._linha.quem, Loja.ensinou], [true, Novela.MERCADOR, false])
	falas[-1].pular()
	assert_eq("conversa do mercador nao pula", Loja.ensinou, false)
	falas[-1]._fechar()
	await quadros(3)
	assert_eq("e abre a loja com a primeira melhoria paga", [paused, p.estado, botao(p, "Voltar") != null, Loja.ensinou, Loja.comprar("vida")],
			[true, Partida.Estado.REFUGIO, true, true, true])
	botao(p, "Voltar").pressed.emit()
	await quadros(3)
	assert_eq("voltar devolve ao refugio sem reabrir", [paused, p.estado, botao(p, "Voltar") == null, p._interface._hud.visible, p.sala.portas.size()],
			[false, Partida.Estado.REFUGIO, true, false, 2])
	j.position = Vector3(5, 0, 6)
	await quadros(3)
	j.position = Refugio.BALCAO
	await quadros(3)
	assert_eq("quem volta ao balcao reabre a loja", [paused, botao(p, "Voltar") != null], [true, true])
	await apertar(KEY_ESCAPE)
	await quadros(3)
	assert_eq("esc fecha a loja sem abrir a pausa", [paused, p._interface._em_pausa, p.estado], [false, false, Partida.Estado.REFUGIO])
	await apertar(KEY_ESCAPE)
	await quadros(2)
	assert_eq("pausa do refugio nao oferece salvar", [paused, botao(p, "Salvar e sair") == null, botao(p, "Sair para o menu") != null], [true, true, true])
	p.despausar()
	j.position = Vector3(10, 0, 8)
	await quadros(2)
	j.move_and_collide(Vector3(20, 0, 16))
	assert_eq("borda segura na ilha", Vector2(j.position.x, j.position.z).length() < Lobby.RAIO + 0.5, true)
	j.position = p.sala.portas[1].pos
	await ate(func() -> bool: return p.estado != Partida.Estado.REFUGIO)
	assert_eq("agua volta fora do lobby", p._agua.visible, true)
	assert_eq("a porta leva a escolha", [p.estado, p.refugio == null, p._interface.sem_hud], [Partida.Estado.ESCOLHA, true, false])
	Novela.ligada = false
	p.comecar("dantas")
	p.equipe.voltas = 0
	p.equipe.protagonista().vida.invulneravel = false
	p.equipe.protagonista().vida.ferir(9999)
	assert_eq("so ensina uma vez", [p.estado, p.morte != null, Loja.notas], [Partida.Estado.CENA, true, 0])
	p.abatidos = 1234
	p.morte.pular()
	await quadros(3)
	assert_eq("depois da primeira, a morte para nos numeros", [p.estado, p.refugio, tem_texto(p, "1.234"), tem_texto(p, "Dano causado"), botao(p, "Sair do jogo") != null],
			[Partida.Estado.FIM, null, true, true, true])
	await apertar(KEY_ESCAPE)
	assert_eq("esc nao fecha os numeros", p.estado, Partida.Estado.FIM)
	botao(p, "Ir para o lobby").pressed.emit()
	await ate(func() -> bool: return p.estado == Partida.Estado.REFUGIO)
	assert_eq("das outras vezes os portais ja estao abertos", p.sala.portas.size(), 2)
	p.tela_menu()
	Loja.liberados.assign(["kaik"])
	p._interface.tela_config()
	botao(p, "Testes").pressed.emit()
	botao(p, "Rever morte").pressed.emit()
	assert_eq("rever morte usa alguem liberado", [p.estado, p.morte != null, p.equipe.protagonista().id], [Partida.Estado.CENA, true, "kaik"])
	p.morte.pular()
	await ate(func() -> bool: return p.refugio != null and p.refugio._fala == 0)
	for i in 6:
		Input.action_press("ataque")
		await quadros(2)
		Input.action_release("ataque")
		await quadros(2)
	assert_eq("clicar sem parar nao engole a fala", p.refugio._fala, 0)
	assert_eq("camera vai para a frente do bot", p.refugio._enquadrar()[0].distance_to(Refugio.POSTO) < 10.0, true)
	for id: String in Elenco.ORDEM:
		assert_eq("%s tem queixa e resposta no lobby" % id, Refugio.QUEIXAS.has(id) and Refugio.RESPOSTAS.has(id), true)
	for i in Refugio.FALAS.size():
		p.refugio._proxima()
	await ate(func() -> bool: return p.estado == Partida.Estado.REFUGIO)
	assert_eq("cena inteira termina andando ate a parada", [p.equipe.protagonista().position.distance_to(Refugio.PARADA) < 0.5, p.sala.portas.size()], [true, 2])
	p.tela_escolha()
	p.comecar("dantas")
	assert_eq("a partida seguinte tem luta e hud", [p.estado, p._interface._hud.visible, p._sol.light_energy], [Partida.Estado.LUTA, true, 1.0])
	p.free()


func testar_abertura() -> void:
	DirAccess.remove_absolute(Loja.arquivo())
	Novela.ligada = true
	var p := nova_partida()
	p.jogar()
	await quadros(2)
	var a: Abertura = p._mundo.get_children().filter(func(n: Node) -> bool: return n is Abertura)[0]
	assert_eq("primeiro jogar mostra a noite da nuke", [p.estado, a._pessoas.size(), p._interface._hud.visible], [Partida.Estado.CENA, Elenco.ORDEM.size(), false])
	for m in Mensagens.TODAS:
		var item := a._chat._montar(m)
		assert_eq("mensagem cabe na tela: " + str(m.t), item.alto > 30.0 and item.alto < 400.0 and not null in item.quadros, true)
	a._tempo = Abertura.SILENCIO
	await ate(func() -> bool: return a._chat.aviso)
	assert_eq("silencio corta o chat e o riso", [a._chat._itens.size() + a._chat._soltos.size(), a._pessoas[0].rindo], [0, 0.0])
	a._tempo = Abertura.FIM
	await ate(func() -> bool: return p._mundo.get_child_count() > 0 and p._mundo.get_child(0) is Telas)
	var telas := p._mundo.get_child(0) as Telas
	assert_eq("queda termina nas telas", [p.estado, telas._pessoas.size()], [Partida.Estado.CENA, Elenco.ORDEM.size()])
	for linha in Telas.ROTEIRO:
		assert_eq("quem fala existe: " + linha[1], linha[0] == Telas.BOT or linha[0] in Elenco.ORDEM, true)
		assert_eq("fala cabe em duas linhas: " + linha[1], Enfeites.LETRA.get_string_size(linha[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x < (Telas.Legenda.LARGURA - 48) * 1.85, true)
	telas._tempo = Telas.SEPARA
	await ate(func() -> bool: return telas._pessoas.all(func(m: Modelo) -> bool: return m.pose == ""))
	assert_eq("cada um fica na sua tela", range(13).all(func(i: int) -> bool: return telas._pessoas[i].get_parent() == telas._celas[i]), true)
	telas._tempo = Telas.FALAS
	for i in Telas.ROTEIRO.size():
		telas.proxima()
		assert_eq("fotos so na fala delas", telas._fotos.visible, Telas.ROTEIRO[i][2] == "fotos")
	telas.proxima()
	assert_eq("a ultima fala nao corta seco", [p.estado, telas._saindo], [Partida.Estado.CENA, 0.0])
	await ate(func() -> bool: return p.estado == Partida.Estado.ESCOLHA)
	assert_eq("a selecao chega escondida", p._interface._tela.visible, false)
	await apertar(KEY_ENTER)
	await ate(func() -> bool: return p._interface._tela.modulate.a == 1.0 and p._camera.position.is_equal_approx(Vector3(0, 0.95, 4.1)))
	assert_eq("e termina toda visivel", [p._interface._tela.visible, p._interface._tela.modulate.a, p.estado], [true, 1.0, Partida.Estado.ESCOLHA])
	var retratos := p._interface._tela.find_children("*", "Button", true, false)
	await mouse(retratos[1], false)
	assert_eq("mouse em cima foca o retrato", p.get_viewport().gui_get_focus_owner(), retratos[1])
	await mouse(botao(p, "Voltar"), true)
	assert_eq("mouse volta ao menu", p.estado, Partida.Estado.MENU)
	await mouse(botao(p, "Jogar"), true)
	await ate(func() -> bool: return p._mundo.get_child(0) is Abertura)
	await mouse(p._mundo.find_children("*", "Button", true, false)[0], true)
	await ate(func() -> bool: return p._mundo.get_child(0) is Telas)
	assert_eq("mouse pula a abertura", p._mundo.get_child(0) is Telas, true)
	await quadros(3)
	await mouse(p._mundo.find_children("*", "Button", true, false)[0], true)
	await ate(func() -> bool: return p.estado == Partida.Estado.ESCOLHA and p._interface._tela.modulate.a == 1.0)
	await mouse(p._interface._tela.find_children("*", "Button", true, false)[1], true)
	assert_eq("a escolha abre a apresentacao", is_instance_valid(p._apresentacao), true)
	assert_eq("todo mundo tem golpe na apresentacao", Elenco.ORDEM.filter(func(id: String) -> bool: return not Apresentacao.GOLPES.has(id)), [])
	var lente: float = p._apresentacao._lente
	await ate(func() -> bool: return p._apresentacao._tempo > Apresentacao.IMPACTO)
	assert_eq("a camera sai do lugar", p._camera.fov != lente, true)
	await apertar(KEY_ESCAPE)
	assert_eq("Esc pula sem voltar ao menu", p.estado != Partida.Estado.MENU, true)
	await ate(func() -> bool: return p.estado != Partida.Estado.ESCOLHA)
	await quadros(2)
	assert_eq("e a camera volta ao normal", [p._camera.fov, p._interface._tela.modulate.a], [lente, 1.0])
	assert_eq("mouse escolhe quem foi clicado", [p.estado != Partida.Estado.ESCOLHA, p.equipe.protagonista().id], [true, Elenco.ORDEM[1]])
	for aberta: Novela in p._interface.find_children("*", "Novela", true, false):
		aberta.pular()
	await quadros(2)
	p.tela_menu()
	Loja.liberados.clear()
	p.jogar()
	await quadros(2)
	await apertar(KEY_ESCAPE)
	await ate(func() -> bool: return p._mundo.get_child(0) is Telas)
	assert_eq("esc pula a abertura", p._mundo.get_child(0) is Telas, true)
	await quadros(3)
	await apertar(KEY_ESCAPE)
	await ate(func() -> bool: return p.estado == Partida.Estado.ESCOLHA)
	assert_eq("e as telas", p.estado, Partida.Estado.ESCOLHA)
	Loja.liberar("iuri")
	p.jogar()
	assert_eq("quem ja escolheu nao ve de novo", p.estado, Partida.Estado.ESCOLHA)
	p.tela_menu()
	Config.opcoes_de_teste = false
	p._interface.tela_config()
	assert_eq("versao da turma sem opcoes de teste", ["Testes", "Rever abertura", "Rever morte", "Voltar"].map(func(t: String) -> bool: return botao(p, t) != null), [false, false, false, true])
	Config.opcoes_de_teste = true
	p._interface.tela_config()
	botao(p, "Testes").pressed.emit()
	var antes := [Loja.notas, Loja.niveis.duplicate(), Loja.ensinou]
	await quadros(3)
	var bloquear := botao(p, "Bloquear elenco")
	await mouse(bloquear, true)
	assert_eq("um clique so pergunta", [Loja.liberados.is_empty(), bloquear.text], [false, "Tem certeza?"])
	botao(p, "Voltar").grab_focus()
	assert_eq("sair do botao desiste", bloquear.text, "Bloquear elenco")
	await mouse(bloquear, true)
	await mouse(bloquear, true)
	Loja.carregar()
	assert_eq("dois cliques bloqueiam todos no arquivo", [Loja.liberados.size(), bloquear.disabled], [0, true])
	assert_eq("moedas e melhorias ficam", [Loja.notas, Loja.niveis, Loja.ensinou], antes)
	botao(p, "Rever abertura").pressed.emit()
	await quadros(2)
	assert_eq("mas pode rever nos ajustes", [p.estado, p._mundo.get_child(0) is Abertura], [Partida.Estado.CENA, true])
	p.free()
	Novela.ligada = false


func testar_novela() -> void:
	for eu: String in Elenco.ORDEM:
		for ele: String in Elenco.ORDEM:
			var cenas: Array = [Novela.do_final(eu, ele), Novela.da_chegada(eu, ele)]
			for n in range(1, Partida.ETAPAS + 1):
				cenas.append(Novela.da_jornada(n, eu, ele))
			if cenas.any(func(c: Array) -> bool: return c.is_empty()):
				assert_eq("cena vazia %s %s" % [eu, ele], true, false)
	Novela.ligada = true
	var p := nova_partida()
	p.comecar("iuri")
	var n: Novela = p._interface.find_children("*", "Novela", true, false)[0]
	assert_eq("bot em 3D na conversa", n._bot is Bot, true)
	for id: String in Elenco.ORDEM:
		for par: Array in Novela.RESPOSTAS[id]:
			for texto: String in par:
				var largo := Enfeites.LETRA.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
				if largo > 510.0:
					assert_eq("resposta cabe no botao: " + texto, largo, 510.0)
	assert_eq("conversa para a luta", [paused, n._linha.quem], [true, "iuri"])
	await ate(func() -> bool: return n._trava <= 0.0)
	await apertar(KEY_ENTER)
	assert_eq("enter completa a fala", [n._escreveu(), n._fila.size()], [true, 4])
	await ate(func() -> bool: return n._trava <= 0.0)
	await apertar(KEY_ENTER)
	assert_eq("enter passa a fala", n._linha.quem, Novela.ROBO)
	while not n._linha.has("escolhas"):
		n.avancar()
	n.avancar()
	n.avancar()
	assert_eq("escolha espera resposta", n._linha.has("escolhas"), true)
	n.escolher(0)
	n.avancar()
	n.avancar()
	assert_eq("resposta rende ult e a luta volta", [paused, p.equipe.protagonista().carga_ult, p.estado], [false, 400.0, Partida.Estado.LUTA])
	await quadros(2)
	p._conversar(2, func() -> void: pass)
	await esperar(0.2)
	await apertar(KEY_ESCAPE)
	assert_eq("esc pula sem abrir a pausa", [paused, p._interface._em_pausa], [false, false])
	p._conversar(2, func() -> void: pass)
	assert_eq("conversa da jornada nao repete", paused, false)
	p.free()
	Novela.ligada = false


func botao(p: Partida, texto: String) -> Button:
	for b: Button in p._interface._tela.find_children("*", "Button", true, false):
		if not b.is_queued_for_deletion() and b.text == texto:
			return b
	return null


func tem_texto(p: Partida, texto: String) -> bool:
	return p._interface._tela.find_children("*", "Label", true, false).any(func(r: Label) -> bool: return r.text == texto)


func testar_menu() -> void:
	var p := nova_partida()
	await quadros(2)
	botao(p, "Configurações").pressed.emit()
	await quadros(2)
	var barra: HSlider = p._interface._tela.find_children("*", "HSlider", true, false)[0]
	barra.value = 0.0
	assert_eq("volume zero deixa mudo", AudioServer.is_bus_mute(0), true)
	barra.value = 0.5
	Config.volume = 1.0
	Config.carregar()
	assert_eq("volume salvo volta", [Config.volume, AudioServer.is_bus_mute(0)], [0.5, false])
	botao(p, "Voltar").pressed.emit()
	await quadros(2)
	botao(p, "Jogar").pressed.emit()
	await quadros(2)
	assert_eq("jogar abre a selecao", p.estado, Partida.Estado.ESCOLHA)
	var quadros_sel := p._interface._tela.find_children("*", "Button", true, false)
	assert_eq("um quadro por pessoa e o Voltar", quadros_sel.size(), Elenco.ORDEM.size() + Elenco.EM_BREVE.size() + 1)
	var ultimo := quadros_sel[4].get_parent().get_parent() as Control
	for i in Elenco.ORDEM.size():
		quadros_sel[i].grab_focus()
		await quadros(2)
		var paineis := p._interface._tela.find_children("*", "PanelContainer", true, false)
		assert_eq(Elenco.ORDEM[i] + " texto nao cobre os retratos", paineis[-1].get_global_rect().end.y + 10 <= ultimo.get_child(0).get_global_rect().position.y, true)
	quadros_sel[4].pressed.emit()
	assert_eq("fundo da bomba so no menu", p._interface._fundo.visible, false)
	p.tela_menu()
	assert_eq("menu tem o fundo da bomba", p._interface._fundo.visible, true)
	await esperar(Apresentacao.FIM + 0.4)
	assert_eq("voltar cancela a escolha", p.estado, Partida.Estado.MENU)
	p.tela_escolha()
	await quadros(2)
	quadros_sel = p._interface._tela.find_children("*", "Button", true, false)
	quadros_sel[4].grab_focus()
	quadros_sel[4].pressed.emit()
	await ate(func() -> bool: return p.estado == Partida.Estado.LUTA)
	assert_eq("escolha comeca a partida", [p.estado, p.equipe.protagonista().id], [Partida.Estado.LUTA, "junin"])
	p.free()
	DirAccess.remove_absolute(Config.arquivo)


func testar_loja() -> void:
	assert_eq("loja de teste separada", Loja.arquivo() != "user://loja.cfg" and "teste" in Loja.arquivo(), true)
	Loja.carregar()
	Loja.notas = 100
	assert_eq("compra desconta", [Loja.comprar("vida"), Loja.notas, Loja.nivel("vida")], [true, 70, 1])
	assert_eq("preco sobe", Loja.preco("vida"), 60)
	assert_eq("sem dinheiro nao compra", [Loja.comprar("vida"), Loja.comprar("vida"), Loja.notas, Loja.nivel("vida")], [true, false, 10, 2])
	Loja.niveis.dano = Loja.ITENS.dano.maximo
	Loja.notas = 9999
	assert_eq("maximo nao compra", [Loja.comprar("dano"), Loja.notas], [false, 9999])
	Loja.notas = 40
	Loja.salvar()
	Loja.notas = 0
	Loja.carregar()
	assert_eq("loja volta do arquivo", [Loja.notas, Loja.nivel("vida"), Loja.nivel("dano")], [40, 2, 5])

	var p := nova_partida()
	p._interface.tela_loja("ima")
	await quadros(2)
	var ler := func(nome: String) -> Array:
		return p._interface.find_children(nome, "Label", true, false).filter(func(l: Node) -> bool: return not l.is_queued_for_deletion())
	assert_eq("carteira mostra o saldo", ler.call("Saldo")[0].text, "40")
	assert_eq("cada casa mostra preco ou maximo", [ler.call("Preco*").size() >= 1, ler.call("Preco*")[1].text], [true, "MÁX"])
	var casa: Button = ler.call("Preco")[Loja.ITENS.keys().find("ima")].get_parent().get_parent()
	casa.pressed.emit()
	await ate(func() -> bool: return ler.call("Saldo")[0].text == "25")
	assert_eq("comprar baixa o numero grande", [Loja.notas, ler.call("Saldo")[0].text], [25, "25"])
	Loja.niveis.ima = 0
	Loja.notas = 40
	p.tela_menu()
	await quadros(2)
	botao(p, "Loja").pressed.emit()
	await quadros(2)
	var casas := p._interface._tela.find_children("*", "Button", true, false)
	assert_eq("casas, devolver e voltar", casas.size(), Loja.ITENS.size() + 2)
	var do_ima := Loja.ITENS.keys().find("ima")
	casas[do_ima].pressed.emit()
	assert_eq("clique compra o ima", [Loja.nivel("ima"), Loja.notas], [1, 25])
	await quadros(2)
	assert_eq("cursor fica na casa", root.gui_get_focus_owner().get_index(), do_ima)
	Loja.niveis.xp = 5
	Loja.niveis.dinheiro = 5
	p.tela_menu()
	p.comecar("iuri")
	var j := p.equipe.protagonista()
	assert_eq("loja vale na partida", [j.vida.maxima, j.vida.atual, j.stats.dano], [96, 96, 1.4])
	p.equipe.ganhar_xp(5)
	assert_eq("xp com bonus", p.equipe.xp, 7)
	p.equipe.ganhar_notas(1)
	assert_eq("fracao nao some nem inventa", [p.equipe.notas, Loja.notas], [2, 27])
	p.recrutar("bampa")
	assert_eq("recruta tambem ganha", p.equipe.membros[1].vida.maxima, roundi(Elenco.FICHAS.bampa.vida * 1.2))
	p.equipe.membros[0].restaurar(p.equipe.membros[0].retrato())
	assert_eq("partida salva nao soma de novo", j.vida.maxima, 96)
	p.free()

	# Cada casa com o seu efeito, tudo no máximo.
	for id: String in Loja.ITENS:
		Loja.niveis[id] = Loja.ITENS[id].maximo
		assert_eq("icone da loja " + id, ResourceLoader.exists("res://cartas/loja_%s.png" % id), true)
		assert_eq("texto da loja " + id, "%" in Loja.texto(id, 1).replace("% ", "").replace("%.", ""), false)
	Loja.notas = 0
	Loja.salvar()
	p = nova_partida()
	p.comecar("iuri")
	j = p.equipe.protagonista()
	assert_eq("atributos da loja", [j.stats.recarga, j.stats.alcance, j.stats.cadencia, j.stats.hab_tempo, j.stats.velocidade].map(func(x: float) -> int: return roundi(x * 100)), [85, 115, 115, 150, 115])
	j.vida.invulneravel = false
	assert_eq("banguela nao fere", [j.receber(0, Vector3.ZERO), j.vida.atual], [false, 120])
	j.receber(10, Vector3.ZERO)
	assert_eq("armadura desconta 3", j.vida.atual, 113)
	await quadros(140)
	assert_eq("vida volta sozinha", j.vida.atual, 114)
	j.vida.invulneravel = false
	j.vida.escudo = 0
	j.vida.ferir(9999)
	await quadros(3)
	assert_eq("segunda chance", [p.estado, j.vida.atual > 0, p.equipe.voltas, j.is_in_group("time"), j.collision_layer], [Partida.Estado.LUTA, true, 0, true, 2])
	p._oferecer_poder(false, func() -> void: p.estado = Partida.Estado.LUTA, "%s")
	var banida: String = p.opcoes[0].id
	p.banir_carta(0)
	assert_eq("banir tira a carta", [p.opcoes.size(), p.opcoes.any(func(x: Dictionary) -> bool: return x.id == banida), p.equipe.banimentos], [3, false, 2])
	assert_eq("banida nao volta", p.equipe.ofertas(j, false).any(func(x: Dictionary) -> bool: return x.id == banida), false)
	for i in 6:
		p.trocar_cartas()
	assert_eq("trocas da loja acabam", p._trocas, 0)
	assert_eq("salvo guarda os usos", [p._retrato().voltas, p._retrato().banidos], [0, [banida]])
	p.pular_poder()
	j.vida.invulneravel = false
	j._imune = 0.0
	j.vida.ferir(9999)
	assert_eq("segunda chance e uma so", p.morte != null, true)
	p.free()
	var gasto := Loja.gasto()
	Loja.devolver()
	assert_eq("devolver cobra a taxa", [Loja.notas, Loja.gasto(), gasto > 0], [gasto - ceili(gasto * 0.2), 0, true])
	Loja.notas = 0
	Loja.salvar()


## Tecla de verdade, segurada por quadros de tela: dois passos de física podem caber num quadro só.
## Mouse de verdade: passa pelo que estiver por cima do botão.
func mouse(b: Button, clicar: bool) -> void:
	var em := b.get_global_transform_with_canvas() * (b.size / 2.0)
	var m := InputEventMouseMotion.new()
	m.position = em
	m.relative = Vector2.ONE
	root.push_input(m, true)
	for apertado: bool in [true, false] if clicar else []:
		await process_frame
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = em
		e.pressed = apertado
		root.push_input(e, true)
	await process_frame


func apertar(tecla: Key) -> void:
	# No começo do quadro, como o teclado de verdade.
	await process_frame
	for apertada: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = tecla
		e.keycode = tecla
		e.pressed = apertada
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		for i in 3:
			await process_frame


func testar_pausa_e_salvo() -> void:
	Salvo.arquivo = "user://partida-teste.save"
	Salvo.apagar()
	var p := nova_partida()
	await quadros(2)
	assert_eq("sem salvo nao oferece continuar", p._interface._tela.find_children("*", "Button", true, false).size(), 4)
	p.comecar("dantas")
	await quadros(3)
	await apertar(KEY_ESCAPE)
	assert_eq("esc pausa a luta", [paused, p._interface._em_pausa], [true, true])
	botao(p, "Configurações").pressed.emit()
	await quadros(2)
	await apertar(KEY_ESCAPE)
	assert_eq("esc na config volta para a pausa", [paused, p._interface._na_config], [true, false])
	await apertar(KEY_ESCAPE)
	assert_eq("esc de novo continua", [paused, p._interface._em_pausa, p._interface._hud.visible], [false, false, true])
	# Luta largada no meio: o acampamento volta a dormir com quem faltava.
	p.equipe.aplicar_poder(p.equipe.membros[0], Elenco.PODERES.dantas[0])
	var perto: Posto = p.exploracao.postos[0]
	p.equipe.membros[0].imunizar(99.0)
	p.equipe.membros[0].global_position = p.sala.ajustar(perto.position + Vector3(0, 0, 8))
	await ate(func() -> bool: return perto.estado == Posto.Estado.LUTANDO)
	p.exploracao.soltos[2].aberto = true
	p.equipe.ganhar_xp(4)
	await quadros(2)
	await apertar(KEY_ESCAPE)
	var agora := p._retrato()
	botao(p, "Salvar e sair").pressed.emit()
	await quadros(2)
	assert_eq("salvar volta ao menu", [p.estado, paused], [Partida.Estado.MENU, false])
	botao(p, "Continuar").pressed.emit()
	assert_eq("salvo volta igual", p._retrato(), agora)
	assert_eq("volta no comeco, com o acampamento dormindo", [p.estado, p.exploracao.postos[0].estado, p.equipe.membros[0].global_position.distance_to(p.sala.entrada()) < 1.0,
			p.exploracao.soltos[2].aberto], [Partida.Estado.LUTA, Posto.Estado.DORMINDO, true, true])
	# Já com recruta e as três chaves: volta com a ponte aberta e sem aplicar poder duas vezes.
	p.recrutar("bampa")
	var ganho := range(11).filter(func(i: int) -> bool: return p.exploracao.postos[i].premio != "" and i > 0)[0] as int
	p.exploracao._vencer(p.exploracao.postos[ganho])
	for posto in p.exploracao.postos:
		posto.tem_chave = false
	p.exploracao.chaves = Pantanal.CHAVES
	p.exploracao._abrir_ponte()
	p.placar.dano = 77
	p.equipe.maior_sequencia = 31
	await quadros(2)
	await apertar(KEY_ESCAPE)
	agora = p._retrato()
	botao(p, "Salvar e sair").pressed.emit()
	await quadros(2)
	p.continuar_salva()
	assert_eq("ponte aberta volta igual", p._retrato(), agora)
	assert_eq("volta no acampamento vencido com o time", [p.exploracao.ponte_aberta, p.exploracao.postos[ganho].estado, p.equipe.membros.size(), p.etapa,
			p.equipe.membros[0].global_position.distance_to(p.exploracao.postos[ganho].position) < 7.0], [true, Posto.Estado.LIMPO, 2, 2, true])
	p._ao_perder()
	assert_eq("perder apaga o salvo", Salvo.ler().is_empty(), true)
	p.free()
	for lixo: PackedByteArray in [PackedByteArray(), "isto nao e um jogo salvo".to_utf8_buffer(), var_to_bytes({"versao": 1, "sala": 99}),
			var_to_bytes({"versao": 2, "semente": 1, "etapa": 1, "mapa": {}, "contadas": [], "nivel": 1, "xp": 0, "pendentes": 0, "patch": 0, "membros": [{}]})]:
		var f := FileAccess.open(Salvo.arquivo, FileAccess.WRITE)
		f.store_32(lixo.size())
		f.store_buffer(lixo)
		f.close()
		assert_eq("salvo estragado e ignorado", Salvo.ler().is_empty(), true)
	Salvo.apagar()


## Joga a partida inteira matando os inimigos direto.
func testar_partida() -> void:
	var p := nova_partida()
	assert_eq("comeca no menu", p.estado, Partida.Estado.MENU)
	p.comecar("dantas")
	var j := p.equipe.protagonista()
	assert_eq("protagonista escolhido", j.id, "dantas")
	j.imunizar(999.0)
	var e := p.exploracao
	assert_eq("comeca sem chave e com a ponte fechada", [p.objetivo(), e.ponte_aberta, p._setas.size()], ["Chaves 0 de 3", false, 0])
	await quadros(3)
	assert_eq("seta aponta para uma chave", p._setas.size(), 1)
	for posto in e.postos:
		if posto.tipo == "bando" and posto != e.postos[0]:
			continue
		j.global_position = p.sala.ajustar(posto.position + Vector3(0, 0, 25))
		await ate(func() -> bool: return not posto.vivos.is_empty(), 6.0, p)
		assert_eq("acampamento dorme ate chegar perto", [posto.estado, posto.vivos[0].is_physics_processing()], [Posto.Estado.DORMINDO, false])
		j.global_position = p.sala.ajustar(posto.position + Vector3(0, 0, 9))
		await ate(func() -> bool: return posto.estado == Posto.Estado.LUTANDO, 6.0, p)
		assert_eq("chave tem guarda", posto.elite != null, posto.tipo == "chave")
		assert_eq("so um acampamento luta", [e.ativo, e.postos.filter(func(q: Posto) -> bool: return q.estado == Posto.Estado.LUTANDO).size()], [posto, 1])
		if posto == e.postos[0]:
			var faltam := posto.restam()
			j.global_position = p.sala.ajustar(p.sala.entrada() + Vector3(22, 0, 0) * -signf(posto.position.x))
			await ate(func() -> bool: return posto.estado == Posto.Estado.DORMINDO, 6.0, p)
			assert_eq("largar o acampamento guarda o que falta", [e.ativo, posto.cota > 0, posto.restam() <= faltam], [null, true, true])
			j.global_position = p.sala.ajustar(posto.position + Vector3(0, 0, 9))
			await ate(func() -> bool: return posto.estado == Posto.Estado.LUTANDO, 6.0, p)
		var etapa := p.etapa
		await ate(func() -> bool:
			e._ate_reforco = 0.0
			for ini in posto.vivos.duplicate():
				ini.vida.ferir(99999)
			return posto.vencido(), 20.0, p)
		assert_eq("vencer sobe a etapa", [p.etapa, posto.restam()], [mini(etapa + 1, Partida.ETAPAS), 0])
		if posto.tipo == "recruta":
			await ate(func() -> bool: return p.estado == Partida.Estado.LUTA and is_instance_valid(p.carrossel), 6.0, p)
			await esperar(1.2)
			var amigo: String = p.carrossel._ids[0]
			await ate(func() -> bool:
				if is_instance_valid(p.carrossel):
					j.global_position = p.carrossel.posicao_de(amigo)
				return p.equipe.membros.size() == 2, 6.0, p)
			assert_eq("so o amigo escolhido entrou", [p.equipe.membros.size(), p.equipe.membros[-1].id, p.carrossel], [2, amigo, null])
		elif posto.premio != "":
			await ate(func() -> bool:
				j.global_position = posto.position + Vector3(0, 0, 1.5)
				return posto.estado == Posto.Estado.ABERTO, 6.0, p)
			assert_eq("bau abre", posto.estado, Posto.Estado.ABERTO)
	await ate(func() -> bool: return p.estado == Partida.Estado.LUTA, 6.0, p)
	assert_eq("tres chaves abrem a ponte", [e.chaves, e.ponte_aberta, p.objetivo()], [3, true, "Ponte aberta: siga a seta"])
	assert_eq("conta de bichos bate", p.inimigos_vivos, p.lista_inimigos().size())
	j.global_position = p.sala.boca(1) + Vector3(0, 0, -4)
	await ate(func() -> bool: return p.campeao is Chefe, 6.0, p)
	assert_eq("chefe tranca a arena", [e.no_chefe, p.sala._chegadas[0]._forma.disabled], [true, false])
	await ate(func() -> bool:
		for ini in p.lista_inimigos():
			ini.vida.ferir(99999)
		return p.estado == Partida.Estado.VITORIA, 20.0, p)
	assert_eq("vitoria", p.estado, Partida.Estado.VITORIA)
	p.tela_escolha()
	assert_eq("volta para a escolha", p.estado, Partida.Estado.ESCOLHA)
	p.free()


func testar_zoom() -> void:
	var p := nova_partida()
	var antes := Config.zoom
	var evento := InputEventMouseButton.new()
	evento.button_index = MOUSE_BUTTON_WHEEL_DOWN
	assert_eq("scroll afasta", InputMap.event_is_action(evento, "zoom_longe"), true)
	Config.zoom = 999.0
	Config.salvar()
	Config.carregar()
	assert_eq("zoom salvo respeita o limite", Config.zoom, Partida.ZOOM_LONGE)
	Config.zoom = antes
	Config.salvar()
	p.free()


func testar_destaques() -> void:
	var p := arena("iuri")
	var j := p.equipe.protagonista()
	j.imunizar(99.0)
	j.global_position = Vector3(0, 0, 9)
	p._criar_chefe()
	var c: Chefe = p.campeao
	await quadros(3)
	assert_eq("pinca tem barra de vida", c.pincas[0]._barrinha != null, true)
	assert_eq("so quem joga tem barra na cabeca", p.equipe.membros.map(func(m: Personagem) -> bool: return m._barra_vida != null), p.equipe.membros.map(func(m: Personagem) -> bool: return m.controlado))
	c._comecar_mare(j)
	assert_eq("mecanica nao para a luta", [paused, p.estado], [false, Partida.Estado.LUTA])
	p._guiar_na_mare()
	assert_eq("seta aponta para o verde", [p._setas.size(), p._setas[0].alvo.distance_to(c._concha.global_position * Vector3(1, 0, 1)) < 1.5], [1, true])
	c._largar_golpe()
	p._guiar_na_mare()
	assert_eq("sem mare, sem seta", p._setas.size(), 0)
	p.free()


func testar_cacos() -> void:
	var area := 0.0
	for mundo in Partida.MUNDOS.size():
		for caco in Cacos.cacos_de(mundo):
			for i in caco.size():
				area += caco[i].cross(caco[(i + 1) % caco.size()]) / 2.0
			assert_eq("caco do mundo %d desenha" % mundo, Geometry2D.triangulate_polygon(caco).is_empty(), false)
	# Os cantos entram como ponta de caco, então a soma cobre a foto inteira.
	assert_eq("os cacos cobrem a foto", absf(absf(area) - 1.0) < 0.001, true)
	Loja.cacos.clear()
	Loja.recuperar_caco(0)
	Loja.recuperar_caco(0)
	Loja.carregar()
	assert_eq("caco fica salvo uma vez", Loja.cacos, [0] as Array[int])
	Loja.cacos.clear()
	Loja.salvar()


func testar_morte_do_chefe() -> void:
	for id: String in Elenco.ORDEM:
		assert_eq("%s tem recado para o chefe" % id, MorteDoChefe.RECADOS.has(id), true)
	for fala: String in MorteDoChefe.RECADOS.values() + [MorteDoChefe.PEDIDO, MorteDoChefe.BOTAS_COM_BAMPA, MorteDoChefe.BOTAS_SEM_BAMPA]:
		assert_eq("fala do chefe cabe em duas linhas: " + fala, Enfeites.LETRA.get_string_size(fala, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x < (Telas.Legenda.LARGURA - 48) * 1.85, true)
	MorteDoChefe.ligada = true
	var p := nova_partida()
	p._testando = 0
	p.tela_escolha()
	p.comecar("iuri")
	await quadros(3)
	p.campeao.vida.ferir(99999)
	await ate(func() -> bool: return p.morte_do_chefe != null)
	var cena := p.morte_do_chefe
	assert_eq("chefe morre em cena, com o Bampa", [p.estado, cena._quem, p._interface._hud.visible, p.equipe.protagonista().visible], [Partida.Estado.CENA, "bampa", false, false])
	cena.avancar()
	cena.pular()
	assert_eq("clique da luta nao pula", [p.morte_do_chefe == cena, cena._tempo < MorteDoChefe.DESCULPA], [true, true])
	cena._tempo = MorteDoChefe.DESCULPA + 1.4
	cena.avancar()
	assert_eq("clique passa a fala", absf(cena._tempo - MorteDoChefe.BOTAS) < 0.1, true)
	cena._tempo = MorteDoChefe.EXPLODE - 0.01
	await ate(func() -> bool: return not cena._pivo.visible)
	assert_eq("explode em mensagens", cena._cartas.all(func(c: Node3D) -> bool: return c.visible), true)
	cena._tempo = MorteDoChefe.FIM
	await ate(func() -> bool: return p.morte_do_chefe == null)
	assert_eq("a luta volta no premio", [p._interface.sem_hud, p.equipe.protagonista().visible, p.equipe.protagonista().process_mode, p._sol.light_energy], [false, true, Node.PROCESS_MODE_INHERIT, 1.0])
	await ate(func() -> bool: return p.estado in [Partida.Estado.VITORIA, Partida.Estado.PODER])
	for i in 12:
		if p.estado == Partida.Estado.PODER:
			p.pular_poder()
			await ate(func() -> bool: return p.estado in [Partida.Estado.VITORIA, Partida.Estado.PODER])
	assert_eq("depois da cena vem o fim", p.estado, Partida.Estado.VITORIA)
	p.free()
	var camera := Camera3D.new()
	root.add_child(camera)
	for id: String in Elenco.ORDEM:
		var solo := MorteDoChefe.new(camera, id, false)
		root.add_child(solo)
		solo._tempo = MorteDoChefe.RACHA
		solo._process(0.01)
		assert_eq("%s da o ultimo golpe" % id, [solo._quem, solo._modelo._encenado], [id, true])
		solo.free()
	camera.free()
	MorteDoChefe.ligada = false


func testar_atalho_do_chefe() -> void:
	var p := nova_partida()
	Loja.liberados.assign(["iuri"])
	Loja.notas = 7
	p._interface.tela_config()
	botao(p, "Testes").pressed.emit()
	botao(p, "Testar chefe").pressed.emit()
	assert_eq("so mundo pronto abre", Partida.MUNDOS.map(func(m: String) -> bool: return not botao(p, m).disabled), [true, false, false, false, false])
	botao(p, "A Lixeira").pressed.emit()
	assert_eq("vai escolher o personagem", p.estado, Partida.Estado.ESCOLHA)
	p.comecar("iuri")
	await quadros(3)
	assert_eq("cai na luta do chefe", [p.estado, p.campeao is Chefe, p.equipe.membros.map(func(m: Personagem) -> String: return m.id)], [Partida.Estado.LUTA, true, ["iuri", "bampa"]])
	assert_eq("recruta de teste nao libera", Loja.liberados, ["iuri"] as Array[String])
	p.equipe.ganhar_notas(50)
	assert_eq("teste nao da notas", Loja.notas, 7)
	p.pausar()
	assert_eq("pausa sem salvar", botao(p, "Salvar e sair") == null, true)
	p.despausar()
	p.campeao.vida.ferir(99999)
	await ate(func() -> bool: return p.estado in [Partida.Estado.VITORIA, Partida.Estado.PODER])
	for i in 8:
		if p.estado == Partida.Estado.PODER:
			p.pular_poder()
			await ate(func() -> bool: return p.estado in [Partida.Estado.VITORIA, Partida.Estado.PODER])
	assert_eq("vencer acaba o teste", p.estado, Partida.Estado.VITORIA)
	await esperar(1.2)
	await apertar(KEY_R)
	await ate(func() -> bool: return p.estado == Partida.Estado.LUTA)
	assert_eq("repete a luta", [p.estado, p.campeao is Chefe], [Partida.Estado.LUTA, true])
	p.equipe.voltas = 0
	p._ao_perder()
	assert_eq("perder nao vai ao lobby", [p.estado, p.morte], [Partida.Estado.VITORIA, null])
	p.tela_menu()
	assert_eq("menu desliga o teste", [p._testando, p._interface.treino], [-1, false])
	p.free()
	Loja.notas = 0
	Loja.liberados.clear()
	Loja.salvar()


func testar_chefe() -> void:
	var p := arena("bampa")
	var j := p.equipe.protagonista()
	j.imunizar(99.0)
	j.global_position = Vector3(0, 0, 9)
	p._criar_chefe()
	var c: Chefe = p.campeao
	await quadros(3)
	assert_eq("duas pincas no lugar", [c.pincas.size(), c.pincas[0].is_in_group("inimigos")], [2, true])
	var antes := c.vida.atual
	c.receber(100, Vector3.ZERO)
	assert_eq("casco fechado nao deixa passar nada", antes - c.vida.atual, 0)
	for pinca: Pinca in c.pincas.duplicate():
		pinca.receber(9999, Vector3.ZERO)
	assert_eq("sem pincas ele tomba", [c.pincas.size(), c.tombado > 0.0], [0, true])
	antes = c.vida.atual
	c.receber(100, Vector3.ZERO)
	assert_eq("tombado leva mais", antes - c.vida.atual, 150)
	c.tombado = 0.0
	c._sem_pincas = 0.0
	await quadros(3)
	assert_eq("pincas crescem de novo", c.pincas.size(), 2)
	c._comecar_mare(j)
	antes = c.vida.atual
	assert_eq("na mare ninguem acerta o chefe", [c.receber(500, Vector3.ZERO), c.vida.atual, c.is_in_group("inimigos"), c.pincas[0].is_in_group("inimigos")], [false, antes, false, false])
	assert_eq("lugar verde nasce longe do chefe", c._concha.global_position.distance_to(c.global_position) >= 10.0, true)
	var tiros := p.get_tree().get_nodes_in_group("pezinhos").size()
	await quadros(30)
	assert_eq("e ele nao ataca", [c._acao, c._golpe, p.get_tree().get_nodes_in_group("pezinhos").size()], ["mare", null, tiros])
	j._imune = 0.0
	j.vida.invulneravel = false
	var vida := j.vida.atual
	j.global_position = c._concha.global_position
	c._soltar_mare()
	assert_eq("verde protege da mare", j.vida.atual, vida)
	assert_eq("depois da mare ele volta", [c.is_in_group("inimigos"), c.collision_layer], [true, 4])
	await process_frame
	c._comecar_mare(j)
	j.global_position = c._concha.global_position + Vector3(5, 0, 0)
	j.vida.atual = j.vida.maxima
	c._soltar_mare()
	assert_eq("fora do verde leva 80%", j.vida.atual, j.vida.maxima - roundi(j.vida.maxima * Chefe.DANO_MARE))
	await process_frame
	var lento := j.velocidade_para(Vector2(1, 0)).length()
	c._papo = 0.0
	c._conversar(0.01)
	assert_eq("caranguejo provoca e o Bampa treme", [j.trauma > 0.0, j.velocidade_para(Vector2(1, 0)).length() > lento * 0.8], [true, true])
	j.imunizar(99.0)
	for golpe in Chefe.GOLPES:
		c.usar(golpe, j)
		await quadros(30)
		c._largar_golpe()
	assert_eq("pezinho no chao", p.get_tree().get_nodes_in_group("pezinhos").size() > 0, true)
	c.vida.ferir(99999)
	await quadros(3)
	assert_eq("chefe morto leva o bando", p.lista_inimigos().size(), 0)
	p.free()


func testar_horda() -> void:
	var p := nova_partida()
	p.comecar("iuri")
	p.equipe.protagonista().imunizar(99.0)
	var horda: Posto = p.exploracao.postos.filter(func(q: Posto) -> bool: return q.tipo == "horda")[-1]
	p.equipe.protagonista().global_position = p.sala.ajustar(horda.position + Vector3(0, 0, 9))
	await ate(func() -> bool:
		p.exploracao._ate_reforco = 0.0
		return p.inimigos_vivos > 50, 15.0, p)
	assert_eq("horda enche e respeita o limite", p.inimigos_vivos > 50 and p.inimigos_vivos <= p.limite_de_vivos(), true)
	p._subir_de_nivel()
	p.trocar_cartas()
	await process_frame
	assert_eq("trocar so uma vez", [p.estado, botao(p, "Trocar cartas")], [Partida.Estado.PODER, null])
	var j := p.equipe.protagonista()
	j.vida.atual = 50
	p.pular_poder()
	assert_eq("pular cura e volta a luta", [j.vida.atual, p.estado, paused, j.poderes.size()], [50 + Partida.CURA_DE_PULAR, Partida.Estado.LUTA, false, 0])
	p.free()


## Todo texto do jogo precisa existir na letra de pixel, e as três cores de carta andam juntas.
func testar_letra_e_classes() -> void:
	var faltam := {}
	for arquivo in DirAccess.get_files_at("res://scripts"):
		if arquivo.ends_with(".gd") and arquivo not in ["tinta.gd"]:
			var achar := RegEx.create_from_string("\"([^\"\\n]*)\"")
			for linha in FileAccess.get_file_as_string("res://scripts/" + arquivo).split("\n"):
				if linha.strip_edges().begins_with("#"):
					continue
				for m in achar.search_all(linha):
					for c in m.get_string(1).replace("\\", "").replace("_", "").replace("#", ""):
						if not Enfeites.LETRA.has_char(c.unicode_at(0)):
							faltam[c] = arquivo
	assert_eq("letra tem tudo", faltam, {})
	var conta := {"defesa": 0, "fisico": 0, "magico": 0}
	for id: String in Elenco.PODERES:
		for poder: Dictionary in Elenco.PODERES[id]:
			conta[poder.classe] += 1
	assert_eq("cartas equilibradas %s" % conta, conta.fisico >= conta.magico and conta.values().min() >= conta.fisico * 0.8, true)


func testar_derrota() -> void:
	var p := nova_partida()
	p.comecar("bampa")
	await esperar(1.2)
	var j := p.equipe.protagonista()
	j.iniciar_dash(Vector3.RIGHT)
	j.vida.invulneravel = false
	j.vida.ferir(9999)
	assert_eq("derrota", p.morte != null, true)
	p.tela_escolha()
	p.comecar("iuri")
	await esperar(0.2)
	assert_eq("recomeca limpo", [p.equipe.membros.size(), p.equipe.protagonista().vida.atual, p.etapa, p.exploracao.chaves], [1, 80, 1, 0])
	p.free()
