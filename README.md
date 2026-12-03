# Craques de Bairro ⚽

Jogo de futebol 2D com apresentação isométrica, partidas automáticas e gerenciamento de clube. Projeto Godot 4, orientado a Android em paisagem.

## Estado do projeto
Esta versão é uma **primeira versão jogável/MVP em desenvolvimento**, não um produto final. Inclui menu, partida automática, placar, cronômetro, pausa, aceleração, carreira local básica e dados fictícios. Ainda serão necessárias rodadas de testes e evolução da IA, regras, arte, áudio e conteúdo.

## Executar
1. Instale Godot 4.4.1 (ou versão 4.x compatível).
2. Importe `project.godot`.
3. Execute a cena principal com F6/F5.

## Android
O workflow GitHub Actions em `.github/workflows/android.yml` valida o projeto e tenta exportar APK. O artefato será publicado na execução do workflow quando a exportação Android estiver disponível. Para Google Play, será necessário configurar assinatura de release e exportar AAB; nunca coloque chaves privadas no repositório.

## Controles
As partidas são automáticas. O usuário pode pausar, retomar, acelerar e retornar ao menu.

## Privacidade e conteúdo
Não há login, publicidade, analytics ou coleta de dados nesta versão. O progresso da carreira é salvo localmente no dispositivo. Todos os nomes e clubes são fictícios.
