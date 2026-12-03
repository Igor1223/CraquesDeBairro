extends Node2D

const MATCH_DURATION := 180.0
const PLAYER_COUNT := 7
const FIELD_CENTER := Vector2(640, 378)
const FIELD_X := 438.0
const FIELD_Y := 204.0

var home: Array[Dictionary] = []
var away: Array[Dictionary] = []
var ball := Vector2.ZERO
var ball_velocity := Vector2.ZERO
var carrier_team := 0
var carrier_index := 5
var elapsed := 0.0
var home_score := 0
var away_score := 0
var paused := false
var speed := 1.0
var action_cooldown := 0.0
var commentary := "A bola está rolando!"
var finished := false
var career_match := true
var opponent_name := "União do Morro"
var home_shots := 0
var away_shots := 0
var home_possession := 50.0
var possession_clock := 0.0
var home_possession_time := 0.0
var away_possession_time := 0.0
var halftime_shown := false

var score_label: Label
var clock_label: Label
var commentary_label: Label
var stats_label: Label
var pause_button: Button
var speed_button: Button

func _ready() -> void:
    randomize()
    career_match = not GameData.quick_match_mode
    speed = GameData.match_speed
    if career_match:
        var fixture := GameData.current_fixture()
        if not fixture.is_empty():
            opponent_name = str(fixture["opponent"])
    else:
        opponent_name = "Seleção do Bairro"
    _create_teams()
    _create_hud()
    _kickoff(0)

func _create_teams() -> void:
    home.clear()
    away.clear()
    var home_spots: Array[Vector2] = _formation_spots(GameData.tactic, false)
    var away_spots: Array[Vector2] = _formation_spots("4-4-2", true)
    var selected := _select_lineup()
    var club_strength := GameData.club_strength()
    var rival_strength := randf_range(56.0, 74.0)
    for i in range(PLAYER_COUNT):
        var player: Dictionary = selected[i]
        var rating := float(GameData.player_overall(player))
        var fitness := float(player.get("fitness", 100)) / 100.0
        var morale := float(player.get("morale", 70)) / 100.0
        var injury_penalty := 0.72 if int(player.get("injury_days", 0)) > 0 else 1.0
        home.append({
            "pos": home_spots[i], "number": i + 1,
            "speed": 0.30 + (float(player.get("pace", rating)) / 100.0) * 0.18 * fitness * injury_penalty,
            "skill": clampf(rating / 100.0 * fitness * (0.85 + morale * 0.15) * injury_penalty, 0.25, 0.98),
            "shooting": float(player.get("shooting", rating)) / 100.0,
            "passing": float(player.get("passing", rating)) / 100.0,
            "defending": float(player.get("defending", rating)) / 100.0,
            "physical": float(player.get("physical", rating)) / 100.0,
            "position": str(player.get("position", "MEI"))
        })
        var rival_rating := clampf(rival_strength + randf_range(-9.0, 9.0), 48.0, 82.0)
        away.append({
            "pos": away_spots[i], "number": i + 1,
            "speed": 0.30 + (rival_rating / 100.0) * 0.18,
            "skill": rival_rating / 100.0,
            "position": ["GOL", "ZAG", "ZAG", "LAT", "VOL", "MEI", "ATA"][i]
        })
    # Small team-strength edge keeps the league tied to squad development.
    for athlete in away:
        athlete["skill"] = clampf(float(athlete["skill"]) + (rival_strength - club_strength) / 350.0, 0.35, 0.92)

func _formation_spots(formation: String, mirrored: bool) -> Array[Vector2]:
    var spots: Array[Vector2]
    match formation:
        "4-4-2":
            spots = [
                Vector2(-0.82, 0), Vector2(-0.58, -0.48), Vector2(-0.58, 0.48),
                Vector2(-0.12, -0.55), Vector2(-0.12, 0.55), Vector2(0.34, -0.25), Vector2(0.34, 0.25)
            ]
        "3-5-2":
            spots = [
                Vector2(-0.82, 0), Vector2(-0.54, -0.45), Vector2(-0.54, 0.45),
                Vector2(-0.08, -0.58), Vector2(0.02, 0), Vector2(-0.08, 0.58), Vector2(0.36, 0)
            ]
        _:
            spots = [
                Vector2(-0.82, 0), Vector2(-0.57, -0.50), Vector2(-0.57, 0.50),
                Vector2(-0.20, -0.45), Vector2(-0.20, 0.45), Vector2(0.13, -0.20), Vector2(0.13, 0.20)
            ]
    if mirrored:
        for i in range(spots.size()):
            spots[i] = Vector2(-spots[i].x, spots[i].y)
    return spots

func _select_lineup() -> Array[Dictionary]:
    var chosen: Array[Dictionary] = []
    var used: Array[String] = []
    var role_groups := [["GOL"], ["ZAG", "LAT"], ["ZAG", "LAT"], ["VOL", "MEI"], ["MEI", "VOL"], ["ATA", "MEI"], ["ATA", "MEI"]]
    for group in role_groups:
        var best_index := -1
        var best_rating := -1.0
        for i in range(GameData.squad.size()):
            var player: Dictionary = GameData.squad[i]
            if used.has(str(player["id"])):
                continue
            if not group.has(str(player["position"])):
                continue
            if int(player.get("injury_days", 0)) > 0:
                continue
            var score := float(GameData.player_overall(player)) * (float(player["fitness"]) / 100.0) * (0.85 + float(player.get("morale", 70)) / 1000.0)
            if score > best_rating:
                best_rating = score
                best_index = i
        if best_index == -1:
            for i in range(GameData.squad.size()):
                var fallback: Dictionary = GameData.squad[i]
                if not used.has(str(fallback["id"])):
                    best_index = i
                    break
        if best_index >= 0:
            var selected: Dictionary = GameData.squad[best_index]
            chosen.append(selected)
            used.append(str(selected["id"]))
    while chosen.size() < PLAYER_COUNT:
        chosen.append({"id": "reserve_%d" % chosen.size(), "rating": 55, "fitness": 100, "position": "MEI"})
    return chosen

func _create_hud() -> void:
    var hud := CanvasLayer.new()
    add_child(hud)

    var top := PanelContainer.new()
    top.position = Vector2(22, 16)
    top.size = Vector2(1236, 76)
    top.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.07, 0.09, 0.96)))
    hud.add_child(top)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 16)
    top.add_child(row)

    score_label = Label.new()
    score_label.text = "%s  0 × 0  %s" % [GameData.club_name, opponent_name]
    score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    score_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    score_label.add_theme_font_size_override("font_size", 24)
    row.add_child(score_label)

    clock_label = Label.new()
    clock_label.custom_minimum_size = Vector2(115, 0)
    clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    clock_label.add_theme_font_size_override("font_size", 23)
    row.add_child(clock_label)

    commentary_label = Label.new()
    commentary_label.position = Vector2(100, 105)
    commentary_label.size = Vector2(1080, 36)
    commentary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    commentary_label.add_theme_font_size_override("font_size", 19)
    commentary_label.add_theme_color_override("font_color", Color("#ffe39a"))
    hud.add_child(commentary_label)

    stats_label = Label.new()
    stats_label.position = Vector2(30, 594)
    stats_label.size = Vector2(1220, 28)
    stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    stats_label.add_theme_font_size_override("font_size", 15)
    stats_label.add_theme_color_override("font_color", Color("#d6e7dc"))
    hud.add_child(stats_label)

    var controls := HBoxContainer.new()
    controls.position = Vector2(22, 640)
    controls.size = Vector2(1236, 58)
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
    menu.text = "SAIR DA PARTIDA"
    menu.custom_minimum_size = Vector2(210, 52)
    menu.pressed.connect(_back_to_menu)
    controls.add_child(menu)

    var mode_label := Label.new()
    mode_label.text = "MODO CARREIRA" if career_match else "PARTIDA RÁPIDA"
    mode_label.add_theme_color_override("font_color", Color("#b5d0c3"))
    controls.add_child(mode_label)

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
        action_cooldown = maxf(0.0, action_cooldown - dt)
        if carrier_team == 0:
            home_possession_time += dt
        else:
            away_possession_time += dt
        possession_clock += dt
        _move_players(dt)
        _move_ball(dt)
        if elapsed >= MATCH_DURATION * 0.5 and not halftime_shown:
            halftime_shown = true
            commentary = "INTERVALO! Os times voltam para o segundo tempo."
        if elapsed >= MATCH_DURATION:
            _end_match()
    _refresh_hud()
    queue_redraw()

func _move_players(dt: float) -> void:
    for team_id in range(2):
        var team: Array = home if team_id == 0 else away
        var direction := 1.0 if team_id == 0 else -1.0
        for i in range(team.size()):
            var athlete: Dictionary = team[i]
            var pos: Vector2 = athlete["pos"]
            var target: Vector2
            if team_id == carrier_team and i == carrier_index:
                target = Vector2(pos.x + direction * 0.32, clampf(pos.y * 0.65, -0.65, 0.65))
            elif team_id == carrier_team:
                var lane := -0.48 + float(i) * 0.16
                target = Vector2(clampf(ball.x + direction * (0.15 + float(i % 3) * 0.09), -0.82, 0.82), lane)
            else:
                target = ball.lerp(Vector2(-direction * 0.38, pos.y * 0.62), 0.30)
            target.x = clampf(target.x, -0.88, 0.88)
            target.y = clampf(target.y, -0.82, 0.82)
            var movement := target - pos
            if movement.length() > 0.01:
                pos += movement.normalized() * minf(movement.length(), float(athlete["speed"]) * dt)
            athlete["pos"] = pos
            team[i] = athlete
        if team_id == 0:
            home = team
        else:
            away = team

    if ball_velocity.length() < 0.10:
        var current_team: Array = home if carrier_team == 0 else away
        if carrier_index >= current_team.size():
            carrier_index = 0
        var carrier: Dictionary = current_team[carrier_index]
        var carrier_pos: Vector2 = carrier["pos"]
        ball = carrier_pos + Vector2(0.035 if carrier_team == 0 else -0.035, -0.01)

        var defending: Array = away if carrier_team == 0 else home
        var closest := 2.0
        for defender in defending:
            closest = minf(closest, (Vector2(defender["pos"]) - carrier_pos).length())
        if closest < 0.16 and action_cooldown <= 0.0 and randf() < 0.025:
            carrier_team = 1 - carrier_team
            carrier_index = _nearest_player_index(carrier_team, ball)
            commentary = "Desarme! A posse de bola mudou."
            action_cooldown = 1.1
            return

        var attack_direction := 1.0 if carrier_team == 0 else -1.0
        var skill := float(carrier["skill"])
        if action_cooldown <= 0.0 and carrier_pos.x * attack_direction > 0.42 and randf() < (0.0010 + skill * 0.0015):
            var shooting_skill := float(carrier.get("shooting", skill)) * 0.65 + skill * 0.35
            _shoot(attack_direction, shooting_skill)
        elif action_cooldown <= 0.0 and randf() < 0.014:
            _pass_ball()

func _nearest_player_index(team_id: int, target: Vector2) -> int:
    var team: Array = home if team_id == 0 else away
    var best_index := 0
    var best_distance := INF
    for i in range(team.size()):
        var distance := (Vector2(team[i]["pos"]) - target).length()
        if distance < best_distance:
            best_distance = distance
            best_index = i
    return best_index

func _shoot(direction: float, skill: float) -> void:
    if carrier_team == 0:
        home_shots += 1
    else:
        away_shots += 1
    var goal_target := Vector2(direction * 1.02, randf_range(-0.20, 0.20) * (1.1 - skill))
    ball_velocity = (goal_target - ball).normalized() * randf_range(0.88, 1.18)
    commentary = "Finalização! O goleiro tenta fazer a defesa."
    action_cooldown = 2.2

func _pass_ball() -> void:
    var team: Array = home if carrier_team == 0 else away
    var direction := 1.0 if carrier_team == 0 else -1.0
    var best_index := carrier_index
    var best_score := -INF
    for i in range(team.size()):
        if i == carrier_index:
            continue
        var player_pos: Vector2 = team[i]["pos"]
        var progress := player_pos.x * direction
        var distance := (player_pos - ball).length()
        var passing_quality := float(team[carrier_index].get("passing", 0.5))
        var receiver_quality := float(team[i].get("passing", 0.5))
        var score := progress * 0.7 - distance * 0.35 + passing_quality * 0.12 + receiver_quality * 0.05 + randf_range(-0.08, 0.08)
        if score > best_score:
            best_score = score
            best_index = i
    carrier_index = best_index
    var target: Vector2 = team[best_index]["pos"]
    ball_velocity = (target - ball).normalized() * 0.62
    commentary = "Passe trabalhado no meio-campo."
    action_cooldown = 0.85

func _move_ball(dt: float) -> void:
    if ball_velocity.length() <= 0.015:
        return
    ball += ball_velocity * dt
    ball_velocity = ball_velocity.move_toward(Vector2.ZERO, 0.34 * dt)
    if absf(ball.y) > 0.88:
        ball.y = clampf(ball.y, -0.88, 0.88)
        ball_velocity.y *= -0.55
    if ball.x > 0.99:
        if absf(ball.y) < 0.23:
            if not _goalkeeper_saves(0):
                _score_goal(0)
        else:
            ball.x = 0.97
            ball_velocity.x *= -0.55
            commentary = "A bola passou perto! Tiro de meta."
            action_cooldown = 0.8
    elif ball.x < -0.99:
        if absf(ball.y) < 0.23:
            if not _goalkeeper_saves(1):
                _score_goal(1)
        else:
            ball.x = -0.97
            ball_velocity.x *= -0.55
            commentary = "A bola passou perto! Tiro de meta."
            action_cooldown = 0.8

func _goalkeeper_saves(scoring_team: int) -> bool:
    var defending: Array = away if scoring_team == 0 else home
    var keeper: Dictionary = defending[0]
    var save_chance := 0.12 + float(keeper["skill"]) * 0.32
    if randf() >= save_chance:
        return false
    ball.x = 0.88 if scoring_team == 0 else -0.88
    ball.y = randf_range(-0.18, 0.18)
    ball_velocity = Vector2(-1.0 if scoring_team == 0 else 1.0, randf_range(-0.12, 0.12)) * 0.38
    carrier_team = 1 - scoring_team
    carrier_index = 0
    commentary = "QUE DEFESA! O goleiro salvou o time."
    action_cooldown = 1.3
    return true

func _score_goal(team_id: int) -> void:
    if team_id == 0:
        home_score += 1
        commentary = "GOOOOOOL DO %s!" % GameData.club_name.to_upper()
    else:
        away_score += 1
        commentary = "GOOOL DO %s!" % opponent_name.to_upper()
    ball_velocity = Vector2.ZERO
    _kickoff(1 - team_id)
    action_cooldown = 1.5

func _kickoff(team_id: int) -> void:
    carrier_team = team_id
    carrier_index = 5
    ball = Vector2(-0.02 if team_id == 0 else 0.02, 0.0)
    ball_velocity = Vector2.ZERO

func _toggle_pause() -> void:
    paused = not paused
    pause_button.text = "▶  CONTINUAR" if paused else "Ⅱ  PAUSAR"

func _toggle_speed() -> void:
    speed = 2.0 if speed == 1.0 else 1.0
    speed_button.text = "VELOCIDADE 2×" if speed == 2.0 else "VELOCIDADE 1×"

func _end_match() -> void:
    finished = true
    paused = true
    commentary = "FIM DE JOGO!"
    if career_match:
        GameData.apply_match_result(home_score, away_score)
    GameData.quick_match_mode = false
    var dialog := AcceptDialog.new()
    dialog.title = "Fim de jogo"
    var result_text := "%s  %d × %d  %s" % [GameData.club_name, home_score, away_score, opponent_name]
    var stats_text := "\nFinalizações: %d × %d\nPosse de bola: %d%% × %d%%" % [
        home_shots, away_shots, int(home_possession), 100 - int(home_possession)
    ]
    if career_match:
        dialog.dialog_text = result_text + stats_text + "\n\nResultado registrado no campeonato."
    else:
        dialog.dialog_text = result_text + stats_text + "\n\nPartida rápida: resultado não altera sua carreira."
    dialog.confirmed.connect(_back_to_menu)
    add_child(dialog)
    dialog.popup_centered()

func _back_to_menu() -> void:
    GameData.quick_match_mode = false
    get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _refresh_hud() -> void:
    score_label.text = "%s   %d  ×  %d   %s" % [GameData.club_name, home_score, away_score, opponent_name]
    var minute := mini(90, int((elapsed / MATCH_DURATION) * 90.0))
    clock_label.text = "%02d'" % minute
    commentary_label.text = commentary
    var total_possession := home_possession_time + away_possession_time
    home_possession = 50.0 if total_possession <= 0.0 else (home_possession_time / total_possession) * 100.0
    stats_label.text = "FINALIZAÇÕES  %d × %d        POSSE  %d%% × %d%%" % [
        home_shots, away_shots, int(home_possession), 100 - int(home_possession)
    ]

func _iso(point: Vector2) -> Vector2:
    return FIELD_CENTER + Vector2(point.x * FIELD_X, point.y * FIELD_Y) + Vector2(0, -point.x * 48.0)

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), Color("#0c2024"))
    # Stadium shadow and touchline surround.
    var outer := PackedVector2Array([
        _iso(Vector2(-1.12, 0)), _iso(Vector2(0, -1.12)),
        _iso(Vector2(1.12, 0)), _iso(Vector2(0, 1.12))
    ])
    draw_colored_polygon(outer, Color("#183d38"))
    var corners := PackedVector2Array([
        _iso(Vector2(-1, 0)), _iso(Vector2(0, -1)),
        _iso(Vector2(1, 0)), _iso(Vector2(0, 1))
    ])
    draw_colored_polygon(corners, Color("#2d8954"))
    for stripe in range(10):
        var x := -0.9 + float(stripe) * 0.2
        var edge := sqrt(maxf(0.0, 1.0 - x * x))
        var shade := Color("#328f58") if stripe % 2 == 0 else Color("#2b804f")
        var stripe_points := PackedVector2Array([
            _iso(Vector2(x - 0.1, -edge)), _iso(Vector2(x + 0.1, -edge)),
            _iso(Vector2(x + 0.1, edge)), _iso(Vector2(x - 0.1, edge))
        ])
        draw_colored_polygon(stripe_points, shade)
    _draw_field_line(Vector2(-0.98, -0.98), Vector2(0.98, -0.98))
    _draw_field_line(Vector2(0.98, -0.98), Vector2(0.98, 0.98))
    _draw_field_line(Vector2(0.98, 0.98), Vector2(-0.98, 0.98))
    _draw_field_line(Vector2(-0.98, 0.98), Vector2(-0.98, -0.98))
    _draw_field_line(Vector2(0, -0.98), Vector2(0, 0.98))
    _draw_circle_line(Vector2.ZERO, 0.18)
    _draw_box(Vector2(-0.98, -0.34), Vector2(-0.70, 0.34))
    _draw_box(Vector2(0.70, -0.34), Vector2(0.98, 0.34))
    _draw_goal(-1)
    _draw_goal(1)
    for athlete in home:
        _draw_player(athlete, Color("#f6f0dd"), Color("#e64e42"))
    for athlete in away:
        _draw_player(athlete, Color("#f5f7ff"), Color("#2872dc"))
    var ball_pos := _iso(ball)
    draw_circle(ball_pos + Vector2(2, 5), 8, Color(0, 0, 0, 0.28))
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
    var x := -1.0 if side < 0 else 1.0
    var a := _iso(Vector2(x, -0.19))
    var b := _iso(Vector2(x, 0.19))
    draw_line(a, b, Color("#f4f4e9"), 6.0)
    draw_line(a, a + Vector2(14 * side, -7), Color("#dce9e4"), 3.0)
    draw_line(b, b + Vector2(14 * side, 7), Color("#dce9e4"), 3.0)

func _draw_field_line(a: Vector2, b: Vector2) -> void:
    draw_line(_iso(a), _iso(b), Color(1, 1, 1, 0.9), 2.5)

func _draw_circle_line(center: Vector2, radius: float) -> void:
    var points := PackedVector2Array()
    for i in range(49):
        var angle := TAU * float(i) / 48.0
        points.append(_iso(center + Vector2(cos(angle), sin(angle)) * radius))
    draw_polyline(points, Color.WHITE, 2.5)

func _draw_box(a: Vector2, b: Vector2) -> void:
    var points := PackedVector2Array([
        _iso(Vector2(a.x, a.y)), _iso(Vector2(b.x, a.y)),
        _iso(Vector2(b.x, b.y)), _iso(Vector2(a.x, b.y)), _iso(Vector2(a.x, a.y))
    ])
    draw_polyline(points, Color.WHITE, 2.5)

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
    var points := PackedVector2Array()
    for i in range(17):
        var angle := TAU * float(i) / 16.0
        points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
    draw_colored_polygon(points, color)
