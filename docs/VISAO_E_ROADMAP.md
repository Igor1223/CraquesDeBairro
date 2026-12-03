# Craques de Bairro — Visão de produto e plano de evolução

## Objetivo

Transformar Craques de Bairro em um jogo mobile de futebol completo, com identidade própria, foco em partidas realmente jogáveis, progressão de longo prazo e modo carreira offline robusto. A qualidade do jogo vem antes do tamanho do APK.

O projeto atual é uma base inicial em Godot 4.4.1: futebol 2D isométrico, partidas automatizadas 7v7, carreira local, liga de oito clubes, mercado e treinamento. Isso não deve ser apresentado como equivalente a um simulador completo. A evolução será incremental, testada e compatível com os saves existentes.

## Pilares do jogo

1. **Futebol jogável:** controle por toque, joystick virtual, passe curto/alto, enfiada, chute, corrida, troca de jogador, carrinho e pressão. Opção de assistência e controles personalizáveis.
2. **Partidas profundas:** 11 contra 11 como objetivo principal, regras completas, faltas, cartões, impedimento, laterais, escanteios, pênaltis, substituições, acréscimos, lesões, clima, gramado e estádios.
3. **Inteligência tática:** funções e instruções individuais, linhas compactas, largura, profundidade, pressão, contra-ataque, construção, bola parada e ajustes durante a partida.
4. **Carreira de clube:** calendário, ligas, copas, divisões, promoção/rebaixamento, reputação, finanças, folha salarial, contratos, objetivos da diretoria, torcida, instalações e histórico.
5. **Carreira de atleta:** criar jogador, escolher posição, treinar atributos, ganhar experiência, disputar vaga, receber propostas e desenvolver uma trajetória.
6. **Elenco vivo:** atributos individuais, pé dominante, altura, peso, potencial, idade, moral, forma, fadiga, condição física, lesões, suspensões, personalidade, química e evolução/regressão.
7. **Mercado completo:** olheiros, observação, propostas, empréstimos, renovações, salários, bônus, cláusulas, agentes livres, janela e negociação com clubes.
8. **Categorias de base:** peneiras, academia, jovens gerados, potencial, evolução por minutos e promoção ao profissional.
9. **Competições:** ligas nacionais fictícias, copas eliminatórias, supercopas, torneios regionais e competições internacionais. Nomes e escudos originais para evitar depender de licenças.
10. **Apresentação:** identidade visual consistente, animações, torcida, narração textual contextual, replays, comemorações, menus rápidos, acessibilidade e áudio configurável.
11. **Modos extras:** partida rápida, torneio personalizado, desafios semanais offline, treino livre, disputa de pênaltis e editor de clubes.
12. **Qualidade mobile:** interface adaptada a telas pequenas, desempenho em aparelhos intermediários, pausa/resumo ao alternar de app, salvamento seguro e opções gráficas.

## Escopo técnico

- Engine: Godot 4.4.1 inicialmente; avaliar atualização somente com testes de compatibilidade.
- Plataforma inicial: Android ARM64, orientação horizontal durante partidas e interface responsiva.
- Dados: recursos/arquivos de dados separados da lógica; saves versionados com migração e backup automático.
- Arquitetura: separar domínio de carreira, simulação de futebol, apresentação, interface, persistência e conteúdo.
- Simulação: lógica determinística quando possível, seed registrada para reproduzir bugs e testes de balanceamento.
- Arte: personagens e estádios originais; nenhum escudo, uniforme, nome ou imagem de atleta real sem licença.
- Offline como prioridade. Multiplayer e sincronização online ficam para uma fase posterior, pois exigem backend, segurança, matchmaking e manutenção.

## Plano de produção por fases

### Fase 0 — Fundação e segurança (em andamento)
- Manter o APK exportável em CI.
- Validar scripts e testes reais; não mascarar falhas de teste.
- Criar migração de save, backup e recuperação.
- Definir contratos de dados e arquitetura modular.

### Fase 1 — Carreira profunda
- Atributos individuais, potencial, forma, moral, fadiga e lesões.
- Escalação, banco, reservas, capitão e instruções.
- Treinos especializados e evolução gradual.
- Finanças, salários, contratos e objetivos.
- Base de jovens, olheiros e mercado com propostas.

### Fase 2 — Partida controlável
- Controles touch configuráveis e assistência.
- Passe, chute, corrida, troca de atleta e defesa manual.
- IA de posicionamento e tomada de decisão.
- Física de bola, colisões e goleiros.
- Regras essenciais e eventos da partida.

### Fase 3 — Futebol completo
- 11v11, substituições, faltas, cartões, impedimento e bolas paradas.
- Táticas coletivas e individuais.
- Animações, efeitos, torcida, áudio e estádios.
- Estatísticas detalhadas, replay e pós-jogo.

### Fase 4 — Mundo do futebol
- Múltiplas divisões, copas, calendário e temporadas.
- Promoção/rebaixamento e reputação.
- Competições regionais e internacionais.
- Carreira de atleta, desafios e editor.

### Fase 5 — Polimento e lançamento
- Balanceamento automatizado em milhares de temporadas simuladas.
- Testes em aparelhos reais de diferentes capacidades.
- Otimização de memória, bateria e tamanho.
- Acessibilidade, localização e privacidade.
- Build release assinada e processo de atualização.

## Critérios de qualidade

Uma funcionalidade só é considerada pronta quando:
- funciona no fluxo normal e em casos extremos;
- salva e carrega sem perder dados;
- tem feedback visual e tratamento de erro;
- possui teste automatizado quando a lógica permite;
- não quebra saves de versões anteriores;
- passa pela exportação Android;
- foi testada em aparelho real quando envolve toque, layout ou desempenho.

## Decisões de produto

- O modo principal será uma carreira de clube offline, com profundidade semelhante a um manager, mas com partidas controláveis.
- A identidade será futebol de bairro que cresce até o cenário nacional e internacional.
- Os atletas e clubes serão fictícios e gerados com atributos coerentes.
- Não haverá promessa de multiplayer, licenças oficiais ou gráficos 3D realistas antes de existir infraestrutura e conteúdo para sustentá-los.
- O projeto será desenvolvido em entregas testáveis; cada fase gera APK de teste e notas de versão.
