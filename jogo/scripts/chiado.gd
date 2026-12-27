class_name Chiado
extends CanvasLayer

## Chiado de tela cheia. Liga duas cenas sem corte seco: fecha numa e abre na outra.

const _CODIGO := "shader_type canvas_item;
uniform float forca = 0.0;
uniform vec4 cor : source_color = vec4(0.3, 0.7, 0.5, 1.0);
float acaso(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 q = floor(UV * vec2(160.0, 90.0));
	float grao = acaso(q + floor(TIME * 14.0));
	// Os pontos somem um a um, em vez de a tela inteira ficar transparente.
	COLOR = vec4(cor.rgb * (0.08 + grao * 0.4), step(acaso(q * 1.3), forca));
}"

var _rect := ColorRect.new()


func _init(forca: float) -> void:
	layer = 6
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = _CODIGO
	_rect.material = mat
	mat.set_shader_parameter("forca", forca)
	# Cobre a tela inteira: sem isto, engole o mouse mesmo depois de sumir.
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func ir(ate: float, tempo: float, espera := 0.0) -> Tween:
	var t := create_tween()
	t.tween_property(_rect.material, "shader_parameter/forca", ate, tempo).set_delay(espera)
	return t
