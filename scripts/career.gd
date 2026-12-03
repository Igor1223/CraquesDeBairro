extends Control

func _ready() -> void:
    _build()

func _build() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var bg := ColorRect.new()
    bg.color = Color("#102a2c")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 34)
    margin.add_theme_constant_override("margin_right", 34)
    margin.add_theme_constant_override("margin_top", 24)
    margin.add_theme_constant_override("margin_bottom", 24)
    add_child(margin)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 12)
    margin.add_child(layout)

    var header := HBoxContainer.new()
    layout.add_child(header)
    var title := Label.new()
    title.text = "MODO CARREIRA  •  " + GameData.club_name
    title.add_theme_font_size_override("font_size", 30)
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(title)
    var back := Button.new()
    back.text = "VOLTAR"
    back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
    header.add_child(back)

    var stats := Label.new()
    stats.text = "Temporada %d   |   Caixa: R$ %s   |   Pontos: %d   |   Jogos: %d   |   V-D-E: %d-%d-%d" % [
        GameData.season, _money(GameData.balance), GameData.league_points, GameData.played,
        GameData.wins, GameData.draws, GameData.losses
    ]
    stats.add_theme_font_size_override("font_size", 20)
    layout.add_child(stats)

    var buttons := HBoxContainer.new()
    buttons.add_theme_constant_override("separation", 12)
    layout.add_child(buttons)
    var play := Button.new()
    play.text = "JOGAR PRÓXIMA PARTIDA"
    play.custom_minimum_size = Vector2(300, 54)
    play.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/match.tscn"))
    buttons.add_child(play)
    var train := Button.new()
    train.text = "TREINAR ELENCO • R$ 12.000"
    train.custom_minimum_size = Vector2(290, 54)
    train.pressed.connect(_train)
    buttons.add_child(train)

    var squad_title := Label.new()
    squad_title.text = "ELENCO PRINCIPAL"
    squad_title.add_theme_font_size_override("font_size", 24)
    layout.add_child(squad_title)

    var list := GridContainer.new()
    list.columns = 4
    list.size_flags_vertical = Control.SIZE_EXPAND_FILL
    list.add_theme_constant_override("h_separation", 12)
    list.add_theme_constant_override("v_separation", 10)
    layout.add_child(list)
    for player in GameData.squad:
        var card := PanelContainer.new()
        card.custom_minimum_size = Vector2(250, 78)
        list.add_child(card)
        var text := Label.new()
        text.text = "%s  •  %s\nGER %d   |   %d anos   |   Condição %d%%" % [
            player["name"], player["position"], player["rating"], player["age"], player["fitness"]
        ]
        text.add_theme_font_size_override("font_size", 17)
        card.add_child(text)

    var notice := Label.new()
    notice.text = "Treinamento recupera condição e pode melhorar atributos. Os resultados das partidas atualizam a carreira automaticamente."
    notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    notice.add_theme_color_override("font_color", Color("#a9c9bb"))
    layout.add_child(notice)

func _train() -> void:
    if GameData.train_squad():
        get_tree().reload_current_scene()
    else:
        var dialog := AcceptDialog.new()
        dialog.title = "Saldo insuficiente"
        dialog.dialog_text = "Você precisa de R$ 12.000 para treinar o elenco."
        add_child(dialog)
        dialog.popup_centered()

func _money(value: int) -> String:
    return "%d" % value
