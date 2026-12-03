extends SceneTree

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    randomize()
    var data_script = load("res://scripts/game_data.gd")
    var data = data_script.new()
    data._create_default_squad()
    data._create_schedule()

    assert(data.schedule.size() == 56, "A liga precisa ter 56 jogos.")
    assert(data.current_fixture().size() > 0, "O próximo jogo do clube precisa existir.")
    assert(data.league_table().size() == 8, "A classificação precisa conter 8 clubes.")

    data.apply_match_result(2, 1)
    assert(data.played == 1, "A partida precisa entrar no histórico.")
    assert(data.wins == 1 and data.league_points == 3, "Vitória deve render 3 pontos.")
    assert(data.goals_for == 2 and data.goals_against == 1, "Gols precisam ser contabilizados.")
    for team_row in data.league_table():
        assert(int(team_row["played"]) == 1, "Cada clube deve disputar uma partida por rodada.")

    data.balance = 500000
    data.refresh_market()
    assert(data.market.size() == 5, "Mercado deve apresentar cinco jogadores.")
    var recruit = data.market[0]
    assert(data.sign_player(str(recruit["id"])), "Contratação válida deve funcionar.")
    assert(data.squad.size() == 12, "Elenco deve receber o jogador contratado.")

    assert(data.train_squad(), "Treinamento deve funcionar com saldo suficiente.")
    assert(data.squad.size() == 12, "Treinamento não pode alterar o tamanho do elenco.")

    for i in range(13):
        data.apply_match_result(1, 1)
    assert(data.season == 2, "Ao completar 14 jogos, a temporada deve avançar.")
    assert(data.matchday == 0 and data.played == 0, "A nova temporada deve reiniciar a campanha.")
    assert(data.schedule.size() == 56, "A nova temporada deve gerar o calendário completo.")

    print("SMOKE_TEST_OK: liga, classificação, resultados, mercado, treino e virada de temporada.")
    data.free()
    quit(0)
