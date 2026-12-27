class_name Cacos
extends Control

## A foto do Pantanal quebrada como vidro. Cada chefe devolve o pedaço do mundo dele.

## Troque este arquivo pela foto de verdade, de preferência quadrada.
const FOTO := preload("res://foto_pantanal.png")
## Onde o vidro levou a pancada.
const PANCADA := Vector2(0.45, 0.42)
## Pontos na borda, em voltas de 0 a 4. Os inteiros são os cantos.
const BORDA := [0.0, 0.28, 0.62, 0.85, 1.0, 1.35, 1.7, 2.0, 2.22, 2.5, 2.81, 3.0, 3.3, 3.55, 3.8]
const LADO := 440.0
## Segundos até o pedaço novo encaixar.
const ENCAIXA := 1.7
const OURO := Color("ffd05a")

var achados: Array[int] = []

var _novo: int
var _tempo := 0.0


func _init(antes: Array[int], novo: int) -> void:
	_novo = novo
	achados = antes.duplicate()
	if novo not in achados:
		achados.append(novo)
	mouse_filter = MOUSE_FILTER_IGNORE


func por(tempo: float) -> void:
	_tempo = maxf(0.0, tempo)
	if visible:
		queue_redraw()


static func _na_borda(t: float) -> Vector2:
	var resto := fmod(t, 1.0)
	return [Vector2(resto, 0), Vector2(1, resto), Vector2(1.0 - resto, 1), Vector2(0, 1.0 - resto)][int(t) % 4]


## Cada raio da pancada dá dois cacos: a ponta e o resto até a borda. Medidas de 0 a 1.
static func cacos_de(mundo: int) -> Array[PackedVector2Array]:
	var lista: Array[PackedVector2Array] = []
	var por_mundo := BORDA.size() / Partida.MUNDOS.size()
	for i in range(mundo * por_mundo, (mundo + 1) * por_mundo):
		var a := _na_borda(BORDA[i])
		var b := _na_borda(BORDA[(i + 1) % BORDA.size()])
		var ma := PANCADA.lerp(a, 0.4 + 0.16 * sin(i * 2.3))
		var mb := PANCADA.lerp(b, 0.4 + 0.16 * sin((i + 1) % BORDA.size() * 2.3))
		lista.append(PackedVector2Array([PANCADA, ma, mb]))
		lista.append(PackedVector2Array([ma, a, b, mb]))
	return lista


func _draw() -> void:
	var aparece := smoothstep(0.0, 0.5, _tempo)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.02, 0.07, 0.6 * aparece))
	var canto := size / 2.0 - Vector2(LADO, LADO) / 2.0 + Vector2(0, 26)
	draw_rect(Rect2(canto, Vector2(LADO, LADO)).grow(12), Color(OURO, aparece), false, 6)
	for mundo in Partida.MUNDOS.size():
		if mundo != _novo:
			_desenhar(mundo, canto, aparece, 1.0)
	# O novo por último, para voar por cima.
	_desenhar(_novo, canto, aparece, smoothstep(0.35, ENCAIXA, _tempo))


func _desenhar(mundo: int, canto: Vector2, alfa: float, chega: float) -> void:
	var tem := mundo in achados
	var lista := cacos_de(mundo)
	for i in lista.size():
		var meio := Vector2.ZERO
		for v in lista[i]:
			meio += v / lista[i].size()
		var longe := 1.0 - chega
		var foge := (meio - PANCADA).normalized().rotated(i * 0.3 - 0.8) * longe * (1.1 + i * 0.12)
		var pontos := PackedVector2Array()
		for v in lista[i]:
			# Uma fresta entre os cacos deixa ver que é vidro.
			var solto := meio + (v - meio) * 0.985
			pontos.append(canto + (meio + foge + (solto - meio).rotated(longe * (3.0 + i))) * LADO)
		if tem:
			draw_polygon(pontos, [Color(1, 1, 1, alfa)], lista[i], FOTO)
			draw_polyline(pontos + PackedVector2Array([pontos[0]]), Color(1, 1, 1, 0.35 * alfa), 1.5)
			var brilho := 0.0
			if mundo == _novo:
				brilho = maxf(0.0, 1.0 - absf(_tempo - ENCAIXA) * 2.2)
			if brilho > 0.0:
				draw_colored_polygon(pontos, Color(1, 0.95, 0.75, brilho * 0.85))
		else:
			draw_colored_polygon(pontos, Color(0.13, 0.12, 0.22, alfa) if i % 2 else Color(0.17, 0.16, 0.28, alfa))
			draw_polyline(pontos + PackedVector2Array([pontos[0]]), Color(0.55, 0.6, 0.85, 0.35 * alfa), 1.5)
