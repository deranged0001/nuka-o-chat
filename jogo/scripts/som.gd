class_name Som

static var _pai: Node
static var _cache := {}
static var _ultimo := {}
static var _variante := 0


static func iniciar(pai: Node) -> void:
	_pai = pai


## Corta todo som no mesmo instante.
static func calar() -> void:
	if is_instance_valid(_pai):
		for p in _pai.get_children():
			p.free()


## Arma batendo em alguém. São três versões de cada, para a sequência não soar repetida.
static func bater(arma: String, forte: bool, critico: bool, volume := 0.0) -> void:
	_variante = (_variante + randi_range(1, 2)) % 3
	tocar("bate_%s%d" % [arma, _variante + 1], volume - 3.0)
	if forte:
		tocar("peso", volume - 5.0)
	if critico:
		tocar("critico", volume - 9.0)


static func tocar(nome: String, volume := 0.0, tom := 1.0) -> void:
	if not is_instance_valid(_pai) or not _pai.is_inside_tree() or _pai.get_child_count() > 24:
		return
	# Na horda, vinte iguais no mesmo instante viram só barulho.
	var familia := nome.rstrip("123") if nome.begins_with("bate_") else nome
	if Time.get_ticks_msec() - _ultimo.get(familia, -1000) < 40:
		return
	_ultimo[familia] = Time.get_ticks_msec()
	if not _cache.has(nome):
		_cache[nome] = load("res://sons/%s.wav" % nome)
	var p := AudioStreamPlayer.new()
	p.stream = _cache[nome]
	p.volume_db = volume - 6.0
	p.pitch_scale = randf_range(0.94, 1.06) * tom
	_pai.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
