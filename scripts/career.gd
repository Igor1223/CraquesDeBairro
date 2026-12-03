extends Control

var status_label: Label
var tabs: TabContainer

func _ready() -> void:
    _build()

func _build() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var background := ColorRect.new()
    background.color = Color("#0d2225")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 28)
    margin.add_theme_constant_override("margin_right", 28)
    margin.add_theme_constant_override("margin_top", 18)
    margin.add_theme_constant_override("margin_bottom", 18)
    add_child(margin)

    var root := VBoxContainer.new()
    root.add_theme_constant_override("separation", 10)
    margin.add_child(root)

    var header := HBoxContainer.new()
    root.add_child(header)
    var title := Label.new()
    title.text = "CENTRAL DO CLUBE"
    title.add_theme_font_size_override("font_size", 30)
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(title)
    var home_button := Button.new()
    home_button.text = "MENU PRINCIPAL"
    home_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
    header.add_child(home_button)

    var summary := PanelContainer.new()
    summary.add_theme_stylebox_override("panel", _panel_style(Color("#17383a")))
    root.add_child(summary)
    var summary_row := HBoxContainer.new()
    summary_row.add_theme_constant_override("separation", 22)
    summary.add_child(summary_row)
    _summary_item(summary_row, "CLUBE", GameData.club_name)
    _summary_item(summary_row, "TEMPORADA", str(GameData.season))
    _summary_item(summary_row, "CAIXA", _money(GameData.balance))
    _summary_item(summary_row, "PONTOS", str(GameData.league_points))
    _summary_item(summary_row, "CAMPANHA", "%dJ  %dV  %dE  %dD" % [GameData.played, GameData.wins, GameData.draws, GameData.losses])

    status_label = Label.new()
    status_label.text = _fixture_text()
    status_label.add_theme_color_override("font_color", Color("#f4d58a"))
    status_label.add_theme_font_size_override("font_size", 17)
    root.add_child(status_label)

    tabs = TabContainer.new()
    tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
    root.add_child(tabs)
    _build_overview_tab()
    _build_squad_tab()
    _build_market_tab()
    _build_table_tab()

func _summary_item(parent: HBoxContainer, heading: String, value: String) -> void:
    var column := VBoxContainer.new()
    column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    parent.add_child(column)
    var label := Label.new()
    label.text = heading
    label.add_theme_font_size_override("font_size", 12)
    label.add_theme_color_override("font_color", Color("#9abbb0"))
    column.add_child(label)
    var data := Label.new()
    data.text = value
    data.add_theme_font_size_override("font_size", 19)
    column.add_child(data)

func _build_overview_tab() -> void:
    var page := VBoxContainer.new()
    page.name = "Resumo"
    page.add_theme_constant_override("separation", 14)
    tabs.add_child(page)

    var title := Label.new()
    title.text = "SUA TEMPORADA"
    title.add_theme_font_size_override("font_size", 25)
    page.add_child(title)

    var fixture := GameData.current_fixture()
    var next_match := Label.new()
    if fixture.is_empty():
        next_match.text = "Temporada concluída. O próximo campeonato começa automaticamente após o último jogo."
    else:
        next_match.text = "RODADA %d  •  %s  •  %s  •  %s" % [
            int(fixture["round"]),
            str(fixture["opponent"]),
            "EM CASA" if bool(fixture["is_home"]) else "FORA DE CASA",
            "PRÓXIMA PARTIDA"
        ]
    next_match.add_theme_font_size_override("font_size", 22)
    page.add_child(next_match)

    var strength := Label.new()
    strength.text = "Força média do elenco: %.1f   |   Jogadores: %d/%d   |   Formação: %s   |   Folha semanal: %s" % [
        GameData.club_strength(), GameData.squad.size(), GameData.MAX_SQUAD, GameData.tactic, _money(GameData.payroll_per_week())
    ]
    strength.add_theme_font_size_override("font_size", 18)
    page.add_child(strength)

    var action_row := HBoxContainer.new()
    action_row.add_theme_constant_override("separation", 12)
    page.add_child(action_row)
    _add_action_button(action_row, "JOGAR PRÓXIMA PARTIDA", _play_next, Vector2(280, 58))
    _add_action_button(action_row, "TREINAR ELENCO • R$ 12.000", _train, Vector2(270, 58))

    var tactic_title := Label.new()
    tactic_title.text = "ESQUEMA TÁTICO"
    tactic_title.add_theme_font_size_override("font_size", 20)
    page.add_child(tactic_title)
    var tactic_row := HBoxContainer.new()
    tactic_row.add_theme_constant_override("separation", 10)
    page.add_child(tactic_row)
    for formation in ["4-3-3", "4-4-2", "3-5-2"]:
        var button := Button.new()
        button.text = formation + ("  ✓" if GameData.tactic == formation else "")
        button.custom_minimum_size = Vector2(140, 46)
        button.pressed.connect(func(): GameData.set_tactic(formation); _refresh())
        tactic_row.add_child(button)

    var rename_title := Label.new()
    rename_title.text = "NOME DO CLUBE"
    rename_title.add_theme_font_size_override("font_size", 20)
    page.add_child(rename_title)
    var rename_row := HBoxContainer.new()
    page.add_child(rename_row)
    var club_input := LineEdit.new()
    club_input.placeholder_text = "Digite o nome do seu clube"
    club_input.text = GameData.club_name
    club_input.custom_minimum_size = Vector2(300, 44)
    rename_row.add_child(club_input)
    var save_name := Button.new()
    save_name.text = "SALVAR NOME"
    save_name.custom_minimum_size = Vector2(150, 44)
    save_name.pressed.connect(func():
        if GameData.set_club_name(club_input.text):
            _show_message("Clube atualizado", "O nome do seu clube foi salvo.")
            _refresh()
        else:
            _show_message("Nome inválido", "Use entre 3 e 22 caracteres.")
    )
    rename_row.add_child(save_name)

func _build_squad_tab() -> void:
    var page := ScrollContainer.new()
    page.name = "Elenco"
    tabs.add_child(page)
    var list := VBoxContainer.new()
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    list.add_theme_constant_override("separation", 7)
    page.add_child(list)
    var title := Label.new()
    title.text = "JOGADORES CONTRATADOS"
    title.add_theme_font_size_override("font_size", 22)
    list.add_child(title)
    for player in GameData.squad:
        var row := PanelContainer.new()
        row.add_theme_stylebox_override("panel", _panel_style(Color("#17383a")))
        list.add_child(row)
        var line := HBoxContainer.new()
        row.add_child(line)
        var details := Label.new()
        details.text = "%s  •  %s  |  GER %d  |  %d anos  |  Cond. %d%%  |  Moral %d  |  Forma %d  |  Pot. %d  |  Lesão %d dias  |  Gols %d" % [
            player["name"], player["position"], GameData.player_overall(player), player["age"],
            player["fitness"], player.get("morale", 70), player.get("form", 50), player.get("potential", player["rating"]), player.get("injury_days", 0), player.get("goals", 0)
        ]
        details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        details.add_theme_font_size_override("font_size", 17)
        line.add_child(details)
        var sell := Button.new()
        sell.text = "VENDER • %s" % _money(int(player["value"]) / 2)
        sell.pressed.connect(func(): _sell_player(str(player["id"])))
        line.add_child(sell)

func _build_market_tab() -> void:
    var page := ScrollContainer.new()
    page.name = "Mercado"
    tabs.add_child(page)
    var list := VBoxContainer.new()
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    list.add_theme_constant_override("separation", 8)
    page.add_child(list)
    var title := Label.new()
    title.text = "JOGADORES DISPONÍVEIS"
    title.add_theme_font_size_override("font_size", 22)
    list.add_child(title)
    var note := Label.new()
    note.text = "Contrate atletas para reforçar seu time. O elenco pode ter até 18 jogadores."
    note.add_theme_color_override("font_color", Color("#a9c9bb"))
    list.add_child(note)
    for player in GameData.market:
        var row := PanelContainer.new()
        row.add_theme_stylebox_override("panel", _panel_style(Color("#17383a")))
        list.add_child(row)
        var line := HBoxContainer.new()
        row.add_child(line)
        var details := Label.new()
        details.text = "%s  •  %s  |  GER %d  |  %d anos  |  Valor %s" % [
            player["name"], player["position"], player["rating"], player["age"], _money(player["value"])
        ]
        details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        details.add_theme_font_size_override("font_size", 17)
        line.add_child(details)
        var hire := Button.new()
        hire.text = "CONTRATAR"
        hire.disabled = GameData.balance < int(player["value"]) or GameData.squad.size() >= GameData.MAX_SQUAD
        hire.pressed.connect(func(): _hire_player(str(player["id"])))
        line.add_child(hire)
    var refresh := Button.new()
    refresh.text = "ATUALIZAR MERCADO"
    refresh.custom_minimum_size = Vector2(210, 46)
    refresh.pressed.connect(func(): GameData.refresh_market(); _refresh())
    list.add_child(refresh)

func _build_table_tab() -> void:
    var page := ScrollContainer.new()
    page.name = "Classificação"
    tabs.add_child(page)
    var list := VBoxContainer.new()
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    list.add_theme_constant_override("separation", 4)
    page.add_child(list)
    var title := Label.new()
    title.text = "CAMPEONATO DO BAIRRO  •  TEMPORADA %d" % GameData.season
    title.add_theme_font_size_override("font_size", 22)
    list.add_child(title)
    var header := Label.new()
    header.text = "POS  CLUBE                         PTS   J   V   E   D   SG"
    header.add_theme_color_override("font_color", Color("#f4d58a"))
    list.add_child(header)
    var position := 1
    for team in GameData.league_table():
        var row := Label.new()
        row.text = "%02d   %-25s %3d  %2d  %2d  %2d  %2d  %3d" % [
            position, str(team["name"]), int(team["points"]), int(team["played"]),
            int(team["wins"]), int(team["draws"]), int(team["losses"]), int(team["gd"])
        ]
        row.add_theme_font_size_override("font_size", 18)
        if str(team["name"]) == GameData.club_name:
            row.add_theme_color_override("font_color", Color("#8fe0ad"))
        list.add_child(row)
        position += 1

func _add_action_button(parent: HBoxContainer, caption: String, callback: Callable, minimum: Vector2) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = minimum
    button.pressed.connect(callback)
    parent.add_child(button)

func _play_next() -> void:
    if GameData.current_fixture().is_empty():
        _show_message("Temporada concluída", "Você já disputou todas as partidas desta temporada.")
        return
    get_tree().change_scene_to_file("res://scenes/match.tscn")

func _train() -> void:
    var dialog := ConfirmationDialog.new()
    dialog.title = "CENTRO DE TREINAMENTO"
    dialog.dialog_text = "Escolha o foco do treino. Cada sessão custa R$ 12.000."
    dialog.ok_button_text = "INICIAR TREINO"
    dialog.cancel_button_text = "CANCELAR"
    var options := OptionButton.new()
    options.add_item("Equilibrado — evolução geral", 0)
    options.add_item("Ataque — chute e velocidade", 1)
    options.add_item("Defesa — marcação e combate", 2)
    options.add_item("Técnico — qualidade de passe", 3)
    options.add_item("Físico — força e resistência", 4)
    options.add_item("Recuperação — condicionamento", 5)
    dialog.add_child(options)
    dialog.confirmed.connect(func():
        var focuses := ["balanced", "attack", "defense", "technical", "physical", "recovery"]
        var focus: String = focuses[options.get_selected_id()]
        if GameData.train_focus(focus):
            _refresh()
            _show_message("Treinamento concluído", "A sessão foi aplicada ao elenco. Confira os atributos, a moral e o condicionamento.")
        else:
            _show_message("Saldo insuficiente", "Você precisa de R$ 12.000 para realizar uma sessão.")
    )
    add_child(dialog)
    dialog.popup_centered(Vector2i(520, 300))

func _hire_player(player_id: String) -> void:
    if GameData.sign_player(player_id):
        _refresh()
        _show_message("Contratação realizada", "O jogador agora faz parte do seu elenco.")
    elif GameData.squad.size() >= GameData.MAX_SQUAD:
        _show_message("Elenco completo", "Venda um jogador antes de contratar outro.")
    else:
        _show_message("Saldo insuficiente", "Seu clube não tem dinheiro suficiente para essa contratação.")

func _sell_player(player_id: String) -> void:
    if GameData.sell_player(player_id):
        _refresh()
        _show_message("Negociação concluída", "O atleta foi vendido e o valor entrou no caixa.")
    else:
        _show_message("Operação não permitida", "Mantenha pelo menos 7 jogadores no elenco.")

func _refresh() -> void:
    var selected_tab := tabs.current_tab if is_instance_valid(tabs) else 0
    for child in tabs.get_children():
        tabs.remove_child(child)
        child.queue_free()
    _build_overview_tab()
    _build_squad_tab()
    _build_market_tab()
    _build_table_tab()
    tabs.current_tab = mini(selected_tab, tabs.get_child_count() - 1)
    status_label.text = _fixture_text()

func _fixture_text() -> String:
    var fixture := GameData.current_fixture()
    if fixture.is_empty():
        return "TEMPORADA FINALIZADA  •  O próximo campeonato será iniciado após a virada da temporada."
    return "PRÓXIMO JOGO  •  Rodada %d contra %s  •  %s" % [
        int(fixture["round"]), str(fixture["opponent"]),
        "Em casa" if bool(fixture["is_home"]) else "Fora de casa"
    ]

func _money(value: int) -> String:
    return "R$ %s" % str(value)

func _panel_style(color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.set_corner_radius_all(10)
    style.content_margin_left = 12
    style.content_margin_right = 12
    style.content_margin_top = 8
    style.content_margin_bottom = 8
    return style

func _show_message(title: String, message: String) -> void:
    var dialog := AcceptDialog.new()
    dialog.title = title
    dialog.dialog_text = message
    add_child(dialog)
    dialog.popup_centered()
