class_name Controles


static func registrar() -> void:
	_acao("cima", [_tecla(KEY_W), _tecla(KEY_UP), _eixo(JOY_AXIS_LEFT_Y, -1.0)])
	_acao("baixo", [_tecla(KEY_S), _tecla(KEY_DOWN), _eixo(JOY_AXIS_LEFT_Y, 1.0)])
	_acao("esquerda", [_tecla(KEY_A), _tecla(KEY_LEFT), _eixo(JOY_AXIS_LEFT_X, -1.0)])
	_acao("direita", [_tecla(KEY_D), _tecla(KEY_RIGHT), _eixo(JOY_AXIS_LEFT_X, 1.0)])
	_acao("ataque", [_mouse(MOUSE_BUTTON_LEFT), _botao(JOY_BUTTON_X)])
	_acao("especial", [_mouse(MOUSE_BUTTON_RIGHT), _botao(JOY_BUTTON_Y)])
	_acao("dash", [_tecla(KEY_SPACE), _botao(JOY_BUTTON_A)])
	_acao("ult", [_tecla(KEY_R), _botao(JOY_BUTTON_RIGHT_SHOULDER)])
	_acao("ult_auto", [_tecla(KEY_Q), _botao(JOY_BUTTON_LEFT_SHOULDER)])
	_acao("zoom_perto", [_mouse(MOUSE_BUTTON_WHEEL_UP)])
	_acao("zoom_longe", [_mouse(MOUSE_BUTTON_WHEEL_DOWN)])
	_acao("pausa", [_tecla(KEY_ESCAPE), _botao(JOY_BUTTON_START)])
	_acao("recomecar", [_tecla(KEY_R), _botao(JOY_BUTTON_START)])
	for par: Array in [["ui_up", KEY_W], ["ui_down", KEY_S], ["ui_left", KEY_A], ["ui_right", KEY_D]]:
		var tecla := _tecla(par[1])
		if not InputMap.action_has_event(par[0], tecla):
			InputMap.action_add_event(par[0], tecla)


static func _acao(nome: StringName, eventos: Array[InputEvent]) -> void:
	if InputMap.has_action(nome):
		return
	InputMap.add_action(nome, 0.25)
	for evento in eventos:
		InputMap.action_add_event(nome, evento)


static func _tecla(tecla: Key) -> InputEvent:
	var e := InputEventKey.new()
	e.physical_keycode = tecla
	return e


static func _mouse(botao: MouseButton) -> InputEvent:
	var e := InputEventMouseButton.new()
	e.button_index = botao
	return e


static func _botao(botao: JoyButton) -> InputEvent:
	var e := InputEventJoypadButton.new()
	e.button_index = botao
	e.device = -1
	return e


static func _eixo(eixo: JoyAxis, valor: float) -> InputEvent:
	var e := InputEventJoypadMotion.new()
	e.axis = eixo
	e.axis_value = valor
	e.device = -1
	return e
