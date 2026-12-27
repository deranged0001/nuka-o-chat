class_name Mapinha
extends Control

## O Pantanal visto de cima, no canto da HUD. Lugar ainda não visto é um "?", menos os das chaves.

const TAMANHO := Vector2(170, 134)
const TERRA := Color("4d6b3a")
const PASSO := 0.1

var p: Partida

var _margem: PackedVector2Array
var _de: Pantanal
var _espera := 0.0


func _init() -> void:
	custom_minimum_size = TAMANHO
	size_flags_horizontal = Control.SIZE_SHRINK_END
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_espera -= delta
	if _espera <= 0.0 and visible:
		_espera = PASSO
		queue_redraw()


## Do chão do mundo para o quadro. A arena fica ao norte, acima da terra.
func no_quadro(ponto: Vector2) -> Vector2:
	var area := _area()
	return ((ponto - area.position) / area.size * (TAMANHO - Vector2(12, 12)) + Vector2(6, 6)).round()


func _area() -> Rect2:
	return p.exploracao.mapa.trechos[0].merge(p.exploracao.mapa.trechos[1])


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, TAMANHO), Color(0.05, 0.04, 0.09, 0.72))
	draw_rect(Rect2(Vector2.ZERO, TAMANHO), Color("8a86a8"), false, 2.0)
	if p == null or p.exploracao == null:
		return
	var e := p.exploracao
	if _de != e.mapa:
		_de = e.mapa
		_margem = PackedVector2Array()
		for ponto in e.mapa.borda:
			_margem.append(no_quadro(ponto))
	draw_colored_polygon(_margem, TERRA)
	var arena: Rect2 = e.mapa.trechos[1]
	var canto := no_quadro(arena.position)
	draw_rect(Rect2(canto, no_quadro(arena.end) - canto), Color("7a3b34") if e.ponte_aberta else Color("4a3a44"))
	for b in e.soltos:
		if not b.aberto and p.equipe.protagonista().global_position.distance_to(b.pos) < 40.0:
			draw_rect(Rect2(no_quadro(Vector2(b.pos.x, b.pos.z)) - Vector2(2, 2), Vector2(4, 4)), Color("c9a15a"))
	for posto in e.postos:
		_marca(posto, no_quadro(Vector2(posto.position.x, posto.position.z)))
	var j := p.equipe.protagonista()
	var eu := no_quadro(Vector2(j.global_position.x, j.global_position.z))
	draw_rect(Rect2(eu - Vector2(4, 4), Vector2(8, 8)), Color("17121c"))
	draw_rect(Rect2(eu - Vector2(3, 3), Vector2(6, 6)), Color.WHITE)


func _marca(posto: Posto, onde: Vector2) -> void:
	if posto.estado == Posto.Estado.ABERTO:
		draw_rect(Rect2(onde - Vector2(2, 2), Vector2(4, 4)), Color(0, 0, 0, 0.45))
		return
	if not posto.visto and posto.tipo != "chave":
		draw_string(Enfeites.LETRA, onde + Vector2(-4, 6), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("d8d4ea"))
		return
	var lado := 5.0 if posto.estado != Posto.Estado.LUTANDO or Time.get_ticks_msec() % 500 < 250 else 7.0
	draw_colored_polygon(PackedVector2Array([onde + Vector2(0, -lado - 1), onde + Vector2(lado + 1, 0), onde + Vector2(0, lado + 1), onde + Vector2(-lado - 1, 0)]), Color("17121c"))
	draw_colored_polygon(PackedVector2Array([onde + Vector2(0, -lado + 1), onde + Vector2(lado - 1, 0), onde + Vector2(0, lado - 1), onde + Vector2(-lado + 1, 0)]), posto.cor())
