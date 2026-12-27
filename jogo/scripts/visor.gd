class_name Visor
extends Control

## O que fica na tela durante a luta.


var _nivel: Label
var _xp: ProgressBar
var _poderes := HFlowContainer.new()
var _aliados := VBoxContainer.new()
var _automatica: Label
var _tempo: Label
var _sala: Label
var _abates: Label
var _restam: Label
var _mapinha: Mapinha
var _notas: Label
var _campeao := VBoxContainer.new()
var _nome_campeao: Label
var _vida_campeao: ProgressBar
## Quanto falta para quebrar a maré do chefe.
var _retrato := Control.new()
var _arma: Label
var _vida: ProgressBar
var _texto_vida: Label
var _escudo: ProgressBar
var _dash: Casa
var _habilidade: Casa
var _ult: Casa
var _casas := HBoxContainer.new()
var _perigo := Control.new()
var _dono := ""
var _sequencia := VBoxContainer.new()
var _conta: Label
var _grito: Label
var _folga: ProgressBar
var _mostrada := 0
var _fogo := ColorRect.new()
var _brilho := ShaderMaterial.new()
## Labareda em pixels que sobe por trás do contador.
const FOGO := """
shader_type canvas_item;
uniform float forca = 0.0;
uniform vec2 tamanho = vec2(300.0, 200.0);
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float r(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 q = floor(UV * tamanho / 4.0);
	vec2 n = (q + 0.5) * 4.0 / tamanho;
	float t = floor(TIME * 15.0) / 15.0;
	float ruido = r(vec2(q.x * 0.17, q.y * 0.1 + t * 6.0)) * 0.65 + r(vec2(q.x * 0.38 + 9.0, q.y * 0.2 + t * 9.0)) * 0.35;
	float lado = abs(n.x - 0.5) * 2.0;
	float altura = 1.0 - n.y;
	float calor = ruido + 0.62 * forca - altura * 0.95 - pow(lado, 3.0) * 0.8 - smoothstep(0.9, 1.0, n.y) * 0.5 - smoothstep(0.72, 1.0, altura) * 0.8;
	vec3 cor = vec3(0.72, 0.13, 0.1);
	if (calor > 0.3) cor = vec3(0.95, 0.36, 0.1);
	if (calor > 0.46) cor = vec3(1.0, 0.66, 0.16);
	if (calor > 0.66) cor = vec3(1.0, 0.93, 0.55);
	COLOR = vec4(cor, step(0.18, calor) * step(0.01, forca));
}
"""
## Arco-íris que corre pelas letras. O contorno escuro fica como está.
const RGB := """
shader_type canvas_item;
void fragment() {
	float tom = FRAGCOORD.x * 0.006 + FRAGCOORD.y * 0.004 - TIME * 0.9;
	vec3 arco = clamp(abs(fract(tom + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
	COLOR.rgb = mix(COLOR.rgb, mix(arco, vec3(1.0), 0.25), step(0.5, max(COLOR.r, max(COLOR.g, COLOR.b))));
}
"""
const CORES_DEGRAU: Array[String] = ["ffffff", "ffd05a", "ff9a3a", "ff5a3c", "ff4fc0"]
var _marca := ""


## Quadrado com desenho, tecla e recarga que esvazia de cima para baixo.
class Casa extends Control:
	var cor: Color
	var tecla: String
	var _cheio := 1.0
	var _resta := 0
	## Quantas cargas tem e quantas cabem. Zero: não usa cargas.
	var cargas := 0
	var cabem := 0
	var _frente := Control.new()

	func _init(lado: float, tom: Color, qual: String, conteudo: Control) -> void:
		cor = tom
		tecla = qual
		custom_minimum_size = Vector2(lado, lado)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(conteudo)
		conteudo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 4)
		conteudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_frente)
		_frente.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_frente.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_frente.draw.connect(_por_cima)

	func por(cheio: float, resta := 0.0) -> void:
		cheio = clampf(cheio, 0.0, 1.0)
		if is_equal_approx(cheio, _cheio) and ceili(resta) == _resta:
			return
		_cheio = cheio
		_resta = ceili(resta)
		_frente.queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), cor.darkened(0.72))

	func _por_cima() -> void:
		var f := _frente
		if _cheio < 1.0:
			f.draw_rect(Rect2(4, 4, size.x - 8, (size.y - 8) * (1.0 - _cheio)), Color(0.04, 0.03, 0.08, 0.72))
		f.draw_rect(Rect2(0, 0, size.x, size.y), Enfeites.ESCURO, false, 8)
		f.draw_rect(Rect2(2, 2, size.x - 4, size.y - 4), cor if _cheio >= 1.0 else cor.darkened(0.5), false, 4)
		if _resta > 0:
			_escrever(str(_resta), 30, size.y / 2.0 + 10, Color.WHITE)
		for i in (cabem if cabem > 1 else 0):
			var o := Vector2(size.x / 2.0 - cabem * 9 + i * 18, 6)
			f.draw_rect(Rect2(o, Vector2(16, 12)), Enfeites.ESCURO)
			f.draw_rect(Rect2(o + Vector2(2, 2), Vector2(12, 8)), Color("ffd05a") if i < cargas else Color("4a4658"))
		if tecla == "mouse":
			# Mouse com o botão direito aceso.
			var o := Vector2(size.x / 2.0 - 9, size.y - 12)
			f.draw_rect(Rect2(o - Vector2(4, 2), Vector2(26, 28)), Enfeites.ESCURO)
			f.draw_rect(Rect2(o, Vector2(18, 24)), Color("c9c6da"))
			f.draw_rect(Rect2(o + Vector2(10, 0), Vector2(8, 10)), Color("ffd05a"))
			f.draw_rect(Rect2(o + Vector2(8, 0), Vector2(2, 10)), Enfeites.ESCURO)
		elif tecla:
			var larg := Enfeites.LETRA.get_string_size(tecla, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
			f.draw_rect(Rect2(size.x / 2.0 - larg / 2.0 - 5, size.y - 11, larg + 10, 22), Enfeites.ESCURO)
			_escrever(tecla, 20, size.y + 7, Color("ffd05a"))

	func _escrever(texto: String, tamanho: int, base: float, tom: Color) -> void:
		var larg := Enfeites.LETRA.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
		var onde := Vector2(roundf((size.x - larg) / 2.0), base)
		_frente.draw_string_outline(Enfeites.LETRA, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, 8, Enfeites.ESCURO)
		_frente.draw_string(Enfeites.LETRA, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, tom)


func _ready() -> void:
	add_child(_perigo)
	_perigo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_perigo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_perigo.draw.connect(func() -> void:
		for i in 6:
			_perigo.draw_rect(Rect2(Vector2.ONE * (i * 14 + 7), _perigo.size - Vector2.ONE * (i * 28 + 14)), Color(0.85, 0.05, 0.1, 0.5 - i * 0.08), false, 14))
	_perigo.resized.connect(_perigo.queue_redraw)

	_xp = Interface._barra(Color("5aa6ff"), Vector2(0, 16))
	add_child(_xp)
	_xp.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_xp.offset_left = 80
	_xp.offset_right = -80
	_xp.offset_top = 34
	_xp.offset_bottom = 50

	var canto := VBoxContainer.new()
	canto.position = Vector2(80, 62)
	canto.add_theme_constant_override("separation", 12)
	add_child(canto)
	_nivel = _texto(canto, 20, Color("8cc3ff"))
	_poderes.custom_minimum_size.x = 270
	_poderes.add_theme_constant_override("h_separation", 5)
	_poderes.add_theme_constant_override("v_separation", 10)
	canto.add_child(_poderes)
	_aliados.add_theme_constant_override("separation", 20)
	canto.add_child(_aliados)
	_automatica = _texto(canto, 16, Color("8cff6b"))

	var meio := _coluna(Control.PRESET_CENTER_TOP, 58, HORIZONTAL_ALIGNMENT_CENTER)
	_tempo = _texto(meio, 32, Color.WHITE)
	_sala = _texto(meio, 16, Color("c9c6da"))
	_sala.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	meio.add_child(_campeao)
	_nome_campeao = _texto(_campeao, 20, Color("ff7ad0"))
	_vida_campeao = Interface._barra(Color("e83aa8"), Vector2(460, 20))
	_campeao.add_child(_vida_campeao)
	_campeao.hide()

	var direita := _coluna(Control.PRESET_TOP_RIGHT, 62, HORIZONTAL_ALIGNMENT_RIGHT)
	direita.offset_right = -80
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_END
	linha.add_theme_constant_override("separation", 10)
	direita.add_child(linha)
	linha.add_child(Enfeites.Caveira.new(2.0))
	_abates = _texto(linha, 24, Color.WHITE)
	var dinheiro := HBoxContainer.new()
	dinheiro.alignment = BoxContainer.ALIGNMENT_END
	dinheiro.add_theme_constant_override("separation", 10)
	direita.add_child(dinheiro)
	dinheiro.add_child(Interface._icone("loja_dinheiro", 24))
	_notas = _texto(dinheiro, 20, Color("b6f28a"))
	_mapinha = Mapinha.new()
	direita.add_child(_mapinha)
	_restam = _texto(direita, 16, Color("c9c6da"))
	_restam.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var base := HBoxContainer.new()
	base.add_theme_constant_override("separation", 14)
	add_child(base)
	base.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	base.grow_horizontal = Control.GROW_DIRECTION_BOTH
	base.grow_vertical = Control.GROW_DIRECTION_BEGIN
	base.offset_bottom = -48
	_retrato.custom_minimum_size = Vector2(68, 68)
	base.add_child(_retrato)
	var barras := VBoxContainer.new()
	barras.alignment = BoxContainer.ALIGNMENT_CENTER
	barras.add_theme_constant_override("separation", 4)
	base.add_child(barras)
	_arma = _texto(barras, 16, Color("ffd05a"))
	_vida = Interface._barra(Color("ef4a4a"), Vector2(290, 26))
	barras.add_child(_vida)
	var riscos := Control.new()
	_vida.add_child(riscos)
	riscos.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	riscos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	riscos.draw.connect(func() -> void:
		for i in range(1, 10):
			riscos.draw_rect(Rect2(roundf(riscos.size.x * i / 10.0), 4, 2, riscos.size.y - 8), Color(0.05, 0.04, 0.09, 0.45)))
	_texto_vida = _texto(_vida, 16, Color.WHITE)
	_texto_vida.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_texto_vida.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto_vida.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_escudo = Interface._barra(Color("9fe3c0"), Vector2(290, 10))
	barras.add_child(_escudo)
	_casas.add_theme_constant_override("separation", 24)
	base.add_child(_casas)
	_montar_sequencia()


func _montar_sequencia() -> void:
	add_child(_sequencia)
	_sequencia.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_sequencia.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_sequencia.grow_vertical = Control.GROW_DIRECTION_BOTH
	_sequencia.offset_right = -120
	_sequencia.offset_top = 40
	_sequencia.offset_bottom = 40
	_sequencia.add_theme_constant_override("separation", 0)
	_conta = _texto(_sequencia, 60, Color.WHITE)
	_grito = _texto(_sequencia, 30, Color.WHITE)
	for r: Label in [_conta, _grito]:
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_brilho.shader = Shader.new()
	_brilho.shader.code = RGB
	var chama := ShaderMaterial.new()
	chama.shader = Shader.new()
	chama.shader.code = FOGO
	_fogo.material = chama
	_fogo.show_behind_parent = true
	_fogo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_conta.add_child(_fogo)
	_fogo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fogo.offset_left = -56
	_fogo.offset_right = 56
	_fogo.offset_top = -80
	_fogo.offset_bottom = 48
	_fogo.resized.connect(func() -> void: chama.set_shader_parameter("tamanho", _fogo.size))
	_folga = Interface._barra(Color("ffd05a"), Vector2(170, 12))
	_sequencia.add_child(_folga)
	_sequencia.hide()


## Só aparece a partir de cinco, para não piscar a cada bicho.
func _mostrar_sequencia(equipe: Equipe) -> void:
	_sequencia.visible = equipe.sequencia >= (1 if _sequencia.visible else 5)
	if not _sequencia.visible:
		_mostrada = 0
		return
	_folga.value = equipe.resta_sequencia / Equipe.JANELA_SEQUENCIA
	_tremer(equipe.degrau())
	if equipe.sequencia == _mostrada:
		return
	var subiu := equipe.sequencia > _mostrada
	_mostrada = equipe.sequencia
	var d := equipe.degrau()
	_conta.text = "x%d" % equipe.sequencia
	_grito.text = Equipe.GRITOS[d]
	_conta.add_theme_color_override("font_color", Color(CORES_DEGRAU[d]))
	_grito.add_theme_color_override("font_color", Color(CORES_DEGRAU[d]))
	for r: Label in [_conta, _grito]:
		r.material = _brilho if d >= 4 else null
	if not subiu:
		return
	_conta.pivot_offset = _conta.size / 2.0
	_conta.scale = Vector2.ONE * 1.35
	_conta.create_tween().tween_property(_conta, "scale", Vector2.ONE, 0.12)


## Treme a partir do FLOOD, pega fogo no SEM FREIO e vira arco-íris no NUKA.
func _tremer(d: int) -> void:
	var forca: float = [0.0, 0.0, 1.5, 3.0, 5.0][d]
	_sequencia.offset_right = -120 + roundf(randf_range(-forca, forca))
	_sequencia.offset_top = 40 + roundf(randf_range(-forca, forca))
	_sequencia.offset_bottom = _sequencia.offset_top
	var alvo: float = [0.0, 0.0, 0.0, 0.7, 1.0][d]
	var agora: float = _fogo.get_meta("forca", 0.0)
	agora = move_toward(agora, alvo, get_process_delta_time() * 2.0)
	_fogo.set_meta("forca", agora)
	(_fogo.material as ShaderMaterial).set_shader_parameter("forca", agora)


func _coluna(canto: LayoutPreset, topo: float, lado: HorizontalAlignment) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	add_child(v)
	v.set_anchors_and_offsets_preset(canto)
	v.offset_top = topo
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH if lado == HORIZONTAL_ALIGNMENT_CENTER else Control.GROW_DIRECTION_BEGIN
	return v


func _texto(pai: Control, tamanho: int, cor: Color) -> Label:
	var r := Interface._rotulo(tamanho, HORIZONTAL_ALIGNMENT_CENTER if pai == _campeao or tamanho == 32 else HORIZONTAL_ALIGNMENT_LEFT)
	r.add_theme_color_override("font_color", cor)
	pai.add_child(r)
	return r


func atualizar(p: Partida) -> void:
	var equipe := p.equipe
	var j := equipe.protagonista()
	if _dono != j.id:
		_montar_dono(j)
	_vida.value = float(j.vida.atual) / j.vida.maxima
	_texto_vida.text = "%d / %d" % [j.vida.atual, j.vida.maxima]
	_escudo.value = float(j.vida.escudo) / Vida.ESCUDO_MAXIMO
	_escudo.modulate.a = 1.0 if j.vida.escudo > 0 else 0.0
	_arma.text = j.texto_arma()
	if _dash.cargas != j.dashes or _dash.cabem != j.cabem_dashes():
		_dash.cargas = j.dashes
		_dash.cabem = j.cabem_dashes()
		_dash._frente.queue_redraw()
	_dash.por(1.0 if j.dashes > 0 else 1.0 - j.espera_dash / j.recarga_do_dash())
	_mostrar_sequencia(equipe)
	_habilidade.por(1.0 - j.espera_habilidade / j.recarga_total(), j.espera_habilidade)
	_ult.por(j.carga_ult / j.carga_ult_total())
	_ult.modulate = Color(1.5, 1.5, 1.5) if j.pode_ult() and Time.get_ticks_msec() % 500 < 250 else Color.WHITE
	_xp.value = float(equipe.xp) / equipe.xp_do_nivel()
	_nivel.text = "Nível %d" % equipe.nivel
	_tempo.text = relogio(p.tempo)
	_sala.text = p.objetivo()
	_abates.text = str(p.abatidos)
	_notas.text = str(equipe.notas)
	var restam := p.exploracao.ativo.restam() if p.exploracao and p.exploracao.ativo else 0
	_mapinha.p = p
	_mapinha.visible = p.exploracao != null and not p.exploracao.no_chefe
	_restam.text = "Restam %d" % restam if restam > 0 else ""
	var chefe := p.campeao if is_instance_valid(p.campeao) and p.campeao.vida.atual > 0 else null
	_campeao.visible = chefe != null
	if chefe:
		_nome_campeao.text = Inimigo.NOMES[chefe.tipo]
		_vida_campeao.value = float(chefe.vida.atual) / chefe.vida.maxima
		var grande := chefe as Chefe
		# Barra apagada: agora não adianta bater no corpo. Acesa: é a hora.
		_vida_campeao.modulate = Color.WHITE
		if grande and (grande.na_mare() or grande.fechado()):
			_vida_campeao.modulate = Color(0.45, 0.45, 0.55)
		elif grande and grande.tombado > 0.0:
			_vida_campeao.modulate = Color(1.5, 1.4, 1.1)
	var fracao := _vida.value
	_perigo.modulate.a = 0.0 if fracao > 0.3 or fracao <= 0.0 else 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.007)
	_mostrar_poderes(equipe)
	_mostrar_aliados(equipe)
	_automatica.text = "Ult automática (Q)" if Config.ult_automatica else ""


static func relogio(segundos: float) -> String:
	return "%02d:%02d" % [int(segundos) / 60, int(segundos) % 60]


## Outra partida: os quadros antigos saem.
func limpar() -> void:
	_dono = ""
	_marca = ""
	for pai: Control in [_aliados, _poderes, _casas, _retrato]:
		for no in pai.get_children():
			pai.remove_child(no)
			no.queue_free()


func _montar_dono(j: Personagem) -> void:
	limpar()
	_dono = j.id
	var quadro := Casa.new(68, j.ficha.cor, "", Interface._retrato(j.id))
	_retrato.add_child(quadro)
	var setas := Control.new()
	setas.draw.connect(func() -> void:
		for x: float in [7.0, 21.0]:
			for i in 7:
				setas.draw_rect(Rect2(x + mini(i, 6 - i) * 4, 12 + i * 4, 7, 4), Color("6fd8ff")))
	_dash = Casa.new(54, Color("6fd8ff"), "Espaço", setas)
	var da_habilidade: Array = Elenco.PODERES[j.id].filter(func(x: Dictionary) -> bool: return x.tipo == "Habilidade")
	_habilidade = Casa.new(54, Color("ffd05a"), "mouse", _arte(da_habilidade[0].id))
	_casas.add_child(_dash)
	_casas.add_child(_habilidade)
	_ult = Casa.new(54, j.ficha.cor, "R", _arte("ult_" + j.id))
	_casas.add_child(_ult)


static func _arte(id: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://cartas/%s.png" % id)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	return t


## Um quadrinho por poder que o time tem, com o nível no canto.
func _mostrar_poderes(equipe: Equipe) -> void:
	var marca := str(equipe.membros.map(func(m: Personagem) -> Dictionary: return m.poderes))
	if marca == _marca:
		return
	_marca = marca
	for no in _poderes.get_children():
		_poderes.remove_child(no)
		no.queue_free()
	for c in casas_de_poder(equipe):
		_poderes.add_child(c)


static func casas_de_poder(equipe: Equipe) -> Array[Casa]:
	var casas: Array[Casa] = []
	for m in equipe.membros:
		for poder: Dictionary in Elenco.PODERES[m.id] + [Elenco.FOLEGO]:
			if m.nivel(poder.id) > 0:
				casas.append(Casa.new(40, Elenco.CLASSES[poder.classe].cor, str(m.nivel(poder.id)), _arte(poder.id)))
		for f: Dictionary in Elenco.FUSOES[m.id]:
			if m.nivel(f.id) > 0:
				casas.append(Casa.new(40, Elenco.CLASSES.fusao.cor, "+", _arte(f.id)))
	return casas


func _mostrar_aliados(equipe: Equipe) -> void:
	while _aliados.get_child_count() < equipe.membros.size() - 1:
		var m := equipe.membros[_aliados.get_child_count() + 1]
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 10)
		linha.add_child(Casa.new(64, m.ficha.cor, "", Interface._retrato(m.id)))
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 4)
		linha.add_child(v)
		linha.add_child(Casa.new(48, m.ficha.cor, "", _arte("ult_" + m.id)))
		_texto(v, 20, Color.WHITE)
		v.add_child(Interface._barra(Color("ef5a50"), Vector2(150, 14)))
		_aliados.add_child(linha)
	for i in _aliados.get_child_count():
		var m := equipe.membros[i + 1]
		var pronta := m.pode_ult()
		var linha := _aliados.get_child(i)
		(linha.get_child(2) as Casa).por(m.carga_ult / m.carga_ult_total())
		var nome: Label = linha.get_child(1).get_child(0)
		nome.text = "Ult pronta!" if pronta else m.ficha.nome
		nome.modulate = Color("ffd05a") if pronta and Time.get_ticks_msec() % 600 < 400 else Color.WHITE
		linha.get_child(1).get_child(1).value = float(m.vida.atual) / m.vida.maxima
