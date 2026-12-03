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
    if not _expect(data.train_squad(), "Treinamento deve funcionar com saldo suficiente."): return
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
