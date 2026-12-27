class_name Formas

static var _fixos := {}


static func material(cor: Color, brilho := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.roughness = 0.85
	if cor.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if brilho > 0.0:
		m.emission_enabled = true
		m.emission = cor
		m.emission_energy_multiplier = brilho
	return m


## Material compartilhado, para cenário. Não alterar depois de criado.
static func fixo(cor: Color, brilho := 0.0) -> Material:
	var chave := [cor, brilho]
	if not _fixos.has(chave):
		_fixos[chave] = material(cor, brilho) if cor.a < 1.0 else Tinta.pintar(cor, brilho)
	return _fixos[chave]


static func peca(pai: Node3D, malha: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = malha
	no.position = pos
	no.material_override = mat
	pai.add_child(no)
	return no


static func caixa(tamanho: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = tamanho
	return m


static func esfera(raio: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = raio
	m.height = raio * 2.0
	return m


static func cilindro(raio: float, altura: float, raio_topo := -1.0) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.bottom_radius = raio
	m.top_radius = raio if raio_topo < 0.0 else raio_topo
	m.height = altura
	return m


## Fatia de anel no chão, aberta para -Z.
static func arco(raio_interno: float, raio_externo: float, graus: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var partes := 32
	for i in partes:
		var a := deg_to_rad(lerpf(-graus / 2.0, graus / 2.0, float(i) / partes))
		var b := deg_to_rad(lerpf(-graus / 2.0, graus / 2.0, float(i + 1) / partes))
		var da := Vector3(sin(a), 0, -cos(a))
		var db := Vector3(sin(b), 0, -cos(b))
		for v: Vector3 in [da * raio_interno, da * raio_externo, db * raio_externo,
				da * raio_interno, db * raio_externo, db * raio_interno]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()


## Triângulo no chão apontando para -Z.
static func seta() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector3 in [Vector3(0, 0, -0.55), Vector3(0.4, 0, 0.25), Vector3(-0.4, 0, 0.25)]:
		st.set_normal(Vector3.UP)
		st.add_vertex(v)
	return st.commit()


static func colisao(pai: Node, forma: Shape3D, pos: Vector3) -> void:
	var c := CollisionShape3D.new()
	c.shape = forma
	c.position = pos
	pai.add_child(c)


## Mostra uma malha brilhante que some em `duracao`.
static func clarao(pai: Node3D, malha: Mesh, pos: Vector3, cor: Color, duracao: float) -> MeshInstance3D:
	var mat := material(cor, 1.5)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var no := peca(pai, malha, pos, mat)
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var t := no.create_tween()
	t.tween_property(mat, "albedo_color:a", 0.0, duracao)
	t.tween_callback(no.queue_free)
	return no


static func piscar(modelo: Node3D, cor: Color, duracao: float) -> void:
	var mat := material(cor, 1.0)
	for no: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		no.material_overlay = mat
	var t := modelo.create_tween()
	t.tween_interval(duracao)
	t.tween_callback(func() -> void:
		for no: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
			if no.material_overlay == mat:
				no.material_overlay = null)
