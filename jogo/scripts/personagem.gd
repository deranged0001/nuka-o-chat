class_name Personagem
extends CharacterBody3D

## Serve para quem é controlado pela pessoa e para os recrutados.

## Passou por dentro de um golpe na hora do dash.
signal escapou
signal acertou(forte: bool, alvo: Node3D)
signal ferido(quem: Personagem)
signal ult_pronta(quem: Personagem)
signal ult_caiu(quem: Personagem)

const VELOCIDADE_DASH := 31.0
const VELOCIDADE_ENTREGA := 22.0
const DURACAO_DASH := 0.17
## Começa simples: um só, e demora. A carta Fôlego melhora os dois.
const RECARGA_DASH := 1.5
const RECARGA_COM_FOLEGO := 1.0
## Quanto tempo depois do dash o golpe ainda sai como investida.
const JANELA_INVESTIDA := 0.35
const FORCA_INVESTIDA := 1.5
const PROTECAO_APOS_DANO := 0.5
const DANO_RECRUTA := 0.5
const PAGINAS := 8
const CARGA_CHEIA := 0.9
const CARGA_MINIMA := 0.3
## Aboema: tempo entre acordes e folga para acertar.
const BATIDA := 0.55
const FOLGA := 0.16
const CARGA_ULT := 2600.0
## Preparo de cada ult: arremesso, voadora, leitura do patch, subida ao palco e queda do céu.
const TEMPO_SALTO := {"iuri": 0.35, "bampa": 0.4, "dantas": 0.3, "aboema": 0.35, "junin": 0.7,
		"crusi": 0.25, "zurui": 0.25, "markin": 0.3, "naka": 0.75, "italos": 0.55, "gian": 0.4, "nico": 0.3, "kaik": 0.3}
const RAIO_ULT := {"iuri": 7.0, "bampa": 3.5, "dantas": 14.0, "aboema": 4.5, "junin": 6.5,
		"crusi": 15.0, "zurui": 15.0, "markin": 7.0, "naka": 10.0, "italos": 5.0, "gian": 7.0, "nico": 9.0, "kaik": 4.5}
const TEMPO_SHOW := 4.0
const PULSO_SHOW := 0.8
## Iuri: o redemoinho fica no lugar e gira sozinho.
const TEMPO_REDEMOINHO := 2.4
const PULSO_REDEMOINHO := 0.3
## Bampa: largura da voadora e distância mínima dela.
const LARGURA_VOADORA := 2.2
const VOADORA_MINIMA := 9.0
## Dantas: uma martelada por inimigo, dos mais fortes para os mais fracos.
const MARTELADAS := 12
const PULSO_MARTELO := 0.13
## Junin: pulo do ataque e tempo sem bônus depois de ouvir "Jorge".
const TEMPO_PULO := 0.3
const ALCANCE_PULO := 4.0
const TEMPO_JORGE := 4.0
const RAIO_PORTEIRO := 7.0
const GOLPES_ATE_JORGE := 3

var id: String
var ficha: Dictionary
var controlado: bool
var equipe: Equipe
var vida: Vida
var stats := Elenco.stats_iniciais()
var poderes := {}
var modelo: Modelo
var olhar := Vector3.FORWARD
var usando_controle := false
## Tempo até voltar o próximo dash gasto.
var espera_dash := 0.0
var dashes := 1
var espera_habilidade := 0.0
## Enche com o dano do time.
var carga_ult := 0.0
## Só carga, só pente e só ritmo.
var carga := 0.0
var paginas := PAGINAS
var volume := 0
## Contagem da arma dos oito da `Turma`: tragos, reclamações, tintas, socos.
var conta := 0
## Qual golpe da sequência saiu por último.
var golpe_n := 0
var acertos := 0
var revolta := 0
var ritmo := 1.0
## Segundos do embalo do Zurui e da hora extra do Kaik.
var animo := 0.0
var entregando := false

## Zoeira do caranguejo: só o Bampa pega, e só deixa um pouco mais lento.
var trauma := 0.0
var raio_corpo := 0.5
## Do último golpe: o som que a arma faz ao acertar e se foi crítico.
var _batida := ""
var _critico := false

var _golpes: Array[Golpe] = []
var _golpe_forte := false
var _dash_restante := 0.0
var _pedido_dash := 0.0
var _investida := 0.0
## Enquanto dura, abater devolve o dash.
var _devolve := 0.0
var _escapou := false
var _direcao_dash := Vector3.ZERO
var _protecao := 0.0
var _imune := 0.0
var _espera_ataque := 0.0
var _janela_combo := 0.0
var _barra_vida: MeshInstance3D
var _rastro_vida := 1.0
var _combo := 0
var _golpe_cura := false
var _livro: Projetil
var _desde_ataque := 9.0
var _pode_carregar := false
var _medidor: MeshInstance3D
var _salto := 0.0
var _salto_de := Vector3.ZERO
var _salto_para := Vector3.ZERO
var _show := 0.0
var _pulso := 0.0
## Redemoinho e marteladas: seguem sozinhos enquanto a pessoa luta.
var _zona := 0.0
var _passo := 0
var _rumo_ult := Vector3.FORWARD
var _condenados: Array[Inimigo] = []
var _atingidos: Array[Inimigo] = []
var _acorde := 0
var _pulo := 0.0
var _velocidade_pulo := Vector3.ZERO
var _jorge := 0.0
var _destaque := 0.0
var _golpes_levados := 0
var _mira := Vector3.ZERO
var _pedido_ataque := 0.0
var _impulso := Vector3.ZERO
var _andar := Vector3.ZERO
var _poeira: CPUParticles3D
var _balao := Label3D.new()
var _tempo_balao := 0.0


func _init(qual: String, eh_controlado := true) -> void:
	id = qual
	ficha = Elenco.FICHAS[qual]
	controlado = eh_controlado
	vida = Vida.new(ficha.vida)
	modelo = Modelo.new(qual)


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	collision_layer = 2
	collision_mask = 1 | 4
	add_to_group("time")
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.4
	capsula.height = 1.7
	Formas.colisao(self, capsula, Vector3(0, 0.85, 0))
	add_child(vida)
	add_child(modelo)
	modelo.rastro = Color(ficha.cor).lightened(0.35) if controlado else Color.TRANSPARENT
	add_child(_extras)
	_poeira = Efeitos.poeira(self)
	var cor: Color = ficha.cor
	Tinta.anel(self, 0.72, 0.24, cor if controlado else cor.darkened(0.35))
	if controlado and ficha.estilo in ["carga", "ritmo"]:
		_medidor = Tinta.anel(self, 1.0, 0.28, ficha.cor, 0.06, 12.0)
		_medidor.hide()
	var luz := OmniLight3D.new()
	luz.light_color = Color(ficha.cor)
	luz.light_energy = 1.8 if controlado else 0.6
	luz.omni_range = 6.0 if controlado else 4.5
	luz.position = Vector3(0.6, 2.4, 0.8)
	add_child(luz)
	_balao.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_balao.no_depth_test = true
	_balao.font_size = 40
	_balao.outline_size = 14
	_balao.pixel_size = 0.008
	_balao.position.y = 3.0 if controlado else 2.6
	if controlado:
		_barra_vida = Tinta.barrinha(self, 2.45, Vector2(1.9, 0.34))
	_balao.hide()
	add_child(_balao)
	vida.morreu.connect(_ao_cair)


func nivel(poder_id: String) -> int:
	return poderes.get(poder_id, 0)


## Alguma fusão com este efeito? Sem "efeito" na ficha, vale o próprio id dela.
func tem(efeito: String) -> bool:
	for f: Dictionary in Elenco.FUSOES[id]:
		if f.get("efeito", f.id) == efeito and nivel(f.id) > 0:
			return true
	return false


var _regenera := 0.0
var _extras := Extras.new(self)


func somar_stat(stat: String, valor: float) -> void:
	if stat == "vida":
		vida.aumentar(int(valor))
	else:
		stats[stat] = maxf(0.3, stats[stat] + valor) if stat == "recarga" else stats[stat] + valor


func recarga_total() -> float:
	return ficha.recarga * stats.recarga


func dano_final(base: float) -> int:
	var d: float = base * stats.arma * stats.dano * (1.0 + bonus_protagonista()) * Turma.bonus(self) \
			* (1.0 + stats.furia * (1.0 - float(vida.atual) / vida.maxima))
	if equipe and equipe.euforia > 0.0:
		d *= 2.0
	if not controlado:
		d *= DANO_RECRUTA
	return maxi(1, roundi(d))


## Só o Junin: de 0 a 1, cresce com a vida perdida.
func bonus_protagonista() -> float:
	if id != "junin":
		return 0.0
	if _destaque > 0.0:
		return 1.0
	return 0.0 if _jorge > 0.0 else 1.0 - float(vida.atual) / vida.maxima


func velocidade_para(entrada: Vector2) -> Vector3:
	var e := entrada.limit_length(1.0)
	return Vector3(e.x, 0, e.y) * float(ficha.velocidade) * float(stats.velocidade) * (equipe.pressa() if equipe else 1.0) * (0.88 if trauma > 0.0 else 1.0)


func iniciar_dash(direcao: Vector3) -> bool:
	if vida.atual <= 0 or dashes <= 0 or _dash_restante > 0.0:
		return false
	direcao.y = 0.0
	_direcao_dash = direcao.normalized() if direcao.length() > 0.01 else olhar
	if _pulo > 0.0:
		_parar_pulo()
		_espera_ataque = 0.2
	_extras.novo_dash()
	_dash_restante = DURACAO_DASH
	dashes -= 1
	if espera_dash <= 0.0:
		espera_dash = recarga_do_dash()
	if controlado:
		# O dash corta a recuperação do golpe anterior.
		_espera_ataque = minf(_espera_ataque, 0.2 if ficha.estilo == "salto" else 0.0)
		_investida = DURACAO_DASH + JANELA_INVESTIDA
	_escapou = false
	vida.invulneravel = true
	collision_mask = 1
	_impulso = Vector3.ZERO
	Som.tocar("dash", -4.0, 1.0 if dashes > 0 else 1.18)
	Efeitos.onda(get_parent(), global_position, 1.5, ficha.cor, 0.0)
	modelo.deslizar(DURACAO_DASH, _direcao_dash, ficha.cor)
	return true


func recarga_do_dash() -> float:
	return RECARGA_COM_FOLEGO if nivel("folego") >= 1 else RECARGA_DASH


func cabem_dashes() -> int:
	return 2 if nivel("folego") >= 2 else 1


func devolver_dash() -> void:
	if nivel("folego") < 3:
		return
	dashes = mini(cabem_dashes(), dashes + 1)
	if dashes == cabem_dashes():
		espera_dash = 0.0


func atacar() -> bool:
	if vida.atual <= 0 or _espera_ataque > 0.0 or _dash_restante > 0.0:
		return false
	var i := 0
	match ficha.estilo:
		"combo":
			i = _combo if _janela_combo > 0.0 else 0
			_combo = (i + 1) % 3
			if not _golpear(i, stats.terceiro if i == 2 else 1.0, i == 2):
				return false
			if i == 2 and nivel("churrascao") > 0:
				_extras.por_no_chao("fogo", 3.2)
			return true
		"carga":
			_combo = (_combo + 1) % 3 if _janela_combo > 0.0 or not controlado else 1
			# O recrutado não segura o botão: gira a cada terceiro ataque.
			if not controlado and _combo == 0:
				return girar(1.0)
			# Ida, volta e um giro no ar. O dano é igual nos três.
			return _golpear(0, 1.0, false, [3, 0, 1][_combo])
		"pente":
			if is_instance_valid(_livro):
				return false
			if paginas <= 0:
				paginas = PAGINAS
				return _golpear(1, 1.0, true)
			paginas -= 1
			return _golpear(0)
		"ritmo":
			if not controlado:
				volume = mini(volume + 1, 2)
			elif no_tempo():
				volume = mini(volume + 1, 3)
			else:
				volume = maxi(volume - 1, 0)
			_golpear(volume, 1.0, volume == 3)
			_golpe_cura = volume == 3
			_extras.acorde_cheio = volume == 3
			if not controlado:
				_espera_ataque = BATIDA / maxf(0.4, stats.cadencia)
			_desde_ataque = 0.0
			return true
		"salto":
			var d := ponto_mirado() - global_position if controlado else olhar * float(ficha.distancia)
			d.y = 0.0
			_velocidade_pulo = d.limit_length(ALCANCE_PULO) / TEMPO_PULO
			_pulo = TEMPO_PULO
			_espera_ataque = TEMPO_PULO + 0.1
			modelo.erguer()
			Som.tocar("dash", -8.0 if controlado else -15.0)
			return true
		"turma":
			return Turma.atacar(self)
	return false


func _parar_pulo() -> void:
	_pulo = 0.0
	modelo.position.y = 0.0


## Golpe carregado da foice. `forca_carga` vai de 0 a 1.
func girar(forca_carga: float) -> bool:
	if vida.atual <= 0 or _espera_ataque > 0.0 or _dash_restante > 0.0:
		return false
	_golpear(1, lerpf(0.5, 1.0, forca_carga), true, 2)
	if forca_carga >= 1.0 and nivel("inferno") > 0:
		_extras.por_no_chao("fogo", ficha.golpes[1].raio * stats.alcance)
	return true


func no_tempo() -> bool:
	return absf(_desde_ataque * stats.cadencia - BATIDA) <= FOLGA


## O que a pessoa precisa saber sobre a própria arma, para a tela.
func texto_arma() -> String:
	match ficha.estilo:
		"pente":
			return "Livro voltando..." if is_instance_valid(_livro) else ("Próximo: livro" if paginas == 0 else "Páginas: %d de %d" % [paginas, PAGINAS])
		"ritmo":
			return "Volume: %d de 3" % volume
		"carga":
			return "Giro: %d%%" % roundi(minf(1.0, carga / CARGA_CHEIA) * 100.0)
		"salto":
			return "Chamaram de Jorge: sem bônus" if _jorge > 0.0 and _destaque <= 0.0 else "Protagonista: +%d%% de dano" % roundi(bonus_protagonista() * 100.0)
		"turma":
			return Turma.texto_arma(self)
	return ""


func texto_poder(poder: Dictionary) -> String:
	if poder.has("textos"):
		return poder.textos[mini(nivel(poder.id), poder.textos.size() - 1)]
	return poder.texto if controlado else poder.get("texto_ult", poder.texto)


func _golpear(i: int, fator := 1.0, forte := false, animacao := -1) -> bool:
	var g: Dictionary = ficha.golpes[i]
	_batida = g.get("bate", ficha.bate)
	_critico = false
	# O golpe sai para onde a pessoa mira, mesmo no meio da virada.
	modelo.rotation.y = atan2(-olhar.x, -olhar.z)
	if randf() < stats.critico:
		fator *= 2.0
		forte = true
		_critico = true
	if _investida > 0.0:
		_investida = 0.0
		_devolve = 0.4
		fator *= FORCA_INVESTIDA
	_golpe_forte = forte
	_golpe_cura = false
	_espera_ataque = g.espera / (maxf(0.4, stats.cadencia) * ritmo * (equipe.furor() if equipe else 1.0))
	_janela_combo = _espera_ataque + 0.5
	var dano := dano_final(g.dano * fator)
	if g.tipo == "corte":
		_cortar(i if animacao < 0 else animacao, g, dano)
	else:
		_atirar(g, dano)
	Som.tocar(g.som, 0.0 if controlado else -9.0)
	return true


func carga_ult_total() -> float:
	return CARGA_ULT * float(ficha.get("carga_ult", 1.0)) * stats.recarga


func carregar_ult(dano: int) -> void:
	if vida.atual <= 0 or em_ult() or carga_ult >= carga_ult_total():
		return
	carga_ult = minf(carga_ult + dano, carga_ult_total())
	if carga_ult >= carga_ult_total():
		if controlado:
			falar("Ult pronta! Aperta R!")
		ult_pronta.emit(self)


func em_ult() -> bool:
	return _salto > 0.0 or _show > 0.0 or _zona > 0.0


func pode_ult() -> bool:
	return vida.atual > 0 and not em_ult() and carga_ult >= carga_ult_total()


## O Bampa atravessa o alvo em linha reta. Quem joga de Aboema toca de onde está.
func alvo_da_ult(ponto: Vector3) -> Vector3:
	if id == "aboema" and controlado:
		return global_position
	if id == "bampa":
		var d := ponto - global_position
		d.y = 0.0
		var rumo := d.normalized() if d.length() > 0.1 else olhar
		return global_position + rumo * maxf(d.length() + 3.0, VOADORA_MINIMA)
	return Turma.alvo_da_ult(self, ponto)


## Prepara e solta a ult no ponto.
func usar_ult(ponto: Vector3) -> bool:
	if not pode_ult():
		return false
	carga_ult = 0.0
	carga = 0.0
	_pode_carregar = false
	_dash_restante = 0.0
	_golpes.clear()
	_parar_pulo()
	_salto = TEMPO_SALTO[id]
	_atingidos.clear()
	_salto_de = global_position
	_salto_para = ponto
	var d := ponto - global_position
	if d.length() > 0.1:
		olhar = d.normalized()
	vida.invulneravel = true
	modelo.erguer()
	falar(ficha.falas_ult.pick_random())
	Som.tocar("dash")
	match id:
		"iuri":
			Efeitos.arremesso(get_parent(), global_position, ponto, ficha.cor, _salto)
		"dantas":
			Efeitos.livro_aberto(self, _salto + MARTELADAS * PULSO_MARTELO)
		"aboema", "junin":
			Efeitos.queda(get_parent(), id, ponto, ficha.cor, _salto, TEMPO_SHOW + stats.hab_tempo if id == "aboema" else 0.9)
		_:
			Turma.preparar_ult(self, ponto)
	return true


## Onde a pessoa está mirando: o mouse, ou o inimigo mais perto no controle.
func ponto_mirado() -> Vector3:
	if not usando_controle:
		return global_position + (_mira - global_position).limit_length(15.0)
	var alvo: Inimigo = null
	for ini in _inimigos_ate(15.0):
		if alvo == null or ini.global_position.distance_to(global_position) < alvo.global_position.distance_to(global_position):
			alvo = ini
	return alvo.global_position if alvo else global_position + olhar * 5.0


## Troca de sala: nada em andamento passa de uma para outra.
func interromper() -> void:
	_golpes.clear()
	_salto = 0.0
	modelo.position.y = 0.0
	modelo.rotation.x = 0.0
	_show = 0.0
	_zona = 0.0
	carga = 0.0
	entregando = false
	_parar_pulo()


func _cair_da_ult() -> void:
	var tempo: float = stats.hab_tempo
	ult_caiu.emit(self)
	Som.tocar("ult_queda", 3.0)
	match id:
		"iuri":
			_zona = TEMPO_REDEMOINHO
			_pulso = 0.0
			Efeitos.redemoinho(get_parent(), _salto_para, RAIO_ULT.iuri, ficha.cor, TEMPO_REDEMOINHO)
		"bampa":
			Efeitos.impacto(get_parent(), id, global_position, ficha.cor, RAIO_ULT.bampa)
			for ini in _inimigos_ate(RAIO_ULT.bampa):
				_ferir_com_ult(ini, 40, (ini.global_position - global_position).normalized() * 18.0)
			for m in equipe.vivos():
				m.vida.proteger(20 + int(tempo * 4.0))
				Efeitos.onda(m, Vector3.ZERO, 1.6, Color("6fd8ff"), 0.1)
		"dantas":
			_condenados = _inimigos_ate(RAIO_ULT.dantas)
			for ini in _condenados:
				ini.enfraquecer(6.0 + tempo)
			_condenados.sort_custom(func(a: Inimigo, b: Inimigo) -> bool: return a.vida.atual > b.vida.atual)
			_condenados = _condenados.slice(0, MARTELADAS)
			_zona = MARTELADAS * PULSO_MARTELO
			_pulso = 0.0
			Efeitos.impacto(get_parent(), id, global_position, ficha.cor, RAIO_ULT.dantas)
		"aboema":
			_show = TEMPO_SHOW + tempo
			_acorde = 0
			_pulso = 0.0
			Efeitos.impacto(self, id, Vector3.ZERO, ficha.cor, RAIO_ULT.aboema)
		"junin":
			Efeitos.impacto(get_parent(), id, global_position, ficha.cor, RAIO_ULT.junin)
			for ini in _inimigos_ate(RAIO_ULT.junin):
				_ferir_com_ult(ini, 100 * (1.0 + bonus_protagonista()), Vector3.ZERO)
				if ini.vida.atual > 0:
					ini.travar(1.5 + tempo * 0.5)
					ini.empurrar((ini.global_position - global_position).normalized() * 14.0)
		_:
			Turma.ult(self)


## Iuri: puxa rodando e, no fim, tranca quem sobrou. Dantas: bate o martelo em um por vez.
func _girar_zona(delta: float) -> void:
	_zona -= delta
	_pulso -= delta
	if id == "dantas":
		if _pulso <= 0.0:
			_pulso += PULSO_MARTELO
			while not _condenados.is_empty():
				var reu: Variant = _condenados.pop_front()
				if is_instance_valid(reu) and reu.vida.atual > 0:
					Efeitos.martelada(get_parent(), reu.global_position, ficha.cor)
					Som.tocar("impacto_forte", -4.0)
					_ferir_com_ult(reu, 45, Vector3.ZERO)
					break
		return
	if _zona <= 0.0:
		Efeitos.carimbo(get_parent(), _salto_para, "BARRADOS!", 0.8)
		Efeitos.onda(get_parent(), _salto_para, RAIO_ULT.iuri, ficha.cor, 0.0)
		Som.tocar("impacto_forte")
		for ini in _inimigos_ate(RAIO_ULT.iuri, _salto_para):
			_ferir_com_ult(ini, 30 + stats.hab_dano, Vector3.ZERO)
			if ini.vida.atual > 0:
				ini.travar(3.0 + float(stats.hab_tempo))
	elif _pulso <= 0.0:
		_pulso += PULSO_REDEMOINHO
		Som.tocar("foice", -6.0)
		for ini in _inimigos_ate(RAIO_ULT.iuri, _salto_para):
			_ferir_com_ult(ini, 8, Vector3.ZERO)
			if ini.vida.atual > 0:
				var d := _salto_para - ini.global_position
				# Velocidade que para perto do centro, com a freada do empurrão, e um tanto de lado para rodar.
				var puxao := sqrt(60.0 * maxf(0.0, d.length() - 1.3))
				ini.empurrar((d.normalized() + d.normalized().cross(Vector3.UP) * 0.45) * puxao)


## O show cresce: cada acorde alcança mais longe que o anterior.
func _pulsar_show() -> void:
	var raio: float = RAIO_ULT.aboema + minf(_acorde, 5.0)
	_acorde += 1
	for ini in _inimigos_ate(raio):
		_ferir_com_ult(ini, 22, (ini.global_position - global_position).normalized() * 5.0)
	for m in equipe.vivos():
		m.vida.curar(4 + int(stats.hab_cura / 5.0))
	for i in 3:
		Efeitos.onda(get_parent(), global_position, raio * (0.4 + i * 0.3), Color.from_hsv(randf(), 0.6, 1.0), 0.09 * i)
	Efeitos.estilhacos(get_parent(), global_position, Color.from_hsv(randf(), 0.6, 1.0), 24, 11.0)
	modelo.tocar(PULSO_SHOW)
	Som.tocar("guitarra%d" % randi_range(1, 3))


func _ferir_com_ult(ini: Inimigo, base: float, impulso: Vector3) -> void:
	if ini.receber(roundi(base * stats.dano), impulso, false):
		if id in ["bampa", "junin"]:
			Efeitos.feixe(get_parent(), ini.global_position, ficha.cor, 0.1, 0.22)
		acertou.emit(true, ini)


func usar_habilidade() -> bool:
	if vida.atual <= 0 or espera_habilidade > 0.0:
		return false
	espera_habilidade = recarga_total()
	modelo.erguer()
	Som.tocar("habilidade")
	var tempo: float = stats.hab_tempo
	match id:
		"iuri":
			Efeitos.portaria(get_parent(), global_position, RAIO_PORTEIRO, ficha.cor)
			Efeitos.carimbo(get_parent(), global_position + Vector3(0, 0.6, 0), "BARRADO!", 0.4)
			for ini in _inimigos_ate(RAIO_PORTEIRO):
				if ini.receber(roundi((25.0 + stats.hab_dano) * stats.dano), Vector3.ZERO):
					acertou.emit(true, ini)
				if ini.vida.atual > 0:
					ini.travar(3.0 + tempo)
					Efeitos.jaula(ini, (3.0 + tempo) * (0.5 if ini.campeao else 1.0))
			falar("Tá barrado!")
		"bampa":
			equipe.euforia = 6.0 + tempo
			for m in equipe.vivos():
				Efeitos.aura(m, ficha.cor, equipe.euforia)
			Efeitos.carimbo(get_parent(), global_position + Vector3(0, 0.6, 0), "DANO 2X!", 0.4)
			falar("EU TOPO!")
		"dantas":
			for m in equipe.vivos():
				m.imunizar(3.0 + tempo)
				Efeitos.aura(m, Color("6fd8ff"), 3.0 + tempo)
			Efeitos.carimbo(get_parent(), global_position + Vector3(0, 0.6, 0), "IMUNE!", 0.4)
			falar("Habeas corpus!")
		"aboema":
			for m in equipe.vivos():
				m.vida.curar(25 + int(stats.hab_cura))
				Efeitos.aura(m, Color("8cff6b"), 1.0)
			Efeitos.carimbo(get_parent(), global_position + Vector3(0, 0.6, 0), "+%d DE VIDA" % (25 + int(stats.hab_cura)), 0.4)
			for ini in _inimigos_ate(6.0):
				ini.travar(1.5 + tempo)
			for i in 3:
				Efeitos.onda(get_parent(), global_position, 2.0 + i * 2.0, Color.from_hsv(i * 0.3, 0.6, 1.0), 0.09 * i)
			Efeitos.estilhacos(get_parent(), global_position, ficha.cor, 24, 11.0)
			Som.tocar("guitarra3")
			falar("Solo!")
		"junin":
			_destaque = 5.0 + tempo
			_jorge = 0.0
			Efeitos.aura(self, ficha.cor, _destaque)
			Efeitos.carimbo(get_parent(), global_position + Vector3(0, 0.6, 0), "PROTAGONISTA!", 0.4)
			falar("Agora é minha cena!")
		_:
			Turma.habilidade(self)
	return true


func imunizar(tempo: float) -> void:
	_imune = maxf(_imune, tempo)
	vida.invulneravel = true


## A onda da maré pega até quem acabou de levar golpe. Armadura, esquiva e dash não salvam.
func afogar(fracao: float, impulso: Vector3) -> void:
	if _imune > 0.0:
		return
	vida.invulneravel = false
	vida.ferir(roundi(vida.maxima * fracao))
	_impulso = impulso
	_protecao = PROTECAO_APOS_DANO
	vida.invulneravel = true
	Formas.piscar(modelo, Chefe.AZUL, 0.3)
	Som.tocar("dano", 0.0 if controlado else -8.0)


## Vida em cima da cabeça: verde, amarela, e vermelha piscando no fim. O branco é o que acabou de sair.
func _mostrar_vida(delta: float) -> void:
	if _barra_vida == null:
		return
	var parte := float(vida.atual) / vida.maxima
	_rastro_vida = maxf(parte, move_toward(_rastro_vida, parte, delta * 0.45))
	var cor := Color("4fe07a") if parte > 0.6 else (Color("ffc93c") if parte > 0.3 else Color("ff3b30"))
	if parte <= 0.3 and Time.get_ticks_msec() % 400 < 160:
		cor = Color("ffd0c8")
	_barra_vida.visible = vida.atual > 0
	_barra_vida.set_instance_shader_parameter("vida", parte)
	_barra_vida.set_instance_shader_parameter("rastro", _rastro_vida)
	_barra_vida.set_instance_shader_parameter("cor", cor)


func receber(dano: int, impulso: Vector3) -> bool:
	# Golpe de banguela.
	if dano <= 0:
		return false
	if controlado and _dash_restante > 0.0 and not _escapou:
		_escapou = true
		devolver_dash()
		escapou.emit()
	if not vida.invulneravel and randf() < stats.esquiva:
		falar("Nem pegou!")
		_protecao = PROTECAO_APOS_DANO
		vida.invulneravel = true
		return false
	var d := maxf(1.0, dano - Loja.bonus("armadura"))
	if equipe and equipe.euforia > 0.0:
		d *= 2.0
	var bloqueou := id == "bampa" and impulso.normalized().dot(olhar) < -0.05
	if bloqueou:
		d *= 0.5
	var valor := maxi(1, roundi(d))
	if not vida.ferir(valor):
		return false
	var absorve: float = stats.absorver + (0.3 if id == "iuri" else 0.0)
	if vida.atual > 0 and absorve > 0.0:
		vida.proteger(roundi(valor * absorve))
	_impulso = impulso * (0.3 if bloqueou else 1.0)
	_protecao = PROTECAO_APOS_DANO
	vida.invulneravel = true
	Formas.piscar(modelo, Color.WHITE if bloqueou else Color(1, 0.2, 0.2), 0.12)
	Som.tocar("escudo" if bloqueou else "dano", 0.0 if controlado else -8.0)
	if id == "junin" and _destaque <= 0.0:
		_golpes_levados += 1
		if _golpes_levados % GOLPES_ATE_JORGE == 0:
			_jorge = TEMPO_JORGE
			falar("Quem me chamou de Jorge?!")
	if id == "italos":
		revolta = mini(revolta + 1, 5)
	_extras.ao_apanhar()
	ferido.emit(self)
	return true


func retrato() -> Dictionary:
	return {"id": id, "poderes": poderes.duplicate(), "stats": stats.duplicate(), "maxima": vida.maxima, "vida": vida.atual,
		"escudo": vida.escudo, "ult": float(carga_ult)}


func restaurar(d: Dictionary) -> void:
	poderes = d.poderes.duplicate()
	for s: String in stats:
		stats[s] = float(d.stats.get(s, stats[s]))
	vida.maxima = d.maxima
	vida.atual = clampi(d.vida, 1, d.maxima)
	vida.escudo = clampi(d.escudo, 0, Vida.ESCUDO_MAXIMO)
	carga_ult = d.ult


func levantar(valor: int) -> void:
	vida.reviver(valor)
	set_deferred("collision_layer", 2)
	add_to_group("time")
	modelo.cair(false)


func falar(texto: String) -> void:
	_balao.text = texto
	_balao.show()
	_tempo_balao = 2.4


func falar_qualquer() -> void:
	falar(ficha.falas.pick_random())


func _input(evento: InputEvent) -> void:
	if evento is InputEventJoypadButton or (evento is InputEventJoypadMotion and absf(evento.axis_value) > 0.3):
		usando_controle = true
	elif evento is InputEventMouse or evento is InputEventKey:
		usando_controle = false


func _physics_process(delta: float) -> void:
	_tempo_balao -= delta
	if _tempo_balao <= 0.0:
		_balao.hide()
	if vida.atual <= 0:
		return
	_regenera += delta * Loja.bonus("recuperacao")
	if _regenera >= 1.0:
		_regenera -= 1.0
		vida.curar(1)
	_mostrar_vida(delta)
	if dashes < cabem_dashes():
		espera_dash -= delta
		if espera_dash <= 0.0:
			dashes += 1
			espera_dash = recarga_do_dash() if dashes < cabem_dashes() else 0.0
	_pedido_dash = maxf(0.0, _pedido_dash - delta)
	_investida = maxf(0.0, _investida - delta)
	_devolve = maxf(0.0, _devolve - delta)
	espera_habilidade = maxf(0.0, espera_habilidade - delta)
	_espera_ataque = maxf(0.0, _espera_ataque - delta)
	_desde_ataque += delta
	_janela_combo = maxf(0.0, _janela_combo - delta)
	_pedido_ataque = maxf(0.0, _pedido_ataque - delta)
	_protecao = maxf(0.0, _protecao - delta)
	_imune = maxf(0.0, _imune - delta)
	_jorge = maxf(0.0, _jorge - delta)
	trauma = maxf(0.0, trauma - delta)
	modelo.position.x = sin(Time.get_ticks_msec() * 0.06) * 0.05 if trauma > 0.0 else 0.0
	_destaque = maxf(0.0, _destaque - delta)
	animo = maxf(0.0, animo - delta)
	_dash_restante = maxf(0.0, _dash_restante - delta)
	_impulso = _impulso.move_toward(Vector3.ZERO, 45.0 * delta)

	if _salto > 0.0:
		_saltar(delta)
		return
	if _zona > 0.0:
		if ficha.estilo != "turma":
			_girar_zona(delta)
		elif Turma.durante_ult(self, delta):
			return
	if _show > 0.0:
		_show -= delta
		_pulso -= delta
		if _pulso <= 0.0:
			_pulso = PULSO_SHOW
			_pulsar_show()
		vida.invulneravel = _show > 0.0
		if controlado:
			# Quem está jogando anda durante o show.
			var passo := velocidade_para(Input.get_vector("esquerda", "direita", "cima", "baixo"))
			_mirar(passo)
			_andar_para(passo, delta)
			_virar(delta)
			velocity = _andar
			move_and_slide()
			position.y = 0.0
		return

	var andar := _comandos() if controlado else _pensar()
	_virar(delta)
	_processar_golpes(delta)

	if _dash_restante > 0.0:
		_andar = andar
		velocity = _direcao_dash * (VELOCIDADE_ENTREGA if entregando else VELOCIDADE_DASH)
		_extras.no_dash()
		Turma.no_dash(self)
	elif _pulo > 0.0:
		_pulo = maxf(0.0, _pulo - delta)
		# Passa por cima dos inimigos, mas não das paredes.
		collision_mask = 1
		velocity = _velocidade_pulo
		modelo.position.y = sin(_pulo / TEMPO_PULO * PI) * 1.6
		if _pulo <= 0.0:
			_parar_pulo()
			_golpear(0, 1.0, true)
			if nivel("meteoro") > 0:
				_extras.por_no_chao("fogo", ficha.golpes[0].raio * stats.alcance)
	else:
		entregando = false
		collision_mask = 1 | 4
		var freio := 1.0
		if carga > 0.0:
			freio = 0.7
		elif _espera_ataque > 0.0:
			freio = 0.85 if ficha.estilo == "pente" else 0.65
		_andar_para(andar * freio, delta)
		velocity = _andar + _impulso
	_atualizar_medidor()
	vida.invulneravel = _dash_restante > 0.0 or _protecao > 0.0 or _imune > 0.0
	modelo.mover = Vector3.ZERO if _pulo > 0.0 else _andar
	_poeira.emitting = _pulo <= 0.0 and _andar.length() > 3.0
	move_and_slide()
	position.y = 0.0


## Arranca e freia rápido, mas não de uma vez.
func _andar_para(alvo: Vector3, delta: float) -> void:
	_andar = _andar.move_toward(alvo, 75.0 * delta)
	modelo.mover = _andar


func _virar(delta: float) -> void:
	modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(-olhar.x, -olhar.z), 1.0 - exp(-24.0 * delta))


func _saltar(delta: float) -> void:
	_andar = Vector3.ZERO
	modelo.mover = Vector3.ZERO
	_poeira.emitting = false
	_salto = maxf(0.0, _salto - delta)
	var t: float = 1.0 - _salto / TEMPO_SALTO[id]
	modelo.rotation.y = atan2(-olhar.x, -olhar.z)
	match id:
		"bampa":
			# Voadora rasante, com os pés na frente.
			global_position = _salto_de.lerp(_salto_para, t)
			modelo.position.y = 0.9
			modelo.rotation.x = 1.15
			_atropelar()
		"aboema":
			global_position = _salto_de.lerp(_salto_para, t)
			modelo.position.y = sin(t * PI) * 2.0
		"kaik":
			# Chega na cara do alvo, sem parar em cima dele.
			var d := _salto_para - _salto_de
			global_position = _salto_de + d.limit_length(maxf(0.0, d.length() - 1.6)) * t
		"junin":
			# Some no céu e volta em cima do alvo.
			global_position = _salto_de.lerp(_salto_para, smoothstep(0.2, 0.6, t))
			modelo.position.y = 14.0 * (sin(t / 0.5 * PI / 2.0) if t < 0.5 else 1.0 - pow((t - 0.5) / 0.5, 3.0))
	if _salto <= 0.0:
		modelo.position.y = 0.0
		modelo.rotation.x = 0.0
		_cair_da_ult()


## Cada inimigo no caminho da voadora apanha uma vez e voa para o lado.
func _atropelar() -> void:
	Efeitos.estilhacos(get_parent(), global_position, Color("ff8a2e"), 7, 6.0)
	for ini: Inimigo in get_tree().get_nodes_in_group("inimigos"):
		var d := ini.global_position - global_position
		if d.length() - ini.raio_corpo > LARGURA_VOADORA or ini in _atingidos:
			continue
		_atingidos.append(ini)
		var lado := olhar.cross(Vector3.UP)
		_ferir_com_ult(ini, 70, (lado * (1.0 if d.dot(lado) >= 0.0 else -1.0) + olhar * 0.5) * 16.0)


## Iuri: o anel enche com a carga. Aboema: o anel fecha na hora do próximo acorde.
func _atualizar_medidor() -> void:
	if _medidor == null:
		return
	var tamanho := 1.0
	var no_ponto := false
	if ficha.estilo == "carga":
		_medidor.visible = carga > 0.05
		tamanho = lerpf(1.0, 4.9, minf(1.0, carga / CARGA_CHEIA))
		no_ponto = carga >= CARGA_CHEIA
	else:
		var t: float = _desde_ataque * stats.cadencia
		_medidor.visible = t <= BATIDA + FOLGA
		tamanho = lerpf(3.2, 1.0, minf(1.0, t / BATIDA))
		no_ponto = no_tempo()
	var cor := Color(1.0, 0.9, 0.3) if no_ponto else Color(ficha.cor)
	var mat: ShaderMaterial = _medidor.material_override
	mat.set_shader_parameter("raio", tamanho * 0.84)
	mat.set_shader_parameter("cor", cor)
	# No ponto certo o anel fecha e o miolo acende.
	mat.set_shader_parameter("gomos", 0.0 if no_ponto else 12.0)
	mat.set_shader_parameter("preenchido", 1.0 if no_ponto else 0.0)


func _comandos() -> Vector3:
	var andar := velocidade_para(Input.get_vector("esquerda", "direita", "cima", "baixo"))
	_mirar(andar)
	# Apertado no fim de um dash, emenda o próximo.
	if Input.is_action_just_pressed("dash"):
		_pedido_dash = 0.15
	if _pedido_dash > 0.0 and iniciar_dash(andar):
		_pedido_dash = 0.0
	if Input.is_action_just_pressed("especial"):
		usar_habilidade()
	# Guarda o clique por um instante para o combo não engolir comandos.
	if Input.is_action_just_pressed("ataque"):
		_pedido_ataque = 0.25
	var segurando := Input.is_action_pressed("ataque")
	if ficha.estilo == "carga":
		_comandar_foice(segurando)
		return andar
	# Segurar toca fora do tempo: o volume do Aboema só sobe com clique.
	var repete: bool = segurando and (ficha.estilo != "ritmo" or _desde_ataque * stats.cadencia > BATIDA + FOLGA + 0.05)
	if (_pedido_ataque > 0.0 or repete) and atacar():
		_pedido_ataque = 0.0
	return andar


func _comandar_foice(segurando: bool) -> void:
	if _pedido_ataque > 0.0 and carga <= 0.0 and atacar():
		_pedido_ataque = 0.0
		_pode_carregar = true
	if segurando and _pode_carregar:
		if _espera_ataque <= 0.0:
			if carga <= 0.0:
				modelo.preparar()
			var antes := carga
			carga += get_physics_process_delta_time() * stats.cadencia
			if antes < CARGA_CHEIA and carga >= CARGA_CHEIA:
				Som.tocar("aviso", -4.0)
		return
	# Soltar no meio do dash guarda o giro para o fim dele.
	if carga > 0.0 and _dash_restante > 0.0:
		return
	if carga >= CARGA_MINIMA:
		girar(minf(1.0, carga / CARGA_CHEIA))
	elif carga > 0.0:
		modelo.descansar()
	carga = 0.0
	if not segurando:
		_pode_carregar = false


func _mirar(andar: Vector3) -> void:
	if usando_controle:
		if andar.length() > 0.5:
			olhar = andar.normalized()
		return
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var tela := get_viewport().get_mouse_position()
	var ponto: Variant = Plane(Vector3.UP, 0.0).intersects_ray(
			camera.project_ray_origin(tela), camera.project_ray_normal(tela))
	if ponto != null:
		_mira = ponto
		var d: Vector3 = ponto - global_position
		d.y = 0.0
		if d.length() > 0.2:
			olhar = d.normalized()


## Recrutado: luta perto da pessoa e volta quando se afasta demais.
func _pensar() -> Vector3:
	var lider := equipe.protagonista()
	var ate_lider := lider.global_position - global_position
	ate_lider.y = 0.0
	if ate_lider.length() > 22.0:
		global_position = lider.global_position + Vector3(1.5, 0, 1.5)
		return Vector3.ZERO
	for z: Pezinho in get_tree().get_nodes_in_group("pezinhos"):
		var fora := (global_position - z.global_position) * Vector3(1, 0, 1)
		if z.seguro:
			# Fica batendo e sai na hora certa para chegar no verde com folga.
			if z.tempo < 1.5 + fora.length() / 4.0:
				return Vector3.ZERO if fora.length() < z.raio * 0.6 else velocidade_para(Vector2(-fora.x, -fora.z))
		elif fora.length() < z.raio + 0.4:
			var rota := fora if fora.length() > 0.1 else Vector3.RIGHT
			return velocidade_para(Vector2(rota.x, rota.z).normalized())
	var alvo: Inimigo = null
	for ini: Inimigo in get_tree().get_nodes_in_group("inimigos"):
		if ini.global_position.distance_to(lider.global_position) > 13.0 or (ini is Chefe and ini.fechado()):
			continue
		if alvo == null or ini.global_position.distance_to(global_position) < alvo.global_position.distance_to(global_position):
			alvo = ini
	var vai := Vector3.ZERO
	if alvo:
		var d := alvo.global_position - global_position
		d.y = 0.0
		if d.length() > 0.01:
			olhar = d.normalized()
		var ideal: float = ficha.distancia + alvo.raio_corpo - 0.5
		if d.length() > ideal:
			vai = _rumo(alvo.global_position)
		elif ideal > 5.0 and d.length() < ideal * 0.5:
			vai = -olhar
		if d.length() <= ideal + 0.6:
			atacar()
	elif ate_lider.length() > 3.0:
		olhar = _rumo(lider.global_position)
		vai = olhar
	return Desvio.ajustar(self, velocidade_para(Vector2(vai.x, vai.z)) * 0.92)


## Direção até o ponto, passando pelas passarelas do mapa.
func _rumo(ponto: Vector3) -> Vector3:
	var d := (equipe.sala.rumo(global_position, ponto) if is_instance_valid(equipe.sala) else ponto) - global_position
	d.y = 0.0
	return d.normalized()


func _cortar(i: int, g: Dictionary, dano: int) -> void:
	var raio: float = g.raio * stats.alcance * Turma.tamanho(self)
	var cor := Turma.cor(self)
	_golpes.append(Golpe.new(dano, raio, g.graus, g.forca))
	_impulso = olhar * float(g.avanco)
	if g.get("escudada", false):
		modelo.estocar(g.espera)
	elif g.get("onda", false):
		modelo.tocar(g.espera)
	elif g.get("pancada", false):
		modelo.esmagar(g.espera)
	elif g.get("soco", false):
		modelo.socar(i, _espera_ataque)
	else:
		modelo.cortar(i, g.espera)
	var claro := 1.0 if controlado else 0.0
	if g.get("onda", false):
		for k in 3:
			var r := raio * (0.45 + 0.27 * k)
			var faixa := Tinta.pincelada(modelo, r, 0.5, g.graus, Vector3(0, 0.7, 0), cor, 0.24 + 0.08 * k, 0.0, 1.0, claro)
			faixa.scale = Vector3(0.6, 1, 0.6)
			faixa.create_tween().tween_property(faixa, "scale", Vector3.ONE, 0.12)
	elif g.get("pancada", false):
		Tinta.pincelada(self, raio, raio * 0.4, 360, Vector3(0, 0.1, 0), ficha.cor, 0.35, 0.0, 1.0, claro)
	else:
		# O rastro varre para o mesmo lado que `Modelo.cortar` gira o tronco.
		Tinta.pincelada(modelo, raio, raio * 0.4, g.graus, Vector3(0, 0.8, 0), cor, 0.28, 1.0, 1.0 if i == 1 else -1.0, claro)


func _atirar(g: Dictionary, dano: int) -> void:
	modelo.arremessar(g.espera)
	var eh_livro: bool = g.get("livro", false)
	var quantos := 1 if eh_livro else 1 + int(stats.paginas)
	var n := golpe_n
	var batida := _batida
	var critico := _critico
	for k in quantos:
		var p := Projetil.new()
		p.direcao = olhar.rotated(Vector3.UP, deg_to_rad(12.0) * (k - (quantos - 1) / 2.0))
		p.velocidade = g.velocidade
		p.alcance = g.alcance * stats.alcance
		p.dano = dano
		p.forca = g.forca
		p.acertou.connect(func(alvo: Node3D) -> void:
			_batida = batida
			_critico = critico
			_registrar_acerto(alvo, eh_livro, n))
		if eh_livro:
			p.perfura = true
			p.volta_para = self
			_livro = p
			p.raio = 0.6
			Formas.peca(p, Formas.caixa(Vector3(0.7, 0.2, 0.85)), Vector3.ZERO, Formas.material(Color("7b3fd1"), 0.7))
			Formas.peca(p, Formas.caixa(Vector3(0.62, 0.12, 0.9)), Vector3(0.05, 0, 0), Formas.material(Color("f3ead2")))
		elif ficha.estilo == "turma":
			Turma.municao(self, p)
		else:
			Formas.peca(p, Formas.caixa(Vector3(0.42, 0.03, 0.55)), Vector3.ZERO, Formas.material(Color("fff6dc"), 0.5))
		get_parent().add_child(p)
		p.global_position = global_position + Vector3(0, 1, 0) + olhar * 0.5


func _processar_golpes(delta: float) -> void:
	for g: Golpe in _golpes.duplicate():
		for alvo in g.processar(delta, global_position, olhar, get_tree().get_nodes_in_group("inimigos")):
			_registrar_acerto(alvo, _golpe_forte)
		if g.acabou():
			_golpes.erase(g)


func _registrar_acerto(alvo: Node3D, forte: bool, n := -1) -> void:
	acertou.emit(forte and controlado, alvo)
	Som.bater(_batida, forte, _critico, 0.0 if controlado else -10.0)
	if alvo is Inimigo:
		_extras.no_acerto(alvo, id == "dantas" and forte)
		Turma.no_acerto(self, alvo, n)
	if alvo.vida.atual <= 0:
		vida.curar(int(stats.cura_abate))
		if _devolve > 0.0:
			_devolve = 0.0
			devolver_dash()
	if _golpe_cura:
		_golpe_cura = false
		for m in equipe.vivos():
			m.vida.curar(1)


func _inimigos_ate(raio: float, centro := Vector3.INF) -> Array[Inimigo]:
	if centro == Vector3.INF:
		centro = global_position
	var lista: Array[Inimigo] = []
	for ini: Inimigo in get_tree().get_nodes_in_group("inimigos"):
		if ini.global_position.distance_to(centro) <= raio:
			lista.append(ini)
	return lista


func _ao_cair() -> void:
	velocity = Vector3.ZERO
	interromper()
	if _medidor:
		_medidor.hide()
	remove_from_group("time")
	set_deferred("collision_layer", 0)
	modelo.mover = Vector3.ZERO
	_andar = Vector3.ZERO
	_poeira.emitting = false
	modelo.cair(true)
	if not controlado:
		falar("Já volto!")
