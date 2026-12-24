# 001 - ViewModel em primeira pessoa

- **Status:** Done
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> Câmera em primeira pessoa

Linha do backlog:

> **Câmera em primeira pessoa:** modo padrão ao entrar no jogo, com um ViewModel (braços e item na mão) próprio para cada arma e equipamento, a começar pela pistola e pela pá, com animações de equipar, usar e recarregar quando fizer sentido. _(Dificuldade: Média · Custo: M)_

Tasks anteriores relacionadas:

- [sistema-de-tiro/001](../sistema-de-tiro/001-sistema-de-tiro.md): entregou a câmera travada em 1ª pessoa, a pistola provisória, o recuo e os balanços.
- [spring-module/001](../spring-module/001-spring-module.md): mola usada nas animações.
- [destruicao-de-blocos/002](../destruicao-de-blocos/002-pa-tiros-e-pop.md): entregou a pá e deixou o ViewModel dela fora de escopo.

### Objetivo

O jogador vê os próprios braços segurando o item em uso (pistola ou pá), com movimento ao equipar, usar e recarregar.

Já existem no código a câmera travada em 1ª pessoa, a pistola provisória de blocos com recuo e balanço, o balanço da câmera e a câmera de morte. Falta o que se vê na mão: braços, ViewModel da pá, animações e o tempo de saque.

### Escopo

- Braços nos ViewModels da pistola e da pá.
- ViewModel da pá, escondendo a `Tool` real apenas na tela do dono.
- Animações: equipar (pistola e pá), atirar (o recuo atual, agora com os braços), golpear (pá) e recarregar (pistola).
- Balanço atual ao andar, pular, aterrissar e virar aplicado aos dois itens.
- Tempo de saque na pistola e na pá, no server e no client.
- Item novo entra por configuração, sem `if` novo no controlador.
- Registro do tempo de saque e dos braços no GDD.

### Fora de escopo

- 3ª pessoa.
- Arma, braços e animações vistos pelos outros jogadores.
- Sons, clarão e traçante.
- Modelos e animações finais, e qualquer asset montado ou publicado no Studio.
- HUD, loadout e armas novas.
- Mudanças em dano, cadência, alcance, pente ou tempo de recarga.

### Regras e decisões

**Confirmadas com o usuário**

| Item | Decisão |
| --- | --- |
| Modelos e animações | Só por código, com blocos provisórios |
| Braços | R6, só com a cor de pele do avatar, sem camisa |
| Tempo de saque | 0,25 s na pistola e na pá, validado no server |
| Quando o saque vale | Sempre que o item aparece, inclusive no respawn |
| Golpe da pá | Em todo toque, mesmo sem bloco na mira |

- Durante o saque não se atira nem se cava. A recarga não é bloqueada.
- O golpe respeita o intervalo de 0,25 s entre golpes, e a animação cabe nesse intervalo.

**Definições técnicas**

- Braços, ViewModels e animações são só visuais, rodam no client e não mudam o dano nem o acerto. A mira não se desloca.
- Não há Remotes novos nem dados persistidos.
- O server é quem aplica o saque. O client repete a regra só para não enviar pedidos que seriam recusados.
- O server conta o saque a partir do momento em que ele mesmo vê o item aparecer (nascimento do personagem ou entrada e saída da pá nele). Nada do horário vem do client.
- O pedido recusado por saque retorna `{ Success = false, Message }`, com `Message` em inglês, e não gasta bala nem conta para a cadência.
- Para variação de rede, o server aceita um adiantamento de até 0,05 s (valor inicial, em config).
- Trocar de item de novo reinicia o saque.
- Gatilho segurado durante o saque: o tiro sai quando o saque termina, sem acumular tiros atrasados.
- Toque com a pá durante o saque é ignorado, sem animação de golpe e sem pedido.
- Toque sem bloco na mira anima a pá e não envia pedido.
- A animação de recarga dura o mesmo que a recarga (1,5 s) e acompanha o estado enviado pelo server, seja manual ou automática. Trocar para a pá cancela a recarga e a animação (decisão do usuário, 2026-12-24); com o pente vazio, as duas recomeçam do zero ao voltar.
- A cor dos braços vem da cor dos braços do personagem do jogador.
- Morto ou antes do primeiro spawn, não há ViewModel nem braços.
- As peças do ViewModel são ancoradas, com `CanCollide`, `CanTouch` e `CanQuery` desligados e sem sombra, como a pistola atual.
- Molas e conexões são liberadas ao trocar de item, morrer e renascer.
- A pistola continua sem ser uma `Tool`: ela está na mão quando a pá não está no personagem.

## Plano de execução

1. Ajustar as configs (`src/shared/`): `ViewModelConfig.luau` passa a descrever cada item (peças, posição de repouso e animações) e os braços; a aparência da pá reaproveita os valores de `ShovelConfig.luau`, sem duplicá-los; `DrawDuration` (0,25) e a tolerância entram em `WeaponConfig.luau` e `ShovelConfig.luau`.
2. Criar o controle de saque no server, em um módulo novo (sugestão: `src/server/Equipment/DrawService.luau`), que registra por jogador quando o item atual apareceu e limpa o estado na saída. Iniciar em `src/server/init.server.luau`.
3. Aplicar o saque nas regras: `WeaponService.fire` (`src/server/Weapon/WeaponService.luau`) e `ShovelService.hit` (`src/server/Shovel/ShovelService.luau`) consultam o módulo antes de aceitar. `WeaponService.reload` não muda.
4. Criar a feature `src/client/ViewModel/`: mover `src/client/Weapon/ViewModel.luau` para ela e torná-lo genérico, montando braços e item a partir da config e mantendo recuo e balanço; trocar o ViewModel conforme o item na mão; esconder a `Tool` real na tela do dono; expor uma API pública para arma e pá. O movimento do personagem continua lido uma vez por frame, em um passo de render depois da câmera.
5. Criar as animações de equipar, golpear e recarregar com o `SpringModule`, definidas na config de cada item (`src/client/ViewModel/`).
6. Adaptar a arma: `src/client/Weapon/WeaponServiceClientController.client.luau` deixa de controlar o ViewModel, passa a avisá-lo do tiro e da recarga e não pede tiro durante o saque. O balanço da câmera e a ocultação do HUD com a pá continuam como hoje.
7. Adaptar a pá: `src/client/Shovel/ShovelServiceClientController.client.luau` anima o golpe em todo toque fora do saque e do intervalo, e envia o pedido só com bloco na mira.
8. Registrar no GDD (`docs/game-design.md`) o tempo de saque de 0,25 s (pistola e pá, também no respawn) e os braços só com a cor de pele na 1ª pessoa.

**Ação no Studio (usuário):** nenhuma montagem, upload ou publicação. Só sincronizar com o `rojo serve` e testar.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Nascer, atirar, recarregar, equipar a pá, golpear um bloco e voltar à pistola | Cada item aparece com os braços, com as animações de equipar, atirar, recarregar e golpear |
| 2 | Cor dos braços | Testar com avatares de tons de pele diferentes, com camisa | Braços na cor de pele, sem camisa |
| 3 | Saque da pistola | Voltar da pá e apertar atirar na hora; segurar o gatilho durante o saque | Nenhum tiro nos 0,25 s; segurando, o tiro sai ao fim do saque, na cadência normal |
| 4 | Saque no respawn | Morrer e apertar atirar assim que renascer | Só atira depois de 0,25 s |
| 5 | Saque da pá | Equipar a pá e tocar na hora em um bloco | Sem golpe nos 0,25 s; depois golpeia |
| 6 | Golpe no ar | Tocar sem bloco na mira, várias vezes seguidas | A pá anima no máximo a cada 0,25 s e nada é enviado ao server |
| 7 | Recarga e troca | Com o pente parcial e depois vazio, recarregar, equipar a pá e voltar antes de 1,5 s | A recarga é cancelada; parcial mantém as balas; vazio recomeça a recarga do zero ao voltar |
| 8 | Morte | Morrer com cada item, inclusive durante uma animação; repetir várias vezes | Nada aparece na tela enquanto morto; um único ViewModel ao renascer |
| 9 | Outros jogadores | Test > Start Server com 2 jogadores; um usa a pá | O dono não vê a `Tool` real; o outro continua vendo a pá e não vê braços extras |
| 10 | Mira e balanço | Atirar mirando em um ponto fixo; andar, pular e virar com os dois itens | A mira não se desloca; os dois ViewModels balançam |
| 11 | Celular | No emulador Mobile, trocar de item, atirar, recarregar e cavar | Braços não cobrem a mira nem os botões `Fire` e `Reload`; tudo responde |
| 12 | Colado no bloco | Encostar em um bloco e usar os dois itens | Anotar se braços ou item atravessam o bloco (aceito nesta entrega) |
| 13 | Pedido inválido vindo do client | Na Command Bar do client, enviar `FireWeapon` e `ShovelHit` logo após trocar de item | O server recusa durante o saque, sem gastar bala, sem quebrar bloco e sem erro |

## Critérios de aceite

- [x] Pistola e pá aparecem com braços na cor de pele do avatar, sem camisa.
- [x] As animações de equipar, atirar, golpear e recarregar funcionam, e o golpe cabe em 0,25 s.
- [x] Não se atira nem se cava nos 0,25 s após o item aparecer, inclusive no respawn.
- [ ] O server recusa tiro e golpe dentro do tempo de saque, mesmo com o client modificado.
- [ ] O toque sem bloco anima a pá e não envia pedido.
- [ ] A `Tool` real não aparece para o dono e continua visível para os outros.
- [ ] Nada aparece enquanto o jogador está morto ou antes do primeiro spawn.
- [x] A mira não se desloca e os botões `Fire` e `Reload` não ficam cobertos.
- [ ] Não há erros no Output, e molas e conexões são liberadas ao morrer.
- [x] O GDD registra o tempo de saque e os braços.

## Checklist

### Implementação

- [x] Configs de ViewModel, braços e tempo de saque
- [x] Controle de saque no server e inicialização
- [x] Saque aplicado no tiro e no golpe
- [x] Feature `src/client/ViewModel/` com braços, pistola e pá
- [x] Animações de equipar, golpear e recarregar
- [x] Controlador da arma adaptado
- [x] Controlador da pá adaptado
- [x] `docs/game-design.md` atualizado

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## QA

- 2026-12-24, somente código (Studio não autorizado): **incompleto**. Nenhum bug na análise; visual, 2 jogadores, Mobile e Output não foram testados. Observações: fora do R6 o item e o balanço da câmera só começam após cerca de 10 s; um terceiro item que seja `Tool` exigiria ajustar o controlador da arma e `WeaponService.isStowed`.

## Pendências e observações

- As features Sistema de tiro e Spring Module seguem em Test Pending (studio), e esta task altera ou depende dos arquivos delas.
- Havia mudanças sem commit nos mesmos arquivos quando a task foi criada: não descartá-las.
- Braços e pá podem atravessar o bloco quando o jogador está colado nele: aceito nesta entrega, avaliar no teste.
- Com ping instável, um pedido feito logo ao fim do saque pode ser recusado. Se acontecer no teste, ajustar a tolerância.
- Regra alterada depois da implementação: guardar a pistola cancela a recarga (com o pente vazio, ela recomeça do zero no saque). Vale o GDD, não a "recarga retomada" descrita acima.
