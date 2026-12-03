extends Control

func _ready() -> void:
    _build()

func _build() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var background := ColorRect.new()
    background.color = Color("#102a2c")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var root := VBoxContainer.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.alignment = BoxContainer.ALIGNMENT_CENTER
    root.add_theme_constant_override("separation", 18)
    root.add_theme_constant_override("margin_left", 60)
    root.add_theme_constant_override("margin_right", 60)
    add_child(root)

    var title := Label.new()
    title.text = "CRAQUES DE BAIRRO"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 54)
    title.add_theme_color_override("font_color", Color("#f4f1df"))
    root.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "SEU CLUBE. SUA HISTÓRIA. SEU CAMINHO ATÉ A GLÓRIA."
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 18)
    subtitle.add_theme_color_override("font_color", Color("#a9c9bb"))
    root.add_child(subtitle)

    var club := Label.new()
    club.text = GameData.club_name + "  •  Temporada " + str(GameData.season)
    club.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    club.add_theme_font_size_override("font_size", 22)
    root.add_child(club)

    _add_button(root, "CONTINUAR CARREIRA", _open_career)
    _add_button(root, "PARTIDA RÁPIDA", _quick_match)
    _add_button(root, "CONFIGURAÇÕES", _settings)

    var footer := Label.new()
    footer.text = "VERSÃO DE DESENVOLVIMENTO • 0.2.0"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_color_override("font_color", Color("#789a8e"))
    root.add_child(footer)

func _add_button(parent: VBoxContainer, caption: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(420, 62)
    button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    button.add_theme_font_size_override("font_size", 22)
    button.pressed.connect(callback)
    parent.add_child(button)

func _open_career() -> void:
    get_tree().change_scene_to_file("res://scenes/career.tscn")

func _quick_match() -> void:
    GameData.match_speed = 1.0
    get_tree().change_scene_to_file("res://scenes/match.tscn")

func _settings() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "Configurações"
    dialog.dialog_text = "Partidas automáticas. Velocidade padrão: 1x. O progresso é salvo localmente neste aparelho."
    dialog.ok_button_text = "FECHAR"
    add_child(dialog)
    dialog.popup_centered()
