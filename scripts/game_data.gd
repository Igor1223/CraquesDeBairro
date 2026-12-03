extends Node

const SAVE_PATH := "user://career_save.cfg"
const VERSION := 1

var club_name := "Bairro FC"
var manager_name := "Treinador"
var balance := 250000
var season := 1
var league_points := 0
var played := 0
var wins := 0
var draws := 0
var losses := 0
var goals_for := 0
var goals_against := 0
var sound_enabled := true
var match_speed := 1.0

var squad: Array[Dictionary] = []

func _ready() -> void:
    _create_default_squad()
    load_game()

func _create_default_squad() -> void:
    squad = [
        _player("Rafael", "GOL", 68, 22),
        _player("Davi", "ZAG", 64, 21),
        _player("Murilo", "ZAG", 62, 24),
        _player("Caio", "MEI", 67, 20),
        _player("Luan", "MEI", 65, 23),
        _player("Breno", "ATA", 70, 19),
        _player("Enzo", "ATA", 66, 22),
        _player("Samuel", "LAT", 61, 25),
        _player("Vitor", "VOL", 63, 21),
        _player("Pedro", "ATA", 60, 18),
        _player("Matheus", "GOL", 58, 27)
    ]

func _player(player_name: String, position: String, rating: int, age: int) -> Dictionary:
    return {
        "name": player_name,
        "position": position,
        "rating": rating,
        "age": age,
        "fitness": 100,
        "value": rating * 1200
    }

func save_game() -> bool:
    var config := ConfigFile.new()
    config.set_value("meta", "version", VERSION)
    config.set_value("career", "club_name", club_name)
    config.set_value("career", "manager_name", manager_name)
    config.set_value("career", "balance", balance)
    config.set_value("career", "season", season)
    config.set_value("career", "league_points", league_points)
    config.set_value("career", "played", played)
    config.set_value("career", "wins", wins)
    config.set_value("career", "draws", draws)
    config.set_value("career", "losses", losses)
    config.set_value("career", "goals_for", goals_for)
    config.set_value("career", "goals_against", goals_against)
    config.set_value("squad", "players", squad)
    config.set_value("settings", "sound_enabled", sound_enabled)
    config.set_value("settings", "match_speed", match_speed)
    return config.save(SAVE_PATH) == OK

func load_game() -> bool:
    var config := ConfigFile.new()
    var error := config.load(SAVE_PATH)
    if error != OK:
        return false
    club_name = str(config.get_value("career", "club_name", club_name))
    manager_name = str(config.get_value("career", "manager_name", manager_name))
    balance = int(config.get_value("career", "balance", balance))
    season = int(config.get_value("career", "season", season))
    league_points = int(config.get_value("career", "league_points", league_points))
    played = int(config.get_value("career", "played", played))
    wins = int(config.get_value("career", "wins", wins))
    draws = int(config.get_value("career", "draws", draws))
    losses = int(config.get_value("career", "losses", losses))
    goals_for = int(config.get_value("career", "goals_for", goals_for))
    goals_against = int(config.get_value("career", "goals_against", goals_against))
    var saved_squad: Variant = config.get_value("squad", "players", squad)
    if saved_squad is Array:
        squad.assign(saved_squad)
    sound_enabled = bool(config.get_value("settings", "sound_enabled", sound_enabled))
    match_speed = float(config.get_value("settings", "match_speed", match_speed))
    return true

func apply_match_result(home_score: int, away_score: int) -> void:
    played += 1
    goals_for += home_score
    goals_against += away_score
    if home_score > away_score:
        wins += 1
        league_points += 3
        balance += 18000
    elif home_score == away_score:
        draws += 1
        league_points += 1
        balance += 9000
    else:
        losses += 1
        balance += 5000
    for player in squad:
        player["fitness"] = maxi(45, int(player.get("fitness", 100)) - randi_range(5, 12))
    save_game()

func train_squad() -> bool:
    const COST := 12000
    if balance < COST:
        return false
    balance -= COST
    for i in range(squad.size()):
        var player: Dictionary = squad[i]
        player["fitness"] = mini(100, int(player.get("fitness", 100)) + 18)
        if int(player["rating"]) < 90 and randf() < 0.25:
            player["rating"] = int(player["rating"]) + 1
        squad[i] = player
    save_game()
    return true

func reset_career() -> void:
    club_name = "Bairro FC"
    manager_name = "Treinador"
    balance = 250000
    season = 1
    league_points = 0
    played = 0
    wins = 0
    draws = 0
    losses = 0
    goals_for = 0
    goals_against = 0
    _create_default_squad()
    save_game()
