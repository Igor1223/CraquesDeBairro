# Craques de Bairro ⚽

Jogo mobile de futebol 2D com apresentação isométrica, partidas automáticas e modo carreira offline. Desenvolvido em Godot 4.4.1, com foco em Android e orientação horizontal.

## Base atual (versão 0.4.0)

- Menu principal e configurações de velocidade.
- Partidas automáticas 7 contra 7, com movimentação, passes, desarmes, finalizações, gols e cronômetro de 90 minutos em tempo acelerado.
- Placar, comentários de jogo, posse de bola, finalizações, pausa e velocidade 1x/2x.
- Modo carreira com campeonato de 8 clubes e 14 rodadas.
- Classificação com pontos, vitórias, empates, derrotas e saldo de gols.
- Elenco com posições, idade, avaliação, condicionamento e gols.
- Mercado de transferências, contratação, venda e limite de 18 atletas.
- Treinamento com custo e recuperação de condicionamento.
- Esquemas táticos selecionáveis e força do elenco influenciando a simulação.
- Nome do clube editável e progresso salvo localmente.
- Partida rápida separada da carreira.

## Executar no computador

1. Instale Godot 4.4.1.
2. Importe o arquivo project.godot.
3. Execute a cena principal.

## Android

O workflow **Android APK** valida os scripts, executa testes automáticos da carreira e tenta exportar o APK para aparelhos ARM64. A cada atualização da branch main, o GitHub Actions executa a compilação. O APK só será disponibilizado quando a etapa de exportação for concluída e o artefato for publicado.

## Testes automatizados

O teste em tests/smoke_test.gd verifica calendário e classificação de 8 clubes, pontuação e registro dos resultados, atualização da tabela por rodada, mercado, contratação e treinamento, encerramento de temporada e geração de novo calendário.

## Estado honesto do desenvolvimento

Esta é uma versão de desenvolvimento avançada, ainda não um jogo comercial final. O motor e os sistemas principais estão sendo construídos e precisam de testes reais em aparelhos Android. Ainda faltam arte final e animações profissionais, efeitos sonoros, mais profundidade tática, competições adicionais, balanceamento e uma rodada completa de testes de jogabilidade. Não há login, publicidade, analytics ou sincronização em nuvem; os dados ficam no dispositivo.

Todos os clubes e atletas são fictícios.


## Próxima geração — em desenvolvimento

A evolução está sendo feita na branch `next-gen-football`, sem substituir a versão estável. O plano completo está em [docs/VISAO_E_ROADMAP.md](docs/VISAO_E_ROADMAP.md).

Primeira entrega da reconstrução:
- Atributos individuais: velocidade, chute, passe, defesa e físico.
- Overall calculado conforme a posição do atleta.
- Potencial, moral, forma, pé dominante, salário, contrato e dias de lesão.
- Migração automática de atletas de saves antigos para o novo modelo.
- Treinamento especializado por foco e recuperação.
- Atributos, moral e lesões influenciam a seleção e o desempenho em campo.
- Testes de regressão obrigatórios no pipeline Android.

O objetivo final inclui partidas controláveis por toque, 11v11, regras completas, táticas avançadas, carreira de clube e atleta, base, mercado profundo, copas, divisões, estádios, áudio e modos extras. Esses recursos ainda não estão prontos; serão entregues em fases testadas.
