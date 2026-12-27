extends SceneTree

## Joga sozinho e salva imagens. Uso: -- <pasta> <personagem> [segundos] [sala inicial]

var p: Partida
var pasta := ""
var quem := ""
var tirou := {}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	pasta = args[0]
	quem = args[1]
	var limite := float(args[2]) if args.size() > 2 else 40.0
	Config.arquivo = "user://config-captura.cfg"
	p = load("res://cenas/partida.tscn").instantiate()
	root.add_child(p)
	Novela.ligada = false
	await esperar(4.2)
	await foto("menu")
	await esperar(5.0)
	await foto("menu_bomba")
	p._interface.tela_loja()
	await esperar(0.3)
	await foto("loja")
	p._interface.tela_config()
	await esperar(0.2)
	await foto("config")
	p.tela_escolha()
	await esperar(0.2)
	p._interface._tela.find_children("*", "Button", true, false)[Elenco.ORDEM.find(quem)].grab_focus()
	await esperar(0.8)
	await foto("escolha")
	p.comecar(quem)
	if args.size() > 3:
		p.equipe.protagonista().global_position = p.sala.ajustar(p.exploracao.postos[int(args[3])].position + Vector3(0, 0, 12))
	if args.size() > 4:
		p.recrutar(args[4])
		p.estado = Partida.Estado.LUTA
	await esperar(0.8)
	p.pausar()
	await esperar(0.6)
	await foto("pausa")
	p.despausar()
	var inicio := Time.get_ticks_msec()
	var pior := 0.0
	var soma := 0.0
	var n := 0
	while (Time.get_ticks_msec() - inicio) / 1000.0 < limite and p.estado != Partida.Estado.VITORIA and p.morte == null:
		await jogar()
		var ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		pior = maxf(pior, ms)
		soma += 1.0 / maxf(1.0, Engine.get_frames_per_second())
		n += 1
	await foto("final")
	var time := p.equipe.membros.map(func(m: Personagem) -> String: return "%s %d/%d" % [m.id, m.vida.atual, m.vida.maxima])
	print("%s: %s, etapa %d, time %s, fps medio %d" % [quem, Partida.Estado.keys()[p.estado], p.etapa, time, n / soma])
	quit()


func jogar() -> void:
	for a: String in ["cima", "baixo", "esquerda", "direita"]:
		Input.action_release(a)
	var j := p.equipe.protagonista()
	j.usando_controle = true
	match p.estado:
		Partida.Estado.PODER:
			await esperar(0.6)
			await foto("poder")
			p.escolher_poder(0)
		Partida.Estado.LUTA:
			var perto: Inimigo = null
			for ini in p.lista_inimigos():
				if perto == null or ini.position.distance_to(j.position) < perto.position.distance_to(j.position):
					perto = ini
			if perto == null or perto.position.distance_to(j.position) > 16.0:
				var alvo: Vector3 = p.carrossel.global_position + Vector3(0, 0, 4.6) if is_instance_valid(p.carrossel) else p.exploracao.objetivo()
				andar(p.sala.rumo(j.position, alvo) - j.position)
			elif perto:
				var d := perto.position - j.position
				var ideal: float = j.ficha.distancia
				if d.length() > ideal * 0.9:
					andar(d)
				elif d.length() < ideal * 0.4:
					andar(-d)
				j.olhar = d.normalized()
				if d.length() < ideal + 0.5:
					golpear(j)
					if p.exploracao.ativo:
						await esperar(0.03)
						await foto("luta")
				if d.length() < 4.0 and p.inimigos_vivos >= 3:
					j.usar_habilidade()
				if is_instance_valid(perto) and perto._estado == Inimigo.Estado.AVISAR and perto._tempo < 0.15 and d.length() < 3.0:
					j.iniciar_dash(-d)
			for i in 1:
				if p.inimigos_vivos >= 3 and p.soltar_ult(i):
					await esperar(0.8)
					await foto("entrada")
					while p.get_tree().paused and p.estado != Partida.Estado.PODER:
						await process_frame
					await esperar(0.42)
					await foto("ult")
					await esperar(0.4)
					await foto("ult2")
	await esperar(0.03)


func golpear(j: Personagem) -> void:
	match j.ficha.estilo:
		"carga":
			if j.carga >= Personagem.CARGA_CHEIA:
				await foto("carga")
				Input.action_release("ataque")
			else:
				Input.action_press("ataque")
		"ritmo":
			if j._desde_ataque > Personagem.BATIDA - 0.05:
				j.atacar()
		_:
			j.atacar()


func andar(d: Vector3) -> void:
	d = d.normalized()
	Input.action_press("direita" if d.x > 0 else "esquerda", absf(d.x))
	Input.action_press("baixo" if d.z > 0 else "cima", absf(d.z))


func esperar(t: float) -> void:
	await create_timer(t, true, false, true).timeout


func foto(nome: String) -> void:
	if tirou.has(nome):
		return
	tirou[nome] = true
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(pasta.path_join("%s-%s.png" % [quem, nome]))
