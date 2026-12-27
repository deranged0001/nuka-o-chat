class_name Desvio


## Contorna obstáculos com que o corpo acabou de bater.
## shortcut: serve para obstáculos convexos; com salas em labirinto, trocar por NavigationAgent3D.
static func ajustar(corpo: CharacterBody3D, desejada: Vector3) -> Vector3:
	for i in corpo.get_slide_collision_count():
		var batida := corpo.get_slide_collision(i)
		if not batida.get_collider() is StaticBody3D:
			continue
		var n := batida.get_normal()
		n.y = 0.0
		if desejada.normalized().dot(n) > -0.2:
			continue
		var lado := Vector3(-n.z, 0, n.x).normalized()
		var tende := lado.dot(desejada.normalized())
		if absf(tende) < 0.2:
			tende = 1.0 if corpo.get_instance_id() % 2 == 0 else -1.0
		return lado * signf(tende) * desejada.length()
	return desejada
