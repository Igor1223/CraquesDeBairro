extends Control

func _ready() -> void:
    _build()

func _build() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var background := ColorRect.new()
    background.color = Color("#0d2225")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var decoration := ColorRect.new()
    decoration.color = Color("#15383a")
    decoration.position = Vector2(0, 0)
    decoration.size = Vector2(1280, 180)
    add_child(decoration)

    var root := VBoxContainer.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.alignment = BoxContainer.ALIGNMENT_CENTER
    root.add_theme_constant_override("separation", 15)
    add_child(root)

    var eyebrow := Label.new()
    eyebrow.text = "O FUTEBOL COMEÇA NA RUA"
    eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    eyebrow.add_theme_font_size_override("font_size", 17)
    eyebrow.add_theme_color_override("font_color", Color("#f2c879"))
    root.add_child(eyebrow)

    var title := Label.new()
    title.text = "CRAQUES DE BAIRRO"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 58)
    title.add_theme_color_override("font_color", Color("#f4f1df"))
    root.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "MONTE SEU TIME • CONQUISTE O CAMPEONATO • FAÇA HISTÓRIA"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 17)
    subtitle.add_theme_color_override("font_color", Color("#a9c9bb"))
    root.add_child(subtitle)

    var club := Label.new()
    club.text = "%s   •   TEMPORADA %d   •   R$ %s" % [GameData.club_name, GameData.season, str(GameData.balance)]
    club.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    club.add_theme_font_size_override("font_size", 21)
    root.add_child(club)

    _add_button(root, "MODO CARREIRA", _open_career, true)
    _add_button(root, "PARTIDA RÁPIDA", _quick_match, false)
    _add_button(root, "CONFIGURAÇÕES", _settings, false)

    var footer := Label.new()
    footer.text = "VERSÃO 0.4.0  •  PROJETO EM DESENVOLVIMENTO"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_font_size_override("font_size", 13)
    footer.add_theme_color_override("font_color", Color("#789a8e"))
    root.add_child(footer)

func _add_button(parent: VBoxContainer, caption: String, callback: Callable, primary: bool) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(440, 58)
    button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    button.add_theme_font_size_override("font_size", 21 if primary else 18)
    if primary:
        button.add_theme_color_override("font_color", Color("#122528"))
        button.add_theme_stylebox_override("normal", _button_style(Color("#f2c879")))
        button.add_theme_stylebox_override("hover", _button_style(Color("#ffda91")))
    else:
        button.add_theme_stylebox_override("normal", _button_style(Color("#1c4140")))
        button.add_theme_stylebox_override("hover", _button_style(Color("#285653")))
    button.pressed.connect(callback)
    parent.add_child(button)

func _button_style(color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.set_corner_radius_all(12)
    style.content_margin_top = 10
    style.content_margin_bottom = 10
    return style

func _open_career() -> void:
    GameData.quick_match_mode = false
    get_tree().change_scene_to_file("res://scenes/career.tscn")

func _quick_match() -> void:
    GameData.quick_match_mode = true
    get_tree().change_scene_to_file("res://scenes/match.tscn")

func _settings() -> void:
    var dialog := ConfirmationDialog.new()
    dialog.title = "Configurações"
    dialog.ok_button_text = "SALVAR"
    dialog.cancel_button_text = "CANCELAR"
    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 12)
    dialog.add_child(layout)

    var audio_note := Label.new()
    audio_note.text = "Áudio e efeitos sonoros serão adicionados em uma próxima atualização."
    audio_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layout.add_child(audio_note)

    var speed_label := Label.new()
    speed_label.text = "Velocidade inicial das partidas"
    layout.add_child(speed_label)
    var speed := OptionButton.new()
    speed.add_item("Normal (1×)", 1)
    speed.add_item("Rápida (2×)", 2)
    speed.select(0 if GameData.match_speed == 1.0 else 1)
    layout.add_child(speed)

    dialog.confirmed.connect(func():
        GameData.match_speed = 1.0 if speed.get_selected_id() == 1 else 2.0
        GameData.save_game()
    )
    add_child(dialog)
    dialog.popup_centered(Vector2i(430, 280))
