extends SceneTree

## Mede o custo de desenhar uma luta cheia, em 1080p. Uso: --resolution 1920x1080 --disable-vsync --script res://testes/peso.gd


func _initialize() -> void:
	var p: Partida = load("res://cenas/partida.tscn").instantiate()
	root.add_child(p)
	Novela.ligada = false
	await create_timer(0.5).timeout
	p.comecar("iuri")
	p.equipe.protagonista().global_position = p.sala.ajustar(p.exploracao.postos[0].position + Vector3(0, 0, 8))
	for outro: String in ["bampa", "dantas", "aboema"]:
		p.recrutar(outro)
	p.estado = Partida.Estado.LUTA
	for m in p.equipe.membros:
		m.imunizar(99.0)
	for i in 72:
		p.criar_inimigo(["siri", "mosquito", "piranha", "siri", "sapo", "jacare"][i % 6], p.sala.ponto_livre(p.equipe.protagonista().position, 4.0))
	var rid := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	await create_timer(1.5).timeout
	var gpu: Array[float] = []
	var inicio := Time.get_ticks_msec()
	while Time.get_ticks_msec() - inicio < 5000:
		p.equipe.protagonista().atacar()
		await process_frame
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
	gpu.sort()
	print("PESO %s: gpu mediana %.2f ms, p95 %.2f ms, fps %d" % [RenderingServer.get_video_adapter_name(),
			gpu[gpu.size() / 2], gpu[int(gpu.size() * 0.95)], gpu.size() / 5])
	quit()
