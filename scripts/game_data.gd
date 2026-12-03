extends Node

const SAVE_PATH := "user://career_save.cfg"
const SAVE_VERSION := 4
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
        "assists": 0,
        "pace": clampi(rating + randi_range(-12, 12), 25, 99),
        "shooting": clampi(rating + randi_range(-12, 12) + (8 if position == "ATA" else 0), 25, 99),
        "passing": clampi(rating + randi_range(-12, 12) + (6 if position in ["MEI", "VOL"] else 0), 25, 99),
        "defending": clampi(rating + randi_range(-12, 12) + (10 if position in ["ZAG", "LAT", "VOL"] else -8), 20, 99),
        "physical": clampi(rating + randi_range(-10, 10), 25, 99),
        "potential": clampi(rating + randi_range(4, 24) if age < 24 else rating + randi_range(0, 8), rating, 99),
        "morale": randi_range(65, 88),
        "form": 50,
        "injury_days": 0,
        "contract_years": randi_range(1, 4),
        "salary": maxi(800, rating * rating * 2),
        "preferred_foot": ["Direito", "Esquerdo"][randi_range(0, 1)]
    }

func _normalize_squad() -> void:
    for i in range(squad.size()):
        var player: Dictionary = squad[i]
        if not player.has("id"):
            player["id"] = "%s_%d" % [str(player.get("name", "atleta")).to_lower(), randi_range(1000, 9999)]
        player["goals"] = int(player.get("goals", 0))
        player["assists"] = int(player.get("assists", 0))
        player["fitness"] = clampi(int(player.get("fitness", 100)), 0, 100)
        player["rating"] = clampi(int(player.get("rating", 50)), 1, 99)
        player["age"] = int(player.get("age", 20))
        var base_rating := int(player["rating"])
        var base_age := int(player["age"])
        player["pace"] = clampi(int(player.get("pace", base_rating)), 1, 99)
        player["shooting"] = clampi(int(player.get("shooting", base_rating)), 1, 99)
        player["passing"] = clampi(int(player.get("passing", base_rating)), 1, 99)
        player["defending"] = clampi(int(player.get("defending", base_rating)), 1, 99)
        player["physical"] = clampi(int(player.get("physical", base_rating)), 1, 99)
        player["potential"] = clampi(int(player.get("potential", mini(99, base_rating + (12 if base_age < 24 else 4)))), base_rating, 99)
        player["morale"] = clampi(int(player.get("morale", 75)), 0, 100)
        player["form"] = clampi(int(player.get("form", 50)), 0, 100)
        player["injury_days"] = maxi(0, int(player.get("injury_days", 0)))
        player["contract_years"] = clampi(int(player.get("contract_years", 2)), 0, 5)
        player["salary"] = maxi(0, int(player.get("salary", base_rating * base_rating * 2)))
        player["preferred_foot"] = str(player.get("preferred_foot", "Direito"))
        player["value"] = int(player.get("value", _player_value(base_rating, base_age)))
        squad[i] = player

func _player_value(rating: int, age: int) -> int:
    return int(rating * rating * 22 * (1.0 if age < 27 else 0.82))

func _team_name(team_id: int) -> String:
    return club_name if team_id == 0 else OPPONENTS[team_id - 1]

func _create_schedule() -> void:
    schedule.clear()
    var rotation: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7]
    var first_leg: Array[Dictionary] = []
    for round_index in range(7):
        for i in range(4):
            var home_id := rotation[i]
            var away_id := rotation[7 - i]
            if round_index % 2 == 1:
                var swap_id := home_id
                home_id = away_id
                away_id = swap_id
            first_leg.append({
                "round": round_index + 1,
                "home_id": home_id,
                "away_id": away_id,
                "home_score": -1,
                "away_score": -1,
                "played": false
            })
        var last_team: int = rotation.pop_back()
        rotation.insert(1, last_team)

    for fixture in first_leg:
        schedule.append(fixture.duplicate(true))
    for fixture in first_leg:
        schedule.append({
            "round": int(fixture["round"]) + 7,
            "home_id": int(fixture["away_id"]),
            "away_id": int(fixture["home_id"]),
            "home_score": -1,
            "away_score": -1,
            "played": false
        })


func current_fixture() -> Dictionary:
    for fixture in schedule:
        if not bool(fixture.get("played", false)) and (int(fixture["home_id"]) == 0 or int(fixture["away_id"]) == 0):
            var is_home := int(fixture["home_id"]) == 0
            return {
                "round": int(fixture["round"]),
                "opponent": _team_name(int(fixture["away_id"]) if is_home else int(fixture["home_id"])),
                "is_home": is_home
            }
    return {}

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
    _normalize_squad()
    var saved_schedule: Variant = config.get_value("league", "schedule", schedule)
    if saved_schedule is Array and saved_schedule.size() == 56:
        schedule.assign(saved_schedule)
    else:
        matchday = 0
        played = 0
        wins = 0
        draws = 0
        losses = 0
        goals_for = 0
        goals_against = 0
        league_points = 0
        _create_schedule()
    sound_enabled = bool(config.get_value("settings", "sound_enabled", sound_enabled))
    match_speed = float(config.get_value("settings", "match_speed", match_speed))
    return true

func apply_match_result(club_score: int, opponent_score: int) -> void:
    var fixture_index := -1
    for i in range(schedule.size()):
        var fixture: Dictionary = schedule[i]
        if not bool(fixture.get("played", false)) and (int(fixture["home_id"]) == 0 or int(fixture["away_id"]) == 0):
            fixture_index = i
            break
    if fixture_index == -1:
        return

    var fixture: Dictionary = schedule[fixture_index]
    if int(fixture["home_id"]) == 0:
        fixture["home_score"] = club_score
        fixture["away_score"] = opponent_score
    else:
        fixture["home_score"] = opponent_score
        fixture["away_score"] = club_score
    fixture["played"] = true
    schedule[fixture_index] = fixture
    var completed_round := int(fixture["round"])
    for i in range(schedule.size()):
        var rival_fixture: Dictionary = schedule[i]
        if int(rival_fixture["round"]) == completed_round and not bool(rival_fixture["played"]):
            if int(rival_fixture["home_id"]) != 0 and int(rival_fixture["away_id"]) != 0:
                rival_fixture["home_score"] = randi_range(0, 3)
                rival_fixture["away_score"] = randi_range(0, 3)
                rival_fixture["played"] = true
                schedule[i] = rival_fixture
    matchday += 1
    _recalculate_club_record()

    for i in range(squad.size()):
        var player: Dictionary = squad[i]
        var played_minutes_penalty := randi_range(5, 11)
        player["fitness"] = maxi(35, int(player.get("fitness", 100)) - played_minutes_penalty)
        player["morale"] = clampi(int(player.get("morale", 70)) + (5 if club_score > opponent_score else (-3 if club_score < opponent_score else 1)), 0, 100)
        player["form"] = clampi(int(player.get("form", 50)) + (7 if club_score > opponent_score else (-5 if club_score < opponent_score else 2)), 0, 100)
        player["injury_days"] = maxi(0, int(player.get("injury_days", 0)) - 7)
        if int(player.get("injury_days", 0)) == 0 and int(player["fitness"]) < 55 and randf() < 0.035:
            player["injury_days"] = randi_range(5, 28)
        squad[i] = player

    if matchday >= 14:
        _finish_season()
    else:
        if club_score > opponent_score:
            balance += 18000
        elif club_score == opponent_score:
            balance += 9000
        else:
            balance += 5000
    save_game()

func _recalculate_club_record() -> void:
    played = 0
    wins = 0
    draws = 0
    losses = 0
    goals_for = 0
    goals_against = 0
    league_points = 0
    for fixture in schedule:
        if not bool(fixture.get("played", false)):
            continue
        var club_is_home := int(fixture["home_id"]) == 0
        var club_is_away := int(fixture["away_id"]) == 0
        if not club_is_home and not club_is_away:
            continue
        var scored := int(fixture["home_score"]) if club_is_home else int(fixture["away_score"])
        var conceded := int(fixture["away_score"]) if club_is_home else int(fixture["home_score"])
        played += 1
        goals_for += scored
        goals_against += conceded
        if scored > conceded:
            wins += 1
            league_points += 3
        elif scored == conceded:
            draws += 1
            league_points += 1
        else:
            losses += 1

func _finish_season() -> void:
    var table := league_table()
    var final_position := 8
    for i in range(table.size()):
        if str(table[i]["name"]) == club_name:
            final_position = i + 1
            break
    var prizes := [180000, 140000, 110000, 85000, 65000, 50000, 35000, 20000]
    balance += int(prizes[final_position - 1])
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
    for team_id in range(8):
        rows.append({
            "name": _team_name(team_id), "played": 0, "wins": 0, "draws": 0,
            "losses": 0, "gf": 0, "ga": 0, "points": 0, "gd": 0
        })
    for fixture in schedule:
        if not bool(fixture.get("played", false)):
            continue
        var home_id := int(fixture["home_id"])
        var away_id := int(fixture["away_id"])
        var home_score := int(fixture["home_score"])
        var away_score := int(fixture["away_score"])
        var home_row: Dictionary = rows[home_id]
        var away_row: Dictionary = rows[away_id]
        home_row["played"] = int(home_row["played"]) + 1
        away_row["played"] = int(away_row["played"]) + 1
        home_row["gf"] = int(home_row["gf"]) + home_score
        home_row["ga"] = int(home_row["ga"]) + away_score
        away_row["gf"] = int(away_row["gf"]) + away_score
        away_row["ga"] = int(away_row["ga"]) + home_score
        if home_score > away_score:
            home_row["wins"] = int(home_row["wins"]) + 1
            away_row["losses"] = int(away_row["losses"]) + 1
            home_row["points"] = int(home_row["points"]) + 3
        elif home_score < away_score:
            away_row["wins"] = int(away_row["wins"]) + 1
            home_row["losses"] = int(home_row["losses"]) + 1
            away_row["points"] = int(away_row["points"]) + 3
        else:
            home_row["draws"] = int(home_row["draws"]) + 1
            away_row["draws"] = int(away_row["draws"]) + 1
            home_row["points"] = int(home_row["points"]) + 1
            away_row["points"] = int(away_row["points"]) + 1
        home_row["gd"] = int(home_row["gf"]) - int(home_row["ga"])
        away_row["gd"] = int(away_row["gf"]) - int(away_row["ga"])
        rows[home_id] = home_row
        rows[away_id] = away_row
    rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
        if int(a["points"]) == int(b["points"]):
            if int(a["gd"]) == int(b["gd"]):
                return int(a["gf"]) > int(b["gf"])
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
    return train_focus("balanced")

func train_focus(focus: String) -> bool:
    if balance < TRAINING_COST:
        return false
    if focus not in ["balanced", "attack", "defense", "technical", "physical", "recovery"]:
        return false
    balance -= TRAINING_COST
    for i in range(squad.size()):
        var player: Dictionary = squad[i]
        player["fitness"] = mini(100, int(player.get("fitness", 100)) + (30 if focus == "recovery" else 12))
        player["morale"] = clampi(int(player.get("morale", 70)) + 3, 0, 100)
        if focus != "recovery" and int(player["rating"]) < int(player["potential"]) and randf() < 0.18:
            var attribute := "passing"
            match focus:
                "attack":
                    attribute = "shooting" if str(player["position"]) == "ATA" else "pace"
                "defense":
                    attribute = "defending"
                "technical":
                    attribute = "passing"
                "physical":
                    attribute = "physical"
                _:
                    attribute = ["pace", "shooting", "passing", "defending", "physical"][randi_range(0, 4)]
            player[attribute] = mini(99, int(player.get(attribute, 50)) + 1)
            var attributes_total := int(player["pace"]) + int(player["shooting"]) + int(player["passing"]) + int(player["defending"]) + int(player["physical"])
            player["rating"] = clampi(roundi(float(attributes_total) / 5.0), 1, 99)
            player["value"] = _player_value(int(player["rating"]), int(player["age"]))
        squad[i] = player
    save_game()
    return true

func rest_squad() -> void:
    for i in range(squad.size()):
        var player: Dictionary = squad[i]
        player["fitness"] = mini(100, int(player.get("fitness", 100)) + 18)
        player["injury_days"] = maxi(0, int(player.get("injury_days", 0)) - 3)
        player["morale"] = clampi(int(player.get("morale", 70)) + 1, 0, 100)
        squad[i] = player
    save_game()

func available_squad() -> Array[Dictionary]:
    var available: Array[Dictionary] = []
    for player in squad:
        if int(player.get("injury_days", 0)) <= 0:
            available.append(player)
    return available

func payroll_per_week() -> int:
    var total := 0
    for player in squad:
        total += int(player.get("salary", 0))
    return total

func player_overall(player: Dictionary) -> int:
    var position := str(player.get("position", "MEI"))
    var weights := {
        "GOL": {"pace": 0.05, "shooting": 0.02, "passing": 0.18, "defending": 0.25, "physical": 0.50},
        "ZAG": {"pace": 0.10, "shooting": 0.02, "passing": 0.16, "defending": 0.48, "physical": 0.24},
        "LAT": {"pace": 0.24, "shooting": 0.08, "passing": 0.22, "defending": 0.26, "physical": 0.20},
        "VOL": {"pace": 0.12, "shooting": 0.08, "passing": 0.28, "defending": 0.30, "physical": 0.22},
        "MEI": {"pace": 0.14, "shooting": 0.20, "passing": 0.38, "defending": 0.08, "physical": 0.20},
        "ATA": {"pace": 0.25, "shooting": 0.42, "passing": 0.14, "defending": 0.02, "physical": 0.17}
    }
    var profile: Dictionary = weights.get(position, weights["MEI"])
    var total := 0.0
    for key in profile:
        total += float(player.get(key, 50)) * float(profile[key])
    return roundi(total)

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
