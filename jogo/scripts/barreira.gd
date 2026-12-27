class_name Barreira
extends StaticBody3D

## Mensagem apagada que tranca a passarela até o trecho ficar limpo.

const ALTURA := 1.5

var _forma := CollisionShape3D.new()
var _placa := Node3D.new()
var _texto := Label3D.new()


## `ao_longo_de_x`: a barra se estende em X (passarela que vai para cima na tela).
func _init(largura: float, ao_longo_de_x: bool, fechada: bool) -> void:
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(largura, 4, 0.6)
	_forma.shape = caixa
	_forma.position.y = 1.0
	add_child(_forma)
	add_child(_placa)
	if not ao_longo_de_x:
		rotation.y = PI / 2.0
	Formas.peca(_placa, Formas.caixa(Vector3(largura, ALTURA, 0.35)), Vector3(0, ALTURA / 2.0, 0), Formas.fixo(Color("241f38")))
	for y: float in [0.06, ALTURA - 0.06]:
		Formas.peca(_placa, Formas.caixa(Vector3(largura + 0.15, 0.14, 0.45)), Vector3(0, y, 0), Formas.fixo(Color("ff4f6a"), 1.2))
	# Pedaços da mensagem que ainda dá para ver.
	for i in int(largura / 0.7):
		if i % 3 != 2:
			Formas.peca(_placa, Formas.caixa(Vector3(0.55, 0.5, 0.42)), Vector3(-largura / 2.0 + 0.5 + i * 0.7, ALTURA / 2.0, 0), Formas.fixo(Color("4a4270")))
	_texto.text = "mensagem apagada"
	_texto.font = Enfeites.LETRA
	_texto.font_size = 40
	_texto.outline_size = 14
	_texto.pixel_size = 0.012
	_texto.modulate = Color("ff8a9a")
	_texto.outline_modulate = Enfeites.ESCURO
	_texto.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_texto.no_depth_test = true
	_texto.position.y = 2.2
	add_child(_texto)
	_forma.disabled = not fechada
	_texto.visible = fechada
	_placa.visible = fechada
	_placa.position.y = 0.0 if fechada else -2.4


func abrir() -> void:
	if _forma.disabled:
		return
	_mover(false)
	Efeitos.estilhacos(self, Vector3(0, 0.6, 0), Color("ff4f6a"), 26, 8.0)
	Som.tocar("estouro")


func fechar() -> void:
	if _forma.disabled:
		_mover(true)
		Som.tocar("porta", -4.0)


func _mover(fecha: bool) -> void:
	_forma.set_deferred("disabled", not fecha)
	_texto.visible = fecha
	_placa.show()
	var t := create_tween()
	t.tween_property(_placa, "position:y", 0.0 if fecha else -2.4, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT if fecha else Tween.EASE_IN)
	if not fecha:
		t.tween_callback(_placa.hide)
