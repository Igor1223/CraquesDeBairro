extends Node2D

const MATCH_DURATION := 150.0
const PLAYER_COUNT := 7
const FIELD_CENTER := Vector2(640, 380)
const FIELD_X := 440.0
const FIELD_Y := 205.0

var home: Array[Dictionary] = []
var away: Array[Dictionary] = []
var ball := Vector2.ZERO
var ball_velocity := Vector2.ZERO
var carrier_team := 0
var carrier_index := 3
var elapsed := 0.0
var home_score := 0
var away_score := 0
var paused := false
var speed := 1.0
var shot_timer := 0.0
var commentary := "Apita o árbitro! Começa a partida."
var finished := false

var score_label: Label
var clock_label: Label
var commentary_label: Label
var pause_button: Button
var speed_button: Button
var finish_panel: PanelContainer

func _ready() -> void:
    randomize()
    _create_teams()
    _create_hud()
    _kickoff(0)

func _create_teams() -> void:
    home.clear()
    away.clear()
    var home_spots := [
        Vector2(-0.78, 0), Vector2(-0.55, -0.52), Vector2(-0.55, 0.52),
        Vector2(-0.18, -0.35), Vector2(-0.18, 0.35), Vector2(0.12, -0.16), Vector2(0.12, 0.16)
    ]
    var away_spots := [
        Vector2(0.78, 0), Vector2(0.55, -0.52), Vector2(0.55, 0.52),
        Vector2(0.18, -0.35), Vector2(0.18, 0.35), Vector2(-0.12, -0.16), Vector2(-0.12, 0.16)
    ]
    for i in range(PLAYER_COUNT):
        home.append({"pos": home_spots[i], "number": i + 1, "speed": randf_range(0.34, 0.43), "skill": randf_range(0.55, 0.88)})
        away.append({"pos": away_spots[i], "number": i + 1, "speed": randf_range(0.34, 0.43), "skill": randf_range(0.55, 0.88)})

func _create_hud() -> void:
    var hud := CanvasLayer.new()
    add_child(hud)

    var top := PanelContainer.new()
    top.position = Vector2(24, 18)
    top.size = Vector2(1232, 72)
    top.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.07, 0.09, 0.94)))
    hud.add_child(top)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 18)
    top.add_child(row)

    score_label = Label.new()
    score_label.text = "BAIRRO FC  0 × 0  UNIÃO"
    score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    score_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    score_label.add_theme_font_size_override("font_size", 27)
    row.add_child(score_label)

    clock_label = Label.new()
    clock_label.custom_minimum_size = Vector2(130, 0)
    clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    clock_label.add_theme_font_size_override("font_size", 24)
    row.add_child(clock_label)

    commentary_label = Label.new()
    commentary_label.position = Vector2(100, 100)
    commentary_label.size = Vector2(1080, 38)
    commentary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    commentary_label.add_theme_font_size_override("font_size", 20)
    commentary_label.add_theme_color_override("font_color", Color("#ffe39a"))
    hud.add_child(commentary_label)

    var controls := HBoxContainer.new()
    controls.position = Vector2(24, 640)
    controls.size = Vector2(1232, 58)
    controls.alignment = BoxContainer.ALIGNMENT_CENTER
    controls.add_theme_constant_override("separation", 14)
    hud.add_child(controls)

    pause_button = Button.new()
    pause_button.text = "Ⅱ  PAUSAR"
    pause_button.custom_minimum_size = Vector2(190, 52)
    pause_button.pressed.connect(_toggle_pause)
    controls.add_child(pause_button)

    speed_button = Button.new()
    speed_button.text = "VELOCIDADE 1×"
    speed_button.custom_minimum_size = Vector2(220, 52)
    speed_button.pressed.connect(_toggle_speed)
    controls.add_child(speed_button)

    var menu := Button.new()
    menu.text = "MENU"
    menu.custom_minimum_size = Vector2(170, 52)
    menu.pressed.connect(_back_to_menu)
    controls.add_child(menu)

    var label := Label.new()
    label.text = "PARTIDA AUTOMÁTICA • 7 CONTRA 7"
    label.add_theme_color_override("font_color", Color("#b5d0c3"))
    controls.add_child(label)

func _panel_style(color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.set_corner_radius_all(14)
    style.content_margin_left = 16
    style.content_margin_right = 16
    return style

func _process(delta: float) -> void:
    if not paused and not finished:
        var dt := delta * speed
        elapsed += dt
        shot_timer = maxf(0.0, shot_timer - dt)
        _move_players(dt)
        _move_ball(dt)
        if elapsed >= MATCH_DURATION:
            _end_match()
    _refresh_hud()
    queue_redraw()

func _move_players(dt: float) -> void:
    for team_id in range(2):
        var team: Array = home if team_id == 0 else away
        for i in range(team.size()):
            var athlete: Dictionary = team[i]
            var pos: Vector2 = athlete["pos"]
            var target: Vector2
            if team_id == carrier_team and i == carrier_index:
                target = ball
            elif team_id == carrier_team:
                var attack := 1.0 if team_id == 0 else -1.0
                target = ball.lerp(Vector2(pos.x + attack * 0.20, pos.y * 0.55), 0.55)
            else:
                target = ball.lerp(Vector2(0.48 if team_id == 0 else -0.48, pos.y * 0.72), 0.60)
            target.x = clampf(target.x, -0.88, 0.88)
            target.y = clampf(target.y, -0.82, 0.82)
            var delta_pos := target - pos
            if delta_pos.length() > 0.012:
                pos += delta_pos.normalized() * minf(delta_pos.length(), float(athlete["speed"]) * dt)
            athlete["pos"] = pos
            team[i] = athlete
        if team_id == 0:
            home = team
        else:
            away = team

    if ball_velocity.length() < 0.10:
        _find_nearest_carrier()

    var team_now: Array = home if carrier_team == 0 else away
    if carrier_index >= team_now.size():
        carrier_index = 0
    var player: Dictionary = team_now[carrier_index]
    var player_pos: Vector2 = player["pos"]
    var direction := 1.0 if carrier_team == 0 else -1.0
    if ball_velocity.length() < 0.12:
        ball = player_pos + Vector2(direction * 0.025, 0.0)

    if shot_timer <= 0.0 and player_pos.x * direction > 0.30 and randf() < 0.012 * speed:
        _shoot(direction, float(player["skill"]))

    if shot_timer <= 0.0 and randf() < 0.006:
        _pass_ball()

func _find_nearest_carrier() -> void:
    var best_distance := 0.14
    var best_team := carrier_team
    var best_index := carrier_index
    for team_id in range(2):
        var team: Array = home if team_id == 0 else away
        for i in range(team.size()):
            var distance: float = (Vector2(team[i]["pos"]) - ball).length()
            if distance < best_distance:
                best_distance = distance
                best_team = team_id
                best_index = i
    carrier_team = best_team
    carrier_index = best_index

func _shoot(direction: float, skill: float) -> void:
    var target := Vector2(direction, randf_range(-0.10, 0.10))
    var accuracy := randf_range(-0.18, 0.18) * (1.1 - skill)
    target.y += accuracy
    ball_velocity = (target - ball).normalized() * randf_range(0.78, 1.08)
    commentary = "Chute a gol! O goleiro se prepara..."
    shot_timer = 2.4

func _pass_ball() -> void:
    var team: Array = home if carrier_team == 0 else away
    var next_index := (carrier_index + randi_range(1, team.size() - 1)) % team.size()
    var target: Vector2 = team[next_index]["pos"]
    ball_velocity = (target - ball).normalized() * 0.48
    carrier_index = next_index
    commentary = "Boa troca de passes!"
    shot_timer = 1.0

func _move_ball(dt: float) -> void:
    if ball_velocity.length() <= 0.015:
        return
    ball += ball_velocity * dt
    ball_velocity = ball_velocity.move_toward(Vector2.ZERO, 0.38 * dt)
    if absf(ball.y) > 0.88:
        ball.y = clampf(ball.y, -0.88, 0.88)
        ball_velocity.y *= -0.55
    if absf(ball.x) > 0.98:
        if absf(ball.y) < 0.20:
            _score_goal(0 if ball.x > 0 else 1)
        else:
            ball.x = signf(ball.x) * 0.97
            ball_velocity.x *= -0.45

func _score_goal(team_id: int) -> void:
    if team_id == 0:
        home_score += 1
        commentary = "GOOOOOOL DO BAIRRO FC!"
    else:
        away_score += 1
        commentary = "GOOOL DO UNIÃO!"
    ball_velocity = Vector2.ZERO
    _kickoff(1 - team_id)

func _kickoff(team_id: int) -> void:
    carrier_team = team_id
    carrier_index = 3
    ball = Vector2(-0.02 if team_id == 0 else 0.02, 0.0)
    ball_velocity = Vector2.ZERO
    shot_timer = 1.2

func _toggle_pause() -> void:
    paused = not paused
    pause_button.text = "▶  CONTINUAR" if paused else "Ⅱ  PAUSAR"

func _toggle_speed() -> void:
    speed = 2.0 if speed == 1.0 else 1.0
    speed_button.text = "VELOCIDADE 2×" if speed == 2.0 else "VELOCIDADE 1×"

func _end_match() -> void:
    finished = true
    paused = true
    commentary = "FIM DE JOGO! Resultado salvo na carreira."
    GameData.apply_match_result(home_score, away_score)
    var overlay := AcceptDialog.new()
    overlay.title = "Fim de jogo"
    overlay.dialog_text = "Bairro FC %d × %d União\n\nO resultado foi registrado na sua carreira." % [home_score, away_score]
    overlay.confirmed.connect(_back_to_menu)
    add_child(overlay)
    overlay.popup_centered()

func _back_to_menu() -> void:
    get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _refresh_hud() -> void:
    score_label.text = "BAIRRO FC   %d  ×  %d   UNIÃO" % [home_score, away_score]
    var remaining := maxi(0, int(MATCH_DURATION - elapsed))
    clock_label.text = "%02d:%02d" % [remaining / 60, remaining % 60]
    commentary_label.text = commentary

func _iso(point: Vector2) -> Vector2:
    return FIELD_CENTER + Vector2(point.x * FIELD_X, point.y * FIELD_Y) + Vector2(0, -point.x * 54.0)

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), Color("#102b2b"))
    var corners := PackedVector2Array([_iso(Vector2(-1, 0)), _iso(Vector2(0, -1)), _iso(Vector2(1, 0)), _iso(Vector2(0, 1))])
    draw_colored_polygon(corners, Color("#28794b"))
    for stripe in range(8):
        var x := -0.875 + float(stripe) * 0.25
        var edge := sqrt(maxf(0.0, 1.0 - x * x))
        draw_line(_iso(Vector2(x, -edge)), _iso(Vector2(x, edge)), Color(0.9, 1.0, 0.9, 0.12), 2.0)
    _draw_field_line(Vector2(0, -0.98), Vector2(0, 0.98))
    _draw_circle_line(Vector2.ZERO, 0.18)
    _draw_box(Vector2(-0.93, -0.34), Vector2(-0.62, 0.34))
    _draw_box(Vector2(0.62, -0.34), Vector2(0.93, 0.34))
    _draw_goal(-1)
    _draw_goal(1)
    for athlete in home:
        _draw_player(athlete, Color("#f5f0df"), Color("#e64e42"))
    for athlete in away:
        _draw_player(athlete, Color("#f4f7ff"), Color("#2872dc"))
    var ball_pos := _iso(ball)
    draw_circle(ball_pos + Vector2(2, 5), 8, Color(0, 0, 0, 0.25))
    draw_circle(ball_pos, 7, Color("#fffdf2"))
    draw_arc(ball_pos, 7, 0, TAU, 16, Color("#202020"), 1.3)

func _draw_player(athlete: Dictionary, shirt: Color, trim: Color) -> void:
    var pos := _iso(athlete["pos"])
    _draw_ellipse(pos + Vector2(0, 10), Vector2(15, 7), Color(0, 0, 0, 0.22))
    draw_circle(pos, 13, trim)
    draw_circle(pos + Vector2(0, -2), 9, shirt)
    draw_circle(pos + Vector2(0, -13), 6, Color("#dca77d"))
    draw_string(ThemeDB.fallback_font, pos + Vector2(-4, 5), str(athlete["number"]), HORIZONTAL_ALIGNMENT_LEFT, 12, 9, Color("#1b2422"))

func _draw_goal(side: int) -> void:
    var x := -0.99 if side < 0 else 0.99
    var a := _iso(Vector2(x, -0.19))
    var b := _iso(Vector2(x, 0.19))
    draw_line(a, b, Color("#f4f4e9"), 6.0)
    draw_line(a, a + Vector2(14 * side, -7), Color("#dce9e4"), 3.0)
    draw_line(b, b + Vector2(14 * side, 7), Color("#dce9e4"), 3.0)

func _draw_field_line(a: Vector2, b: Vector2) -> void:
    draw_line(_iso(a), _iso(b), Color.WHITE, 2.5)

func _draw_circle_line(center: Vector2, radius: float) -> void:
    var points := PackedVector2Array()
    for i in range(49):
        var angle := TAU * float(i) / 48.0
        points.append(_iso(center + Vector2(cos(angle), sin(angle)) * radius))
    draw_polyline(points, Color.WHITE, 2.5)

func _draw_box(a: Vector2, b: Vector2) -> void:
    var points := PackedVector2Array([_iso(Vector2(a.x, a.y)), _iso(Vector2(b.x, a.y)), _iso(Vector2(b.x, b.y)), _iso(Vector2(a.x, b.y)), _iso(Vector2(a.x, a.y))])
    draw_polyline(points, Color.WHITE, 2.5)

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
    var points := PackedVector2Array()
    for i in range(17):
        var angle := TAU * float(i) / 16.0
        points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
    draw_colored_polygon(points, color)
