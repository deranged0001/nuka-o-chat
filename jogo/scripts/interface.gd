class_name Interface
extends CanvasLayer

signal jogar
signal rever_abertura
signal rever_morte
signal personagem_focado(id: String)
signal personagem_escolhido(id: String)
signal poder_escolhido(indice: int)
signal trocar_cartas
signal pular_poder
signal banir_carta(indice: int)
signal continuar_salva
signal continuar
signal salvar_e_sair
signal sair_sem_salvar
signal voltar_ao_menu
signal testar_chefe(mundo: int)
signal entrada_acabou
signal ir_ao_lobby

var _surgindo: Tween

const FUNDO := Color(0.07, 0.06, 0.11, 0.92)

var _hud := Visor.new()
var _clarao := ColorRect.new()
var _aviso: Label
var _tempo_aviso := 0.0
var _tela := Control.new()
var _fundo := FundoMenu.new()
var _preto := ColorRect.new()
var _em_pausa := false
var _na_config := false
var _quadro_pausa := 0
## Cena e refúgio não têm luta para mostrar.
var sem_hud := false
## Aberta no refúgio, a loja volta para ele. Vazio volta para o menu.
var saida_da_loja := Callable()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for c: Control in [_hud, _fundo, _tela, _clarao, _preto]:
		add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preto.color = Color.BLACK
	_clarao.color = Color.TRANSPARENT
	_montar_hud()


func _process(delta: float) -> void:
	_tempo_aviso -= delta
	_aviso.modulate.a = clampf(_tempo_aviso, 0.0, 1.0)
	if saida_da_loja.is_valid() and Input.is_action_just_pressed("ui_cancel"):
		_sair_da_loja()
		return
	# O mesmo Esc que abriu a pausa não pode fechar.
	if _em_pausa and Engine.get_process_frames() != _quadro_pausa and (Input.is_action_just_pressed("pausa") or Input.is_action_just_pressed("ui_cancel")):
		if _na_config:
			tela_pausa()
		else:
			continuar.emit()


func clarear(cor := Color.BLACK) -> void:
	_preto.color = cor
	create_tween().tween_property(_preto, "color:a", 0.0, 0.45)


func avisar(texto: String, tempo := 3.5) -> void:
	_aviso.text = texto
	_tempo_aviso = tempo


## A luta fica pausada até `entrada_acabou`.
func entrada_da_ult(m: Personagem) -> void:
	Som.tocar("ult", 2.0)
	var e := Entrada.new(m, m.ficha.falas_ult.pick_random())
	e.acabou.connect(entrada_acabou.emit)
	add_child(e)
	e.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func novela(falas: Array, eu: String, depois: Callable, obrigatoria := false) -> void:
	var n := Novela.new(falas, eu, obrigatoria)
	_hud.hide()
	n.acabou.connect(func(efeito: String) -> void:
		_hud.visible = not sem_hud
		depois.call(efeito))
	add_child(n)
	n.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func piscar_tela(cor: Color) -> void:
	_clarao.color = Color(cor.lightened(0.6), 0.5)
	_clarao.create_tween().set_ignore_time_scale().tween_property(_clarao, "color:a", 0.0, 0.2)


func atualizar(partida: Partida) -> void:
	_hud.atualizar(partida)


func limpar_tela() -> void:
	if _surgindo:
		_surgindo.kill()
	_tela.show()
	_tela.modulate.a = 1.0
	for no in _tela.get_children():
		no.queue_free()
	_fundo.hide()
	_hud.visible = not sem_hud


func _tela_sem_hud(com_fundo := false) -> void:
	limpar_tela()
	_fundo.visible = com_fundo
	_hud.hide()
	_hud.limpar()


## Coluna no centro, com os balões no topo. Na pausa, a luta aparece escurecida atrás.
func _coluna_do_menu(baloes: Array[Control], subtitulo: String) -> VBoxContainer:
	_tela_sem_hud(not _em_pausa)
	if _em_pausa:
		var fundo := ColorRect.new()
		fundo.color = Color(0.05, 0.03, 0.1, 0.72)
		_tela.add_child(fundo)
		fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 10)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tela.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for b in baloes:
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(b)
	var sub := _rotulo(20)
	sub.text = subtitulo
	v.add_child(sub)
	return v


func _botao_do_menu(coluna: Control, texto: String, cor: Color, acao: Callable) -> Button:
	var b := _botao(texto, cor, Vector2(400, 52))
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 30)
	# Escolhido: cheio de cor, letra escura e a bomba acesa.
	for estilo: String in ["focus", "hover", "pressed"]:
		b.add_theme_stylebox_override(estilo, _estilo(cor, cor.lightened(0.45), 4))
	for tom: String in ["font_focus_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(tom, Enfeites.ESCURO)
	var bomba := Enfeites.Bomba.new(2.5)
	bomba.position = Vector2(354, 2)
	bomba.hide()
	b.add_child(bomba)
	b.focus_entered.connect(bomba.show)
	b.focus_exited.connect(bomba.hide)
	b.mouse_entered.connect(b.grab_focus)
	b.pressed.connect(func() -> void:
		Som.tocar("botao")
		acao.call())
	coluna.add_child(b)
	return b


func tela_menu() -> void:
	_em_pausa = false
	var v := _coluna_do_menu([Enfeites.Balao.new("NUKA", "CHAT", Color("5a4fe0")), Enfeites.Balao.new("NUKA", "CHAT", Color("e0443a"), 60.0)],
			"Suba e recupere as mensagens apagadas.")
	var salva := Salvo.ler()
	var primeiro: Button
	if salva:
		primeiro = _botao_do_menu(v, "Continuar", Color("ffd05a"), continuar_salva.emit)
		primeiro.tooltip_text = "%s, nível %d, chaves %d de %d" % [Elenco.FICHAS[salva.membros[0].id].nome, salva.nivel, salva.mapa.chaves, Pantanal.CHAVES]
	var novo := _botao_do_menu(v, "Jogar", Color("4fbf85"), jogar.emit)
	_botao_do_menu(v, "Loja", Color("ff9a3c"), tela_loja)
	_botao_do_menu(v, "Configurações", Color("5aa6ff"), tela_config)
	_botao_do_menu(v, "Sair do jogo", Color("ef5a50"), get_tree().quit)
	(primeiro if primeiro else novo).grab_focus()


func tela_pausa() -> void:
	_em_pausa = true
	_na_config = false
	_quadro_pausa = Engine.get_process_frames()
	var v := _coluna_do_menu([Enfeites.Balao.new("PAUSA", "", Color("5a4fe0"))], "Luta de teste: nada daqui é salvo." if treino else "As melhorias compradas já estão salvas." if sem_hud else "Salvou no meio da luta, volta no começo deste mapa.")
	_botao_do_menu(v, "Continuar", Color("4fbf85"), continuar.emit).grab_focus()
	_botao_do_menu(v, "Configurações", Color("5aa6ff"), tela_config)
	if not sem_hud and not treino:
		_botao_do_menu(v, "Salvar e sair", Color("ffd05a"), salvar_e_sair.emit)
	_botao_do_menu(v, "Sair para o menu" if sem_hud else "Sair sem salvar", Color("ef5a50"), sair_sem_salvar.emit)


## Não aparece no executável da turma.
func tela_testes() -> void:
	_na_config = true
	var v := _coluna_do_menu([Enfeites.Balao.new("TESTES", "", Color("ff9a3c"))], "Só aparece para quem está fazendo o jogo.")
	var primeiro := _botao_do_menu(v, "Rever abertura", Color("4fbf85"), rever_abertura.emit)
	if not Loja.liberados.is_empty():
		_botao_do_menu(v, "Testar chefe", Color("ff9a3c"), tela_chefes)
		_botao_do_menu(v, "Rever morte", Color("4fe3ff"), rever_morte.emit)
		_botao_de_bloquear(v)
	_botao_do_menu(v, "Voltar", Color("ffd05a"), tela_config)
	primeiro.grab_focus()


## Só para teste: um botão por mundo, direto na luta do chefe.
func tela_chefes() -> void:
	_na_config = true
	var v := _coluna_do_menu([Enfeites.Balao.new("CHEFES", "", Color("ef5a50"))], "Só a Lixeira tem chefe por enquanto.")
	for i in Partida.MUNDOS.size():
		var b := _botao_do_menu(v, Partida.MUNDOS[i], Color("ff9a3c"), testar_chefe.emit.bind(i))
		b.disabled = i >= Partida.CHEFES_PRONTOS
		if i == 0:
			b.grab_focus()
	_botao_do_menu(v, "Voltar", Color("ffd05a"), tela_testes)


func fechar_pausa() -> void:
	_em_pausa = false
	limpar_tela()


func avisar_falha_ao_salvar() -> void:
	tela_pausa()
	var r := _rotulo(20)
	r.text = "Não deu para salvar. A partida continua aberta."
	r.modulate = Color("ff8a7a")
	_tela.add_child(r)
	r.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	r.offset_top = -70


func _barra_de_som(v: Control, nome: String, inicial: float, mudar: Callable) -> HSlider:
	var barra := HSlider.new()
	var nome_volume := _rotulo(20)
	var mostrar_volume := func() -> void: nome_volume.text = "%s: %d%%" % [nome, roundi(barra.value * 100)]
	v.add_child(nome_volume)
	barra.custom_minimum_size = Vector2(400, 30)
	barra.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	barra.max_value = 1.0
	barra.step = 0.05
	barra.value = inicial
	mostrar_volume.call()
	for par: Array in [["slider", Color(0.05, 0.04, 0.09, 0.9)], ["grabber_area", Color("5aa6ff")], ["grabber_area_highlight", Color("8cc3ff")]]:
		var e := _estilo(par[1], par[1], 0)
		e.set_content_margin_all(6)
		barra.add_theme_stylebox_override(par[0], e)
	barra.focus_entered.connect(func() -> void: nome_volume.modulate = Color("ffd05a"))
	barra.focus_exited.connect(func() -> void: nome_volume.modulate = Color.WHITE)
	barra.mouse_entered.connect(barra.grab_focus)
	barra.value_changed.connect(func(valor: float) -> void:
		mudar.call(valor)
		mostrar_volume.call()
		_mudou_config())
	v.add_child(barra)
	return barra


func tela_config() -> void:
	_na_config = true
	var v := _coluna_do_menu([Enfeites.Balao.new("AJUSTES", "", Color("2f7fd0"))], "O jogo lembra do que você escolher.")
	var barra := _barra_de_som(v, "Volume", Config.volume, func(valor: float) -> void: Config.volume = valor)
	_barra_de_som(v, "Música", Config.musica, func(valor: float) -> void: Config.musica = valor)
	var texto_tela := func() -> String: return "Tela cheia: %s" % ("ligada" if Config.tela_cheia else "desligada")
	var tela := _botao_do_menu(v, texto_tela.call(), Color("5aa6ff"), func() -> void:
		Config.tela_cheia = not Config.tela_cheia
		_mudou_config())
	tela.pressed.connect(func() -> void: tela.text = texto_tela.call())
	var texto_ult := func() -> String: return "Ult automática: %s" % ("ligada" if Config.ult_automatica else "desligada")
	var ult := _botao_do_menu(v, texto_ult.call(), Color("c08bff"), func() -> void:
		Config.ult_automatica = not Config.ult_automatica
		_mudou_config())
	ult.pressed.connect(func() -> void: ult.text = texto_ult.call())
	if Config.opcoes_de_teste and not _em_pausa:
		_botao_do_menu(v, "Testes", Color("ff9a3c"), tela_testes)
	_botao_do_menu(v, "Voltar", Color("ffd05a"), tela_pausa if _em_pausa else tela_menu)
	barra.grab_focus()


## Só o segundo clique bloqueia. Sair de cima do botão desiste.
func _botao_de_bloquear(v: Container) -> void:
	const TEXTO := "Bloquear elenco"
	var b := _botao_do_menu(v, TEXTO, Color("ef5a50"), func() -> void: pass)
	b.pressed.connect(func() -> void:
		if b.text == TEXTO:
			b.text = "Tem certeza?"
		elif Loja.bloquear_todos():
			b.text = "Todos bloqueados"
			b.disabled = true
		else:
			b.text = "Não salvou")
	b.focus_exited.connect(func() -> void:
		if not b.disabled:
			b.text = TEXTO)


func _sair_da_loja() -> void:
	if not saida_da_loja.is_valid():
		tela_menu()
		return
	var saida := saida_da_loja
	saida_da_loja = Callable()
	saida.call()


## Quadros à esquerda, detalhe do escolhido à direita. `foco` é onde o cursor volta depois de uma compra.
## Luta de teste aberta: a pausa não oferece salvar.
var treino := false

const PODE := Color("a4f5b4")
const NAO_PODE := Color("ff8a7a")
## Saldo de antes da compra, para o número correr até o novo. -1 quando nada mudou.
var _saldo_antes := -1
var _carteira: PanelContainer


## Quanto a pessoa tem: o maior número da loja.
func _montar_carteira() -> PanelContainer:
	var painel := PanelContainer.new()
	painel.add_theme_stylebox_override("panel", _estilo(Color("ffd05a"), Color("fff0b8"), 5))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 16)
	painel.add_child(linha)
	linha.add_child(_icone("loja_dinheiro", 64))
	var quanto := _letra_escura(56)
	quanto.name = "Saldo"
	quanto.text = str(Loja.notas)
	linha.add_child(quanto)
	var legenda := _letra_escura(20)
	legenda.text = "NOTAS PARA\nGASTAR"
	legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	linha.add_child(legenda)
	if _saldo_antes >= 0:
		quanto.text = str(_saldo_antes)
		quanto.ready.connect(func() -> void:
			quanto.create_tween().tween_method(func(v: int) -> void: quanto.text = str(v), _saldo_antes, Loja.notas, 0.45)
			_saldo_antes = -1)
	return painel


func _letra_escura(tamanho: int) -> Label:
	var r := _rotulo(tamanho)
	r.add_theme_color_override("font_color", Enfeites.ESCURO)
	r.add_theme_constant_override("outline_size", 0)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return r


func tela_loja(foco := "vida", recado := "Vale para qualquer personagem, da próxima partida em diante.") -> void:
	_tela_sem_hud(true)
	var centro := _centro(0.8)
	centro.add_theme_constant_override("separation", 14)
	var topo := HBoxContainer.new()
	topo.alignment = BoxContainer.ALIGNMENT_CENTER
	topo.add_theme_constant_override("separation", 40)
	centro.add_child(topo)
	centro.add_theme_constant_override("separation", 12)
	topo.add_child(Enfeites.Balao.new("LOJA", "", Color("d0662a")))
	_carteira = _montar_carteira()
	topo.add_child(_carteira)

	var meio := HBoxContainer.new()
	meio.alignment = BoxContainer.ALIGNMENT_CENTER
	meio.add_theme_constant_override("separation", 18)
	centro.add_child(meio)
	var grade := GridContainer.new()
	grade.columns = 6
	grade.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grade.add_theme_constant_override("h_separation", 8)
	grade.add_theme_constant_override("v_separation", 8)
	meio.add_child(grade)
	var painel := _painel(Color("ffd05a"))
	painel.custom_minimum_size = Vector2(290, 316)
	meio.add_child(painel)
	var detalhe := VBoxContainer.new()
	detalhe.add_theme_constant_override("separation", 7)
	painel.add_child(detalhe)
	for id: String in Loja.ITENS:
		var b := _casa_da_loja(id)
		b.focus_entered.connect(_detalhar.bind(detalhe, id))
		grade.add_child(b)
		if id == foco:
			b.grab_focus()

	var aviso := _rotulo(20)
	aviso.text = recado
	centro.add_child(aviso)
	var baixo := HBoxContainer.new()
	baixo.alignment = BoxContainer.ALIGNMENT_CENTER
	baixo.add_theme_constant_override("separation", 22)
	centro.add_child(baixo)
	var devolver := _botao("Desfazer compras: +%d" % (Loja.gasto() - Loja.taxa()), Color("9a96b0"), Vector2(400, 50))
	devolver.disabled = Loja.gasto() == 0
	devolver.focus_entered.connect(func() -> void: aviso.text = "Devolve %d notas. A loja fica com %d de taxa." % [Loja.gasto() - Loja.taxa(), Loja.taxa()])
	devolver.focus_exited.connect(func() -> void: aviso.text = recado)
	devolver.pressed.connect(func() -> void:
		var taxa := Loja.taxa()
		_saldo_antes = Loja.notas
		Loja.devolver()
		Som.tocar("poder")
		tela_loja(foco, "Compras desfeitas. A loja ficou com %d notas de taxa." % taxa))
	baixo.add_child(devolver)
	var voltar := _botao("Voltar", Color("ffd05a"), Vector2(260, 50))
	voltar.pressed.connect(_sair_da_loja)
	baixo.add_child(voltar)
	for b: Button in [devolver, voltar]:
		b.mouse_entered.connect(b.grab_focus)


func _detalhar(detalhe: VBoxContainer, id: String) -> void:
	for no in detalhe.get_children():
		detalhe.remove_child(no)
		no.queue_free()
	var item: Dictionary = Loja.ITENS[id]
	var n := Loja.nivel(id)
	var cheio := Loja.cheio(id)
	detalhe.add_child(_icone("loja_" + id, 60))
	var linhas := [[item.nome, 26, Color(item.cor).lightened(0.35)], [item.frase, 15, Color("c9c6da")], ["Nível %d de %d" % [n, item.maximo], 18, Color.WHITE]]
	if n > 0:
		linhas.append(["Agora: " + Loja.texto(id, n), 16, Color.WHITE])
	if not cheio:
		linhas.append(["Compra: " + Loja.texto(id, n + 1), 16, Color("a4f5b4")])
	var sobra := Loja.notas - Loja.preco(id)
	if cheio:
		linhas.append(["No máximo", 26, Color("ffd05a")])
	else:
		linhas.append(["Custa %d" % Loja.preco(id), 26, PODE if sobra >= 0 else NAO_PODE])
		linhas.append(["Clique para comprar.\nSobram %d." % sobra if sobra >= 0 else "Faltam %d notas" % -sobra, 18, PODE if sobra >= 0 else NAO_PODE])
	for l: Array in linhas:
		var r := _rotulo(l[1])
		r.text = l[0]
		r.add_theme_color_override("font_color", l[2])
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detalhe.add_child(r)


func _casa_da_loja(id: String) -> Button:
	var item: Dictionary = Loja.ITENS[id]
	var b := _botao("", item.cor, Vector2(104, 116))
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var desenho := _icone("loja_" + id, 56)
	v.add_child(desenho)
	var marcas := HBoxContainer.new()
	marcas.alignment = BoxContainer.ALIGNMENT_CENTER
	marcas.add_theme_constant_override("separation", 4)
	marcas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(marcas)
	for i in int(item.maximo):
		var m := ColorRect.new()
		m.custom_minimum_size = Vector2(12, 8)
		m.color = Color("ffd05a") if i < Loja.nivel(id) else Color(1, 1, 1, 0.18)
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marcas.add_child(m)
	# Preço na própria casa: verde dá para comprar, vermelho ainda não.
	var preco := _rotulo(20)
	preco.name = "Preco"
	v.add_child(preco)
	if Loja.cheio(id):
		preco.text = "MÁX"
		preco.add_theme_color_override("font_color", Color("ffd05a"))
	else:
		var pode := Loja.notas >= Loja.preco(id)
		preco.text = str(Loja.preco(id))
		preco.add_theme_color_override("font_color", PODE if pode else NAO_PODE)
		if not pode:
			desenho.modulate = Color(0.5, 0.5, 0.58)
	b.mouse_entered.connect(b.grab_focus)
	b.pressed.connect(func() -> void:
		var falta := Loja.preco(id) - Loja.notas
		var cheio := Loja.cheio(id)
		_saldo_antes = Loja.notas
		if Loja.comprar(id):
			Som.tocar("poder")
			tela_loja(id, "%s subiu para o nível %d." % [item.nome, Loja.nivel(id)])
		else:
			_saldo_antes = -1
			Som.tocar("botao")
			tela_loja(id, "%s já está no máximo." % item.nome if cheio else "Faltam %d notas. Os bichos largam notas quando morrem." % falta)
			if not cheio:
				_carteira.modulate = Color(1.0, 0.35, 0.35)
				_carteira.create_tween().tween_property(_carteira, "modulate", Color.WHITE, 0.6))
	return b


static func _icone(nome: String, lado: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://cartas/%s.png" % nome)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.custom_minimum_size = Vector2(lado, lado)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _mudou_config() -> void:
	Config.aplicar()
	Config.salvar()
	Som.tocar("botao")


## Seleção de jogo de luta: boneco grande à esquerda, ficha à direita, retratos embaixo.
func tela_escolha() -> void:
	_tela_sem_hud()
	var titulo := _rotulo(22)
	var estreia := Loja.liberados.is_empty()
	titulo.text = "Escolha quem vai subir"
	if estreia:
		titulo.text = "Todo mundo foi apagado. Quem você traz de volta primeiro?"
	elif Loja.liberados.size() < Elenco.ORDEM.size():
		titulo.text = "Escolha quem vai subir. Recrute os apagados para liberar."
	_tela.add_child(titulo)
	titulo.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	titulo.offset_top = 30

	var ficha_do_foco := VBoxContainer.new()
	ficha_do_foco.add_theme_constant_override("separation", 7)
	_tela.add_child(ficha_do_foco)
	ficha_do_foco.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	ficha_do_foco.offset_left = -170
	ficha_do_foco.offset_right = 560
	ficha_do_foco.offset_top = 70
	# Placa inclinada de jogo de luta, na cor de quem está escolhido.
	var placa := PanelContainer.new()
	placa.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	ficha_do_foco.add_child(placa)
	var nome := _rotulo(36, HORIZONTAL_ALIGNMENT_LEFT)
	nome.add_theme_constant_override("outline_size", 16)
	placa.add_child(nome)
	var etiquetas := HBoxContainer.new()
	etiquetas.add_theme_constant_override("separation", 8)
	ficha_do_foco.add_child(etiquetas)
	var medidas := {}
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 26)
	ficha_do_foco.add_child(fila)
	for m: String in ["Vida", "Dano", "Velocidade", "Alcance"]:
		var coluna := VBoxContainer.new()
		coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		coluna.add_theme_constant_override("separation", 2)
		fila.add_child(coluna)
		var r := _rotulo(16, HORIZONTAL_ALIGNMENT_LEFT)
		r.text = m
		coluna.add_child(r)
		medidas[m] = _barra(Color.WHITE, Vector2(0, 12))
		coluna.add_child(medidas[m])
	var painel := _painel(Color.WHITE)
	ficha_do_foco.add_child(painel)
	var comandos := VBoxContainer.new()
	comandos.add_theme_constant_override("separation", 6)
	painel.add_child(comandos)

	var grade := VBoxContainer.new()
	grade.alignment = BoxContainer.ALIGNMENT_END
	grade.add_theme_constant_override("separation", 8)
	_tela.add_child(grade)
	grade.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	grade.offset_top = -260
	grade.offset_bottom = -44
	var total := Elenco.ORDEM.size() + Elenco.EM_BREVE.size()
	var fileira: HBoxContainer
	for i in total:
		if i % ceili(total / 2.0) == 0:
			fileira = HBoxContainer.new()
			fileira.alignment = BoxContainer.ALIGNMENT_CENTER
			fileira.add_theme_constant_override("separation", 8)
			grade.add_child(fileira)
		if i >= Elenco.ORDEM.size():
			fileira.add_child(_quadro_fechado(Elenco.EM_BREVE[i - Elenco.ORDEM.size()]))
			continue
		var id := Elenco.ORDEM[i]
		var ficha: Dictionary = Elenco.FICHAS[id]
		if not estreia and id not in Loja.liberados:
			fileira.add_child(_quadro_apagado(id))
			continue
		var b := _quadro(ficha.nome, ficha.cor)
		b.add_child(_retrato(id))
		b.move_child(b.get_child(-1), 0)
		fileira.add_child(b)
		if estreia:
			_chiar(b)
		var mostrar := func() -> void:
			nome.text = ficha.nome.to_upper()
			var fundo_da_placa := _estilo(Color(ficha.cor).darkened(0.15), Color(ficha.cor).lightened(0.4), 4)
			fundo_da_placa.skew = Vector2(0.22, 0)
			fundo_da_placa.content_margin_left = 34
			fundo_da_placa.content_margin_right = 34
			fundo_da_placa.content_margin_top = 0
			fundo_da_placa.content_margin_bottom = 0
			placa.add_theme_stylebox_override("panel", fundo_da_placa)
			var secreto := Loja.liberados.is_empty() and not b.disabled
			medidas.Vida.value = 0.0 if secreto else ficha.vida / 130.0
			medidas.Dano.value = 0.0 if secreto else ficha.nota_dano
			medidas.Velocidade.value = 0.0 if secreto else (ficha.velocidade - 6.0) / 1.5
			medidas.Alcance.value = 0.0 if secreto else ficha.distancia / 8.0
			for m: String in medidas:
				medidas[m].get_theme_stylebox("fill").bg_color = ficha.cor
				(medidas[m].get_parent().get_child(0) as Label).text = m + (": ???" if secreto else "")
			for velha in etiquetas.get_children():
				etiquetas.remove_child(velha)
				velha.queue_free()
			etiquetas.add_child(_etiqueta(ficha.papel, ficha.cor))
			etiquetas.add_child(_etiqueta(Elenco.CLASSES[ficha.fere].nome, Elenco.CLASSES[ficha.fere].cor))
			for linha in comandos.get_children():
				comandos.remove_child(linha)
				linha.queue_free()
			if secreto:
				_corrompido(comandos, Elenco.PISTAS[id], ficha.cor)
			else:
				_comando(comandos, "acao_ataque", "Clique", ficha.arma, ficha.resumo, ficha.cor)
				if ficha.has("segurar"):
					_comando(comandos, "acao_segurar", "Segurar", ficha.arma, ficha.segurar, ficha.cor)
				_comando(comandos, "acao_habilidade", "Botão direito", ficha.habilidade, ficha.texto_habilidade, ficha.cor)
				_comando(comandos, "ult_" + id, "R", ficha.ult, ficha.texto_ult, ficha.cor)
				var passiva: PackedStringArray = ficha.passiva.split(": ", true, 1)
				_comando(comandos, "acao_passiva", "Sempre ativo", passiva[0], passiva[1], ficha.cor)
			var estilo := _estilo(FUNDO, ficha.cor, 3)
			estilo.set_content_margin_all(9)
			painel.add_theme_stylebox_override("panel", estilo)
		b.focus_entered.connect(func() -> void:
			# Depois da escolha, passar por outro retrato não pode revelar ninguém.
			if b.disabled:
				return
			mostrar.call()
			Som.tocar("botao", -8.0)
			personagem_focado.emit(id))
		b.mouse_entered.connect(func() -> void:
			if not b.disabled:
				b.grab_focus())
		b.pressed.connect(func() -> void:
			for outro: Button in grade.find_children("*", "Button", true, false):
				outro.disabled = true
			if estreia:
				b.get_child(1).modulate = Color.WHITE
				b.get_node("Chiado").queue_free()
				mostrar.call()
			Som.tocar("poder")
			personagem_escolhido.emit(id))
	var voltar := _botao("Voltar", Color("ffd05a"), Vector2(150, 48))
	_tela.add_child(voltar)
	voltar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE)
	voltar.position -= Vector2(80, 64)
	voltar.mouse_entered.connect(voltar.grab_focus)
	voltar.pressed.connect(voltar_ao_menu.emit)
	for b: Button in grade.find_children("*", "Button", true, false):
		if not b.disabled:
			b.grab_focus()
			break


const _CHIADO := "shader_type canvas_item;
float acaso(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 q = floor(UV * 26.0);
	COLOR = vec4(vec3(0.45, 0.45, 0.6) * (0.5 + acaso(q + floor(TIME * 9.0))), 1.0);
}"


## A tela pronta entra aos poucos. Escondida, não recebe clique nem tecla.
func surgir(espera: float) -> void:
	_tela.hide()
	_tela.modulate.a = 0.0
	_surgindo = create_tween()
	_surgindo.tween_interval(espera)
	_surgindo.tween_callback(func() -> void:
		_tela.show()
		for b: Button in _tela.find_children("*", "Button", true, false):
			if not b.disabled:
				b.grab_focus()
				break)
	_surgindo.tween_property(_tela, "modulate:a", 1.0, 0.6)


static func _etiqueta(texto: String, cor: Color) -> PanelContainer:
	var caixa := PanelContainer.new()
	var e := _estilo(Color(cor).darkened(0.65), cor, 2)
	e.content_margin_left = 10
	e.content_margin_right = 10
	e.content_margin_top = 1
	e.content_margin_bottom = 1
	caixa.add_theme_stylebox_override("panel", e)
	var r := _rotulo(16)
	r.text = texto
	caixa.add_child(r)
	return caixa


## Linha da ficha: ícone, botão que usa e o que faz.
func _comando(pai: Control, icone: String, botao: String, titulo: String, texto: String, cor: Color) -> void:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	linha.add_child(_icone(icone, 38))
	var tecla := _rotulo(15, HORIZONTAL_ALIGNMENT_LEFT)
	tecla.text = botao
	tecla.custom_minimum_size.x = 126
	tecla.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tecla.add_theme_color_override("font_color", Color(cor).lightened(0.35))
	linha.add_child(tecla)
	var r := _rotulo(16, HORIZONTAL_ALIGNMENT_LEFT)
	r.text = "%s: %s" % [titulo, texto]
	# Sem largura mínima, a primeira medida sai com uma letra por linha e estica a ficha até os retratos.
	r.custom_minimum_size.x = 510
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(r)
	pai.add_child(linha)


func _quadro(texto: String, cor: Color) -> Button:
	var b := _botao("", cor, Vector2(104, 104))
	var r := _rotulo(20)
	r.text = texto
	b.add_child(r)
	r.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	r.offset_top = -27
	r.offset_bottom = -5
	return b


func _quadro_fechado(texto: String) -> Button:
	var b := _quadro(texto, Color(0.45, 0.45, 0.55))
	b.disabled = true
	b.focus_mode = Control.FOCUS_NONE
	b.modulate = Color(0.75, 0.75, 0.8)
	b.tooltip_text = "Em breve"
	var r := _rotulo(44)
	r.text = "?"
	b.add_child(r)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.offset_top = 6
	return b


## Personagem do jogo que ainda não foi recuperado: só a silhueta.
func _quadro_apagado(id: String) -> Button:
	var b := _quadro_fechado(Elenco.FICHAS[id].nome)
	b.tooltip_text = "%s\n%s\nRecupere no acampamento do amigo preso" % [Elenco.rotulos(id), Elenco.PISTAS[id]]
	var rosto := _retrato(id)
	rosto.modulate = Color(0.02, 0.02, 0.05)
	b.add_child(rosto)
	b.move_child(rosto, 0)
	_chiar(b)
	return b


## Rosto vira silhueta e o chiado cobre o quadro.
static func _chiar(b: Button) -> void:
	(b.get_child(0) as CanvasItem).modulate = Color(0, 0, 0)
	var r := ColorRect.new()
	r.name = "Chiado"
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = _CHIADO
	r.material = m
	b.add_child(r)
	# Atrás do rosto: a silhueta preta aparece recortada no chiado.
	b.move_child(r, 0)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)


## No lugar dos golpes: só a pista.
static func _corrompido(lista: VBoxContainer, pista: String, cor: Color) -> void:
	var aviso := _rotulo(26, HORIZONTAL_ALIGNMENT_LEFT)
	aviso.text = "Arquivo corrompido"
	aviso.add_theme_color_override("font_color", Color("ff4f6a"))
	lista.add_child(aviso)
	var r := _rotulo(24, HORIZONTAL_ALIGNMENT_LEFT)
	r.text = pista
	r.add_theme_color_override("font_color", cor.lightened(0.45))
	r.autowrap_mode = TextServer.AUTOWRAP_WORD
	r.custom_minimum_size = Vector2(690, 84)
	lista.add_child(r)
	var resto := _rotulo(16, HORIZONTAL_ALIGNMENT_LEFT)
	resto.text = "Golpes e atributos só aparecem depois da escolha."
	resto.modulate.a = 0.75
	lista.add_child(resto)


## Rosto do próprio modelo, desenhado em poucos pixels.
static func _retrato(id: String) -> TextureRect:
	var v := SubViewport.new()
	v.size = Vector2i(48, 48)
	v.own_world_3d = true
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	var m := Modelo.new(id)
	m.esconder_arma()
	v.add_child(m)
	var cam := Camera3D.new()
	cam.fov = 19
	cam.position = Vector3(0.45, 1.785, -1.75)
	cam.basis = Basis.looking_at(Vector3(0, 1.65, 0) - cam.position)
	var amb := Environment.new()
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = Color.WHITE
	amb.ambient_light_energy = 0.55
	cam.environment = amb
	v.add_child(cam)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-35, 150, 0)
	v.add_child(luz)
	var t := TextureRect.new()
	t.add_child(v)
	t.texture = v.get_texture()
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
	return t


const CARTA := Vector2(186, 280)


func tela_poderes(cabecalho: String, dono: Personagem, opcoes: Array[Dictionary], trocas := 1, banimentos := 0) -> void:
	limpar_tela()
	var centro := _centro(0.62)
	var titulo := _rotulo(24)
	titulo.text = cabecalho
	centro.add_child(titulo)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 22)
	centro.add_child(linha)
	for i in opcoes.size():
		var poder := opcoes[i]
		var n := dono.nivel(poder.id)
		var classe: Dictionary = Elenco.CLASSES[poder.classe]
		var b := _botao("", classe.cor, CARTA)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 5)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(v)
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
		var arte := TextureRect.new()
		arte.texture = load("res://cartas/%s.png" % poder.id)
		arte.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		arte.custom_minimum_size = Vector2(128, 72)
		arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		arte.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		arte.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(arte)
		var linha_classe := HBoxContainer.new()
		linha_classe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(linha_classe)
		for item: Array in [[classe.nome, classe.cor, HORIZONTAL_ALIGNMENT_LEFT], ["Novo" if n == 0 else "Nível %d" % (n + 1), Color("ffd05a"), HORIZONTAL_ALIGNMENT_RIGHT]]:
			var r := _rotulo(12, item[2])
			r.text = item[0]
			r.add_theme_color_override("font_color", item[1])
			r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			linha_classe.add_child(r)
		for item: Array in [[poder.nome, 16, classe.cor], [dono.texto_poder(poder), 13, Color.WHITE]]:
			var r := _rotulo(item[1])
			r.text = item[0]
			r.add_theme_color_override("font_color", Color(item[2]).lightened(0.45))
			r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(r)
		var dica := _dica_de_fusao(dono, poder)
		if dica[0]:
			var r := _rotulo(12)
			r.text = dica[0]
			r.add_theme_color_override("font_color", Color("ffd05a") if dica[1] else Color("a79fbd"))
			r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			r.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
			v.add_child(r)
		b.mouse_entered.connect(b.grab_focus)
		b.pressed.connect(func() -> void: poder_escolhido.emit(i))
		var coluna := VBoxContainer.new()
		coluna.add_theme_constant_override("separation", 10)
		linha.add_child(coluna)
		coluna.add_child(b)
		_liberar_depois(b, i == 0)
		if banimentos > 0:
			var banir := _botao("Banir (%d)" % banimentos, Color("ef5a50"), Vector2(CARTA.x, 34))
			banir.pressed.connect(banir_carta.emit.bind(i))
			coluna.add_child(banir)
			_liberar_depois(banir)
	var baixo := HBoxContainer.new()
	baixo.alignment = BoxContainer.ALIGNMENT_CENTER
	baixo.add_theme_constant_override("separation", 22)
	centro.add_child(baixo)
	if trocas > 0:
		var trocar := _botao("Trocar cartas" if trocas == 1 else "Trocar cartas (%d)" % trocas, Color("5aa6ff"), Vector2(220, 42))
		trocar.pressed.connect(trocar_cartas.emit)
		baixo.add_child(trocar)
		_liberar_depois(trocar)
	var pular := _botao("Pular: +%d de vida" % Partida.CURA_DE_PULAR, Color("9a96b0"), Vector2(220, 42))
	pular.pressed.connect(pular_poder.emit)
	baixo.add_child(pular)
	_liberar_depois(pular)


## Texto do pé da carta e se a outra metade da fusão já está com o dono.
static func _dica_de_fusao(dono: Personagem, poder: Dictionary) -> Array:
	if poder.has("de"):
		return ["%s + %s" % [Elenco.poder(dono.id, poder.de[0]).nome, Elenco.poder(dono.id, poder.de[1]).nome], true]
	var f := Elenco.fusao_com(dono.id, poder.id)
	if f.is_empty() or dono.nivel(f.id) > 0:
		return ["", false]
	var base: bool = poder.id == f.de[0]
	var outra: String = f.de[1] if base else f.de[0]
	return [("Fusão: nível 3 desta + %s" if base else "Fusão: esta + %s nível 3") % Elenco.poder(dono.id, outra).nome, dono.nivel(outra) > 0]


## Evita escolher sem querer com o clique da luta.
static func _liberar_depois(b: Button, focar := false) -> void:
	b.disabled = true
	var t := b.create_tween()
	t.tween_interval(0.45)
	t.tween_callback(func() -> void:
		b.disabled = false
		if focar:
			b.grab_focus())


## Fim da partida: a lápide de quem jogou ao lado da lista de números.
func tela_fim(p: Partida) -> void:
	_tela_sem_hud()
	var eu := p.equipe.protagonista()
	var meio := _centro(0.86)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 48)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meio.add_child(linha)
	linha.add_child(_lapide(eu.ficha.nome))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(v)
	var titulo := _rotulo(44, HORIZONTAL_ALIGNMENT_LEFT)
	titulo.text = "Fim da partida"
	v.add_child(titulo)
	var onde := _rotulo(20, HORIZONTAL_ALIGNMENT_LEFT)
	onde.text = "%s caiu com %d de %d chaves" % [eu.ficha.nome, p.exploracao.chaves if p.exploracao else 0, Pantanal.CHAVES]
	onde.add_theme_color_override("font_color", eu.ficha.cor.lightened(0.3))
	v.add_child(onde)
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 0)
	v.add_child(lista)
	for par: Array in [
			["Tempo", Visor.relogio(p.tempo), Color("8fd0ff")], ["Abates", _milhar(p.abatidos), Color("ff8a5a")], ["Maior combo", _milhar(p.equipe.maior_sequencia), Color("ffd05a")],
			["Dano causado", _milhar(p.placar.dano), Color("ff8a5a")], ["Maior golpe", _milhar(p.placar.maior), Color("ffd05a")], ["Dano levado", _milhar(p.placar.levado), Color("ff6a6a")],
			["Chefões vencidos", _milhar(p.placar.campeoes), Color("c79bff")], ["Ults do time", _milhar(p.placar.ults), Color("c79bff")], ["Nível", _milhar(p.equipe.nivel), Color("8ff0a8")]]:
		lista.add_child(_numero(par[0], par[1], par[2], lista.get_child_count() % 2 == 0))
	var casas := Visor.casas_de_poder(p.equipe)
	if casas:
		var cartas := HFlowContainer.new()
		cartas.custom_minimum_size.x = 556
		cartas.add_theme_constant_override("h_separation", 6)
		cartas.add_theme_constant_override("v_separation", 6)
		for c in casas:
			cartas.add_child(c)
		v.add_child(cartas)
	var ganho := HBoxContainer.new()
	ganho.add_theme_constant_override("separation", 10)
	ganho.add_child(_icone("loja_dinheiro", 36))
	var notas := _rotulo(24, HORIZONTAL_ALIGNMENT_LEFT)
	notas.text = "+%s notas para gastar no lobby" % _milhar(p.equipe.notas)
	notas.add_theme_color_override("font_color", Color("ffd05a"))
	ganho.add_child(notas)
	v.add_child(ganho)
	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 12)
	v.add_child(botoes)
	for par: Array in [["Ir para o lobby", Color("4fbf85"), ir_ao_lobby.emit], ["Sair do jogo", Color("ef5a50"), get_tree().quit]]:
		var b := _botao(par[0], par[1], Vector2(272, 52))
		b.add_theme_font_size_override("font_size", 26)
		b.mouse_entered.connect(b.grab_focus)
		b.pressed.connect(Som.tocar.bind("botao"))
		b.pressed.connect(par[2])
		botoes.add_child(b)
		_liberar_depois(b, botoes.get_child_count() == 1)


static func _numero(legenda: String, valor: String, cor: Color, listrada: bool) -> PanelContainer:
	var faixa := PanelContainer.new()
	var e := StyleBoxFlat.new()
	e.bg_color = Color(1, 1, 1, 0.07 if listrada else 0.0)
	e.content_margin_left = 14
	e.content_margin_right = 14
	e.content_margin_top = 3
	e.content_margin_bottom = 3
	faixa.add_theme_stylebox_override("panel", e)
	var h := HBoxContainer.new()
	faixa.add_child(h)
	for par: Array in [[legenda, 20, Color(0.86, 0.86, 0.92)], [valor, 24, cor]]:
		var r := _rotulo(par[1], HORIZONTAL_ALIGNMENT_LEFT)
		r.text = par[0]
		r.add_theme_color_override("font_color", par[2])
		h.add_child(r)
	h.get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return faixa


static func _lapide(nome: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://lapide.png")
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.custom_minimum_size = t.texture.get_size() * 4.0
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := _rotulo(32)
	r.text = nome
	r.position = Vector2(84, 244)
	r.size = Vector2(232, 48)
	t.add_child(r)
	return t


## 12345 vira 12.345.
static func _milhar(n: int) -> String:
	var s := str(n)
	for i in range(s.length() - 3, 0, -3):
		s = s.insert(i, ".")
	return s


func tela_mensagem(titulo: String, texto: String) -> void:
	limpar_tela()
	var centro := _centro(0.72)
	var t := _rotulo(50)
	t.text = titulo
	centro.add_child(t)
	var s := _rotulo(20)
	s.text = texto
	centro.add_child(s)


func _centro(escuro: float) -> VBoxContainer:
	var fundo := ColorRect.new()
	fundo.color = Color(0.03, 0.02, 0.06, escuro)
	_tela.add_child(fundo)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 26)
	fundo.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


func _montar_hud() -> void:
	_aviso = _rotulo(16)
	_hud.add_child(_aviso)
	_aviso.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_aviso.offset_top = -214
	_aviso.offset_bottom = -174


static func _rotulo(tamanho: int, alinhar := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var r := Label.new()
	r.horizontal_alignment = alinhar
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.08))
	r.add_theme_constant_override("outline_size", 7)
	return r


static func _estilo(fundo: Color, borda: Color, largura: int) -> StyleBoxFlat:
	var e := StyleBoxFlat.new()
	e.bg_color = fundo
	e.border_color = borda
	e.set_border_width_all(largura)
	e.set_corner_radius_all(9)
	e.corner_detail = 1
	e.anti_aliasing = false
	e.set_content_margin_all(14)
	return e


func _painel(cor: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _estilo(FUNDO, cor, 3))
	return p


static func _botao(texto: String, cor: Color, tamanho: Vector2) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = tamanho
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_stylebox_override("normal", _estilo(FUNDO, cor.darkened(0.45), 2))
	b.add_theme_stylebox_override("disabled", _estilo(FUNDO, cor.darkened(0.45), 2))
	b.add_theme_stylebox_override("hover", _estilo(cor.darkened(0.6), cor, 3))
	b.add_theme_stylebox_override("pressed", _estilo(cor.darkened(0.4), cor, 3))
	b.add_theme_stylebox_override("focus", _estilo(Color(cor, 0.16), cor.lightened(0.2), 5))
	b.add_theme_color_override("font_disabled_color", Color(0.75, 0.75, 0.8))
	return b


static func _barra(cor: Color, tamanho: Vector2) -> ProgressBar:
	var b := ProgressBar.new()
	b.custom_minimum_size = tamanho
	b.max_value = 1.0
	b.step = 0.0
	b.show_percentage = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for par: Array in [["background", Color(0.05, 0.04, 0.09, 0.85)], ["fill", cor]]:
		var e := StyleBoxFlat.new()
		e.bg_color = par[1]
		e.anti_aliasing = false
		e.border_color = Enfeites.ESCURO if par[0] == "background" else Color(cor).lightened(0.35)
		if par[0] == "background":
			e.set_border_width_all(3)
		else:
			# Faixa clara em cima e miolo dentro da moldura.
			e.border_width_top = 3
			e.expand_margin_top = -3
			e.expand_margin_bottom = -3
			e.expand_margin_left = -3
			e.expand_margin_right = -3
		b.add_theme_stylebox_override(par[0], e)
	return b
