class_name Enfeites

## Peças desenhadas do menu: bomba, balão de chat e caveira.

const LETRA := preload("res://fontes/pixel.ttf")
const ESCURO := Color("15121f")


class Bomba extends Control:
	var _lado: float
	var _tempo := 0.0

	func _init(lado: float) -> void:
		_lado = lado
		custom_minimum_size = Vector2(15, 18) * lado
		size = custom_minimum_size
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_tempo += delta
		queue_redraw()

	func _ponto(x: int, y: int, cor: Color) -> void:
		draw_rect(Rect2(x * _lado, y * _lado, _lado + 0.5, _lado + 0.5), cor)

	func _draw() -> void:
		for y in 13:
			for x in 13:
				var d := Vector2(x - 6, y - 6).length()
				if d < 6.6:
					var brilho := Vector2(x - 3.6, y - 3.6).length() < 1.3
					_ponto(x, y + 5, Color("f3ead2") if d > 5.6 or brilho else Color("3a3550") if x + y < 10 else Color("201c30"))
		for p: Vector2i in [Vector2i(8, 4), Vector2i(9, 4), Vector2i(9, 3), Vector2i(10, 2), Vector2i(11, 2)]:
			_ponto(p.x, p.y, Color("c98a4a"))
		var forte := fmod(_tempo, 0.24) < 0.12
		for p: Vector2i in [Vector2i(12, 0), Vector2i(12, 2), Vector2i(11, 1), Vector2i(13, 1)] if forte else [Vector2i(11, 0), Vector2i(13, 0), Vector2i(11, 2), Vector2i(13, 2)]:
			_ponto(p.x, p.y, Color("ff7a2f"))
		_ponto(12, 1, Color("fff3a0"))


## Balão de mensagem. Com `depois`, a bomba fica entre as duas palavras, no lugar do O.
class Balao extends Control:
	const CORPO := 70
	var _antes: String
	var _depois: String
	var _cor: Color
	var _recuo: float
	var _largura: float
	var _tempo := 0.0

	func _init(antes: String, depois: String, cor: Color, recuo := 0.0) -> void:
		_antes = antes
		_depois = depois
		_cor = cor
		_recuo = recuo
		_largura = _medir(antes) + (_medir(depois) + 112.0 if depois else 0.0) + 40.0
		custom_minimum_size = Vector2(_largura + recuo, 112)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if depois:
			var b := Bomba.new(5.0)
			b.position = Vector2(recuo + 24 + _medir(antes) + 12, -4)
			add_child(b)

	func _medir(texto: String) -> float:
		return LETRA.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, CORPO).x

	func _ready() -> void:
		pivot_offset = Vector2(_recuo, 90)
		scale = Vector2.ZERO
		var t := create_tween()
		t.tween_interval(0.1 + _recuo * 0.005)
		t.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _process(delta: float) -> void:
		_tempo += delta
		# De vez em quando o balão treme, como se fosse explodir.
		var tremendo := _depois != "" and fmod(_tempo + _recuo * 0.03, 3.2) > 2.8
		rotation = sin(_tempo * 60.0) * 0.012 if tremendo else 0.0

	func _forma(desloca: Vector2, cor: Color, folga: float) -> void:
		var o := desloca + Vector2(_recuo, 0)
		var q := 12.0
		var a := -folga
		var l := _largura + folga
		var h := 88.0 + folga
		draw_colored_polygon(PackedVector2Array([o + Vector2(a + q, a), o + Vector2(l - q, a), o + Vector2(l, a + q), o + Vector2(l, h - q),
				o + Vector2(l - q, h), o + Vector2(62 + folga, h), o + Vector2(28 - folga, h + 22), o + Vector2(28 - folga, h), o + Vector2(a + q, h), o + Vector2(a, h - q), o + Vector2(a, a + q)]), cor)

	func _draw() -> void:
		_forma(Vector2(9, 9), Color(0, 0, 0, 0.5), 5)
		_forma(Vector2.ZERO, ESCURO, 6)
		_forma(Vector2.ZERO, _cor, 0)
		draw_rect(Rect2(_recuo + 14, 5, _largura - 28, 5), _cor.lightened(0.35))
		_palavra(_antes, _recuo + 24)
		_palavra(_depois, _recuo + _medir(_antes) + 132)

	func _palavra(texto: String, x: float) -> void:
		draw_string_outline(LETRA, Vector2(x, 78), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, CORPO, 14, ESCURO)
		draw_string(LETRA, Vector2(x, 78), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, CORPO, Color("d8c8a0"))
		draw_string(LETRA, Vector2(x, 72), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, CORPO, Color("fff6e0"))



class Caveira extends Control:
	const DESENHO := ["0111110", "1111111", "1001001", "1001001", "1110111", "0111110", "0101010"]
	var _lado: float

	func _init(lado: float) -> void:
		_lado = lado
		custom_minimum_size = Vector2(7, 7) * lado
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for volta: Array in [[_lado, ESCURO], [0.0, Color("efe9ff")]]:
			for y in 7:
				for x in 7:
					if DESENHO[y][x] == "1":
						draw_rect(Rect2(x * _lado, y * _lado, _lado, _lado).grow(volta[0]), volta[1])


## Pula a cutscene com o mouse. A tecla é lida pela própria cena.
static func pular(acao: Callable) -> Button:
	var b := Button.new()
	b.text = "Pular (Esc)"
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.position = Vector2(72, 50)
	b.add_theme_font_override("font", LETRA)
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	b.add_theme_color_override("font_hover_color", Color("ffd05a"))
	b.pressed.connect(acao)
	return b
