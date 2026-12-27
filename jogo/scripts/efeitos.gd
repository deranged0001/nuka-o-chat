class_name Efeitos

## Efeitos das ults e das habilidades no cenário. Só visual: o dano fica em Personagem.
## Tudo opaco, para passar pelo filtro de pixel junto com o resto da cena.

const TERRA := Color("6b5340")


## A arma cai do céu junto com a pessoa: o palco do Aboema e o osso do Junin.
static func queda(pai: Node3D, id: String, ponto: Vector3, cor: Color, tempo: float, fica: float) -> void:
	Tinta.pincelada(pai, 2.2 if id == "aboema" else 5.0, 0.5, 360, ponto + Vector3(0, 0.08, 0), cor, tempo * 2.0, 0.0, 1.0, 0.0)
	var arma := _arma(id, 5.0 if id == "junin" else 3.0)
	pai.add_child(arma)
	var fim := ponto + Vector3(0, 3.4 if id == "junin" else 2.7, -1.4)
	arma.position = fim + Vector3(0, 16, 0)
	arma.rotation = Vector3(0.0, 0.5, 0.2)
	var t := arma.create_tween()
	t.tween_property(arma, "position", fim, tempo).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	t.tween_interval(fica)
	t.tween_property(arma, "scale", Vector3.ONE * 0.01, 0.2)
	t.tween_callback(arma.queue_free)


## Iuri: a foice sai da mão e vai rodando até o ponto.
static func arremesso(pai: Node3D, de: Vector3, ate: Vector3, cor: Color, tempo: float) -> void:
	Tinta.pincelada(pai, 2.2, 0.5, 360, ate + Vector3(0, 0.08, 0), cor, tempo * 2.0, 0.0, 1.0, 0.0)
	var eixo := Node3D.new()
	eixo.position = de + Vector3(0, 1.2, 0)
	pai.add_child(eixo)
	var foice := _arma("iuri", 2.2)
	foice.rotation.x = PI / 2.0
	eixo.add_child(foice)
	eixo.create_tween().tween_property(eixo, "rotation:y", -TAU * 2.0, tempo)
	var t := eixo.create_tween()
	t.tween_property(eixo, "position", ate + Vector3(0, 1.0, 0), tempo)
	t.tween_callback(eixo.queue_free)


static func redemoinho(pai: Node3D, pos: Vector3, raio: float, cor: Color, tempo: float) -> void:
	estilhacos(pai, pos, cor, 45, 13.0)
	_foices(pai, pos, raio, tempo)
	Tinta.pincelada(pai, raio, 0.35, 360, pos + Vector3(0, 0.1, 0), cor.darkened(0.2), tempo * 1.4, 0.0, 1.0, 0.0)
	for i in int(tempo / 0.2):
		onda(pai, pos, raio * (1.0 - 0.25 * (i % 3)), cor if i % 2 else cor.lightened(0.4), 0.2 * i, true)


## Dantas: o patch notes aberto em cima da cabeça enquanto ele lê as sentenças.
static func livro_aberto(quem: Node3D, tempo: float) -> void:
	var livro := Node3D.new()
	livro.position = Vector3(0, 4.0, 0)
	livro.rotation.x = 0.5
	quem.add_child(livro)
	for lado: float in [-1.0, 1.0]:
		var meia := Node3D.new()
		meia.rotation.z = lado * 0.35
		livro.add_child(meia)
		Formas.peca(meia, Formas.caixa(Vector3(1.9, 0.12, 2.5)), Vector3(lado * 0.98, 0, 0), Formas.fixo(Color("5b2f9e")))
		Formas.peca(meia, Formas.caixa(Vector3(1.7, 0.12, 2.25)), Vector3(lado * 0.9, 0.1, 0), Formas.fixo(Color("fff6dc"), 0.5))
		for i in 5:
			Formas.peca(meia, Formas.caixa(Vector3(1.2, 0.04, 0.12)), Vector3(lado * 0.9, 0.18, -0.8 + i * 0.4), Formas.fixo(Color("d8362f") if i % 2 else Color("6b5a86")))
	livro.scale = Vector3(0.05, 1, 1)
	var t := livro.create_tween()
	t.tween_property(livro, "scale", Vector3.ONE, 0.15)
	t.tween_interval(tempo)
	t.tween_property(livro, "scale", Vector3.ONE * 0.01, 0.15)
	t.tween_callback(livro.queue_free)


## Martelo de juiz: desce, bate e some.
static func martelada(pai: Node3D, pos: Vector3, cor: Color) -> void:
	var no := Node3D.new()
	no.position = pos + Vector3(0, 6.0, 0)
	no.rotation.y = randf_range(-0.6, 0.6)
	pai.add_child(no)
	Formas.peca(no, Formas.cilindro(0.6, 1.5), Vector3(0, 0.75, 0), Formas.fixo(Color("8a4f2a")))
	for y: float in [0.2, 1.3]:
		Formas.peca(no, Formas.cilindro(0.68, 0.22), Vector3(0, y, 0), Formas.fixo(Color("ffd05a"), 0.4))
	Formas.peca(no, Formas.caixa(Vector3(0.24, 0.24, 2.6)), Vector3(0, 0.75, 1.7), Formas.fixo(Color("6b3a1e")))
	var t := no.create_tween()
	t.tween_property(no, "position:y", 0.1, 0.09).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func() -> void:
		onda(pai, pos, 1.8, cor.lightened(0.3), 0.0)
		estilhacos(pai, pos, cor, 10, 8.0))
	t.tween_interval(0.2)
	t.tween_property(no, "scale", Vector3.ONE * 0.01, 0.1)
	t.tween_callback(no.queue_free)


static func impacto(pai: Node3D, id: String, pos: Vector3, cor: Color, raio: float) -> void:
	estilhacos(pai, pos, cor, 45, 13.0)
	match id:
		"bampa":
			onda(pai, pos, raio, Color("ff8a2e"), 0.0)
			_pedras(pai, pos, raio * 0.7, 12)
		"junin":
			feixe(pai, pos, cor, 1.4, 0.3)
			estilhacos(pai, pos, TERRA, 40, 16.0)
			for i in 3:
				_pedras(pai, pos, raio * (0.35 + 0.3 * i), 8 + i * 6)
				onda(pai, pos, raio * (0.6 + 0.35 * i), cor.lightened(0.4 - 0.2 * i), 0.09 * i)
		"dantas":
			_paginas(pai, pos, raio)
			onda(pai, pos, raio, cor, 0.0)
			carimbo(pai, pos + Vector3(0, 0.5, 3.5), "NERF", 0.45)
		"aboema":
			_holofotes(pai, pos, raio)


static func feixe(pai: Node3D, pos: Vector3, cor: Color, raio: float, duracao: float) -> void:
	var no := Formas.peca(pai, Formas.cilindro(raio, 16.0), pos + Vector3(0, 8, 0), Tinta.pintar(cor.lightened(0.35), 1.4))
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var t := no.create_tween()
	t.tween_property(no, "scale", Vector3(0.02, 1, 0.02), duracao).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	t.tween_callback(no.queue_free)


## Anel que abre. `fecha`: vem de fora para dentro.
static func onda(pai: Node3D, pos: Vector3, raio: float, cor: Color, espera: float, fecha := false) -> void:
	var t := pai.create_tween()
	t.tween_interval(maxf(espera, 0.001))
	t.tween_callback(func() -> void:
		var anel := Tinta.pincelada(pai, raio, minf(1.1, raio * 0.3), 360, pos + Vector3(0, 0.2, 0), cor, 0.6, 0.0, 1.0, 0.0)
		var fora := Vector3.ONE
		var dentro := Vector3(0.1, 1, 0.1)
		anel.scale = fora if fecha else dentro
		anel.create_tween().tween_property(anel, "scale", dentro if fecha else fora, 0.3))


static func estilhacos(pai: Node3D, pos: Vector3, cor: Color, quantidade: int, forca: float) -> void:
	var p := CPUParticles3D.new()
	p.mesh = Formas.caixa(Vector3.ONE * 0.24)
	p.material_override = Formas.material(cor, 1.0)
	p.amount = quantidade
	p.lifetime = 0.9
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 75.0
	p.initial_velocity_min = forca * 0.4
	p.initial_velocity_max = forca
	p.gravity = Vector3(0, -22, 0)
	p.scale_amount_min = 0.4
	p.position = pos + Vector3(0, 0.3, 0)
	pai.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


## Só a arma do boneco, gigante, com a ponta para baixo.
static func _arma(id: String, escala: float) -> Node3D:
	var m := Modelo.new(id)
	var arma := m.tirar_arma()
	m.free()
	var no := Node3D.new()
	no.add_child(arma)
	arma.transform = Transform3D(Basis.from_scale(Vector3.ONE * escala))
	return no


static func _foices(pai: Node3D, pos: Vector3, raio: float, tempo: float) -> void:
	var eixo := Node3D.new()
	eixo.position = pos + Vector3(0, 1.0, 0)
	pai.add_child(eixo)
	for i in 3:
		var braco := Node3D.new()
		braco.rotation.y = TAU / 3.0 * i
		eixo.add_child(braco)
		var foice := _arma("iuri", 3.0)
		foice.rotation = Vector3(PI / 2.0, 0, 0)
		foice.position = Vector3(0, 0, -raio * 0.65)
		braco.add_child(foice)
		foice.create_tween().tween_property(foice, "position:z", -0.8, tempo).set_ease(Tween.EASE_IN)
	var t := eixo.create_tween()
	t.tween_property(eixo, "rotation:y", -TAU * 2.5 * tempo, tempo)
	t.tween_property(eixo, "scale", Vector3.ONE * 0.01, 0.12)
	t.tween_callback(eixo.queue_free)


static func _pedras(pai: Node3D, pos: Vector3, raio: float, quantas: int) -> void:
	for i in quantas:
		var a := TAU * i / quantas + randf_range(-0.15, 0.15)
		var no := Formas.peca(pai, Formas.caixa(Vector3(0.5, randf_range(0.9, 1.7), 0.45)), pos + Vector3(cos(a) * raio, -1.0, sin(a) * raio), Formas.fixo(TERRA))
		no.rotation = Vector3(sin(a) * 0.5, randf() * PI, -cos(a) * 0.5)
		var t := no.create_tween()
		t.tween_property(no, "position:y", 0.3, 0.08)
		t.tween_interval(0.8)
		t.tween_property(no, "position:y", -1.2, 0.4)
		t.tween_callback(no.queue_free)


static func _paginas(pai: Node3D, pos: Vector3, raio: float) -> void:
	var p := CPUParticles3D.new()
	p.mesh = Formas.caixa(Vector3(0.42, 0.03, 0.56))
	p.material_override = Formas.material(Color("fff6dc"), 0.5)
	p.amount = 90
	p.lifetime = 1.1
	p.one_shot = true
	p.explosiveness = 0.4
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(raio * 0.8, 1.0, raio * 0.8)
	p.direction = Vector3.DOWN
	p.spread = 20.0
	p.initial_velocity_min = 7.0
	p.initial_velocity_max = 11.0
	p.particle_flag_rotate_y = true
	p.angle_max = 360.0
	p.position = pos + Vector3(0, 9, 0)
	pai.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


## Nome fixo em cima de alguma coisa, sempre virado para a câmera.
static func letreiro(pai: Node3D, texto: String, cor: Color, altura: float) -> Label3D:
	var n := Label3D.new()
	n.text = texto
	n.font = Enfeites.LETRA
	n.font_size = 64
	n.outline_size = 22
	n.pixel_size = 0.015
	n.modulate = cor
	n.outline_modulate = Enfeites.ESCURO
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.no_depth_test = true
	n.position.y = altura
	pai.add_child(n)
	return n


static func carimbo(pai: Node3D, pos: Vector3, texto: String, tamanho := 1.0) -> void:
	var n := Label3D.new()
	n.text = texto
	n.font = Enfeites.LETRA
	n.font_size = 96
	n.outline_size = 30
	# Texto comprido encolhe para caber na tela.
	n.pixel_size = 0.03 * minf(tamanho, 8.0 / texto.length())
	n.modulate = Color("ff5a4d")
	n.outline_modulate = Enfeites.ESCURO
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.no_depth_test = true
	n.position = pos + Vector3(0, 3.2, 0)
	n.scale = Vector3.ONE * 2.2
	pai.add_child(n)
	var t := n.create_tween()
	t.tween_property(n, "scale", Vector3.ONE, 0.16).set_ease(Tween.EASE_IN)
	t.tween_interval(0.8)
	t.tween_property(n, "scale", Vector3.ONE * 0.01, 0.15)
	t.tween_callback(n.queue_free)


static func _holofotes(pai: Node3D, pos: Vector3, raio: float) -> void:
	var cores: Array[Color] = [Color("ff4fa3"), Color("4fc3ff"), Color("ffd05a"), Color("8cff6b"), Color("b07bff")]
	for i in cores.size():
		var a := TAU * i / cores.size()
		var pe := Node3D.new()
		pe.position = pos + Vector3(cos(a), 0, sin(a)) * raio * 0.9
		pai.add_child(pe)
		var luz := Formas.peca(pe, Formas.cilindro(0.1, 7.0), Vector3(0, 3.5, 0), Tinta.pintar(cores[i], 1.4))
		luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var t := pe.create_tween()
		for n in 4:
			t.tween_property(pe, "rotation", Vector3(sin(a + n * 2.0), 0, cos(a + n * 2.0)) * 0.35, 0.9).set_trans(Tween.TRANS_SINE)
		t.tween_property(pe, "scale", Vector3.ONE * 0.01, 0.2)
		t.tween_callback(pe.queue_free)


## Cancela de portaria em volta: sobe, segura e desce.
static func portaria(pai: Node3D, pos: Vector3, raio: float, cor: Color) -> void:
	onda(pai, pos, raio, cor, 0.0)
	onda(pai, pos, raio * 0.6, Color.WHITE, 0.08)
	estilhacos(pai, pos, cor, 30, 11.0)
	for i in 20:
		var a := TAU * i / 20
		var no := Formas.peca(pai, Formas.caixa(Vector3(0.24, 1.7, 0.24)), pos + Vector3(cos(a) * raio, -1.0, sin(a) * raio),
				Formas.fixo(Color("ffd05a") if i % 2 else Color("d8362f"), 0.6))
		var t := no.create_tween()
		t.tween_property(no, "position:y", 0.85, 0.1).set_delay(0.12)
		t.tween_interval(0.8)
		t.tween_property(no, "position:y", -1.2, 0.3)
		t.tween_callback(no.queue_free)


## Grade em volta de um inimigo travado. Vai embora com ele ou no fim do tempo.
static func jaula(alvo: Node3D, tempo: float) -> void:
	var grade := Node3D.new()
	alvo.add_child(grade)
	for i in 6:
		var a := TAU * i / 6
		Formas.peca(grade, Formas.caixa(Vector3(0.12, 1.7, 0.12)), Vector3(cos(a) * 0.85, 0.85, sin(a) * 0.85), Formas.fixo(Color("ffd05a"), 0.6))
	grade.scale = Vector3(1, 0.05, 1)
	var t := grade.create_tween()
	t.tween_property(grade, "scale", Vector3.ONE, 0.12)
	t.tween_interval(maxf(0.01, tempo - 0.27))
	t.tween_property(grade, "scale", Vector3(1, 0.05, 1), 0.15)
	t.tween_callback(grade.queue_free)


## Anel e faíscas subindo enquanto um bônus dura.
static func aura(quem: Node3D, cor: Color, tempo: float) -> void:
	onda(quem, Vector3.ZERO, 3.0, cor, 0.0)
	feixe(quem, Vector3.ZERO, cor, 0.6, 0.3)
	var no := Node3D.new()
	quem.add_child(no)
	Tinta.anel(no, 1.15, 0.24, cor, 0.07, 8.0)
	var p := CPUParticles3D.new()
	p.mesh = Formas.caixa(Vector3.ONE * 0.13)
	p.material_override = Formas.material(cor, 1.2)
	p.amount = 14
	p.lifetime = 0.8
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.8
	p.direction = Vector3.UP
	p.spread = 5.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 3.2
	no.add_child(p)
	var t := no.create_tween()
	t.tween_interval(maxf(0.1, tempo))
	t.tween_callback(no.queue_free)


## Poeira dos pés. Fica no chão por onde a pessoa passou.
static func poeira(quem: Node3D) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = Formas.caixa(Vector3.ONE * 0.16)
	p.material_override = Formas.fixo(Color("8d7f74"))
	p.amount = 7
	p.lifetime = 0.4
	p.emitting = false
	p.local_coords = false
	p.direction = Vector3.UP
	p.spread = 60.0
	p.initial_velocity_min = 0.6
	p.initial_velocity_max = 1.4
	p.gravity = Vector3(0, -3, 0)
	p.scale_amount_min = 0.4
	p.position.y = 0.08
	quem.add_child(p)
	return p


static var _estrela: ArrayMesh
static var _lampejos := 0


## Estrela branca de dois quadros no ponto da batida.
static func lampejo(pai: Node3D, pos: Vector3, tamanho: float) -> void:
	if _lampejos >= 8:
		return
	if _estrela == null:
		var pontos := PackedVector3Array()
		for i in 12:
			pontos.append(Vector3.ZERO)
			for k: int in [i, i + 1]:
				var r := 0.2 if k % 2 else (1.0 if k % 4 else 0.6)
				pontos.append(Vector3(cos(k * TAU / 12.0), sin(k * TAU / 12.0), 0) * r)
		var partes := []
		partes.resize(Mesh.ARRAY_MAX)
		partes[Mesh.ARRAY_VERTEX] = pontos
		_estrela = ArrayMesh.new()
		_estrela.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, partes)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.no_depth_test = true
		m.albedo_color = Color("fff3c4")
		_estrela.surface_set_material(0, m)
	var brilho := MeshInstance3D.new()
	brilho.mesh = _estrela
	brilho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(brilho)
	brilho.global_position = pos
	brilho.scale = Vector3.ONE * tamanho * 0.45
	_lampejos += 1
	brilho.tree_exited.connect(func() -> void: _lampejos -= 1)
	var t := brilho.create_tween()
	t.tween_property(brilho, "scale", Vector3.ONE * tamanho, 0.05)
	t.tween_property(brilho, "scale", Vector3.ONE * 0.01, 0.09)
	t.tween_callback(brilho.queue_free)
