# 002 - XP por arma (só salvamento)

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-31

## Descrição

### Demanda original
Pedido do usuário: "Nessa versão 1, ja deve ser salvo a exp referente a arma que eliminou outro jogador; Mas ainda não deve ser visivel para o player; Monte a estrutura".

Item do backlog (Release 1.0.0): "**XP por arma (só salvamento):** cada arma de fogo, primária ou secundária, passa a acumular XP própria a cada jogador que elimina, já salva desde esta versão, para que o progresso exista quando o **Nível de arma** chegar. Nada aparece para o jogador: sem tela, aviso, som ou número, e o valor não é enviado ao client. A XP vem dos pontos feitos com a arma (kill e bônus de headshot, 1 XP por ponto como valor inicial, em config) e vai para a arma usada na eliminação, inclusive a pega do chão; ela não muda a XP nem o nível do jogador. Pá, gadgets, arremessáveis e arame farpado ficam fora, assim como assistências e bonecos de teste. A estrutura é um campo novo no registro do `DataService`, com a XP total por arma (o nível será derivado dela, sem ser salvo), em que uma arma nova entra sozinha pelo catálogo. Os registros já salvos continuam valendo, a XP ganha enquanto os dados carregam é somada quando o registro chega, um registro que falhou ao carregar não é sobrescrito, e só o server conta. Se as kills por arma já salvas viram XP inicial: a definir. _(Dificuldade: Média · Custo: P)_"

**Depende de:** [001 - XP e Level](001-xp-e-level.md) (seção `Progress` e `ProgressionService`) e [estatisticas-do-jogador/001](../estatisticas-do-jogador/001-contagem-de-estatisticas.md) (aviso de cada kill), ambas já no código.

### Objetivo
Salvar desde a Release 1.0.0 a XP de cada arma de fogo, para o jogador já ter progresso quando o **Nível de arma** (Release 2.0.0) chegar. Por enquanto, ele não percebe nada.

### Escopo
- XP total por arma, salva no registro do jogador, a cada **jogador** eliminado por tiro.
- Todas as 21 armas de `WeaponConfig.Weapons` (13 primárias e 8 secundárias). Arma nova entra sozinha pelo catálogo.
- Conferência só no Output do Studio.

### Fora de escopo
- Nível de arma, curva de XP e attachments.
- Tela, aviso, som, Remote, atributo no `Player` e Profile.
- Qualquer mudança na XP ou no nível do jogador.
- Conversão das kills por arma já salvas.

### Regras e decisões

**Confirmadas pelo usuário (backlog, perguntas e plano aprovado)**
- Cada kill dá os pontos de `ScoreConfig` (50, mais 25 se o tiro final foi na cabeça) vezes `WeaponXpPerPoint` (valor inicial 1).
- A XP vai para a arma do tiro final, inclusive a pega do chão.
- Não contam: pá, granada, arame farpado, assistências e bonecos de teste.
- Todas as armas começam em 0: as kills já salvas em `KillsByWeapon` não viram XP.
- Só o server conta, e nada é enviado ao client. O nível não é salvo: será derivado da XP.

**Detalhamento**
- Registro antigo, sem o campo, começa vazio, com os outros dados intactos.
- A XP ganha durante o carregamento é somada quando o registro chega.
- Se o carregamento falhar ou a sessão for perdida, a contagem fica só em memória, e o registro salvo não é sobrescrito.
- Nas escopetas, cada jogador eliminado dá um só ganho, com a regra de headshot atual.
- A XP não zera no fim da partida.
- A chave salva é o `Id` da arma (o da M4A1 é `Rifle`). Mudar um `Id` perde o progresso daquela arma.

## Plano de execução

Sem service, módulo ou Remote novo.

1. Criar `WeaponXpPerPoint = 1`, separado do `XpPerPoint` do jogador (`src/shared/ProgressionConfig.luau`).
2. Criar `Progress.WeaponXp: { [string]: number }`, com padrão `{}`. Validar a tabela e cada valor em `isProgressReadable` (número, não negativo, finito) e somar por arma em `mergeProgress`. O `Reconcile` do ProfileStore preenche o campo nos registros antigos antes da validação, e `VERSION` não muda (`src/server/Data/DataSchema.luau`).
3. Criar `addWeaponXp(userId, weaponId, amount)`, no padrão de `addXp`, e uma leitura em cópia para o log (`src/server/Data/DataService.luau`).
4. Passar também o `weaponId` ao `KillObserver`, em `reportKill`. O outro observador, o `ScoreService`, ignora o argumento (`src/server/Stats/StatsService.luau`).
5. Observar as kills, seguir só se `WeaponConfig.Weapons[weaponId]` existir, calcular com `ScoreService.getKillPoints` e `WeaponXpPerPoint` e salvar com `addWeaponXp`, sem chamar `publish` (`src/server/Progression/ProgressionService.luau`).
6. Incluir a XP por arma no log de saída, só no Studio (`src/server/Player/PlayerController.server.luau`).
7. Registrar a regra na seção "XP e nível" (`docs/game-design.md`).
8. Rodar `stylua`, `selene src` e `rojo build`.

## Plano de testes

Usar o servidor local com 2 ou mais clients (3 para a assistência), porque bonecos não contam. O acesso à API de DataStore precisa estar ligado para testar a persistência. O valor aparece no Output do server quando o jogador sai.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Com uma conta sem XP de arma, eliminar com a MP5 uma vez no corpo e outra na cabeça, e sair | `MP5 = 125` no Output |
| 2 | Secundária e arma do chão | Eliminar com uma secundária e com uma primária pega do chão, e sair | XP em cada arma usada |
| 3 | O que não conta | Eliminar com pá, granada e arame farpado; dar uma assistência; eliminar um boneco de teste; sair | A XP das armas não muda |
| 4 | Vários projéteis | Eliminar um jogador com um tiro da M870 e sair | Um ganho só, na M870 |
| 5 | Persistência | Sair, voltar, eliminar de novo com a mesma arma e sair | O novo ganho se soma ao valor salvo |
| 6 | Registro antigo | Entrar com uma conta salva antes da mudança | Carrega sem aviso de formato inválido; XP, estatísticas, settings e Self-revives iguais; armas sem XP |
| 7 | Kill durante o carregamento | Atrasar temporariamente a abertura da sessão, eliminar antes do fim dela e sair | A XP é somada uma única vez ao registro salvo |
| 8 | Carregamento que falha | Forçar temporariamente a falha da abertura da sessão, eliminar e sair; desfazer e entrar de novo | O jogo segue, e o registro salvo não muda |
| 9 | Nada visível | Eliminar um jogador olhando a tela, o Scoreboard e o Profile | XP do jogador, widget, Scoreboard e Profile como antes, sem nada sobre a XP da arma |

## Critérios de aceite

- [ ] Cada kill por arma de fogo soma uma vez, na arma certa, com o bônus de headshot.
- [ ] Pá, granada, arame farpado, assistência e boneco de teste não somam.
- [ ] O valor persiste entre sessões, e registros antigos carregam sem perda.
- [ ] Um registro que falhou ao carregar não é sobrescrito.
- [ ] Nada é enviado ao client nem muda para o jogador.
- [ ] Uma arma nova no catálogo acumula XP sem mudança no código de XP.

## Checklist

### Implementação
- [x] 1. `WeaponXpPerPoint` no `ProgressionConfig`
- [x] 2. `Progress.WeaponXp` no `DataSchema`
- [x] 3. Gravação e leitura no `DataService`
- [x] 4. `weaponId` no `KillObserver`
- [x] 5. Regra no `ProgressionService`
- [x] 6. Log no Studio
- [x] 7. GDD atualizado
- [x] 8. `stylua`, `selene src` e `rojo build`

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- **2027-01-01, código e Studio:** **passou, sem bugs**. Com 3 jogadores, o rifle foi de 50 a 125 com uma kill no corpo e outra na cabeça, e a assistência não somou. Falta: persistência com dados reais, registro antigo e falha de carregamento (o teste usou um perfil simulado). `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- [001 - XP e Level](001-xp-e-level.md) ainda está em Test Pending (studio). Não impede esta task, mas convém testar as duas juntas, porque ambas usam a seção `Progress`.
- Sem o acesso à API de DataStore, o ProfileStore usa dados simulados no Studio, que não servem para validar os cenários 5 e 6.
- Os atrasos e falhas forçados nos cenários 7 e 8 são temporários e devem sair antes da entrega.
- O log `[WeaponXp]` mostra o que está em memória, mesmo sem sessão de dados. No cenário 8, a prova é entrar de novo, sem a falha forçada, e ver o valor antigo igual.
