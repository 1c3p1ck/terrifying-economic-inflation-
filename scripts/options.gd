extends PanelContainer

@onready var bgm_slider: HSlider = $VBoxContainer/BGMRow/BGMSlider
@onready var sfx_slider: HSlider = $VBoxContainer/SFXRow/SFXSlider
@onready var amb_slider: HSlider = $VBoxContainer/Ambience/AmbSlider
@onready var ms_slider: HSlider = $VBoxContainer/SensitivityRow/MSSlider


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameSettings.set_bus_volume("BGM", GameSettings.bgm_volume)
	GameSettings.set_bus_volume("SFX", GameSettings.sfx_volume)
	GameSettings.set_bus_volume("Ambience", GameSettings.ambience_volume)
	
	bgm_slider.value = GameSettings.bgm_volume
	sfx_slider.value = GameSettings.sfx_volume
	amb_slider.value = GameSettings.ambience_volume
	ms_slider.value = remap(
	GameSettings.mouse_sensitivity,
	0.0005,
	0.01,
	1.0,
	100.0
)


func _on_bgm_slider_value_changed(value: float) -> void:
	GameSettings.bgm_volume = value
	GameSettings.set_bus_volume("BGM", value)


func _on_sfx_slider_value_changed(value: float) -> void:
	GameSettings.sfx_volume = value
	GameSettings.set_bus_volume("SFX", value)


func _on_amb_slider_value_changed(value: float) -> void:
	GameSettings.ambience_volume = value
	GameSettings.set_bus_volume("Ambience", value)


func _on_ms_slider_value_changed(value: float) -> void:
	#GameSettings.mouse_sensitivity = value
	GameSettings.mouse_sensitivity = remap(
		value,
		1.0,
		100.0,
		0.0005,
		0.01
	)
