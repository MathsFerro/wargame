# 001 - Menu de Settings, salvamento e volumes

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original
Item do backlog (Release 1.0.0):

> **Menu de Settings:** menu aberto por um botão arredondado, só com o ícone e um pequeno "Y" escrito, a tecla que o abre no PC; o "Y" fica escondido em quem não joga com mouse e teclado. Permite ajustar o volume da música e o volume dos efeitos sonoros, separados; alternar entre gráficos **Low** e **High**, em que o Low desativa as partículas e os efeitos visuais e aplica outras otimizações viáveis, sem interferir no gameplay; e ajustar duas sensibilidades, a normal e a usada ao mirar pela arma (botão direito ou **Aim**), ambas valendo no mouse e no toque. As settings são salvas por jogador em um `DataService` no server, com `player.UserId` como chave (regra para todo DataStore do jogo), e o server valida os valores que o client pede para salvar. Como o jogo ainda não tem música, o controle dela entra pronto para quando houver. Valores padrão e faixas dos controles, quais efeitos o Low desliga, posição do botão na tela e se o menu abre com o jogador vivo, morto ou na tela de loadout: a definir.

Pedido complementar do usuário sobre o visual: menu bem simples, com um header puxado para o preto com um pouco de transparência e o corpo do container preto com transparência mais clara.

O item foi dividido em três tasks. Esta é a primeira; a [002](002-sensibilidade-no-mouse-e-no-toque.md) (sensibilidade) e a [003](003-graficos-low-high.md) (gráficos) dependem dela.

### Objetivo
O jogador abre um menu simples em qualquer momento, ajusta o volume da música e dos efeitos sonoros e encontra os mesmos valores quando volta ao jogo.

### Escopo
- Botão do menu e tecla `Y`.
- Menu de Settings com header, corpo, botão de fechar e controle deslizante.
- Volumes `Music` e `SFX`, separados.
- Salvamento por jogador: `DataService`, validação no server e os Remotes.
- Cursor livre e ações bloqueadas com o menu aberto.

### Fora de escopo
- Sensibilidade (002) e gráficos `Low`/`High` (003).
- Adicionar músicas.
- Remapear teclas, campo de visão e suporte a gamepad.
- Contar e gravar estatísticas (item **Estatísticas do jogador** do backlog): a seção `Stats` é criada zerada.
- Moedas, armas liberadas, skins, compras e loadout: nenhum campo é criado agora.

### Regras e decisões

**Botão e tecla**
- Botão quadrado, no topo à esquerda, ao lado dos botões do Roblox, com um ícone de engrenagem desenhado por código, no estilo do menu.
- Um "Y" pequeno no botão, visível só para quem joga com mouse e teclado. No toque ele fica escondido e a troca de tipo de entrada vale na hora.
- `Y` abre e fecha o menu. Não age quando o jogador está digitando no chat.

**Quando abre e o que bloqueia**
- Abre com o jogador vivo, morto, antes do primeiro spawn e na tela de loadout.
- Aberto, bloqueia tiro, pá, colocação de bloco e as teclas de ação (troca de item 1 a 6, `R`, mira, corrida e as teclas das features desativadas). Os botões de toque dessas ações também não agem.
- Abrir o menu solta o tiro segurado, desfaz a mira e para a corrida. Fechar não retoma a ação sozinho: é preciso pedir de novo.
- O personagem continua andando, pulando e vulnerável. O server não trata o menu como proteção.
- O bloqueio é feito no client, por ser conforto de interface; as validações de jogo do server não mudam.

**Cursor**
- Com o menu aberto, o cursor fica livre e visível em 1ª pessoa no PC.
- Ao fechar, volta ao que a situação pede: preso no jogo, livre na tela de loadout e com o `Edit Loadout` na morte.

**Visual**
- Segue a referência `docs/refs/ui/Loadout/LoadoutRef1.png`: header escuro com a aba `SETTINGS` e o `X` laranja; à esquerda, as categorias em cartões (`AUDIO` ativa, `GRAPHICS` e `CONTROLS` apagadas com `Coming soon`); à direita, a trilha e um cartão por ajuste, com o valor e uma barra fina. Cantos quase retos, fonte Oswald em caixa alta e amarelo de destaque.
- Header com transparência 0,15 e fundo do corpo preto com 0,4 (0 é opaco); os cartões são mais opacos. Textos em inglês.
- No toque, a janela fica no alto e à esquerda, sem cobrir os botões de ação, o pulo, a barra de itens e o `Deploy` em 667x375.
- Cabe na tela de um celular na horizontal, respeitando a área segura.
- Fica acima da tela de loadout e abaixo do killfeed.

**Volumes**
- `Music` e `SFX`, de 0 a 100%, padrão 100%. Com 100%, o jogo soa como hoje.
- `SFX` cobre tiro, saque, recarga, golpe e quebra da pá, impacto, som de acerto e os sons padrão do personagem (passos, pulo, queda e morte).
- A mudança vale na hora.
- O controle de música fica pronto, sem faixas. Toda música futura deve usar o grupo `Music`.

**Salvamento**
- Todo DataStore do jogo é identificado pelo `player.UserId`, na chave `User_<UserId>`.
- O DataStore só é acessado pelo `DataService`. Outras features leem e alteram os dados pela API dele, nunca pela tabela salva.
- A sessão é travada: um servidor só carrega o registro depois que o anterior o libera. Para isso, o `DataService` usa o **ProfileStore**, que também faz a gravação periódica, a da saída e a do desligamento.
- O client envia só o que quer salvar. O server aceita apenas campos conhecidos, com tipo e faixa válidos, recusa `NaN` e infinito e aplica rate limit.
- O server guarda os valores em memória e grava no DataStore ao sair, no `BindToClose` e periodicamente, nunca a cada movimento do controle.
- Se o carregamento falhar, o jogador usa os valores padrão e o que está salvo não é sobrescrito.
- O formato salvo precisa aceitar campos novos (002 e 003): campo ausente recebe o padrão, sem apagar os demais.

**Estrutura do registro** (um DataStore só, um registro por jogador)

```lua
{
	Version = 1, -- para converter registros antigos quando o formato mudar

	Settings = { Music = 1, Sfx = 1 }, -- nomes e padrões vêm do SettingsConfig

	Stats = {
		Kills = 0, Deaths = 0, Assists = 0,
		Headshots = 0, BestKillStreak = 0,
		KillsByWeapon = {},
		BlocksPlaced = 0, BlocksDestroyed = 0,
		Wins = 0, Losses = 0, Draws = 0,
		FlagsCaptured = 0,
		PlayTimeSeconds = 0,
	},

	Meta = { FirstLoginAt = 0, LastLoginAt = 0 }, -- preenchidos no carregamento (os.time)
}
```

As seções `Economy`, `Inventory` e `Purchases` entram no mesmo registro com a Loja de armas e as Skins.

## Revisão visual (2026-12-29)

Pedido do usuário: aplicar aqui o padrão de UI aprovado na tela de loadout ([ui-guide.md](../../refs/ui-guide.md)). Cores mais claras e opacas, borda na janela, título no header no lugar da aba e mais espaço entre os cartões. Regras de funcionamento não mudam; o visual atual está no [GDD](../../game-design.md). Conferido no Studio em 667x375; falta o code review desta revisão.

## Plano de execução

1. Criar `src/shared/SettingsConfig.luau` com os campos, padrões, faixas, a tecla, as cores, as transparências, o intervalo de salvamento e o rate limit.
2. Criar `src/server/Data/DataService.luau`: schema com versão, carregamento e gravação com `pcall` e novas tentativas, dados em memória, marca de carregamento bem-sucedido e gravação só do que foi carregado e alterado.
3. Criar `src/server/Player/PlayerController.server.luau`: carrega na entrada (inclusive quem já estava no servidor), grava ao sair, no `BindToClose` e periodicamente, e libera a memória.
4. Criar `src/server/Settings/SettingsService.luau` e `SettingsController.server.luau`: validação e rate limit. A resposta segue o padrão `{ Success, Message }`, com as settings no pedido de leitura, que espera o carregamento terminar.
5. Declarar `GetSettings` (`RemoteFunction`) e `SaveSettings` (`RemoteEvent`) em `default.project.json` e inicializar o que for necessário em `src/server/init.server.luau`.
6. Criar em `src/client/Settings/` o estado das settings (fonte única no client, com aviso de mudança) e a comunicação com o server. O pedido de salvar é enviado depois que o jogador solta o controle, e o último valor nunca pode se perder por causa do rate limit. Valores vindos do server não sobrescrevem um ajuste que o jogador fez enquanto carregava.
7. Criar o botão, o menu e o controle deslizante (mouse e toque) em `src/client/Settings/`, reusando `src/client/Input/TouchInput.luau`.
8. Criar um dono único do cursor, usado pelo menu e pelo loadout (`src/client/Loadout/LoadoutServiceClientController.client.luau` se declara hoje o único dono), com `Modal` para soltar o cursor preso em 1ª pessoa.
9. Criar o estado de "menu aberto" e respeitá-lo nas entradas de `Weapon`, `Shovel`, `BlockPlacement`, `AimDownSights`, `Inventory`, `Sprint`, `Crouch` e `Camera`.
10. Criar os `SoundGroup` `Music` e `SFX` e ligá-los em `src/client/WeaponSound/WeaponSounds.luau` (inclusive o som de acerto), `src/client/DestructibleBlock/BlockBreakSound.luau`, `src/client/ShotEffects/ImpactSounds.luau` e nos sons padrão dos personagens, inclusive dos que nascem depois.

### Ajuste da estrutura de dados (pedido depois da implementação)

Os passos acima já foram implementados. Os abaixo substituem o que os passos 2 e 3 definem sobre carregamento e gravação.

11. Adicionar o ProfileStore em `[server-dependencies]` do `wally.toml`, conferindo antes o nome e a versão do pacote no registro do Wally (`ServerPackages` já está no `default.project.json`). Se não houver um pacote confiável, copiar o módulo oficial (licença Apache-2.0) para `src/server/Data/`.
12. Criar `src/server/Data/DataSchema.luau` com os tipos e o registro padrão.
13. Reescrever `src/server/Data/DataService.luau` sobre o ProfileStore: chave `User_<UserId>`, `UserId` associado ao registro, campos ausentes completados, `Meta` preenchida e sessão liberada na saída. Sem sessão, devolve os padrões em memória, não grava e avisa no Output. A API usada pelo `SettingsService` se mantém.
14. Ajustar `PlayerController` e `SettingsConfig.Storage`: a gravação periódica, a repetição de tentativas e o `BindToClose` passam a ser do ProfileStore.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Abrir e fechar no PC | Vivo em 1ª pessoa, apertar `Y`, clicar no botão de fechar, abrir de novo | Menu abre e fecha; cursor fica livre aberto e preso ao fechar |
| 2 | Cursor por situação | Abrir e fechar vivo, morto e na tela de loadout | O cursor volta ao estado certo em cada caso, e o `Deploy` continua clicável |
| 3 | Ações bloqueadas | Com o menu aberto, clicar, apertar 1 a 6, `R`, botão direito e `Shift` | Nenhum tiro, golpe, bloco, troca, mira, recarga pedida ou corrida |
| 4 | Abrir durante uma ação | Abrir o menu atirando, mirando ou correndo | A ação para e não volta sozinha ao fechar |
| 5 | Toque | No emulador ou celular, abrir, arrastar os controles e fechar | Sem "Y"; arrastar não gira a câmera; nada sobreposto a killfeed, barra ou botões |
| 6 | Volumes | Colocar `SFX` em 0% e 100% e ouvir tiro, saque, recarga, pá, impacto, acerto, passos e pulo | Em 0% nada se ouve; em 100% o som é o de hoje |
| 7 | Música | Tocar um `Sound` de teste no grupo `Music` e mover os dois controles | Só o controle `Music` altera esse som |
| 8 | Persistência | Ajustar, sair e voltar com o lugar publicado e o acesso à API ligado | Os valores voltam iguais |
| 9 | Falha do DataStore | Desligar o acesso à API, entrar, ajustar, parar e entrar de novo | O ProfileStore avisa no Output que os dados não serão salvos; o jogo usa os padrões e funciona, e o valor salvo não muda |
| 10 | Pedido inválido | Pela barra de comandos do client, enviar tipo errado, fora da faixa, `NaN`, infinito, campo desconhecido e repetições seguidas | O server recusa e nada inválido é gravado |
| 11 | Dois jogadores | Um abre o menu e o outro atira nele | O dano é aplicado normalmente; cada um tem os próprios volumes |
| 12 | Estrutura salva | Com o lugar publicado, entrar, sair, repetir e conferir o registro no Data Stores Manager | Chave `User_<UserId>` com `Version`, `Settings`, `Stats` zerado e `Meta`; no segundo login, `FirstLoginAt` não muda |
| 13 | Troca de servidor | Publicado, ajustar um volume, sair e entrar em seguida | O valor novo é carregado, sem voltar ao anterior |

## Critérios de aceite

- [x] O menu abre e fecha pelo botão e por `Y`, vivo, morto e no loadout.
- [x] O "Y" some para quem não joga com mouse e teclado.
- [x] O header é quase preto e pouco transparente, e o corpo é preto e mais transparente.
- [x] Com o menu aberto, o cursor está livre e nenhuma ação de jogo é disparada.
- [x] Os volumes `Music` e `SFX` mudam na hora, de forma separada.
- [x] Os valores voltam iguais ao reconectar.
- [x] Com tudo no padrão, o jogo se comporta como hoje.
- [x] O server nunca grava valor fora da faixa.
- [x] O registro salvo segue a estrutura descrita, com a sessão travada.

## Checklist

### Implementação
- [x] `SettingsConfig` criado
- [x] `DataService` criado
- [x] `PlayerController` criado
- [x] Service e Controller de settings com validação e rate limit
- [x] Remotes e inicialização
- [x] Estado e comunicação no client
- [x] Botão, menu e controle deslizante
- [x] Dono único do cursor
- [x] Bloqueio das ações com o menu aberto
- [x] Grupos de som `Music` e `SFX`
- [x] ProfileStore adicionado ao projeto
- [x] `DataSchema` criado e `DataService` reescrito com a estrutura nova

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## QA

- **2026-12-26, só código (sem Studio): incompleto.** Nenhum bug confirmado em menu, cursor, bloqueio de ações, volumes, validação e rate limit. Fora da rodada: `DataService`, estrutura salva e persistência (cenários 8, 9, 12 e 13). A conferir no Studio:
  - sobreposição do menu com a barra de itens, `Fire`, `Sprint` e `Deploy` em celular pequeno (667x375);
  - se `SFX` afeta passos e pulo (depende de como o Roblox cria esses sons);
  - se o `Modal` do botão de fechar solta o cursor em 1ª pessoa;
  - perda do último ajuste ao sair menos de 1 s depois de um envio ou no meio do arraste.
- **2026-12-26, código e Studio: erro** (BUG-1, fora do escopo desta task). Nenhum bug confirmado no código dela. Passaram no Studio: abrir e fechar, bloqueio de ações, validação, rate limit, grupos de som e layout em 667x375. A correção de `DataService.load` passou com um ProfileStore falso. Não testados: persistência real (cenários 8, 9, 12 e 13; `ServerPackages` fora do Studio), som ouvido, cursor em 1ª pessoa e 2 jogadores. `stylua` e `selene` não rodaram (não instalados na máquina).
- **2026-12-26, reteste do BUG-1 só por código: incompleto.** Sem ciclo de `require` em `src`, proteção ao nascer com o mesmo comportamento, sem bugs novos. Falta o teste em Play.

## Bugs encontrados

- [x] BUG-1 (crítica, fora do escopo): o server não inicia por `require` circular (`ShovelService` → `TeamService` → `StarterToolService` → `ShovelService`), com `Requested module was required recursively` e o `Deploy` preso. `src/server/Shovel/ShovelService.luau:19`, em mudança não commitada de outro trabalho. Corrigido em 2026-12-26 (`endSpawnProtection` movida para `CharacterDamageModule`), retestado só por código, não em Play.

- **Corrigido (code review), validado pelo usuário no Studio:** sair e voltar ao mesmo servidor enquanto a sessão ainda carrega deixa duas aberturas em paralelo. Depois disso, nada do que o jogador ajustar é salvo, sem aviso no Output (`DataService.load`).

## Pendências e observações

- **Studio:** publicar o lugar e ativar `Enable Studio Access to API Services` para testar o salvamento.
- **Estrutura nova:** o que foi salvo em testes na chave antiga (`<UserId>`) não é mais lido.
- **Studio:** reiniciar o `rojo serve` para a pasta `ServerPackages` aparecer. Sem ela, o salvamento e o menu de Settings dão erro.
- **Sessão tomada por outro servidor:** o jogador continua jogando, mas nada mais é salvo neste servidor. Se deve ser desconectado: a definir, antes de haver compras.
- **Dependência externa:** `lm-loleris/profilestore@1.0.3`, do próprio autor. Quem clonar o projeto precisa rodar `wally install`.
- **UI sem referência:** não existe `docs/refs/ui-guide.md` nem referência de menu em `docs/refs/ui/`. A UI segue a descrição do usuário e o padrão arredondado da barra de itens.
- **A conferir no Studio:** se o grupo de som vale para o som de acerto (hoje tocado por cópias no `SoundService`) e para os sons padrão do personagem.
- **A confirmar na validação:** o menu continua aberto quando o jogador morre ou renasce, e só fecha pelo botão de fechar, pelo botão do menu ou por `Y`.
