class_name Turma

## Golpes, passivas, habilidades e ults de Crusi, Zurui, Markin, Naka, Ítalos, Gian, Nico e Kaik.
## Os cinco primeiros ficam em `Personagem`, que chama estas funções para o resto.

const SEQUENCIA := [1, 1, 2, 3, 5]
const RECLAMACAO := 5
const TRAGOS := 10
const TEMPO_PUXAR := 0.9
const LANCHE := 15
const DADO := [0.4, 0.6, 0.9, 1.1, 1.4, 3.0]
const CHANCE_DE_NUKE := 0.12
const CAPTURA := 0.15
const NOTAS_DE_POBRE := 50
const TINTAS := [Color("ff4d4d"), Color("4db8ff"), Color("ffd84d")]
const NOMES_TINTAS := ["vermelha", "azul", "amarela"]
const JABS := 7
const TEXTAO := ["DE NOVO?!", "SEM MIM?!", "ABSURDO!", "TÁ ERRADO!", "EU AVISEI!"]
const RAIO_CIRCUITO := 5.5
const FUMACA := Color("ffb3d9")


static func atacar(p: Personagem) -> bool:
	var seguiu := p._janela_combo > 0.0
	match p.id:
		"crusi":
			var n: int = p.conta if seguiu else 0
			p.conta = (n + 1) % SEQUENCIA.size()
			p.golpe_n = n
			return p._golpear(0, SEQUENCIA[n] * 0.5, n == 4)
		"zurui":
			p.conta = mini(p.conta + 1, RECLAMACAO) if seguiu else 0
			return p._golpear(0, 1.0 + 0.12 * p.conta, p.conta == RECLAMACAO)
		"markin":
			p.conta += 1
			p.golpe_n = p.conta % 2
			return p._golpear(1 - p.golpe_n, 1.0, p.golpe_n == 0)
		"naka":
			var face := randi() % 6
			p.golpe_n = face
			p.conta = face + 1
			return p._golpear(0, DADO[face], face == 5)
		"italos":
			# Só joga de novo quando a bola volta para a mão.
			return false if is_instance_valid(p._livro) else p._golpear(0)
		"gian":
			if p.conta >= TRAGOS:
				_puxar(p)
				return true
			# Parou de atirar um pouco, puxou sem ninguém ver.
			p.conta = 1 if p._desde_ataque > 1.6 else p.conta + 1
			p._desde_ataque = 0.0
			return p._golpear(0)
		"nico":
			p.conta = (p.conta + 1) % TINTAS.size()
			return p._golpear(0, 1.0, p.conta == 2, p.conta % 2)
		"kaik":
			p.conta = p.conta + 1 if seguiu else 1
			p.ritmo = 1.0 + minf(p.conta, 15.0) * 0.04 + (0.8 if p.animo > 0.0 else 0.0)
			var direto := p.conta % JABS == 0
			return p._golpear(1 if direto else 0, 1.0, direto, p.conta % 2)
	return false


static func _puxar(p: Personagem) -> void:
	p.conta = 0
	p._desde_ataque = 0.0
	p._espera_ataque = TEMPO_PUXAR / maxf(0.4, p.stats.cadencia)
	p.modelo.erguer()
	Som.tocar("puxao", -6.0 if p.controlado else -14.0)
	fumaca(p, Vector3(0, 1.6, 0), 0.7, 10, 0.8)
	if p.tem("narguile"):
		p._extras.por_no_chao("veneno", 3.5)


static func texto_arma(p: Personagem) -> String:
	match p.id:
		"crusi":
			return "Sequência: próximo vale %d" % SEQUENCIA[p.conta if p._janela_combo > 0.0 else 0]
		"zurui":
			return "Reclamação: %d de %d" % [p.conta if p._janela_combo > 0.0 else 0, RECLAMACAO]
		"markin":
			return "Próximo: hambúrguer" if p.conta % 2 else "Próximo: chapada"
		"naka":
			return "Última aposta: %d de 6" % p.conta if p.conta else "Faça sua aposta"
		"italos":
			return ("Bola voltando..." if is_instance_valid(p._livro) else "Bola na mão") + ("  Revolta: %d de 5" % p.revolta if p.revolta else "")
		"gian":
			return "Acabou: puxa de novo" if p.conta >= TRAGOS else "Vape: %d de %d" % [TRAGOS - p.conta, TRAGOS]
		"nico":
			return "Próxima tinta: %s" % NOMES_TINTAS[(p.conta + 1) % 3]
		"kaik":
			return "Ritmo: +%d%%" % roundi((p.ritmo - 1.0) * 100.0 if p._janela_combo > 0.0 else 0.0)
	return ""


## Passivas que mudam o dano de quem ataca.
static func bonus(p: Personagem) -> float:
	match p.id:
		"zurui":
			return 1.3 if p.animo > 0.0 else 1.0
		"italos":
			return 1.0 + 0.08 * p.revolta
		"gian":
			return 1.2 if p.equipe and p.equipe.notas < NOTAS_DE_POBRE else 1.0
		"kaik":
			if p.equipe:
				for m in p.equipe.vivos():
					if m != p and m.global_position.distance_to(p.global_position) < 3.0:
						return 1.0
			return 1.25
	return 1.0


static func tamanho(p: Personagem) -> float:
	return 1.0 + 0.1 * p.conta if p.id == "zurui" else 1.0


static func cor(p: Personagem) -> Color:
	return TINTAS[p.conta] if p.id == "nico" else Color(p.ficha.cor)


## Desenho e jeito de voar do que cada um atira.
static func municao(p: Personagem, tiro: Projetil) -> void:
	match p.id:
		"crusi":
			var n := Label3D.new()
			n.text = str(SEQUENCIA[p.golpe_n])
			n.font = Enfeites.LETRA
			n.font_size = 96
			n.outline_size = 30
			n.pixel_size = 0.009 + 0.0022 * p.golpe_n
			n.modulate = Color(p.ficha.cor).lightened(0.3)
			n.outline_modulate = Enfeites.ESCURO
			n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			tiro.add_child(n)
			tiro.perfura = p.golpe_n == 4
			tiro.raio = 0.35 + 0.08 * p.golpe_n
		"markin":
			tiro.raio = 0.5
			Formas.peca(tiro, Formas.cilindro(0.34, 0.14, 0.3), Vector3(0, 0.17, 0), Formas.fixo(Color("e09a45")))
			Formas.peca(tiro, Formas.cilindro(0.4, 0.05), Vector3(0, 0.08, 0), Formas.fixo(Color("7ed957")))
			Formas.peca(tiro, Formas.cilindro(0.36, 0.12), Vector3.ZERO, Formas.fixo(Color("6b3520")))
			Formas.peca(tiro, Formas.cilindro(0.34, 0.12), Vector3(0, -0.12, 0), Formas.fixo(Color("e09a45")))
		"naka":
			var sorte := p.golpe_n == 5
			tiro.raio = 0.6 if sorte else 0.35
			var m := 1.7 if sorte else 1.0
			Formas.peca(tiro, Formas.cilindro(0.32 * m, 0.12), Vector3.ZERO, Formas.fixo(Color("ffd84d") if sorte else Color("d8362f"), 0.7 if sorte else 0.2))
			for i in 4:
				Formas.peca(tiro, Formas.caixa(Vector3(0.14, 0.14, 0.14) * m), Vector3(cos(i * PI / 2.0), 0, sin(i * PI / 2.0)) * 0.28 * m, Formas.fixo(Color("fff6dc")))
		"italos":
			tiro.perfura = true
			tiro.volta_para = p
			tiro.raio = 0.5
			p._livro = tiro
			bola(tiro, 0.34)
		"gian":
			tiro.perfura = true
			tiro.raio = 0.75
			for i in 5:
				Formas.peca(tiro, Formas.esfera(randf_range(0.2, 0.42)), Vector3(randf_range(-0.35, 0.35), randf_range(-0.2, 0.25), randf_range(-0.35, 0.35)), Formas.fixo(FUMACA.lerp(Color.WHITE, randf() * 0.7), 0.3))


## A bola do Ítalos: laranja e grafite, com trava em losango.
static func bola(pai: Node3D, r: float) -> void:
	Formas.peca(pai, Formas.esfera(r), Vector3.ZERO, Formas.fixo(Color("ff8a2e")))
	Formas.peca(pai, Formas.cilindro(r * 1.06, r * 0.5), Vector3.ZERO, Formas.fixo(Color("2b2f3a")))
	var trava := Formas.peca(pai, Formas.caixa(Vector3.ONE * r * 0.55), Vector3(0, 0, -r), Formas.fixo(Color("8ff0ff"), 1.0))
	trava.rotation.z = PI / 4.0


static func no_acerto(p: Personagem, alvo: Inimigo, n: int) -> void:
	var pai := p.get_parent()
	match p.id:
		"crusi":
			if n == 4 and p.tem("fractal"):
				for ini: Inimigo in p._inimigos_ate(5.0, alvo.global_position).slice(0, 4):
					if ini != alvo:
						Efeitos.feixe(pai, ini.global_position, p.ficha.cor, 0.12, 0.25)
						ini.receber(p.dano_final(30), Vector3.ZERO)
		"zurui":
			if p.conta == RECLAMACAO and p.tem("silencio"):
				alvo.esfriar(1.0)
		"markin":
			p.acertos += 1
			if p.acertos % LANCHE == 0:
				for m in p.equipe.vivos():
					m.vida.curar(3)
				Efeitos.onda(p, Vector3.ZERO, 1.8, Color("8cff6b"), 0.0)
			if n == 0 and p.tem("flambado"):
				p._extras.por_no_chao("fogo", 2.0, alvo.global_position)
		"naka":
			if n != 5:
				return
			if p.tem("jackpot"):
				_estourar(p, alvo.global_position, 4.0, p.dano_final(35))
			if randf() < CHANCE_DE_NUKE:
				Efeitos.carimbo(pai, alvo.global_position, "NUKINHA!", 0.4)
				Efeitos.feixe(pai, alvo.global_position, Color("ffd84d"), 1.2, 0.35)
				Som.tocar("estouro")
				_estourar(p, alvo.global_position, 5.0, p.dano_final(60))
		"italos":
			if alvo.vida.atual > 0 and not alvo.campeao and alvo.vida.atual <= alvo.vida.maxima * CAPTURA:
				Efeitos.onda(pai, alvo.global_position, 1.6, Color("8ff0ff"), 0.0, true)
				alvo.receber(alvo.vida.atual, Vector3.ZERO)
				p.vida.curar(1)
		"gian":
			if p.tem("vapegelo"):
				alvo.esfriar(0.4)
		"nico":
			if p.tem("aquarela"):
				for i in 3:
					_pintar(p, alvo, i)
			else:
				_pintar(p, alvo, p.conta)
		"kaik":
			if p.conta % JABS == 0:
				if p.tem("burnout"):
					p._extras.por_no_chao("fogo", 2.4, alvo.global_position)
				if p.tem("friocorp"):
					Efeitos.onda(pai, alvo.global_position, 3.0, Color("8fe3ff"), 0.0)
					for ini in p._inimigos_ate(3.0, alvo.global_position):
						ini.esfriar(1.0)


static func _estourar(p: Personagem, onde: Vector3, raio: float, dano: int) -> void:
	Efeitos.onda(p.get_parent(), onde, raio, p.ficha.cor, 0.0)
	for ini in p._inimigos_ate(raio, onde):
		ini.receber(dano, (ini.global_position - onde).normalized() * 9.0)


## Vermelha queima, azul esfria, amarela cura quem pintou.
static func _pintar(p: Personagem, alvo: Inimigo, tinta: int) -> void:
	match tinta:
		0:
			if alvo.vida.atual > 0:
				alvo.queimar(5.0 * p._extras._forca(), 3.0)
		1:
			if alvo.vida.atual > 0:
				alvo.esfriar(0.25)
		2:
			p.acertos += 1
			if p.acertos % 3 == 0:
				p.vida.curar(1)


static func ao_entrar(p: Personagem) -> void:
	match p.id:
		"zurui":
			p.animo = 8.0
			p.falar("Já começaram sem mim?!")
		"nico":
			for m in p.equipe.vivos():
				m.vida.proteger(8)


static func habilidade(p: Personagem) -> void:
	var pai := p.get_parent()
	var aqui := p.global_position
	var tempo: float = p.stats.hab_tempo
	var extra: float = p.stats.hab_dano
	var selo := ""
	match p.id:
		"crusi":
			selo = "RAIZ QUADRADA!"
			p.falar("Simplifica aí!")
			for i in 3:
				Efeitos.onda(pai, aqui, 7.0 - i * 2.0, p.ficha.cor, 0.08 * i, true)
			for ini in p._inimigos_ate(7.0):
				# Tira um terço do que ainda resta. O teto existe por causa dos chefes.
				_ferir(p, ini, minf(ini.vida.atual * 0.33, 120.0) + 20.0 + extra, Vector3.ZERO)
				if ini.vida.atual > 0:
					ini.travar(1.0 + tempo)
		"zurui":
			selo = "MUTADO!"
			p.falar("Tá todo mundo mutado!")
			Efeitos.onda(pai, aqui, 8.0, p.ficha.cor, 0.0)
			for ini in p._inimigos_ate(8.0):
				ini.enfraquecer(4.0 + tempo)
				ini.travar(2.0 + tempo)
		"markin":
			selo = "ENTREGA!"
			p.falar("Sai da frente, tá esfriando!")
			moto(p, 0.5)
			p._atingidos.clear()
			p._direcao_dash = p.olhar
			p._dash_restante = 0.5
			p.entregando = true
		"naka":
			Som.tocar("botao")
			match randi() % 3:
				0:
					selo = "VERDE: CURA!"
					for m in p.equipe.vivos():
						m.vida.curar(30)
						Efeitos.aura(m, Color("8cff6b"), 1.0)
				1:
					selo = "VERMELHO: DANO 2X!"
					p.equipe.euforia = 4.0 + tempo
					for m in p.equipe.vivos():
						Efeitos.aura(m, Color("ff4d4d"), 4.0 + tempo)
				2:
					selo = "PRETO: PAROU TUDO!"
					Efeitos.onda(pai, aqui, 10.0, Color("6b5a86"), 0.0)
					for ini in p._inimigos_ate(10.0):
						ini.travar(3.0 + tempo)
			p.falar("A casa sempre ganha!")
		"italos":
			selo = "VAI!"
			p.falar("Vai lá, que eu tô cansado!")
			for i in 2 if p.tem("timelendario") else 1:
				Ajudante.soltar(p, aqui + p.olhar * 2.0 + Vector3(i * 1.2, 0, 0), randi(), 8.0 + tempo)
		"gian":
			selo = "ME EMPRESTA 10?"
			p.falar("É pro pod, juro que devolvo!")
			var perto := p._inimigos_ate(7.0)
			p.equipe.ganhar_notas(mini(perto.size(), 5))
			fumaca(pai, aqui + Vector3(0, 0.6, 0), 4.0, 26, 1.2)
			for ini in perto:
				_ferir(p, ini, 20.0 + extra, Vector3.ZERO)
				if ini.vida.atual > 0:
					ini.atrasar(0.5, 3.0 + tempo)
		"nico":
			selo = "DESENHEI VOCÊS!"
			p.falar("Ficou bom? Fala que ficou bom!")
			for m in p.equipe.vivos():
				m.vida.curar(15 + int(p.stats.hab_cura))
				m.vida.proteger(15)
				Efeitos.aura(m, TINTAS[randi() % 3], 1.5)
		"kaik":
			selo = "HORA EXTRA!"
			p.falar("...")
			p.animo = 5.0 + tempo
			Efeitos.aura(p, p.ficha.cor, p.animo)
	# As cartas de habilidade valem também para quem não fere nem cura por conta própria.
	if extra > 0.0 and p.id not in ["crusi", "markin", "gian"]:
		Efeitos.onda(pai, aqui, 6.0, p.ficha.cor, 0.1)
		for ini in p._inimigos_ate(6.0):
			_ferir(p, ini, extra, (ini.global_position - aqui).normalized() * 6.0)
	if p.stats.hab_cura > 0.0 and p.id != "nico":
		for m in p.equipe.vivos():
			m.vida.curar(int(p.stats.hab_cura))
	Efeitos.carimbo(pai, aqui + Vector3(0, 0.6, 0), selo, 0.4)


## Enquanto a moto da entrega passa.
static func no_dash(p: Personagem) -> void:
	if p.tem("escapamento") and Engine.get_physics_frames() % 5 == 0:
		p._extras.por_no_chao("veneno", 1.6)
	if not p.entregando:
		return
	Efeitos.estilhacos(p.get_parent(), p.global_position, Color("ff8a2e"), 5, 5.0)
	_passar_por_cima(p, 2.2, 50.0 + p.stats.hab_dano)


static func _passar_por_cima(p: Personagem, largura: float, dano: float) -> void:
	for ini in p._inimigos_ate(largura + 1.5):
		var d := ini.global_position - p.global_position
		if ini in p._atingidos or d.length() - ini.raio_corpo > largura:
			continue
		p._atingidos.append(ini)
		_ferir(p, ini, dano, (d.normalized() + p.olhar) * 9.0)


static func _ferir(p: Personagem, ini: Inimigo, base: float, impulso: Vector3) -> void:
	if ini.receber(roundi(base * p.stats.dano), impulso):
		p.acertou.emit(true, ini)


## Quem solta a ult em volta de si não depende da mira.
static func alvo_da_ult(p: Personagem, ponto: Vector3) -> Vector3:
	return p.global_position if p.id == "nico" and p.controlado else ponto


static func preparar_ult(p: Personagem, ponto: Vector3) -> void:
	match p.id:
		"naka":
			bomba(p.get_parent(), ponto, Personagem.TEMPO_SALTO.naka)
			Som.tocar("queda")
		"italos":
			for i in 6:
				var b := Node3D.new()
				p.get_parent().add_child(b)
				bola(b, 0.45)
				b.global_position = p.global_position + Vector3(0, 1.5, 0)
				var fim := ponto + Vector3(cos(i * TAU / 6.0), 0.12, sin(i * TAU / 6.0)) * 2.6
				var t := b.create_tween()
				t.tween_property(b, "global_position", (p.global_position + ponto) / 2.0 + Vector3(0, 5, 0), Personagem.TEMPO_SALTO.italos * 0.5)
				t.tween_property(b, "global_position", fim, Personagem.TEMPO_SALTO.italos * 0.5)
				t.tween_callback(b.queue_free)


static func ult(p: Personagem) -> void:
	var pai := p.get_parent()
	var onde := p._salto_para
	var tempo: float = p.stats.hab_tempo
	var raio: float = Personagem.RAIO_ULT[p.id]
	p._pulso = 0.0
	p._passo = 0
	match p.id:
		"crusi":
			p._zona = 1.4
			p._rumo_ult = p.olhar
			Efeitos.carimbo(pai, p.global_position, "CALCULANDO...", 0.5)
		"zurui":
			p._zona = 2.6 + tempo
		"markin":
			p._zona = 3.2
			moto(p, 3.2)
			Efeitos.onda(pai, onde, 3.5, Color("ff8a2e"), 0.0)
			for ini in p._inimigos_ate(3.5, onde):
				p._ferir_com_ult(ini, 40 + p.stats.hab_dano, (ini.global_position - onde).normalized() * 6.0)
		"naka":
			Efeitos.carimbo(pai, onde, "NUKA O CHAT!", 1.1)
			Efeitos.feixe(pai, onde, Color("ffd84d"), 3.5, 0.6)
			cogumelo(pai, onde)
			for i in 4:
				Efeitos.onda(pai, onde, raio * (0.4 + 0.25 * i), [Color("fff6dc"), Color("ffd84d"), Color("ff8a2e"), Color("7ed957")][i], 0.09 * i)
			Efeitos.estilhacos(pai, onde, Color("ff8a2e"), 70, 20.0)
			Som.tocar("estouro", 4.0)
			for ini in p._inimigos_ate(raio, onde):
				p._ferir_com_ult(ini, 150, (ini.global_position - onde).normalized() * 20.0)
			p._extras.por_no_chao("veneno", 6.0, onde)
		"italos":
			Efeitos.onda(pai, onde, raio, p.ficha.cor, 0.0)
			for ini in p._inimigos_ate(raio, onde):
				p._ferir_com_ult(ini, 50, (ini.global_position - onde).normalized() * 6.0)
			for i in 6:
				Ajudante.soltar(p, onde + Vector3(cos(i * TAU / 6.0), 0, sin(i * TAU / 6.0)) * 2.6, i, 7.0 + tempo)
			Efeitos.carimbo(pai, onde, "TIME COMPLETO!", 0.8)
		"gian":
			p._zona = 5.0 + tempo
			fumaca(pai, onde + Vector3(0, 0.5, 0), raio * 0.8, 90, 5.0 + tempo)
			Tinta.pincelada(pai, raio, 0.4, 360, onde + Vector3(0, 0.1, 0), FUMACA, 5.0 + tempo, 0.0, 1.0, 0.0)
		"nico":
			p._zona = 1.35
			Efeitos.carimbo(pai, onde, "OBRA-PRIMA!", 0.9)
		"kaik":
			p._zona = 2.0 + tempo * 0.3


## Roda enquanto a ult dura. Devolve verdadeiro se ela também controla o movimento.
static func durante_ult(p: Personagem, delta: float) -> bool:
	p._zona -= delta
	p._pulso -= delta
	p.imunizar(0.1)
	var pai := p.get_parent()
	var onde := p._salto_para
	var raio: float = Personagem.RAIO_ULT[p.id]
	var fim := p._zona <= 0.0
	match p.id:
		"crusi":
			if fim:
				var ponta := p._salto_de + p._rumo_ult * 15.0
				Efeitos.carimbo(pai, ponta, "= 42!", 1.0)
				Efeitos.feixe(pai, ponta, p.ficha.cor, 1.2, 0.35)
				Som.tocar("impacto_forte")
				for ini in p._inimigos_ate(15.0, p._salto_de):
					var ate := ini.global_position - p._salto_de
					if ate.normalized().dot(p._rumo_ult) > 0.5:
						p._ferir_com_ult(ini, 45 + p.stats.hab_dano, p._rumo_ult * 6.0)
			elif p._pulso <= 0.0 and p._passo < 14:
				p._pulso += 0.08
				p._passo += 1
				var x := p._passo * 1.1
				var y := absf(sin(p._passo * 0.55)) * 4.5
				var lado := p._rumo_ult.cross(Vector3.UP)
				Som.tocar("pagina", -6.0)
				for s: float in [-1.0, 1.0]:
					var ponto := p._salto_de + p._rumo_ult * x + lado * y * s
					Efeitos.feixe(pai, ponto, p.ficha.cor if s > 0.0 else Color("ff6b8a"), 0.22, 0.4)
					Efeitos.estilhacos(pai, ponto, p.ficha.cor, 6, 6.0)
				# Vale a área toda entre as duas curvas, não só a linha.
				for ini in p._inimigos_ate(18.0, p._salto_de):
					var d := ini.global_position - p._salto_de
					if absf(d.dot(p._rumo_ult) - x) < 1.1 + ini.raio_corpo and absf(d.dot(lado)) < y + 1.2:
						p._ferir_com_ult(ini, 32, Vector3.ZERO)
		"zurui":
			if p._pulso <= 0.0:
				p._pulso += 0.2
				var boca := p.global_position
				for k in 4:
					Efeitos.onda(pai, boca + p.olhar * (2.0 + 3.6 * k), 1.0 + 0.35 * k, p.ficha.cor if (k + p._passo) % 2 else Color("ff6b4d"), 0.04 * k)
				if p._passo % 4 == 0:
					Efeitos.carimbo(pai, boca + p.olhar * randf_range(5.0, 9.0), TEXTAO[(p._passo / 4) % TEXTAO.size()], 0.55)
				p._passo += 1
				Som.tocar("dano", -5.0)
				for ini in p._inimigos_ate(raio):
					var d := ini.global_position - boca
					if d.dot(p.olhar) > 0.0 and absf(d.dot(p.olhar.cross(Vector3.UP))) < 2.4 + ini.raio_corpo:
						p._ferir_com_ult(ini, 24, p.olhar * 5.0)
		"markin":
			if fim:
				cavalo(pai, onde, p.olhar)
				Efeitos.carimbo(pai, onde, "O CAVALO!!", 0.9)
				Efeitos.onda(pai, onde, raio, Color("ff8a2e"), 0.0)
				Efeitos.estilhacos(pai, onde, Color("a8703f"), 40, 14.0)
				Som.tocar("ult_queda")
				for ini in p._inimigos_ate(raio, onde):
					p._ferir_com_ult(ini, 80 + p.stats.hab_dano, (ini.global_position - onde).normalized() * 16.0)
				p.velocity = Vector3.ZERO
				p.modelo.position.y = 0.0
				return true
			if p._pulso <= 0.0:
				p._pulso += 0.8
				p._atingidos.clear()
			p._passo += 1
			var angulo := p._passo * 0.105
			var rota := onde + Vector3(cos(angulo), 0, sin(angulo)) * RAIO_CIRCUITO
			var ate := (rota - p.global_position) * Vector3(1, 0, 1)
			if ate.length() > 0.05:
				p.olhar = ate.normalized()
			p.modelo.rotation.y = atan2(-p.olhar.x, -p.olhar.z)
			p.modelo.position.y = 0.45
			p.collision_mask = 1
			p.velocity = (ate / delta).limit_length(26.0)
			p.move_and_slide()
			p.position.y = 0.0
			if p._passo % 14 == 0:
				p._extras.por_no_chao("fogo", 1.8)
			Efeitos.estilhacos(pai, p.global_position, Color("cfc4b0"), 3, 4.0)
			for ini in p._inimigos_ate(3.5):
				var d := ini.global_position - p.global_position
				if ini not in p._atingidos and d.length() - ini.raio_corpo < 2.4:
					p._atingidos.append(ini)
					p._ferir_com_ult(ini, 40, (onde - ini.global_position).normalized() * 8.0)
			return true
		"gian":
			if p._pulso <= 0.0:
				p._pulso += 0.5
				for ini in p._inimigos_ate(raio, onde):
					p._ferir_com_ult(ini, 18, Vector3.ZERO)
					if ini.vida.atual > 0:
						ini.atrasar(0.5, 0.8)
						if randf() < 0.25:
							ini.hipnotizar(2.5)
		"nico":
			if p._pulso <= 0.0 and p._passo < 3:
				p._pulso += 0.4
				var tinta: Color = TINTAS[p._passo]
				for k in 3:
					Tinta.pincelada(pai, raio * (0.4 + 0.3 * k), raio * 0.24, 250, onde + Vector3(0, 0.15 + 0.1 * p._passo, 0), tinta if k % 2 == 0 else tinta.lightened(0.35), 1.6, 1.0, 1.0 if p._passo % 2 else -1.0, 0.0)
				Efeitos.estilhacos(pai, onde, tinta, 50, 16.0)
				p.modelo.cortar(p._passo % 2, 0.4)
				Som.tocar("foice")
				for ini in p._inimigos_ate(raio, onde):
					p._ferir_com_ult(ini, 45, (ini.global_position - onde).normalized() * 3.0)
					if ini.vida.atual > 0:
						if p._passo == 0:
							ini.queimar(12.0 * p.stats.dano, 4.0)
						elif p._passo == 1:
							ini.esfriar(1.0)
				if p._passo == 2:
					for m in p.equipe.vivos():
						m.vida.curar(20 + int(p.stats.hab_cura))
				p._passo += 1
		"kaik":
			if fim:
				Efeitos.feixe(pai, p.global_position + p.olhar * 1.8, p.ficha.cor, 1.0, 0.35)
				Efeitos.carimbo(pai, p.global_position, "FIM DO EXPEDIENTE!", 0.7)
				Efeitos.onda(pai, p.global_position, raio + 1.5, p.ficha.cor, 0.0)
				Som.tocar("impacto_forte", 2.0)
				p.modelo.erguer()
				for ini in p._inimigos_ate(raio + 1.5):
					p._ferir_com_ult(ini, 120, (ini.global_position - p.global_position).normalized() * 20.0)
				return true
			if p._pulso <= 0.0:
				p._pulso += 0.09
				p._passo += 1
				p.modelo.socar(p._passo % 2, 0.09)
				Som.tocar("impacto", -5.0)
				var punho := Vector3(randf_range(-1.3, 1.3), randf_range(0.5, 1.7), -randf_range(1.6, 3.4))
				soco(p.modelo, punho, p.ficha.cor)
				# Punhos em toda a volta, porque a ult acerta em toda a volta.
				for k in 3:
					var giro := p._passo * 0.9 + k * TAU / 3.0
					var bate := p.global_position + Vector3(cos(giro), 0, sin(giro)) * randf_range(1.8, raio)
					Efeitos.estilhacos(pai, bate, p.ficha.cor, 5, 8.0)
					Efeitos.onda(pai, bate, 1.3, p.ficha.cor if k else Color("ff8a2e"), 0.0)
				if p._passo % 6 == 0:
					Efeitos.onda(pai, p.global_position, raio, Color("fff6dc"), 0.0)
					Som.tocar("impacto_forte", -4.0)
				for ini in p._inimigos_ate(raio):
					p._ferir_com_ult(ini, 14, Vector3.ZERO)
			p.velocity = Vector3.ZERO
			return true
	return false


# Desenhos

static func fumaca(pai: Node3D, pos: Vector3, raio: float, quantas: int, tempo: float) -> void:
	var f := CPUParticles3D.new()
	f.mesh = Formas.esfera(0.75)
	f.material_override = Formas.material(Color(FUMACA, 0.42), 0.2)
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.amount = quantas
	f.lifetime = minf(1.6, tempo)
	f.explosiveness = 0.3
	f.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	f.emission_sphere_radius = raio
	f.direction = Vector3.UP
	f.gravity = Vector3.ZERO
	f.initial_velocity_min = 0.3
	f.initial_velocity_max = 1.1
	f.scale_amount_min = 0.4 if raio > 1.0 else 0.15
	f.scale_amount_max = 1.3 if raio > 1.0 else 0.4
	f.position = pos
	pai.add_child(f)
	var t := f.create_tween()
	t.tween_interval(maxf(0.1, tempo - 0.4))
	t.tween_callback(func() -> void: f.emitting = false)
	t.tween_interval(1.7)
	t.tween_callback(f.queue_free)


static func soco(pai: Node3D, pos: Vector3, tom: Color) -> void:
	var m := Formas.peca(pai, Formas.caixa(Vector3(0.42, 0.36, 0.42)), pos, Formas.material(tom.lightened(0.3), 0.8))
	var t := m.create_tween()
	t.tween_property(m, "position:z", pos.z - 0.9, 0.09)
	t.tween_callback(m.queue_free)


static func moto(quem: Node3D, tempo: float) -> void:
	var m := Node3D.new()
	(quem as Personagem).modelo.add_child(m)
	m.position.y = -0.1
	var preto := Formas.fixo(Color("26222c"))
	var pintura := Formas.fixo(Color("e0392f"))
	for z: float in [-0.95, 0.8]:
		var roda := Formas.peca(m, Formas.cilindro(0.4, 0.2), Vector3(0, 0.3, z), preto)
		roda.rotation.z = PI / 2.0
	Formas.peca(m, Formas.caixa(Vector3(0.36, 0.32, 1.1)), Vector3(0, 0.62, -0.1), pintura)
	Formas.peca(m, Formas.caixa(Vector3(0.3, 0.12, 0.8)), Vector3(0, 0.82, 0.35), preto)
	Formas.peca(m, Formas.caixa(Vector3(1.0, 0.08, 0.08)), Vector3(0, 1.1, -0.7), preto)
	Formas.peca(m, Formas.esfera(0.16), Vector3(0, 0.92, -0.95), Formas.fixo(Color("fff0a8"), 2.0))
	Formas.peca(m, Formas.caixa(Vector3(0.75, 0.7, 0.65)), Vector3(0, 1.2, 1.0), Formas.fixo(Color("ff8a2e")))
	var t := m.create_tween()
	t.tween_interval(tempo)
	t.tween_callback(m.queue_free)


## O cavalo que atravessou a pista. Ele sai correndo inteiro.
static func cavalo(pai: Node3D, pos: Vector3, rumo: Vector3) -> void:
	var c := Node3D.new()
	pai.add_child(c)
	var pelo := Formas.fixo(Color("8a5530"))
	var crina := Formas.fixo(Color("2e1c14"))
	Formas.peca(c, Formas.caixa(Vector3(0.8, 0.85, 1.9)), Vector3(0, 1.5, 0), pelo)
	var pescoco := Formas.peca(c, Formas.caixa(Vector3(0.45, 1.1, 0.5)), Vector3(0, 2.2, -1.0), pelo)
	pescoco.rotation.x = -0.45
	Formas.peca(c, Formas.caixa(Vector3(0.42, 0.42, 0.95)), Vector3(0, 2.7, -1.5), pelo)
	Formas.peca(c, Formas.caixa(Vector3(0.16, 1.0, 0.3)), Vector3(0, 2.5, -0.75), crina)
	Formas.peca(c, Formas.caixa(Vector3(0.18, 0.9, 0.2)), Vector3(0, 1.4, 1.1), crina)
	for x: float in [-0.28, 0.28]:
		for z: float in [-0.75, 0.75]:
			Formas.peca(c, Formas.caixa(Vector3(0.22, 1.1, 0.24)), Vector3(x, 0.55, z), pelo)
	c.rotation.y = atan2(-rumo.x, -rumo.z)
	c.position = pos - rumo * 7.0
	var t := c.create_tween()
	for i in 6:
		t.tween_property(c, "position", pos + rumo * (-7.0 + 5.0 * (i + 0.5)) + Vector3(0, 0.9, 0), 0.1)
		t.tween_property(c, "position", pos + rumo * (-7.0 + 5.0 * (i + 1)), 0.1)
	t.tween_callback(c.queue_free)


static func bomba(pai: Node3D, ponto: Vector3, tempo: float) -> void:
	Tinta.pincelada(pai, 5.0, 0.6, 360, ponto + Vector3(0, 0.08, 0), Color("ff4d4d"), tempo * 1.6, 0.0, 1.0, 0.0)
	var b := Node3D.new()
	pai.add_child(b)
	Formas.peca(b, Formas.esfera(1.1), Vector3.ZERO, Formas.fixo(Color("3a4152")))
	Formas.peca(b, Formas.cilindro(1.1, 1.6), Vector3(0, 0.8, 0), Formas.fixo(Color("3a4152")))
	Formas.peca(b, Formas.cilindro(1.14, 0.35), Vector3(0, 0.6, 0), Formas.fixo(Color("ffd84d"), 0.6))
	for i in 4:
		var asa := Formas.peca(b, Formas.caixa(Vector3(0.12, 1.0, 1.0)), Vector3(sin(i * PI / 2.0), 0, cos(i * PI / 2.0)) * 0.9 + Vector3(0, 2.0, 0), Formas.fixo(Color("d8362f")))
		asa.rotation.y = i * PI / 2.0
	b.position = ponto + Vector3(0, 20, 0)
	var t := b.create_tween()
	t.tween_property(b, "position", ponto + Vector3(0, 0.8, 0), tempo).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(b.queue_free)


static func cogumelo(pai: Node3D, ponto: Vector3) -> void:
	var c := Node3D.new()
	c.position = ponto
	pai.add_child(c)
	Formas.peca(c, Formas.cilindro(1.0, 4.5, 0.7), Vector3(0, 2.2, 0), Formas.fixo(Color("ff9a3d"), 0.8))
	for i in 7:
		var a := i * TAU / 6.0
		var fora := 0.0 if i == 6 else 1.5
		Formas.peca(c, Formas.esfera(1.5), Vector3(cos(a) * fora, 4.8 + (0.7 if i == 6 else 0.0), sin(a) * fora), Formas.fixo(Color("ffcf5a") if i % 2 else Color("ff7a2f"), 0.7))
	c.scale = Vector3.ONE * 0.1
	var t := c.create_tween()
	t.tween_property(c, "scale", Vector3.ONE, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	t.tween_interval(0.5)
	t.tween_property(c, "scale", Vector3(1.4, 0.02, 1.4), 0.3)
	t.tween_callback(c.queue_free)
