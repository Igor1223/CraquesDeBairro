extends SceneTree

func _init() -> void:
    _run_tests()

func _expect(condition: bool, message: String) -> bool:
    if not condition:
        push_error("SMOKE_TEST_FAILED: " + message)
        quit(1)
        return false
    return true

func _run_tests() -> void:
    print("SMOKE_TEST_START")
    randomize()
    var data_script = load("res://scripts/game_data.gd")
    var data = data_script.new()
    data._create_default_squad()
    data._create_schedule()
    print("SMOKE_TEST_SCHEDULE_READY")

    if not _expect(data.schedule.size() == 56, "A liga precisa ter 56 jogos."): return
    if not _expect(data.current_fixture().size() > 0, "O próximo jogo do clube precisa existir."): return
    if not _expect(data.league_table().size() == 8, "A classificação precisa conter 8 clubes."): return
    var first_player: Dictionary = data.squad[0]
    for attribute in ["pace", "shooting", "passing", "defending", "physical", "potential", "morale", "form", "injury_days", "contract_years", "salary", "preferred_foot"]:
        if not _expect(first_player.has(attribute), "Atleta precisa conter o atributo " + attribute): return
    if not _expect(data.player_overall(first_player) >= 1, "Overall posicional precisa ser calculado."): return
    if not _expect(data.payroll_per_week() > 0, "Folha salarial deve ser calculada."): return
    var legacy_player := {"name": "Atleta antigo", "position": "MEI", "rating": 60, "age": 21}
    data.squad.append(legacy_player)
    data._normalize_squad()
    if not _expect(data.squad.back().has("potential"), "Save antigo precisa receber campos novos na migração."): return
    data.squad.pop_back()

    data.apply_match_result(2, 1)
    print("SMOKE_TEST_FIRST_RESULT")
    if not _expect(data.played == 1, "A partida precisa entrar no histórico."): return
    if not _expect(data.wins == 1 and data.league_points == 3, "Vitória deve render 3 pontos."): return
    if not _expect(data.goals_for == 2 and data.goals_against == 1, "Gols precisam ser contabilizados."): return
    for team_row in data.league_table():
        if not _expect(int(team_row["played"]) == 1, "Cada clube deve disputar uma partida por rodada."): return

    data.balance = 500000
    data.refresh_market()
    if not _expect(data.market.size() == 5, "Mercado deve apresentar cinco jogadores."): return
    var recruit = data.market[0]
    if not _expect(data.sign_player(str(recruit["id"])), "Contratação válida deve funcionar."): return
    if not _expect(data.squad.size() == 12, "Elenco deve receber o jogador contratado."): return
    if not _expect(data.train_squad(), "Treinamento equilibrado deve funcionar com saldo suficiente."): return
    if not _expect(data.train_focus("technical"), "Treino técnico deve funcionar."): return
    if not _expect(data.train_focus("recovery"), "Treino de recuperação deve funcionar."): return
    if not _expect(not data.train_focus("invalid"), "Foco de treino inválido deve ser recusado."): return
    data.rest_squad()
    if not _expect(data.available_squad().size() == data.squad.size(), "Elenco sem lesões deve estar disponível."): return
    print("SMOKE_TEST_MARKET_TRAINING_OK")

    print("SMOKE_TEST_SEASON_LOOP_START")
    for i in range(13):
        data.apply_match_result(1, 1)
    print("SMOKE_TEST_SEASON_LOOP_DONE")
    if not _expect(data.season == 2, "Ao completar 14 jogos, a temporada deve avançar."): return
    if not _expect(data.matchday == 0 and data.played == 0, "A nova temporada deve reiniciar a campanha."): return
    if not _expect(data.schedule.size() == 56, "A nova temporada deve gerar o calendário completo."): return

    print("SMOKE_TEST_OK: liga, classificação, resultados, mercado, treino e virada de temporada.")
    data.free()
    quit(0)
