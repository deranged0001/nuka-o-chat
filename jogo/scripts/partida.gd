class_name Partida
extends Node3D

enum Estado { MENU, ESCOLHA, LUTA, PREMIO, PODER, VITORIA, CENA, REFUGIO, FIM }

const ETAPAS := 6
const MUNDOS: Array[String] = ["A Lixeira", "O Descampado", "Bomba no B", "Rota do Meio", "Mundo Quadrado"]
const CHEFES_PRONTOS := 1
## Quem chega ao chefe pegando quase tudo no caminho: contas de XP e prêmios das salas, não medição.
const NIVEL_NO_CHEFE := 6
const CARTAS_NO_CHEFE := 9
const ZOOM_PERTO := 11.0
const ZOOM_LONGE := 28.0
const PASSO_ZOOM := 1.5
const ANGULO_CAMERA := 55.0
const CURA_DO_PREMIO := 40
const CURA_DE_PULAR := 15
const CHANCE_MARMITA := 0.025
const XP_DO_CAMPEAO := 20
const CHANCE_NOTA := 0.12
const NOTAS_DO_CAMPEAO := 10
const NOTAS_DO_CHEFE := 50
## O começo é duro de propósito: a loja é o que vira o jogo.
const VIDA_BASE := 1.9
## Cada grau do mapa multiplica: as cartas também somam em cima umas das outras.
const VIDA_POR_GRAU := 1.2
const PRESSA_POR_GRAU := 0.05
## Bicho maior, mais duro e com mais XP. Fica comum conforme a pessoa avança.
const CHANCE_CASCUDO := 0.035
const XP_DO_CASCUDO := 4
const DANO_DA_BOMBA := 90
const DANO_BASE := 1.4
const NUMEROS_NA_TELA := 40

var estado := Estado.MENU
var equipe: Equipe
var sala: Sala
var etapa := 0
var inimigos_vivos := 0
## Bichos que o chefe ainda vai chamar.
var a_nascer := 0
var campeao: Inimigo
var abatidos := 0
## Números da partida para a tela do fim.
var placar := {}
var _vida_antes := 0
## Primeira visita ao lobby: os portais só abrem depois da primeira compra.
var _falta_comprar := false
var tempo := 0.0
var carrossel: Carrossel
var opcoes: Array[Dictionary] = []

var _mundo := Node3D.new()
var _camera := Camera3D.new()
var _interface := Interface.new()
var _sons := Node.new()
var _trilha := Trilha.new()
var _tremor := 0.0
var _espera := 0.0
var _tempo_fim := 0.0
var exploracao: Exploracao
var _semente := 0
## Conversas da jornada que já aconteceram.
var _contadas: Array[int] = []
var _dono_poder: Personagem
var _depois_do_poder := Callable()
## Mundo da luta de teste. -1 na partida normal.
var _testando := -1
var _exposto: Modelo
var _vitrine: Vitrine
var _apresentacao: Apresentacao
var _sol := DirectionalLight3D.new()
var refugio: Refugio
var morte: Morte
var morte_do_chefe: MorteDoChefe
var _agua: MeshInstance3D
## Só fala de novo com quem se afastou do balcão.
var _no_balcao := false
var _titulo_poder := ""
var _so_melhorar := false
var _trocas := 0
var _ate_nascer := 0.0
## O próximo trecho está aberto e com inimigos, mas quem joga ainda não chegou nele.
var _fim_do_congelar := 0
var _numeros := 0
var _setas: Array[Dictionary] = []
## Como estava ao entrar na sala: é para onde volta quem salva no meio da luta.
## Esta partida é a que está no arquivo, então o fim dela apaga o arquivo.
var _esta_salva := false


func _ready() -> void:
	Controles.registrar()
	_sons.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_sons)
	Som.iniciar(_sons)
	add_child(_trilha)
	Config.carregar()
	Loja.carregar()
	_ambiente()
	add_child(_interface)
	_interface.personagem_focado.connect(_ao_focar)
	_interface.personagem_escolhido.connect(_ao_escolher)
	_interface.jogar.connect(jogar)
	_interface.rever_abertura.connect(abertura)
	_interface.rever_morte.connect(rever_morte)
	_interface.testar_chefe.connect(func(mundo: int) -> void:
		_testando = mundo
		tela_escolha())
	_interface.poder_escolhido.connect(escolher_poder)
	_interface.trocar_cartas.connect(trocar_cartas)
	_interface.pular_poder.connect(pular_poder)
	_interface.banir_carta.connect(banir_carta)
	_interface.continuar_salva.connect(continuar_salva)
	_interface.continuar.connect(despausar)
	_interface.salvar_e_sair.connect(salvar_e_sair)
	_interface.sair_sem_salvar.connect(tela_menu)
	_interface.voltar_ao_menu.connect(tela_menu)
	_interface.ir_ao_lobby.connect(ir_ao_refugio)
	_interface.entrada_acabou.connect(func() -> void: get_tree().paused = false)
	_camera.fov = 50
	add_child(_camera)
	Tinta.na_camera(_camera)
	_camera.make_current()
	tela_menu()


func _exit_tree() -> void:
	Loja.salvar()
	Engine.time_scale = 1.0
	get_tree().paused = false


func tela_menu() -> void:
	_testando = -1
	Loja.salvar()
	_montar_palco()
	estado = Estado.MENU
	_interface.tela_menu()
	_interface.clarear()


## Quem nunca escolheu ninguém vê a abertura antes.
func jogar() -> void:
	if not Loja.liberados.is_empty() or not Novela.ligada:
		tela_escolha()
		return
	abertura()


## A noite da nuke e as telas, até a seleção. Também é o "Rever abertura" dos ajustes.
func abertura() -> void:
	_novo_mundo()
	estado = Estado.CENA
	_interface.sem_hud = true
	_interface.limpar_tela()
	_interface.clarear()
	_sol.light_energy = 0.12
	var a := Abertura.new(_camera)
	a.acabou.connect(func() -> void:
		_novo_mundo()
		_interface.sem_hud = true
		_interface.clarear()
		_sol.light_energy = 0.12
		var telas := Telas.new(_camera)
		telas.acabou.connect(_chegar_na_escolha)
		_mundo.add_child(telas))
	_mundo.add_child(a)


## Toda morte é filmada. A primeira segue direto para o lobby, sem pular; as outras param na tela de números.
func filmar_morte(primeira := not Loja.ensinou) -> void:
	estado = Estado.CENA
	equipe.sequencia = 0
	_interface.sem_hud = true
	_interface.limpar_tela()
	_sol.light_energy = 0.45
	var p := equipe.protagonista()
	for no in _mundo.get_children():
		if no is Node3D and no != p and no != sala:
			no.process_mode = Node.PROCESS_MODE_DISABLED
			# Os bichos de longe ficam parados olhando. Os de perto tapariam a câmera.
			no.visible = no.is_in_group("inimigos") and no.global_position.distance_to(p.global_position) > 6.5
	_tirar_setas()
	morte = Morte.new(_camera, p, sala, primeira and not Loja.ensinou)
	morte.acabou.connect(ir_ao_refugio.bind(true) if primeira else _mostrar_fim)
	_mundo.add_child(morte)


func _mostrar_fim() -> void:
	morte.queue_free()
	morte = null
	equipe.protagonista().hide()
	estado = Estado.FIM
	_interface.clarear(Color(0.85, 0.97, 1.0))
	_interface.tela_fim(self)


## Todo chefe morre em cena. A luta espera escondida e volta no prêmio.
func filmar_chefe() -> void:
	if estado != Estado.PREMIO or not MorteDoChefe.ligada:
		return
	estado = Estado.CENA
	Engine.time_scale = 1.0
	_interface.sem_hud = true
	_interface.limpar_tela()
	_sol.light_energy = 0.8
	_tirar_setas()
	var guardados: Array[Array] = []
	for no: Node in _mundo.get_children() + sala.entulho:
		if no is Node3D and no != sala:
			guardados.append([no, no.visible, no.process_mode])
			no.hide()
			no.process_mode = Node.PROCESS_MODE_DISABLED
	morte_do_chefe = MorteDoChefe.new(_camera, equipe.protagonista().id, equipe.membros.any(func(m: Personagem) -> bool: return m.id == "bampa"), maxi(0, _testando))
	# No meio da clareira nenhuma árvore tapa a câmera.
	morte_do_chefe.position = sala.centro()
	morte_do_chefe.acabou.connect(func() -> void:
		morte_do_chefe.queue_free()
		morte_do_chefe = null
		for g in guardados:
			if is_instance_valid(g[0]):
				g[0].visible = g[1]
				g[0].process_mode = g[2]
		_interface.sem_hud = false
		_interface.limpar_tela()
		_sol.light_energy = 1.0
		estado = Estado.PREMIO
		_camera.rotation_degrees = Vector3(-ANGULO_CAMERA, 0, 0)
		_camera.position = _alvo_camera())
	_mundo.add_child(morte_do_chefe)


## Mostra a morte e o lobby de novo, com alguém já liberado. É o "Rever morte" dos ajustes.
func rever_morte() -> void:
	_nova_equipe()
	sala = Sala.new(5, 1)
	_mundo.add_child(sala)
	equipe.sala = sala
	_adicionar(Loja.liberados.pick_random(), true)
	_camera.rotation_degrees = Vector3(-ANGULO_CAMERA, 0, 0)
	_camera.position = _alvo_camera()
	filmar_morte(true)
	_interface.clarear()


## Volta de quem morreu, num lobby entre as partidas. A primeira vez é encenada e ensina a loja.
func ir_ao_refugio(primeira := false) -> void:
	var id := equipe.protagonista().id
	_nova_equipe()
	_falta_comprar = primeira and not Loja.ensinou
	estado = Estado.CENA
	_interface.sem_hud = true
	_interface.limpar_tela()
	_sol.light_energy = 0.4
	_agua.hide()
	sala = Lobby.new()
	_mundo.add_child(sala)
	equipe.sala = sala
	_adicionar(id, true)
	refugio = Refugio.new()
	_mundo.add_child(refugio)
	refugio.montar(sala)
	var p := equipe.protagonista()
	p.position = Refugio.INICIO
	refugio.chegou.connect(func() -> void:
		estado = Estado.REFUGIO
		_por_seta(Color("ffb45a"), Refugio.BALCAO)
		if not primeira:
			refugio.dizer(Refugio.BOAS_VINDAS.pick_random())
		_abrir_saida())
	refugio.falou_dos_portais.connect(_abrir_saida)
	refugio.encenar(_camera, p, primeira, _falta_comprar)
	_interface.clarear(Color(0.85, 0.97, 1.0))


func _abrir_saida() -> void:
	if sala.portas:
		return
	sala.abrir_portas(["partir", "partir"] as Array[String])
	# Quem ainda não comprou nada só vê as setas até o mercador.
	if not _falta_comprar:
		_apontar_portais()


func _apontar_portais() -> void:
	for porta in sala.portas:
		_por_seta(Sala.PREMIOS.partir.cor, porta.pos)


func _falar_no_balcao() -> void:
	_no_balcao = true
	refugio.fechar_trilha()
	if Loja.ensinou:
		_abrir_loja("As notas que você junta ficam com você quando cai.")
		return
	_cena(Novela.do_mercador(equipe.protagonista().id), func() -> void:
		Loja.ensinar()
		refugio.dizer("Volte sempre. Você vai voltar.")
		_abrir_loja("Compre uma melhoria. Ela vale para sempre."), _falta_comprar)


func _abrir_loja(recado: String) -> void:
	get_tree().paused = true
	_interface.saida_da_loja = func() -> void:
		_interface.limpar_tela()
		get_tree().paused = false
		if not _falta_comprar:
			return
		if Loja.gasto() > 0:
			_falta_comprar = false
			_apontar_portais()
		else:
			refugio.dizer("Sem comprar nada, você cai de novo.")
			refugio._abrir_trilha()
	_interface.tela_loja("vida", recado)


func tela_escolha() -> void:
	_novo_mundo()
	_exposto = null
	_vitrine = Vitrine.new()
	_mundo.add_child(_vitrine)
	estado = Estado.ESCOLHA
	_camera.rotation_degrees = Vector3(-3, 0, 0)
	_camera.position = Vector3(0, 0.95, 4.1)
	_interface.tela_escolha()
	_interface.clarear()


## Vem da cutscene: a câmera sai de dentro da tela, recua até o lugar, e só então entram boneco e ficha.
func _chegar_na_escolha() -> void:
	tela_escolha()
	var chiado := Chiado.new(1.0)
	_mundo.add_child(chiado)
	chiado.ir(0.0, 0.7, 0.1)
	_interface.surgir(1.0)
	var fim := _camera.position
	_camera.position = Vector3(-1.2, 2.0, -4.6)
	_exposto.hide()
	_mundo.create_tween().tween_property(_camera, "position", fim, 1.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _montar_palco() -> void:
	_novo_mundo()
	_mundo.add_child(Sala.new(5, 1))
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.85, 0.65)
	luz.light_energy = 1.2
	luz.omni_range = 14.0
	luz.position = Vector3(0, 5, 6)
	_mundo.add_child(luz)


func comecar(id: String) -> void:
	if estado not in [Estado.MENU, Estado.ESCOLHA]:
		return
	if _testando >= 0:
		lutar_com_chefe(id)
		return
	Loja.liberar(id)
	_nova_equipe()
	_adicionar(id, true)
	entrar_no_mapa(Pantanal.new(_nova_semente()))
	_comecar_jornada()


## Direto na última clareira, com um recruta e poderes sorteados. Nada é salvo.
## shortcut: todo mundo cai no caranguejo, trocar quando houver o segundo chefe.
func lutar_com_chefe(id: String) -> void:
	_nova_equipe()
	equipe.treino = true
	_interface.treino = true
	_adicionar(id, true)
	_adicionar("bampa" if id != "bampa" else "iuri", false)
	equipe.nivel = NIVEL_NO_CHEFE
	for i in CARTAS_NO_CHEFE:
		var dono: Personagem = equipe.membros.pick_random()
		equipe.aplicar_poder(dono, equipe.ofertas(dono, false)[0])
	for m in equipe.membros:
		m.vida.curar(m.vida.maxima)
	entrar_no_mapa(Pantanal.new(_nova_semente()))
	etapa = ETAPAS
	equipe.etapa = etapa
	sala.ir_ao_fim()
	for i in equipe.membros.size():
		equipe.membros[i].global_position = sala.boca(1) + Vector3(1.6 * i, 0, -3.0)
	_camera.position = _alvo_camera()
	exploracao.no_chefe = true
	entrar_na_arena()


## A ponte tranca atrás do time e a luta final começa.
func entrar_na_arena() -> void:
	_tirar_setas()
	for ini in lista_inimigos():
		sumir(ini)
	for posto in exploracao.postos:
		posto.vivos.clear()
		posto.elite = null
	exploracao.ativo = null
	sala.fechar_atras()
	for m in equipe.membros:
		m.global_position = sala.ajustar(m.global_position)
	a_nascer = 40
	_criar_chefe()
	_nascer(16)
	_interface.avisar("%s chegou!" % Inimigo.NOMES[campeao.tipo])
	Som.tocar("habilidade")
	_conversar(6, _apresentar_chefe)


func _apresentar_chefe() -> void:
	_cena(Novela.do_chefe(equipe.protagonista().id, equipe.membros.any(func(m: Personagem) -> bool: return m.id == "bampa")), func() -> void: pass)


func _fim_do_teste(titulo: String) -> void:
	estado = Estado.VITORIA
	Engine.time_scale = 1.0
	_interface.tela_mensagem(titulo, "%s  -  %d abates\nAtaque ou R para lutar de novo. Esc para escolher outro chefe." % [Visor.relogio(tempo), abatidos])


func _avisar_controles() -> void:
	var ficha := equipe.protagonista().ficha
	var ataque: String = ficha.resumo + (" Segure o clique: " + ficha.segurar if ficha.has("segurar") else "")
	_interface.avisar("%s\nBotão direito, %s: %s\nR, %s: %s" % [ataque, ficha.habilidade, ficha.texto_habilidade, ficha.ult, ficha.texto_ult], 10.0)


func _nova_equipe() -> void:
	_novo_mundo()
	_interface.limpar_tela()
	equipe = Equipe.new()
	_mundo.add_child(equipe)
	equipe.patch.connect(func(texto: String) -> void: _interface.avisar(texto, 5.0))
	equipe.subiu_degrau.connect(func(degrau: int) -> void: _ao_subir_degrau.call_deferred(degrau))


func pausar() -> void:
	if estado not in [Estado.LUTA, Estado.PREMIO, Estado.REFUGIO]:
		return
	get_tree().paused = true
	_interface.tela_pausa()


func despausar() -> void:
	_interface.fechar_pausa()
	get_tree().paused = false


func salvar_e_sair() -> void:
	if Salvo.gravar(_retrato()):
		tela_menu()
	else:
		_interface.avisar_falha_ao_salvar()


func continuar_salva() -> void:
	var d := Salvo.ler()
	if estado != Estado.MENU or d.is_empty():
		return
	_nova_equipe()
	for m: Dictionary in d.membros:
		_adicionar(m.id, equipe.membros.is_empty())
		Loja.liberar(m.id)
	# Depois de todos entrarem: os números salvos já incluem os poderes de time.
	for i in equipe.membros.size():
		equipe.membros[i].restaurar(d.membros[i])
	equipe.nivel = maxi(1, d.nivel)
	equipe.xp = d.xp
	equipe.niveis_pendentes = d.pendentes
	equipe._versao = d.patch
	tempo = float(d.get("tempo", 0.0))
	abatidos = int(d.get("abatidos", 0))
	for chave: String in d.get("placar", {}):
		placar[chave] = int(d.placar[chave])
	equipe.maior_sequencia = int(d.get("combo", 0))
	_vida_antes = equipe.protagonista().vida.atual
	equipe.notas = int(d.get("notas", 0))
	equipe.voltas = int(d.get("voltas", 0))
	equipe.banimentos = int(d.get("banimentos", 0))
	equipe.banidos = d.get("banidos", [])
	_contadas.assign(d.contadas)
	_semente = d.semente
	entrar_no_mapa(Pantanal.new(_semente))
	etapa = d.etapa
	equipe.etapa = etapa
	exploracao.restaurar(d.mapa)
	_por_time_em(exploracao.seguro)
	for posto in exploracao.postos:
		if posto.tipo == "recruta" and posto.estado == Posto.Estado.LIMPO:
			_por_carrossel(posto)
	_esta_salva = true


func _retrato() -> Dictionary:
	return {"semente": _semente, "etapa": etapa, "mapa": exploracao.retrato(), "contadas": _contadas.duplicate(), "nivel": equipe.nivel, "xp": equipe.xp,
		"pendentes": equipe.niveis_pendentes, "patch": equipe._versao, "tempo": tempo, "abatidos": abatidos, "notas": equipe.notas,
		"placar": placar.duplicate(), "combo": equipe.maior_sequencia,
		"voltas": equipe.voltas, "banimentos": equipe.banimentos, "banidos": equipe.banidos.duplicate(),
		"membros": equipe.membros.map(func(m: Personagem) -> Dictionary: return m.retrato())}


func _acabou() -> void:
	Loja.salvar()
	if _esta_salva:
		Salvo.apagar()


func _nova_semente() -> int:
	_semente = randi()
	return _semente


## Troca o chão e põe o time no começo. Só o Pantanal aberto tem exploração.
func entrar_no_mapa(novo: Sala) -> void:
	Loja.salvar()
	_setas.clear()
	if sala:
		sala.queue_free()
	if exploracao:
		exploracao.queue_free()
		exploracao = null
	for no in get_tree().get_nodes_in_group("projeteis") + get_tree().get_nodes_in_group("coletas"):
		no.queue_free()
	sala = novo
	_mundo.add_child(sala)
	equipe.sala = sala
	etapa = 1
	equipe.etapa = 1
	if sala is Pantanal:
		exploracao = Exploracao.new(self, sala)
		_mundo.add_child(exploracao)
	_camera.rotation_degrees = Vector3(-ANGULO_CAMERA, 0, 0)
	_por_time_em(sala.entrada())
	_interface.clarear()
	estado = Estado.LUTA
	a_nascer = 0


func _por_time_em(pos: Vector3) -> void:
	for i in equipe.membros.size():
		equipe.membros[i].interromper()
		equipe.membros[i].global_position = pos + Vector3(1.6 * i, 0, 0.6 * i)
	_camera.position = _alvo_camera()


func _comecar_jornada() -> void:
	_conversar(1, func() -> void:
		equipe.ao_entrar_na_sala()
		_avisar_controles())


## Cada conversa da jornada acontece uma vez só.
func _conversar(numero: int, depois: Callable) -> void:
	if numero in _contadas:
		depois.call()
		return
	var falas := Novela.da_jornada(numero, equipe.protagonista().id, _id_do_recruta())
	if falas:
		_contadas.append(numero)
	_cena(falas, depois)


func avisar(texto: String) -> void:
	_interface.avisar(texto)


func pegou_chave(pos: Vector3, quantas: int) -> void:
	var no := Node3D.new()
	no.position = pos + Vector3(0, 1.2, 0)
	_mundo.add_child(no)
	Posto.chave(no, 1.3)
	var voo := no.create_tween().set_parallel()
	voo.tween_property(no, "position:y", 4.6, 1.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	voo.tween_property(no, "rotation:y", TAU * 2.0, 1.6)
	voo.chain().tween_property(no, "scale", Vector3.ONE * 0.01, 0.25)
	voo.chain().tween_callback(no.queue_free)
	Som.tocar("recruta")
	_interface.avisar("Chave %d de %d!" % [quantas, Pantanal.CHAVES], 4.0)


func abriu_a_ponte() -> void:
	Som.tocar("porta")
	_interface.avisar("As três chaves abriram a ponte do norte. O dono do acampamento espera lá.", 6.0)


func apontar_para(alvo: Variant, cor: Color) -> void:
	_tirar_setas()
	if alvo != null:
		_por_seta(cor, alvo)


func venceu_acampamento(posto: Posto) -> void:
	campeao = null
	etapa = mini(etapa + 1, ETAPAS)
	equipe.etapa = etapa
	equipe.ao_limpar_sala()
	equipe.ao_entrar_na_sala()
	# Ninguém volta para buscar o que ficou para trás.
	for c: Coleta in get_tree().get_nodes_in_group("coletas"):
		c.puxada = true
	Som.tocar("vitoria")
	_interface.avisar("Acampamento vencido!" + (" Abra o baú." if posto.premio != "" else ""), 4.0)
	Loja.salvar()
	if posto.tipo == "recruta":
		_conversar(3, _por_carrossel.bind(posto))
		return
	for numero: int in [2, 4, 5]:
		if numero not in _contadas and (numero == 2 or _id_do_recruta() != ""):
			_conversar(numero, func() -> void: pass)
			return


func _id_do_recruta() -> String:
	return equipe.membros[1].id if equipe.membros.size() > 1 else ""


## Para a luta e mostra a conversa. O que vem depois roda quando ela acaba ou é pulada.
func _cena(falas: Array, depois: Callable, obrigatoria := false) -> void:
	if not Novela.ligada or falas.is_empty():
		depois.call()
		return
	get_tree().paused = true
	_interface.novela(falas, equipe.protagonista().id if equipe else "", _depois_da_cena.bind(depois), obrigatoria)


func _depois_da_cena(efeito: String, depois: Callable) -> void:
	get_tree().paused = false
	depois.call()
	match efeito:
		"vida":
			equipe.protagonista().vida.curar(25)
		"ult":
			equipe.protagonista().carregar_ult(400)
		"xp":
			equipe.ganhar_xp(35)
	if efeito != "" and etapa > 1:
		_interface.avisar("Boa resposta: " + Novela.EFEITOS[efeito])


func limite_de_vivos() -> int:
	return 24 if is_instance_valid(campeao) and campeao is Chefe else Exploracao.TETO


## Bichos que o chefe chama, dentro da arena.
func _nascer(quantos: int) -> void:
	for i in mini(mini(quantos, a_nascer), limite_de_vivos() - inimigos_vivos):
		a_nascer -= 1
		nascer(sala.ponto_livre(equipe.protagonista().global_position, 9.0, sala.trechos.size() - 1), ETAPAS)


func nascer(pos: Vector3, nivel: int) -> Inimigo:
	var ini := criar_inimigo(_sortear_tipo(nivel), pos, false, nivel)
	if randf() < chance_de_cascudo(nivel):
		ini.engrossar()
	return ini


## Tira do mapa sem contar como abate.
func sumir(ini: Inimigo) -> void:
	inimigos_vivos -= 1
	ini.queue_free()


## O lugar manda na força, e quem já venceu muita coisa encontra bicho mais forte em todo canto.
func forca(nivel: int) -> int:
	return clampi(maxi(nivel, etapa - 1), 1, ETAPAS)


func criar_inimigo(tipo: String, pos: Vector3, eh_campeao := false, nivel := 1) -> Inimigo:
	var grau := forca(nivel)
	var vida := vida_do_grau(grau) * (1.0 + Loja.bonus("maldicao"))
	var banguela := not eh_campeao and randf() < Loja.bonus("banguela")
	var ini := Inimigo.new(tipo, vida, eh_campeao, 0.0 if banguela else DANO_BASE + 0.06 * (grau - 1))
	ini.apressar(1.0 + PRESSA_POR_GRAU * (grau - 1))
	return _por_inimigo(ini, pos)


static func vida_do_grau(numero: int) -> float:
	return VIDA_BASE * pow(VIDA_POR_GRAU, maxi(0, numero - 1))


## O primeiro acampamento do jogo vem sem nenhum.
func chance_de_cascudo(nivel: int) -> float:
	return 0.0 if etapa == 1 and nivel == 1 else CHANCE_CASCUDO * forca(nivel)


func _criar_chefe() -> void:
	var chefe := Chefe.new(DANO_BASE)
	campeao = chefe
	chefe.abalou.connect(func(forca: float) -> void: _tremor = maxf(_tremor, forca))
	chefe.chamou.connect(func(quantos: int) -> void: a_nascer += quantos)
	_por_inimigo(chefe, sala.centro())


## Na maré, uma seta verde sai do personagem para o lugar seguro.
func _guiar_na_mare() -> void:
	var chefe: Chefe = campeao as Chefe if is_instance_valid(campeao) else null
	if chefe == null:
		_apontar_setas()
		return
	var tem := chefe.na_mare() and is_instance_valid(chefe._concha)
	if tem and _setas.is_empty():
		_por_seta(Color("58e08a"), chefe._concha.global_position)
		_setas[-1].no.scale = Vector3.ONE * 1.8
	elif not tem and not _setas.is_empty():
		_tirar_setas()
	_apontar_setas()


func _por_inimigo(ini: Inimigo, pos: Vector3) -> Inimigo:
	ini.levou.connect(_ao_levar)
	ini.equipe = equipe
	ini.position = pos
	_mundo.add_child(ini)
	inimigos_vivos += 1
	ini.vida.morreu.connect(_ao_matar.bind(ini))
	return ini


func lista_inimigos() -> Array[Inimigo]:
	var lista: Array[Inimigo] = []
	for no in _mundo.get_children():
		if no is Inimigo and not no.is_queued_for_deletion():
			lista.append(no)
	return lista


func escolher_poder(indice: int) -> void:
	if estado != Estado.PODER:
		return
	var texto := _dono_poder.texto_poder(opcoes[indice])
	equipe.aplicar_poder(_dono_poder, opcoes[indice])
	_fechar_poder("%s: %s" % [opcoes[indice].nome, texto])


func pular_poder() -> void:
	if estado != Estado.PODER:
		return
	equipe.protagonista().vida.curar(CURA_DE_PULAR)
	_fechar_poder("+%d de vida" % CURA_DE_PULAR)


## Sorteia de novo, talvez de outra pessoa do time. Uma vez por oferta, mais as da loja.
func trocar_cartas() -> void:
	if estado == Estado.PODER and _trocas > 0:
		_trocas -= 1
		_oferecer_poder(_so_melhorar, _depois_do_poder, _titulo_poder, false)


## Tira a carta da partida e põe outra da mesma pessoa no lugar, se houver.
func banir_carta(indice: int) -> void:
	if estado != Estado.PODER or equipe.banimentos <= 0:
		return
	equipe.banimentos -= 1
	equipe.banidos.append(opcoes[indice].id)
	opcoes.remove_at(indice)
	for poder in equipe.ofertas(_dono_poder, _so_melhorar):
		if poder not in opcoes:
			opcoes.insert(indice, poder)
			break
	Som.tocar("dano")
	_mostrar_cartas()


func _mostrar_cartas() -> void:
	_interface.tela_poderes(_titulo_poder % _dono_poder.ficha.nome, _dono_poder, opcoes, _trocas, equipe.banimentos)


func _fechar_poder(texto: String) -> void:
	_interface.limpar_tela()
	_interface.avisar(texto)
	Som.tocar("poder")
	get_tree().paused = false
	_depois_do_poder.call()


## Solta a ult no ponto, ou onde a pessoa mira.
## A entrada na tela é só de quem está jogando, e sem a automática.
func soltar_ult(indice: int, ponto := Vector3.INF) -> bool:
	if estado != Estado.LUTA or indice >= equipe.membros.size():
		return false
	var m := equipe.membros[indice]
	if ponto == Vector3.INF:
		ponto = equipe.protagonista().ponto_mirado()
	if not m.usar_ult(sala.ajustar(m.alvo_da_ult(ponto))):
		return false
	placar.ults += 1
	if m.controlado and not Config.ult_automatica:
		get_tree().paused = true
		_interface.entrada_da_ult(m)
	return true


## Recrutados soltam assim que carregam, no maior bolo de inimigos perto. Quem joga, só se ligar a automática.
func ults_automaticas() -> void:
	for i in equipe.membros.size():
		var m := equipe.membros[i]
		if m.pode_ult() and (not m.controlado or Config.ult_automatica):
			var ponto := _maior_bolo()
			if ponto != Vector3.INF:
				soltar_ult(i, ponto)


func _maior_bolo() -> Vector3:
	var melhor := Vector3.INF
	var mais := 0
	var perto := lista_inimigos().filter(func(x: Inimigo) -> bool:
		return x.global_position.distance_to(equipe.protagonista().global_position) < 14.0)
	for ini: Inimigo in perto:
		var n := 6 if ini == campeao else 0
		for outro: Inimigo in perto:
			if outro.global_position.distance_to(ini.global_position) < 4.5:
				n += 1
		if n > mais:
			mais = n
			melhor = ini.global_position
	return melhor


func _ao_cair_ult(quem: Personagem) -> void:
	# Segura o congelamento por acerto: a câmera lenta daqui já faz esse papel.
	_fim_do_congelar = Time.get_ticks_msec() + 600
	if not quem.controlado or Config.ult_automatica:
		_tremor = maxf(_tremor, 0.4)
		return
	_tremor = 0.75
	_interface.piscar_tela(quem.ficha.cor)
	_camera.fov = 42
	_camera.create_tween().set_ignore_time_scale().tween_property(_camera, "fov", 50.0, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	Engine.time_scale = 0.2
	get_tree().create_timer(0.35, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)


func recrutar(id: String) -> void:
	if is_instance_valid(carrossel):
		carrossel.queue_free()
		carrossel = null
	for posto in exploracao.postos if exploracao else [] as Array[Posto]:
		if posto.tipo == "recruta":
			posto.mudar(Posto.Estado.ABERTO)
	var estreia := Loja.liberar(id)
	var novo := _adicionar(id, false)
	novo.global_position = equipe.protagonista().global_position + Vector3(1.4, 0, 0.6)
	novo.falar_qualquer()
	Som.tocar("recruta")
	_interface.avisar("Mensagem recuperada: %s entrou no time e solta a ult sem você mandar.%s" % [novo.ficha.nome,
		"\nPersonagem liberado! Já dá para começar uma partida com %s." % novo.ficha.nome if estreia else ""], 7.0)
	_cena(Novela.da_chegada(equipe.protagonista().id, id), func() -> void: pass)


func _process(delta: float) -> void:
	_tremor = maxf(0.0, _tremor - delta * 1.8)
	_camera.h_offset = randf_range(-_tremor, _tremor)
	_camera.v_offset = randf_range(-_tremor, _tremor)
	if estado in [Estado.MENU, Estado.ESCOLHA]:
		if Input.is_action_just_pressed("ui_cancel"):
			if is_instance_valid(_apresentacao):
				_apresentacao.pular()
			elif estado == Estado.ESCOLHA:
				tela_menu()
			else:
				_interface.tela_menu()
		return
	if estado == Estado.FIM:
		return
	if estado == Estado.CENA:
		if Input.is_action_just_pressed("pausa"):
			if refugio:
				refugio.pular()
			elif morte and morte.pode_pular():
				morte.pular()
			elif morte_do_chefe:
				morte_do_chefe.pular()
		return
	if Input.is_action_just_pressed("pausa"):
		pausar()
	var ritmo := 7.0
	if estado == Estado.REFUGIO:
		# Sai do ombro e sobe para a vista de cima.
		var de_cima := Quaternion(Vector3.RIGHT, -deg_to_rad(ANGULO_CAMERA))
		if _camera.quaternion.angle_to(de_cima) > 0.02:
			ritmo = 3.5
		_camera.quaternion = _camera.quaternion.slerp(de_cima, 1.0 - exp(-3.5 * delta))
	_camera.position = _camera.position.lerp(_alvo_camera(), 1.0 - exp(-ritmo * delta))
	if estado != Estado.REFUGIO:
		_interface.atualizar(self)
	var roda := int(Input.is_action_just_pressed("zoom_longe")) - int(Input.is_action_just_pressed("zoom_perto"))
	if roda != 0:
		Config.zoom = clampf(Config.zoom + roda * PASSO_ZOOM, ZOOM_PERTO, ZOOM_LONGE)
		Config.salvar()
	if Input.is_action_just_pressed("ult"):
		soltar_ult(0)
	if Input.is_action_just_pressed("ult_auto"):
		Config.ult_automatica = not Config.ult_automatica
		Config.salvar()
		Som.tocar("botao")
	if estado == Estado.LUTA:
		ults_automaticas()

	equipe.em_luta = estado == Estado.LUTA
	equipe.segurar_sequencia = equipe.em_luta and ((is_instance_valid(campeao) and campeao is Chefe) or not _tem_bicho_perto(equipe.protagonista().global_position))
	var pos := equipe.protagonista().global_position
	match estado:
		Estado.LUTA, Estado.PREMIO:
			if equipe.niveis_pendentes > 0:
				_subir_de_nivel()
				return
			if estado == Estado.PREMIO and get_tree().get_nodes_in_group("coletas"):
				return
			if estado == Estado.LUTA:
				tempo += delta
				_ate_nascer -= delta
				_guiar_na_mare()
				if a_nascer > 0 and _ate_nascer <= 0.0 and inimigos_vivos < limite_de_vivos():
					_ate_nascer = 0.35
					_nascer(5 + ETAPAS)
				if exploracao:
					if is_instance_valid(carrossel):
						carrossel.tentar_pegar(pos)
						if estado != Estado.LUTA:
							return
					exploracao.passo(delta, pos)
					if estado != Estado.LUTA:
						return
			if _espera > 0.0:
				_espera -= delta
				if _espera <= 0.0:
					_vencer_partida()
		Estado.REFUGIO:
			_apontar_setas()
			var longe := pos.distance_to(Refugio.BALCAO)
			if longe > 4.0:
				_no_balcao = false
			elif longe < 2.4 and not _no_balcao:
				_falar_no_balcao()
			if sala.porta_em(pos) != "":
				if _falta_comprar:
					refugio.barrar()
				else:
					tela_escolha()
		Estado.VITORIA:
			_tempo_fim += delta
			# A pausa evita sair sem querer com o clique da luta.
			var quer := Input.is_action_just_pressed("ataque") or Input.is_action_just_pressed("recomecar")
			var testando := equipe.treino
			if _tempo_fim > 1.0 and quer:
				if testando:
					lutar_com_chefe(equipe.protagonista().id)
					return
				tela_escolha()
			elif _tempo_fim > 1.0 and Input.is_action_just_pressed("pausa"):
				tela_menu()
				if testando:
					_interface.tela_chefes()
				else:
					_interface.tela_loja()


func _novo_mundo() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	if _mundo.is_inside_tree():
		remove_child(_mundo)
		_mundo.queue_free()
	_mundo = Node3D.new()
	add_child(_mundo)
	sala = null
	equipe = null
	carrossel = null
	exploracao = null
	_contadas.clear()
	refugio = null
	morte = null
	morte_do_chefe = null
	_agua.show()
	_no_balcao = false
	_interface.sem_hud = false
	_interface.treino = false
	_interface.saida_da_loja = Callable()
	_sol.light_energy = 1.0
	inimigos_vivos = 0
	a_nascer = 0
	campeao = null
	abatidos = 0
	placar = {"dano": 0, "maior": 0, "levado": 0, "campeoes": 0, "ults": 0}
	_falta_comprar = false
	tempo = 0.0
	_numeros = 0
	_setas.clear()
	_esta_salva = false
	_espera = 0.0
	_tempo_fim = 0.0
	_tremor = 0.0


func _adicionar(id: String, controlado: bool) -> Personagem:
	var p := Personagem.new(id, controlado)
	Loja.aplicar(p)
	equipe.adicionar(p)
	_mundo.add_child(p)
	p.acertou.connect(_ao_acertar)
	if controlado:
		p.ult_pronta.connect(func(_quem: Personagem) -> void: Som.tocar("recruta", -4.0))
	p.ult_caiu.connect(_ao_cair_ult)
	if controlado:
		p.escapou.connect(_ao_escapar)
		p.ferido.connect(func(_quem: Personagem) -> void: _tremor = 0.35)
		_vida_antes = p.vida.atual
		p.vida.mudou.connect(func(atual: int, _maxima: int) -> void:
			placar.levado += maxi(0, _vida_antes - atual)
			_vida_antes = atual)
		p.vida.morreu.connect(_ao_perder)
	return p


func _sortear_tipo(nivel: int) -> String:
	if etapa == 1 and nivel == 1:
		return ["siri", "siri", "siri", "mosquito"].pick_random()
	var tipos: Array[String] = ["siri", "siri", "siri", "siri", "mosquito", "mosquito"]
	if forca(nivel) >= 2:
		tipos.append_array(["piranha", "piranha", "sapo"])
	if forca(nivel) >= 3:
		tipos.append("jacare")
	return tipos.pick_random()


## O que fazer agora, em uma linha, embaixo do relógio.
func objetivo() -> String:
	if exploracao == null or exploracao.no_chefe:
		return ""
	if exploracao.ponte_aberta:
		return "Ponte aberta: siga a seta"
	return "Chaves %d de %d" % [exploracao.chaves, Pantanal.CHAVES]


func _tem_bicho_perto(pos: Vector3) -> bool:
	return lista_inimigos().any(func(ini: Inimigo) -> bool: return ini.is_physics_processing() and ini.global_position.distance_to(pos) < 20.0)


func _vencer_partida() -> void:
	if equipe.treino:
		Som.tocar("vitoria")
		_fim_do_teste("Chefe derrotado!")
		return
	estado = Estado.VITORIA
	_acabou()
	Som.tocar("vitoria")
	_cena(Novela.do_final(equipe.protagonista().id, _id_do_recruta()), func() -> void:
		_interface.tela_mensagem("Caranguejo na panela!", _resumo("jogar com outro")))


## O que sai do baú de um acampamento.
func dar_premio(premio: String) -> void:
	var voltar := func() -> void:
		estado = Estado.LUTA
		equipe.protagonista().imunizar(0.7)
	if premio != "vida" and (_oferecer_poder(premio == "melhorar", voltar, "%s oferece") or _oferecer_poder(false, voltar, "%s oferece")):
		return
	for m in equipe.membros:
		m.vida.curar(CURA_DO_PREMIO)
	_interface.avisar("+%d de vida para o time" % CURA_DO_PREMIO)
	Som.tocar("poder")


func _subir_de_nivel() -> void:
	equipe.niveis_pendentes -= 1
	var antes := estado
	var voltar := func() -> void:
		estado = antes
		equipe.protagonista().imunizar(0.7)
	Som.tocar("poder")
	if not _oferecer_poder(false, voltar, "Nível %d! %%s oferece" % (equipe.nivel - equipe.niveis_pendentes)):
		equipe.protagonista().vida.curar(CURA_DO_PREMIO)


## Mostra 3 poderes de alguém do time. Falso se não sobrou nenhum.
func _oferecer_poder(so_melhorar: bool, depois: Callable, titulo: String, nova := true) -> bool:
	_so_melhorar = so_melhorar
	if nova:
		_trocas = 1 + Loja.nivel("trocar")
	_titulo_poder = titulo
	var donos := equipe.membros.duplicate()
	donos.shuffle()
	for dono: Personagem in donos:
		opcoes = equipe.ofertas(dono, so_melhorar).slice(0, 3)
		if opcoes:
			_dono_poder = dono
			_depois_do_poder = depois
			estado = Estado.PODER
			get_tree().paused = true
			_mostrar_cartas()
			return true
	return false


func _por_carrossel(posto: Posto) -> void:
	var ids: Array[String] = Elenco.ORDEM.filter(func(id: String) -> bool:
		return not equipe.membros.any(func(m: Personagem) -> bool: return m.id == id))
	ids.shuffle()
	# Bloqueados primeiro: toda ida ao carrossel tem alguém novo, enquanto houver.
	var presos := ids.filter(func(id: String) -> bool: return id not in Loja.liberados)
	ids = presos + ids.filter(func(id: String) -> bool: return id in Loja.liberados)
	carrossel = Carrossel.new(ids.slice(0, 3))
	carrossel.escolhido.connect(recrutar)
	carrossel.position = posto.position
	_mundo.add_child(carrossel)
	_interface.avisar("Três mensagens apagadas voltaram. Corra até um amigo para recuperar.", 7.0)
	Som.tocar("habilidade")


func _por_seta(cor: Color, alvo: Vector3) -> void:
	var seta := Formas.peca(sala, Formas.seta(), Vector3.ZERO, Formas.material(cor, 1.2))
	# Aparece por cima do entulho.
	var tinta: StandardMaterial3D = seta.material_override
	tinta.no_depth_test = true
	tinta.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	seta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_setas.append({"no": seta, "alvo": alvo})


func _tirar_setas() -> void:
	for s in _setas:
		s.no.queue_free()
	_setas.clear()


## Setas no chão, em volta da pessoa, na direção de cada porta ou do próximo trecho.
func _apontar_setas() -> void:
	var pos := equipe.protagonista().global_position
	for s in _setas:
		var d: Vector3 = s.alvo - pos
		d.y = 0.0
		s.no.visible = d.length() > 4.0
		s.no.global_position = pos + d.normalized() * 2.8 + Vector3(0, 0.06, 0)
		s.no.rotation.y = atan2(-d.x, -d.z)


func _ao_matar(ini: Inimigo) -> void:
	inimigos_vivos -= 1
	abatidos += 1
	placar.campeoes += int(ini.campeao)
	equipe.somar_abate()
	_particulas(ini.position + Vector3(0, 0.7, 0), Color(0.45, 0.9, 0.35), 40 if ini.campeao else 7)
	largar("xp", ini.position)
	if ini.cascudo:
		for i in XP_DO_CASCUDO - 1:
			largar("xp", ini.position + Vector3.RIGHT.rotated(Vector3.UP, i * 2.1) * 0.7)
	if ini.campeao:
		for i in XP_DO_CAMPEAO - 1:
			largar("xp", ini.position + Vector3.RIGHT.rotated(Vector3.UP, i) * randf_range(0.6, 1.6))
		largar("vida", ini.position)
		var total := NOTAS_DO_CHEFE if ini is Chefe else NOTAS_DO_CAMPEAO
		for i in 5:
			largar("nota", ini.position + Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 5.0) * 1.3, total / 5)
	elif randf() < CHANCE_NOTA * (1.0 + Loja.bonus("sorte")):
		largar("nota", ini.position + Vector3(-0.6, 0, 0.3))
	if randf() < CHANCE_MARMITA * (1.0 + Loja.bonus("sorte")):
		largar("vida", ini.position + Vector3(0.7, 0, 0))
	if randf() < 0.02:
		var quem: Personagem = equipe.vivos().pick_random()
		if quem:
			quem.falar_qualquer()
	if ini is Chefe:
		# Sem o chefe, o resto do bando cai junto.
		a_nascer = 0
		for outro in lista_inimigos():
			outro.vida.ferir(99999)
		# shortcut: só o mundo 0 tem chefe; com o segundo mapa, usar o mundo da partida.
		if _testando < 0:
			Loja.recuperar_caco(0)
		filmar_chefe.call_deferred()
		for c: Coleta in get_tree().get_nodes_in_group("coletas"):
			c.puxada = true
		if estado == Estado.LUTA:
			estado = Estado.PREMIO
			_espera = 0.8
			equipe.ao_limpar_sala()
	elif exploracao:
		exploracao.morreu(ini)


func largar(tipo: String, pos: Vector3, valor := 1) -> void:
	var c := Coleta.new(tipo)
	c.valor = valor
	c.equipe = equipe
	c.position = Vector3(pos.x, 0, pos.z)
	_mundo.add_child(c)


func _resumo(de_novo: String) -> String:
	return "%s  -  %d abates  -  +%d notas\nAtaque ou R para %s. Esc para gastar na loja." % [Visor.relogio(tempo), abatidos, equipe.notas, de_novo]


func _ao_perder() -> void:
	if equipe.voltas > 0:
		equipe.voltas -= 1
		var j := equipe.protagonista()
		j.levantar(roundi(j.vida.maxima * Loja.ITENS.reviver.passo))
		j.imunizar(2.5)
		_interface.avisar("Segunda chance! Você voltou.")
		Som.tocar("recruta")
		return
	if equipe.treino:
		Som.tocar("derrota")
		_fim_do_teste("O chefe venceu.")
		return
	_acabou()
	Som.tocar("derrota")
	Engine.time_scale = 1.0
	filmar_morte()


func _ao_acertar(forte: bool, alvo: Node3D) -> void:
	_particulas(alvo.global_position + Vector3(0, 0.8, 0), Color(1.0, 0.9, 0.5), 9 if forte else 4)
	Efeitos.lampejo(_mundo, alvo.global_position + Vector3(0, 0.9, 0), 1.9 if forte else 1.1)
	_tremor = maxf(_tremor, 0.26 if forte else 0.08)
	# Golpe em vários congela uma vez só, senão a horda vira câmera lenta.
	if Time.get_ticks_msec() < _fim_do_congelar:
		return
	_fim_do_congelar = Time.get_ticks_msec() + 700
	Engine.time_scale = 0.05
	await get_tree().create_timer(0.06 if forte else 0.03, true, false, true).timeout
	Engine.time_scale = 1.0


## Dash por dentro do golpe: câmera lenta curta e o dash volta.
func _ao_escapar() -> void:
	var j := equipe.protagonista()
	Efeitos.onda(_mundo, j.global_position, 3.0, Color.WHITE, 0.0)
	Som.tocar("critico", -3.0, 1.3)
	if equipe.sequencia > 0:
		equipe.manter_sequencia()
	if Time.get_ticks_msec() < _fim_do_congelar:
		return
	_fim_do_congelar = Time.get_ticks_msec() + 1500
	j.falar("Liso!")
	Engine.time_scale = 0.25
	await get_tree().create_timer(0.16, true, false, true).timeout
	Engine.time_scale = 1.0


## Cada degrau da sequência dá um presente na hora.
func _ao_subir_degrau(degrau: int) -> void:
	if estado != Estado.LUTA or not equipe:
		return
	Som.tocar("poder", -2.0, 0.9 + 0.12 * degrau)
	_tremor = maxf(_tremor, 0.12 * degrau)
	var j := equipe.protagonista()
	Efeitos.onda(_mundo, j.global_position, 2.0 + degrau, Color(Visor.CORES_DEGRAU[degrau]), 0.0)
	if degrau >= 3:
		for c: Coleta in get_tree().get_nodes_in_group("coletas"):
			c.puxada = true
	if degrau < 4:
		return
	Som.tocar("estouro")
	Efeitos.onda(_mundo, j.global_position, 9.0, Color("ff5a3c"), 0.0)
	Efeitos.estilhacos(_mundo, j.global_position, Color("ffb03a"), 40, 12.0)
	for ini in lista_inimigos():
		var d := ini.global_position - j.global_position
		if d.length() < 9.0:
			ini.receber(DANO_DA_BOMBA, d.normalized() * 12.0, false)


## Dano que sobe e some em cima de quem levou.
func _ao_levar(ini: Inimigo, valor: int) -> void:
	placar.dano += valor
	placar.maior = maxi(placar.maior, valor)
	if _numeros >= NUMEROS_NA_TELA:
		return
	_numeros += 1
	var n := Label3D.new()
	n.text = str(valor)
	n.font = Enfeites.LETRA
	n.font_size = 40
	n.outline_size = 14
	n.pixel_size = 0.013 if valor < 40 else 0.019
	n.modulate = Color.WHITE if valor < 40 else Color("ffd05a")
	n.outline_modulate = Enfeites.ESCURO
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.no_depth_test = true
	n.position = ini.global_position + Vector3(randf_range(-0.4, 0.4), 2.0, 0)
	_mundo.add_child(n)
	var t := n.create_tween()
	t.tween_property(n, "position:y", 3.2, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.parallel().tween_property(n, "scale", Vector3.ONE * 0.4, 0.15).set_delay(0.35)
	t.tween_callback(func() -> void:
		_numeros -= 1
		n.queue_free())


func _alvo_camera() -> Vector3:
	var a := deg_to_rad(ANGULO_CAMERA)
	var foco := equipe.protagonista().global_position
	var longe := Config.zoom
	if is_instance_valid(campeao) and campeao is Chefe:
		# Puxa para o chefe, que é grande e ficava atrás da barra de vida.
		if campeao.na_mare() and is_instance_valid(campeao._concha):
			# Mostra para onde fugir.
			foco += ((campeao._concha.global_position - foco) * 0.5 * Vector3(1, 0, 1)).limit_length(7.0)
		else:
			foco += ((campeao.global_position - foco) * 0.45).limit_length(6.0) + Vector3(0, 0, -1.0)
		longe *= 1.3
	return foco + Vector3(0, sin(a), cos(a)) * longe


func _ao_focar(id: String) -> void:
	if _exposto:
		_exposto.queue_free()
	_vitrine.vestir(Elenco.FICHAS[id].cor)
	_exposto = Modelo.new(id)
	_exposto.position = Vector3(-3.2, 0, 0)
	_exposto.rotation.y = PI + 0.3
	if Loja.liberados.is_empty():
		_exposto.apagar(Elenco.FICHAS[id].cor)
	_mundo.add_child(_exposto)
	_exposto.create_tween().tween_property(_exposto, "position:x", -1.85, 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


## A apresentação toca antes da partida.
func _ao_escolher(id: String) -> void:
	_exposto.acender()
	_apresentacao = Apresentacao.new(_camera, _exposto, id, _interface._tela, Loja.liberados.is_empty())
	_apresentacao.acabou.connect(func() -> void:
		comecar(id)
		_interface.clarear(Color.WHITE))
	_mundo.add_child(_apresentacao)


func _particulas(pos: Vector3, cor: Color, quantidade: int) -> void:
	var p := CPUParticles3D.new()
	p.mesh = Formas.caixa(Vector3.ONE * 0.13)
	p.material_override = Formas.material(cor, 0.8)
	p.amount = quantidade
	p.lifetime = 0.5
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 7.0
	p.gravity = Vector3(0, -14, 0)
	p.position = pos
	_mundo.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


func _ambiente() -> void:
	var mundo := WorldEnvironment.new()
	var amb := Environment.new()
	amb.background_mode = Environment.BG_COLOR
	amb.background_color = Color("0c3a40")
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = Color("8a86c0")
	amb.ambient_light_energy = 0.6
	mundo.environment = amb
	add_child(mundo)
	var sol := _sol
	sol.rotation_degrees = Vector3(-44, -32, 0)
	sol.light_color = Color("ffdcae")
	sol.light_energy = 1.0
	sol.shadow_blur = 0.3
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 60.0
	add_child(sol)

	var agua := ShaderMaterial.new()
	agua.shader = Shader.new()
	agua.shader.code = """
shader_type spatial;
varying vec3 pos;
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = pos.xz * 1.25;
	float t = TIME * 0.35;
	float a = sin(p.x * 1.7 + sin(p.y * 1.3 + t) * 1.6 + t) * sin(p.y * 2.1 - t * 0.8 + sin(p.x * 0.9) * 1.4);
	float linha = smoothstep(0.78, 0.86, a);
	float mancha = smoothstep(-0.2, 0.5, sin(p.x * 0.31 + 1.0) * sin(p.y * 0.27));
	ALBEDO = mix(mix(vec3(0.02, 0.09, 0.09), vec3(0.05, 0.13, 0.06), mancha), vec3(0.25, 0.45, 0.33), linha * 0.35);
	ROUGHNESS = 0.18;
}
"""
	_agua = Formas.peca(self, Formas.caixa(Vector3(330, 0.1, 310)), Vector3(0, -1.6, -20), agua)
