class_name Vida
extends Node

signal mudou(atual: int, maxima: int)
signal morreu

const ESCUDO_MAXIMO := 40

var maxima: int
var atual: int
var escudo := 0
var invulneravel := false


func _init(valor := 100) -> void:
	maxima = valor
	atual = valor


func ferir(dano: int) -> bool:
	if invulneravel or atual <= 0 or dano <= 0:
		return false
	var absorvido := mini(escudo, dano)
	escudo -= absorvido
	atual = maxi(0, atual - dano + absorvido)
	mudou.emit(atual, maxima)
	if atual == 0:
		morreu.emit()
	return true


## Não levanta quem já caiu; para isso existe reviver().
func curar(valor: int) -> void:
	if atual > 0:
		atual = mini(maxima, atual + valor)
		mudou.emit(atual, maxima)


func reviver(valor: int) -> void:
	atual = clampi(valor, 1, maxima)
	mudou.emit(atual, maxima)


func aumentar(valor: int) -> void:
	maxima += valor
	if atual > 0:
		atual += valor
	mudou.emit(atual, maxima)


func proteger(valor: int) -> void:
	escudo = mini(ESCUDO_MAXIMO, escudo + valor)
