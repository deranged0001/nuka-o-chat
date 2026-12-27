class_name FundoMenu
extends Control

## Fundo do menu: as mensagens do grupo sobem, a bomba cai atrás do Pantanal e apaga todas.

const FALAS := [
	["Naka", "f2c414", "juro que não fui eu"], ["Zurui", "ffe27a", "já começaram sem mim??"],
	["Dantas", "8fa0ff", "isso tava no patch notes"], ["Junin", "ffd05a", "quem me mutar vai ficar sem cargo"],
	["Iuri", "6fd8a0", "sou mono kayn, foi mal"], ["Bampa", "ff8a7a", "eu topo"],
	["Aboema", "ff7aa8", "não vi nada passar"], ["Ítalos", "ff9a5a", "que revolta"],
	["Markin", "ffb35c", "foi o cavalo que entrou na frente"], ["Crusi", "9fd8e8", "na USP isso não acontece"],
]
const CICLO := 15.0
const QUEDA := 6.4
const IMPACTO := 7.6
const LARGURA := 270.0
## Distância até a borda da tela.
const MARGEM := 80.0
const SUBIDA := 34.0

var _tempo := 0.0
var _cena := Cena.new()
var _baloes: Array[Dictionary] = []
var _n := randi() % FALAS.size()
var _espera := 0.0
var _apagou := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	# Desenhado em um quarto do tamanho, para ficar no mesmo pixel do jogo.
	var quadro := SubViewportContainer.new()
	quadro.stretch = true
	quadro.stretch_shrink = 4
	quadro.texture_filter = TEXTURE_FILTER_NEAREST
	quadro.mouse_filter = MOUSE_FILTER_IGNORE
	quadro.show_behind_parent = true
	add_child(quadro)
	quadro.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var tela := SubViewport.new()
	tela.disable_3d = true
	quadro.add_child(tela)
	tela.add_child(_cena)
	_cena.set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_tempo += delta
	if _tempo >= CICLO:
		_tempo -= CICLO
		_apagou = false
		_baloes.clear()
		_espera = 0.0
	_espera -= delta
	if _espera <= 0.0 and _tempo < IMPACTO - 0.6:
		_espera = 1.5
		_nova_mensagem()
	if _tempo >= IMPACTO and not _apagou:
		_apagou = true
		for b in _baloes:
			b.queda = -60.0
			b.alto = 42.0
	for b in _baloes:
		b.idade += delta
		if _apagou:
			b.queda += 160.0 * delta
			b.y += b.queda * delta
		else:
			b.y -= SUBIDA * delta
	_cena.tempo = _tempo
	_cena.queue_redraw()
	queue_redraw()


func _nova_mensagem() -> void:
	var f: Array = FALAS[_n % FALAS.size()]
	_n += 1
	var letra := Enfeites.LETRA
	var alto := letra.get_multiline_string_size(f[2], HORIZONTAL_ALIGNMENT_LEFT, LARGURA - 28, 20).y
	_baloes.append({"nome": f[0], "cor": Color(f[1]), "texto": f[2], "alto": alto + 46.0, "y": size.y * 0.8,
			"direita": _baloes.size() % 2 == 1, "idade": 0.0, "queda": 0.0})


func _draw() -> void:
	var letra := Enfeites.LETRA
	for b in _baloes:
		var forte := clampf(b.idade * 4.0, 0.0, 1.0) * clampf((b.y - 50.0) / 60.0, 0.0, 1.0)
		if _apagou:
			forte *= clampf(1.0 - (_tempo - IMPACTO - 1.6), 0.0, 1.0)
		if forte <= 0.0:
			continue
		var x := size.x - MARGEM - LARGURA if b.direita else MARGEM
		var r := Rect2(roundf(x), roundf(b.y), LARGURA, b.alto)
		draw_rect(Rect2(r.position + Vector2(6, 6), r.size), Color(0, 0, 0, 0.4 * forte))
		draw_rect(r.grow(4), Color(b.cor if not _apagou else Color("5a5568"), forte))
		draw_rect(r, Color(Enfeites.ESCURO, forte))
		if _apagou:
			draw_string(letra, r.position + Vector2(14, 28), "mensagem apagada", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(Color("9a94ac"), forte))
			continue
		draw_string(letra, r.position + Vector2(14, 28), b.nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(b.cor, forte))
		draw_multiline_string(letra, r.position + Vector2(14, 54), b.texto, HORIZONTAL_ALIGNMENT_LEFT, LARGURA - 28, 20, -1, Color(1, 1, 1, forte))


## O Pantanal de noite, a bomba e o cogumelo.
class Cena extends Control:
	const CEU := ["120f2b", "1b1640", "2a1d55", "43276a", "6b3576"]
	const CEU_ACESO := ["4a1a2c", "7c2a2a", "b8452a", "e8772e", "ffc25a"]
	var tempo := 0.0

	func _draw() -> void:
		var l := size.x
		var chao := roundf(size.y * 0.72)
		var depois := tempo - IMPACTO
		# Acende de uma vez e apaga devagar.
		var luz := 0.0 if depois < 0.0 else clampf(1.0 - (depois - 2.0) / 4.5, 0.0, 1.0)
		for i in CEU.size():
			var y := roundf(chao * i / CEU.size())
			draw_rect(Rect2(0, y, l, chao / CEU.size() + 1), Color(CEU[i]).lerp(Color(CEU_ACESO[i]), luz))
		for i in 46:
			var pos := Vector2(fposmod(i * 73.7, l), fposmod(i * 41.3, chao * 0.7))
			var pisca := 0.35 + 0.35 * sin(tempo * 2.0 + i * 1.7)
			draw_rect(Rect2(pos.floor(), Vector2.ONE), Color(1, 0.95, 0.8, pisca * (1.0 - luz)))
		draw_circle(Vector2(l * 0.8, 30), 11, Color("f3ead2").lerp(Color("ffd08a"), luz))
		draw_circle(Vector2(l * 0.8 + 5, 27), 10, Color(CEU[1]).lerp(Color(CEU_ACESO[1]), luz))
		if depois >= 0.0:
			_cogumelo(Vector2(l * 0.5, chao), depois)
		var mata := Color("150f2c").lerp(Color("4a1c26"), luz)
		for i in int(l / 9) + 2:
			draw_circle(Vector2(i * 9, chao), 6.0 + fposmod(i * 5.3, 9.0), mata)
		_agua(l, chao, luz)
		_palafita(Vector2(l * 0.17, chao + 12), 1, luz)
		_palafita(Vector2(l * 0.84, chao + 16), -1, luz)
		if tempo > QUEDA and depois < 0.0:
			var t := (tempo - QUEDA) / (IMPACTO - QUEDA)
			_bomba(Vector2(lerpf(l * 0.1, l * 0.5, t * t * t), lerpf(-12.0, chao, t * t)))
		if depois >= 0.0:
			draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.93, 0.75, 0.75 * clampf(1.0 - depois / 0.5, 0.0, 1.0)))

	func _agua(l: float, chao: float, luz: float) -> void:
		draw_rect(Rect2(0, chao, l, size.y - chao), Color("171338").lerp(Color("5c2230"), luz))
		for i in 34:
			var y := chao + 3 + fposmod(i * 17.0, size.y - chao - 3)
			var largo := 6.0 + fposmod(i * 7.0, 16.0)
			var x := fposmod(i * 61.0 + sin(tempo * 0.8 + i) * 4.0, l + 20) - 10
			var no_meio := 1.0 - clampf(absf(x - l * 0.5) / (l * 0.35), 0.0, 1.0)
			draw_rect(Rect2(roundf(x), roundf(y), largo, 1), Color("37307a").lerp(Color("ffb04a"), luz * no_meio))

	func _palafita(pe: Vector2, lado: int, luz: float) -> void:
		var escuro := Color("0d0a1c").lerp(Color("2a1018"), luz)
		for x: int in [-15, -5, 5, 15]:
			draw_rect(Rect2(pe.x + x, pe.y - 14, 2, 20), escuro)
		draw_rect(Rect2(pe.x - 22, pe.y - 16, 44, 3), escuro)
		draw_rect(Rect2(pe.x - 15, pe.y - 34, 31, 18), escuro)
		draw_colored_polygon(PackedVector2Array([pe + Vector2(-20, -33), pe + Vector2(0, -46), pe + Vector2(21, -33)]), escuro)
		# A explosão derruba a luz das casas.
		var acesa := luz <= 0.0 and fmod(tempo + pe.x, 3.7) > 0.12
		for x: int in [-9, 4]:
			draw_rect(Rect2(pe.x + x * lado, pe.y - 29, 6, 6), Color("ffc95a") if acesa else Color("1f1730"))

	func _bomba(c: Vector2) -> void:
		for i in 7:
			var atras := c + Vector2(-5.0 * i, -6.0 * i - 8.0)
			draw_circle(atras, 4.0 - i * 0.5, Color("ff9a3c") if (i + int(tempo * 20.0)) % 2 == 0 else Color("fff3a0"))
		draw_circle(c, 9, Color("f3ead2"))
		draw_circle(c, 8, Color("2b2740"))
		draw_circle(c + Vector2(-3, -3), 2, Color("f3ead2"))

	## Coluna e chapéu de bolas que sobem, esfriam e somem.
	func _cogumelo(pe: Vector2, t: float) -> void:
		var cresce := 1.0 - exp(-t * 1.5)
		var alto := 98.0 * cresce
		var some := clampf((t - 4.6) / 2.4, 0.0, 1.0)
		var frio := clampf((t - 1.0) / 4.0, 0.0, 1.0)
		var onda := t * 150.0
		if t < 1.6:
			draw_rect(Rect2(pe.x - onda, pe.y - 4, onda * 2.0, 4), Color(1, 0.85, 0.5, 1.0 - t / 1.6))
		for camada in 3:
			var cor: Color = [Color("7a2438"), Color("e0562c"), Color("ffd66b")][camada].lerp([Color("2c1c3c"), Color("4c2a48"), Color("8a4550")][camada], frio)
			cor.a = 1.0 - some
			var folga: float = [5.0, 0.0, -6.0][camada]
			for i in 8:
				var sobe := fposmod(i / 8.0 + t * 0.12, 1.0)
				var raio := (20.0 + 14.0 * absf(sobe - 0.45)) * cresce + folga * 0.7
				if raio > 0.0:
					draw_circle(pe + Vector2(sin(i * 2.4 + t) * 3.0, -alto * sobe), raio, cor)
			for i in 11:
				var a := PI * i / 10.0
				var bola := Vector2(cos(a) * 92.0, -sin(a) * 22.0) * cresce
				bola += Vector2(sin(t * 1.3 + i) * 2.0, cos(t + i * 1.7) * 2.0)
				var raio := (23.0 + 5.0 * sin(i * 1.9)) * cresce + folga
				if raio > 0.0:
					draw_circle(pe + Vector2(0, -alto) + bola, raio, cor)
			draw_rect(Rect2(pe.x - 80.0 * cresce, pe.y - alto - 14.0, 160.0 * cresce, 20.0 + folga), cor)
