class_name Config

## Preferências de quem joga, guardadas fora da pasta do jogo.

static var arquivo := "user://config.cfg"
static var volume := 0.8
static var musica := 0.7
static var tela_cheia := false
## Distância da câmera, mudada no scroll.
static var zoom := 18.0
## Solta a ult dos recrutas sozinha, sem a entrada na tela.
static var ult_automatica := false
## Rever cenas e bloquear elenco: só aberto pelo Godot, nunca no executável da turma.
static var opcoes_de_teste := OS.has_feature("editor")


static func carregar() -> void:
	var c := ConfigFile.new()
	# Sem arquivo ainda, ou arquivo estragado: fica o padrão.
	if c.load(arquivo) == OK:
		volume = clampf(float(c.get_value("som", "volume", volume)), 0.0, 1.0)
		musica = clampf(float(c.get_value("som", "musica", musica)), 0.0, 1.0)
		tela_cheia = bool(c.get_value("tela", "cheia", tela_cheia))
		zoom = clampf(float(c.get_value("tela", "zoom", zoom)), Partida.ZOOM_PERTO, Partida.ZOOM_LONGE)
		ult_automatica = bool(c.get_value("jogo", "ult_automatica", ult_automatica))
	aplicar()


static func salvar() -> void:
	var c := ConfigFile.new()
	c.set_value("som", "volume", volume)
	c.set_value("som", "musica", musica)
	c.set_value("tela", "cheia", tela_cheia)
	c.set_value("tela", "zoom", zoom)
	c.set_value("jogo", "ult_automatica", ult_automatica)
	if c.save(arquivo) != OK:
		push_warning("Não deu para salvar as configurações.")


static func aplicar() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(0, volume <= 0.0)
	var modo := DisplayServer.WINDOW_MODE_FULLSCREEN if tela_cheia else DisplayServer.WINDOW_MODE_WINDOWED
	# Só mexe na troca, senão desfaz a janela maximizada.
	if tela_cheia != (DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN):
		DisplayServer.window_set_mode(modo)
