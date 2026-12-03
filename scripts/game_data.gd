extends Node

const SAVE_PATH := "user://career_save.cfg"
const SAVE_VERSION := 3
const MAX_SQUAD := 18
const TRAINING_COST := 12000

const OPPONENTS := [
    "União do Morro", "Atlético da Vila", "Real Esperança", "Estrela do Norte",
    "Juventude FC", "Fênix do Bairro", "Operário da Quebrada"
]

const FIRST_NAMES := ["André", "Bruno", "Cauã", "Diego", "Erick", "Felipe", "Gustavo", "Heitor", "Ícaro", "João", "Kevin", "Lucas", "Miguel", "Nicolas", "Otávio", "Pablo", "Ruan", "Thiago", "Yuri"]
const LAST_NAMES := ["Alves", "Barbosa", "Costa", "Dias", "Ferreira", "Lima", "Melo", "Nascimento", "Oliveira", "Pereira", "Ribeiro", "Santos", "Souza"]
const POSITIONS := ["GOL", "ZAG", "ZAG", "LAT", "VOL", "MEI", "MEI", "ATA", "ATA"]

var club_name := "Bairro FC"
var manager_name := "Treinador"
var balance := 250000
var season := 1
var matchday := 0
var league_points := 0
var played := 0
var wins := 0
var draws := 0
var losses := 0
var goals_for := 0
var goals_against := 0
var sound_enabled := true
var match_speed := 1.0
var quick_match_mode := false
var tactic := "4-3-3"
var squad: Array[Dictionary] = []
var schedule: Array[Dictionary] = []
var market: Array[Dictionary] = []

func _ready() -> void:
    randomize()
    _create_default_squad()
    _create_schedule()
    load_game()
    refresh_market()

func _create_default_squad() -> void:
    squad = [
        _player("Rafael", "GOL", 68, 22),
        _player("Davi", "ZAG", 64, 21),
        _player("Murilo", "ZAG", 62, 24),
        _player("Samuel", "LAT", 61, 25),
        _player("Vitor", "VOL", 63, 21),
        _player("Caio", "MEI", 67, 20),
        _player("Luan", "MEI", 65, 23),
        _player("Breno", "ATA", 70, 19),
        _player("Enzo", "ATA", 66, 22),
        _player("Pedro", "ATA", 60, 18),
        _player("Matheus", "GOL", 58, 27)
    ]

func _player(player_name: String, position: String, rating: int, age: int) -> Dictionary:
    return {
        "id": "%s_%d" % [player_name.to_lower(), randi_range(1000, 9999)],
        "name": player_name,
        "position": position,
        "rating": rating,
        "age": age,
        "fitness": 100,
        "value": _player_value(rating, age),
        "goals": 0,
        "assists": 0
    }

func _player_value(rating: int, age: int) -> int:
    return int(rating * rating * 22 * (1.0 if age < 27 else 0.82))

func _create_schedule() -> void:
    schedule.clear()
    for round_index in range(14):
        var opponent_index := round_index % OPPONENTS.size()
        var home_game := round_index < 7
        schedule.append({
            "round": round_index + 1,
            "opponent": OPPONENTS[opponent_index],
            "is_home": home_game,
            "played": false,
            "club_score": -1,
            "opponent_score": -1
        })

func current_fixture() -> Dictionary:
    if schedule.is_empty() or matchday >= schedule.size():
        return {}
    return schedule[matchday].duplicate(true)

func club_strength() -> float:
    if squad.is_empty():
        return 50.0
    var total := 0.0
    var count := mini(11, squad.size())
    for i in range(count):
        var player: Dictionary = squad[i]
        total += float(player.get("rating", 50)) * (float(player.get("fitness", 100)) / 100.0)
    return total / maxf(1.0, float(count))

func save_game() -> bool:
    var config := ConfigFile.new()
    config.set_value("meta", "version", SAVE_VERSION)
    config.set_value("career", "club_name", club_name)
    config.set_value("career", "manager_name", manager_name)
    config.set_value("career", "balance", balance)
    config.set_value("career", "season", season)
    config.set_value("career", "matchday", matchday)
    config.set_value("career", "league_points", league_points)
    config.set_value("career", "played", played)
    config.set_value("career", "wins", wins)
    config.set_value("career", "draws", draws)
    config.set_value("career", "losses", losses)
    config.set_value("career", "goals_for", goals_for)
    config.set_value("career", "goals_against", goals_against)
    config.set_value("career", "tactic", tactic)
    config.set_value("squad", "players", squad)
    config.set_value("league", "schedule", schedule)
    config.set_value("settings", "sound_enabled", sound_enabled)
    config.set_value("settings", "match_speed", match_speed)
    var error := config.save(SAVE_PATH)
    return error == OK

func load_game() -> bool:
    var config := ConfigFile.new()
    if config.load(SAVE_PATH) != OK:
        return false
    club_name = str(config.get_value("career", "club_name", club_name))
    manager_name = str(config.get_value("career", "manager_name", manager_name))
    balance = int(config.get_value("career", "balance", balance))
    season = int(config.get_value("career", "season", season))
    matchday = int(config.get_value("career", "matchday", matchday))
    league_points = int(config.get_value("career", "league_points", league_points))
    played = int(config.get_value("career", "played", played))
    wins = int(config.get_value("career", "wins", wins))
    draws = int(config.get_value("career", "draws", draws))
    losses = int(config.get_value("career", "losses", losses))
    goals_for = int(config.get_value("career", "goals_for", goals_for))
    goals_against = int(config.get_value("career", "goals_against", goals_against))
    tactic = str(config.get_value("career", "tactic", tactic))
    var saved_squad: Variant = config.get_value("squad", "players", squad)
    if saved_squad is Array:
        squad.assign(saved_squad)
    var saved_schedule: Variant = config.get_value("league", "schedule", schedule)
    if saved_schedule is Array and saved_schedule.size() == 14:
        schedule.assign(saved_schedule)
    sound_enabled = bool(config.get_value("settings", "sound_enabled", sound_enabled))
    match_speed = float(config.get_value("settings", "match_speed", match_speed))
    return true

func apply_match_result(club_score: int, opponent_score: int) -> void:
    if matchday >= schedule.size() or bool(schedule[matchday].get("played", false)):
        return
    var fixture: Dictionary = schedule[matchday]
    fixture["played"] = true
    fixture["club_score"] = club_score
    fixture["opponent_score"] = opponent_score
    schedule[matchday] = fixture

    played += 1
    goals_for += club_score
    goals_against += opponent_score
    if club_score > opponent_score:
        wins += 1
        league_points += 3
        balance += 18000
    elif club_score == opponent_score:
        draws += 1
        league_points += 1
        balance += 9000
    else:
        losses += 1
        balance += 5000

    var goals_to_assign := club_score
    for i in range(squad.size()):
        var player: Dictionary = squad[i]
        player["fitness"] = maxi(42, int(player.get("fitness", 100)) - randi_range(5, 11))
        if goals_to_assign > 0 and i >= 5 and randf() < 0.45:
            player["goals"] = int(player.get("goals", 0)) + 1
            goals_to_assign -= 1
        squad[i] = player

    matchday += 1
    if matchday >= schedule.size():
        _finish_season()
    save_game()

func _finish_season() -> void:
    var prize := 100000 + league_points * 2500
    balance += prize
    season += 1
    matchday = 0
    league_points = 0
    played = 0
    wins = 0
    draws = 0
    losses = 0
    goals_for = 0
    goals_against = 0
    _create_schedule()
    for i in range(squad.size()):
        var player: Dictionary = squad[i]
        player["fitness"] = mini(100, int(player.get("fitness", 100)) + 25)
        squad[i] = player

func league_table() -> Array[Dictionary]:
    var rows: Array[Dictionary] = []
    var club_row := {"name": club_name, "played": played, "wins": wins, "draws": draws, "losses": losses, "gf": goals_for, "ga": goals_against, "points": league_points}
    club_row["gd"] = goals_for - goals_against
    rows.append(club_row)
    for opponent in OPPONENTS:
        var row := {"name": opponent, "played": 0, "wins": 0, "draws": 0, "losses": 0, "gf": 0, "ga": 0, "points": 0, "gd": 0}
        for fixture in schedule:
            if not bool(fixture.get("played", false)) or str(fixture.get("opponent", "")) != opponent:
                continue
            var club_score := int(fixture["club_score"])
            var opponent_score := int(fixture["opponent_score"])
            row["played"] += 1
            row["gf"] += opponent_score
            row["ga"] += club_score
            if opponent_score > club_score:
                row["wins"] += 1
                row["points"] += 3
            elif opponent_score == club_score:
                row["draws"] += 1
                row["points"] += 1
            else:
                row["losses"] += 1
        row["gd"] = int(row["gf"]) - int(row["ga"])
        rows.append(row)
    rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
        if int(a["points"]) == int(b["points"]):
            return int(a["gd"]) > int(b["gd"])
        return int(a["points"]) > int(b["points"])
    )
    return rows

func refresh_market() -> void:
    market.clear()
    for i in range(5):
        var position: String = POSITIONS[randi_range(0, POSITIONS.size() - 1)]
        var rating := randi_range(54, 76)
        var age := randi_range(17, 31)
        var player := _player(FIRST_NAMES[randi_range(0, FIRST_NAMES.size() - 1)] + " " + LAST_NAMES[randi_range(0, LAST_NAMES.size() - 1)], position, rating, age)
        market.append(player)

func sign_player(player_id: String) -> bool:
    if squad.size() >= MAX_SQUAD:
        return false
    for player in market:
        if str(player["id"]) == player_id and balance >= int(player["value"]):
            balance -= int(player["value"])
            squad.append(player.duplicate(true))
            market.erase(player)
            save_game()
            return true
    return false

func sell_player(player_id: String) -> bool:
    if squad.size() <= 7:
        return false
    for i in range(squad.size()):
        if str(squad[i]["id"]) == player_id:
            balance += int(squad[i]["value"]) / 2
            squad.remove_at(i)
            save_game()
            return true
    return false

func train_squad() -> bool:
    if balance < TRAINING_COST:
        return false
    balance -= TRAINING_COST
    for i in range(squad.size()):
        var player: Dictionary = squad[i]
        player["fitness"] = mini(100, int(player.get("fitness", 100)) + 22)
        if int(player["rating"]) < 90 and randf() < 0.22:
            player["rating"] = int(player["rating"]) + 1
            player["value"] = _player_value(int(player["rating"]), int(player["age"]))
        squad[i] = player
    save_game()
    return true

func set_club_name(new_name: String) -> bool:
    var clean_name := new_name.strip_edges()
    if clean_name.length() < 3 or clean_name.length() > 22:
        return false
    club_name = clean_name
    save_game()
    return true

func set_tactic(new_tactic: String) -> void:
    if new_tactic in ["4-3-3", "4-4-2", "3-5-2"]:
        tactic = new_tactic
        save_game()

func reset_career() -> void:
    club_name = "Bairro FC"
    manager_name = "Treinador"
    balance = 250000
    season = 1
    matchday = 0
    league_points = 0
    played = 0
    wins = 0
    draws = 0
    losses = 0
    goals_for = 0
    goals_against = 0
    tactic = "4-3-3"
    _create_default_squad()
    _create_schedule()
    save_game()
