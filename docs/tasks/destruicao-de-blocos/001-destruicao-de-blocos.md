# 001 - Sistema de destruição de blocos

- **Status:** Done
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> Sistema de destruição de blocos

Linha do backlog:

> **Sistema de destruição de blocos:** estruturas, terreno escavável e blocos das áreas permitidas têm vida e são danificados por picareta e tiros até quebrar; a cada golpe o bloco reage com uma animação com Spring e anima até o vermelho, voltando à cor original. Vida, dano e restauração dos blocos a definir. _(Dificuldade: Alta · Custo: G)_

Acréscimo do usuário:

> Deve utilizar o Spring Module para animação dos blocos a cada hit que levar da picareta;
>
> Deve ficar avermelhado e voltar a cor e tamanho normal apos um pequeno intervalo de tempo ( tempo do hit );
>
> Faça com que o objeto tenha um limite do Spring, para que não aconteça dele sumir ou ficar exagerado quando vários jogadores baterem nele ao mesmo tempo;

### Objetivo

Permitir que o jogador golpeie blocos das áreas permitidas até quebrá-los, com uma reação clara a cada golpe. É a base da escavação e, depois, das estruturas.

### Escopo

- Blocos destrutíveis com vida controlada pelo server.
- Picareta mínima (Tool), entregue ao nascer.
- Ponto de mira no centro da tela para escolher o bloco.
- Reação visual a cada golpe, com o `SpringModule`.
- API de dano no server, para o tiro e a construção reutilizarem.

### Fora de escopo

- Dano dos tiros em blocos.
- Construção e estruturas.
- Times e loadout.
- Roblox Terrain.
- Mudanças na câmera em 1ª pessoa e no ViewModel da pistola, além de guardar a arma enquanto a picareta está em uso.
- ViewModel próprio e animação da picareta.
- Barra de vida, sons e partículas.

### Regras e decisões

**Confirmadas com o usuário**

| Item | Valor |
| --- | --- |
| Tamanho do bloco | 4x4x4 studs |
| Vida do bloco | 75 |
| Dano por golpe | 25 (3 golpes) |
| Intervalo entre golpes | 0,5 s |
| Alcance | 8 studs |

- Picareta mínima (Tool), entregue ao nascer, usada com toque.
- Blocos destrutíveis são marcados com a tag `DestructibleBlock`. Há 5 blocos de teste lado a lado no centro do mapa, em `Workspace.TestBlocks` (`default.project.json`).
- Um único tipo de bloco nesta entrega.
- Bloco quebrado só volta no reinício da partida (por ora, reiniciar o Play).
- Mira no centro da tela: tocar golpeia o bloco sob o ponto.
- O vermelho se acumula: o bloco fica mais vermelho a cada golpe, sem chegar a um vermelho muito forte.

**Animação do golpe (exigência do usuário)**

- Obrigatoriamente com `src/shared/Modules/SpringModule.luau`, a cada golpe de picareta, visível para todos os jogadores.
- Estilo desenho animado e infantil: o bloco encolhe e quica de volta, com um quique de volta suave e pequeno. Ao fim do tempo do golpe (0,5 s, ajustável em `BlockConfig`), o tamanho original é restaurado com exatidão; o vermelho do dano permanece.
- **Limite da mola:** o tamanho fica sempre entre 75% e 104% do original, e o vermelho entre a cor original e 55% da cor de dano. Assim o bloco nunca some nem fica exagerado.
- **Golpes simultâneos:** cada bloco tem uma única mola. Um novo golpe reinicia a reação, sem somar força à anterior.
- A animação é só visual, no client. No server, a Part não muda de tamanho.

**Definições técnicas**

- A vida fica em um atributo da Part. O client reage à mudança desse atributo.
- O client envia só o bloco e o ponto atingido. O dano vem da config, no server.
- O server valida os tipos dos argumentos, a tag, o jogador vivo com a picareta equipada, o intervalo, o ponto sobre o bloco, a distância e a linha de visão a partir da cabeça.
- A validação do ponto tem uma pequena tolerância, porque o tamanho do bloco no client varia durante a reação.
- No golpe final, o bloco é destruído na hora, sem reação.

**Convivência com a pistola (confirmada pelo usuário)**

- A pistola já existe no código (feature Sistema de tiro): todo jogador nasce com ela, e o clique ou o botão `Fire` atira.
- Com a picareta equipada, a pistola fica guardada: sem ViewModel, sem os botões `Fire` e `Reload` e sem contador. O client ignora o gatilho e o server recusa o tiro.
- Ao desequipar a picareta, a pistola volta, com a munição que tinha.
- A troca é feita pela barra de itens padrão do Roblox.

## Plano de execução

1. Criar as configs de vida, dano, intervalo, alcance, cores, tempo do golpe e valores e limites da mola (`src/shared/BlockConfig.luau`, `src/shared/PickaxeConfig.luau`).
2. Declarar o `RemoteEvent` `PickaxeHit` em `ReplicatedStorage.Events`, sem alterar os Remotes existentes (`default.project.json`).
3. Criar a regra de dano, com `applyDamage(block, amount)`, vida em atributo e destruição ao chegar a 0 (`src/server/DestructibleBlock/DestructibleBlockService.luau`).
4. Criar a regra da picareta, que entrega a Tool a cada spawn e valida o golpe (`src/server/Pickaxe/PickaxeService.luau`), e a entrada do Remote (`src/server/Pickaxe/PickaxeController.server.luau`), como é feito na arma.
5. Inicializar os dois services (`src/server/init.server.luau`).
6. Criar o golpe no client: no `Tool.Activated`, Raycast a partir do centro da tela e envio do bloco e do ponto (`src/client/Pickaxe/`).
7. Guardar a pistola enquanto a picareta estiver equipada e manter a mira visível, reaproveitando o `+` do `WeaponHud` em vez de criar outro (`src/client/Weapon/WeaponServiceClientController.client.luau`, `src/client/Weapon/WeaponHud.luau`, `src/server/Weapon/WeaponService.luau`).
8. Criar a reação descrita em "Animação do golpe": guardar cor e tamanho originais antes do primeiro golpe, limitar os valores dentro do `Bind` e chamar `Destroy` na mola quando o bloco sumir (`src/client/DestructibleBlock/`).
9. Registrar as decisões de vida, dano, restauração e mira (`docs/game-design.md`).

Não há dados persistidos.

**Ação no Studio (usuário):** nenhuma para os blocos de teste, que vêm pelo `rojo serve`. Eles supõem o chão em `Y = 0`.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`. Reiniciar o `rojo serve` e reconectar, por causa da mudança no `default.project.json`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Equipar a picareta, mirar em um bloco e golpear 3 vezes | Encolhe e quica a cada golpe, ficando mais vermelho; o bloco some na hora no 3º |
| 2 | Volta ao original | Golpear uma vez e esperar o tempo do golpe | Tamanho exatamente igual ao original; continua com o vermelho do dano |
| 3 | Vários jogadores | Vários jogadores golpeiam o mesmo bloco ao mesmo tempo | Tamanho dentro dos limites; o bloco não some antes de a vida zerar e não fica deformado |
| 4 | Part sem tag | Golpear uma Part sem `DestructibleBlock` | Sem dano e sem reação |
| 5 | Pedido inválido vindo do client | Na Command Bar do client, enviar tipo errado, bloco fora do alcance ou atrás de outro e vários pedidos seguidos | Golpe recusado, sem erro no server e no máximo 1 golpe a cada 0,5 s |
| 6 | Respawn | Morrer e renascer | A picareta volta, sem duplicar |
| 7 | Replicação | Test > Start Server com 2 jogadores | Os dois veem a reação e a quebra |
| 8 | Celular | No emulador Mobile, equipar, mirar e tocar | O bloco sob o ponto é golpeado |
| 9 | Troca de item | Alternar entre pistola e picareta, inclusive segurando o gatilho | Só o item em uso age; a pistola volta com a mesma munição |

## Critérios de aceite

- [ ] 3 golpes quebram o bloco, com mola e mais vermelho a cada golpe.
- [ ] A animação usa o `SpringModule` e é vista por todos os jogadores.
- [ ] Depois do tempo do golpe, o tamanho é exatamente o original e a cor reflete o dano.
- [ ] Golpes simultâneos não fazem o bloco passar dos limites, sumir antes da hora ou ficar deformado.
- [ ] Parts sem a tag não sofrem dano.
- [ ] Golpe fora do alcance, atrás de outro bloco ou antes de 0,5 s é recusado.
- [ ] O dano é decidido só pelo server.
- [ ] A picareta volta após o respawn.
- [ ] No emulador Mobile, mirar e tocar funciona.
- [ ] A pistola continua funcionando quando a picareta não está equipada.
- [ ] Não há erros no Output.

## Checklist

### Implementação

- [x] `BlockConfig.luau` e `PickaxeConfig.luau`
- [x] Remote `PickaxeHit` em `default.project.json`
- [x] `DestructibleBlockService.luau`
- [x] `PickaxeService.luau` e `PickaxeController.server.luau`
- [x] Inicialização em `init.server.luau`
- [x] Golpe no client (`src/client/Pickaxe/`)
- [x] Pistola guardada e mira visível com a picareta
- [x] Reação do bloco (`src/client/DestructibleBlock/`)
- [x] Decisões registradas no `docs/game-design.md`

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- [x] **BUG-1 (baixa):** golpe legítimo pode ser recusado perto da divisa entre blocos encostados, em ângulo rasante, porque `getAimPoint` também recua o ponto no eixo da face (`src/server/Pickaxe/PickaxeService.luau`). Corrigido: o raio passa pelo ponto recebido, sem desviá-lo.

## Pendências e observações

- Encerrada em 2026-12-24 a pedido do usuário: a task 002 substituiu a picareta, e a validação no Studio foi feita nela. Os testes e critérios daqui não foram executados separadamente.
- Ajuste pedido pelo usuário: 3 golpes, vermelho acumulado e moderado, mola mais cartunesca. Depois: o bloco encolhe na mola e some na hora no último golpe. Sem code review do `code-reviewer` nesta alteração.
- A convivência entre pistola e picareta foi confirmada: a pistola fica guardada enquanto a picareta estiver equipada.
- Depende do `SpringModule` (feature Spring Module), ainda em andamento, sem validação no Studio.
- A feature Sistema de tiro está em andamento, sem testes confirmados no Studio, e esta task altera arquivos dela.
- O tiro continua apenas parando nos blocos. O dano dos tiros em blocos, previsto no backlog e no GDD, fica para uma task futura, usando `applyDamage`.
- `docs/refs/ui-guide.md` não existe: a UI da mira continua provisória.

## QA

**2026-12-24, só análise de código (sem Studio). Resultado: erro, com 1 bug baixo.** Os demais cenários conferem pela leitura do código; o toque no celular e a ausência de erros no Output dependem do Studio.

**Conferir no Studio:** vermelho forte muito curto (cerca de 0,09 s), golpe recusado por variação de rede e tremor ao golpear o bloco em que se está em cima.

**Reteste em 2026-12-24, só análise de código:** BUG-1 corrigido. Uma regressão baixa encontrada.

- [x] **BUG-2 (baixa):** golpe de um segundo jogador pode ser recusado enquanto o bloco está ampliado no client pela reação, porque `AimRayOvershoot` (0,1) não alcança a face real em ângulo inclinado. Corrigido: `AimRayOvershoot` passou para 0,5.

**Reteste do BUG-2 em 2026-12-24, só análise de código:** corrigido, sem bug novo. Resultado incompleto, por faltar o teste no Studio.
