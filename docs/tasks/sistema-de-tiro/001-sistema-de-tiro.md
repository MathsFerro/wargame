# 001 - Sistema de tiro

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> Sistema de tiro

Linha do backlog:

> **Sistema de tiro:** tiro da pistola por Raycast, sem instanciar objetos, com cadência, pente limitado, recarga e reserva de munição sem limite; o client envia a intenção e o server valida e aplica o dano em jogadores, estruturas, terreno e blocos. Valores de dano, cadência e pente a definir. _(Dificuldade: Alta · Custo: M)_

Acréscimo do usuário:

> Utilize o modulo do SpringModule criado em outra tarefa para criar o recuo da arma ( no first person ), balanço suave da camera ( first e third person ), e adicione também o balanço suave da arma quando anda/pula/vira a camera no first person

### Objetivo

Entregar a primeira mecânica de combate do jogo: o jogador atira com a pistola no celular ou no PC e causa dano decidido pelo server, com uma arma na tela que reage ao tiro e ao movimento.

### Escopo

- Tiro por Raycast no server, sem criar objetos por disparo.
- Segurar o botão atira na cadência da arma.
- Pente, recarga automática e manual, reserva de munição sem limite.
- Dano em jogadores e bonecos com `Humanoid`, com bônus na cabeça.
- Câmera travada em 1ª pessoa.
- Arma provisória na 1ª pessoa: ViewModel simples de blocos, criado uma vez por código e fácil de trocar pelo modelo final.
- Recuo da arma a cada tiro, só visual.
- Balanço suave da arma ao andar, pular, aterrissar e virar a câmera.
- Balanço suave da câmera em 1ª pessoa.
- Recuo e balanços feitos com o `SpringModule` (feature Spring Module).
- UI provisória em inglês: botões de atirar e recarregar, mira, contador de munição e marcador de acerto.

### Fora de escopo

- Dano em estruturas, terreno e blocos: nesta entrega o tiro só para neles.
- Modelo final da arma, animações de equipar e recarregar, efeitos (clarão, traçante) e áudio.
- Arma visível para os outros jogadores.
- Compensação de latência.
- 3ª pessoa, inclusive o balanço de câmera nela (fica no item de câmera em terceira pessoa do backlog).
- Loadout, troca de itens, HUD completa, KillFeed, placar, times e modos de jogo.

### Regras e decisões

**Confirmadas com o usuário**

| Item | Valor |
| --- | --- |
| Dano no corpo | 25 |
| Dano na cabeça | 50 (2x) |
| Cadência | 4 tiros por segundo |
| Pente | 12 balas |
| Recarga | 1,5 s |
| Alcance | 300 studs |

- Segurar o botão atira continuamente.
- Não há fogo amigo.
- Ao acertar estruturas, terreno ou blocos, o tiro só para neles.
- A câmera fica travada em 1ª pessoa nesta entrega.
- A arma provisória aparece só na visão do próprio jogador.
- O recuo é só visual: a mira não sai do lugar.

**Definições técnicas (aprovadas com o plano)**

- Todo jogador nasce com a pistola ativa.
- Sem times, todos se acertam. Entre jogadores do mesmo `Team`, não há dano.
- A recarga começa sozinha quando o pente esvazia e também pode ser pedida manualmente. O pedido é ignorado com o pente cheio ou já recarregando.
- A morte cancela a recarga e o respawn volta com 12 balas. Se o botão continuar pressionado, o tiro volta depois da recarga.
- O client envia só a intenção, com origem e direção. O server faz o próprio Raycast, ignorando o atirador, e controla munição, recarga, cadência e dano.
- O server valida tipo, `NaN`, infinito, direção unitária, jogador vivo, munição, recarga e cadência.
- A origem do tiro pode estar a até 6 studs da cabeça, sem parede entre as duas.
- A cadência tem uma pequena tolerância para variação de rede, sem permitir média acima de 4 tiros por segundo.
- Acessórios dos personagens não bloqueiam o tiro, para um chapéu não anular o acerto na cabeça.
- O dano usa `TakeDamage`, portanto o `ForceField` protege.
- No PC, clique esquerdo atira e a tecla R recarrega.
- O disparo para ao soltar o dedo (mesmo fora do botão), ao morrer e quando o jogo perde o foco.
- O balanço da câmera usa `Humanoid.CameraOffset`, sem desviar a mira, e deve poder ser reaproveitado na 3ª pessoa.
- As molas usam `Manual = true`, são avançadas em um único passo de render depois da câmera e são destruídas na morte e no respawn.
- Forças, `Frequency`, `DampingRatio` e limites de recuo e balanço ficam em config. Os valores iniciais são definidos na implementação e ajustados no teste.
- Os métodos do service que respondem a um pedido retornam `{ Success, Message }`, com `Message` em inglês.

## Plano de execução

1. Criar a config da pistola, com os valores confirmados e as tolerâncias do server (`src/shared/WeaponConfig.luau`).
2. Declarar os `RemoteEvent` `FireWeapon`, `ReloadWeapon`, `AmmoChanged` e `HitConfirmed` em `ReplicatedStorage.Events` (`default.project.json`).
3. Criar o controle do pente, com gasto, recarga e cancelamento (`src/server/Weapon/Magazine.luau`).
4. Criar a resolução do acerto, com Raycast, cabeça, acessórios ignorados, fogo amigo e dano (`src/server/Weapon/ShotResolver.luau`).
5. Criar a regra da arma, com estado por jogador, cadência, validação da origem, respawn e limpeza na saída (`src/server/Weapon/WeaponService.luau`).
6. Criar a entrada dos Remotes, que valida os argumentos e delega ao service, e inicializar o service (`src/server/Weapon/WeaponController.server.luau`, `src/server/init.server.luau`).
7. Criar a comunicação e o controle no client: câmera travada em 1ª pessoa, entrada por segurar, envio de origem e direção e recarga (`src/client/Weapon/WeaponServiceClient.luau`, `src/client/Weapon/WeaponServiceClientController.client.luau`).
8. Criar a UI provisória com atirar, recarregar, mira, contador e marcador de acerto, sem cobrir o botão de pulo (`src/client/Weapon/WeaponHud.luau`).
9. Criar a config de recuo e balanço (`src/shared/ViewModelConfig.luau`).
10. Criar o ViewModel, que monta a arma provisória uma única vez e aplica o recuo a cada tiro e o balanço ao andar, pular, aterrissar e virar (`src/client/Weapon/ViewModel.luau`).
11. Criar o balanço suave da câmera (`src/client/Camera/CameraSway.luau`).
12. Completar o item de câmera em terceira pessoa com "com balanço suave da câmera, o mesmo da 1ª pessoa", se ainda não constar (`docs/backlog.md`).
13. Registrar os valores confirmados, a ausência de fogo amigo e o disparo ao segurar, se ainda não constarem (`docs/game-design.md`).

Os arquivos do Spring Module e `src/client/SpringTest.client.luau` não são alterados. Não há dados persistidos.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

Preparação no Studio (usuário):

- Reiniciar o `rojo serve` e reconectar, por causa da mudança no `default.project.json`.
- Criar um chão e uma parede no `Workspace`.
- Criar um boneco em Avatar > Rig Builder, ancorar o `HumanoidRootPart` e deixá-lo no `Workspace`.
- Usar Test > Start Server com 2 jogadores, o emulador de dispositivo e, por fim, um celular real.
- Para o fogo amigo, criar um time no serviço `Teams`.
- Esperar o `ForceField` de spawn acabar antes de testar dano em jogadores.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Segurar o botão mirando no corpo do boneco | 4 tiros por segundo; morre no 4º acerto |
| 2 | Tiro na cabeça | Acertar a cabeça, inclusive de um personagem com chapéu | Morre no 2º acerto |
| 3 | Obstáculo e alcance | Atirar através da parede, no chão e em um alvo além de 300 studs | Sem dano; parede e chão não mudam |
| 4 | Pente vazio | Segurar o botão até esvaziar | Recarrega em 1,5 s e volta a atirar |
| 5 | Recarga manual | Recarregar com o pente parcial e depois cheio | Parcial recarrega; cheio não faz nada |
| 6 | Morte na recarga | Morrer enquanto recarrega | Renasce com 12 balas, sem recarga pendente |
| 7 | Fogo amigo | Atirar em outro jogador sem time e depois no mesmo `Team` | Há dano no primeiro caso e não no segundo |
| 8 | Pedido inválido vindo do client | Na Command Bar do client, enviar tipo errado, `NaN`, origem distante e vários pedidos seguidos | Sem dano indevido, sem erro no server e sem exceder a cadência |
| 9 | Celular | Segurar atirar com um dedo e mirar com outro; arrastar para fora e soltar | Os dois funcionam e o tiro para ao soltar |
| 10 | PC | Segurar o clique e apertar R | Atira e recarrega |
| 11 | Recuo | Atirar um tiro e depois em sequência, mirando em um ponto fixo | A arma dá coice e volta suavemente; a mira não se desloca |
| 12 | Balanço | Andar, pular, aterrissar, virar a câmera e parar | A arma reage e a câmera balança de leve; ambas voltam ao repouso |
| 13 | FPS diferentes | Comparar recuo e balanço com FPS alto e baixo | Movimento equivalente |
| 14 | Respawn | Morrer várias vezes e repetir os cenários 11 e 12 | O movimento não se acumula e há uma única arma na tela |

## Critérios de aceite

- [ ] Segurar o botão atira a 4 tiros por segundo no celular e no PC.
- [ ] O dano é 25 no corpo e 50 na cabeça, calculado só pelo server.
- [ ] Parede, estruturas e terreno param o tiro sem sofrer alteração.
- [ ] Pente de 12, recarga de 1,5 s, reserva sem limite e contador funcionam corretamente.
- [ ] O respawn restaura o pente.
- [ ] Não há fogo amigo no mesmo time.
- [ ] Pedidos inválidos (tipo errado, `NaN`, origem distante, spam) não causam dano nem erro.
- [ ] Nenhum objeto é criado por disparo.
- [ ] A câmera fica em 1ª pessoa.
- [ ] A arma dá coice a cada tiro e volta suavemente, sem deslocar a mira.
- [ ] A arma balança ao andar, pular, aterrissar e virar, e a câmera balança de leve.
- [ ] O movimento é igual em FPS alto e baixo e não se acumula após o respawn.
- [ ] O movimento é confortável no celular (validação do usuário).

## Checklist

### Implementação

- [x] `WeaponConfig.luau`
- [x] Remotes em `default.project.json`
- [x] `Magazine.luau`
- [x] `ShotResolver.luau`
- [x] `WeaponService.luau`
- [x] `WeaponController.server.luau` e inicialização
- [x] `WeaponServiceClient.luau` e `WeaponServiceClientController.client.luau`
- [x] `WeaponHud.luau`
- [x] `ViewModelConfig.luau`
- [x] `ViewModel.luau` com recuo e balanço da arma
- [x] `CameraSway.luau`
- [x] Item de 3ª pessoa completado no `docs/backlog.md`
- [x] Decisões registradas no `docs/game-design.md`

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

**2026-12-24, só análise de código (sem Studio):** resultado `erro`, com 1 bug baixo. Os demais cenários estão implementados no código; o 9 (toque) não foi testado. Os testes no Studio ficam pendentes, a pedido do usuário.

Observações a conferir no Studio: toque muito rápido pode não atirar; botão de atirar pode ficar alto em celular pequeno.

## Bugs encontrados

- [x] BUG-1 (baixa): após um frame longo (atraso de 0,1 a 0,25 s), o client dispara cedo demais, o server recusa e a arma dá coice sem bala (`WeaponServiceClientController.client.luau`). Corrigido no código; sem reteste do QA e não testado no Studio.

## Pendências e observações

- Testes no Studio e validação do usuário adiados, a pedido do usuário; a task continua em andamento.
- A feature Spring Module ainda está em andamento, sem validação. Se a mola mudar, esta task é afetada.
- `docs/refs/ui-guide.md` não existe e não há referência de mira nem de munição: a UI é provisória.
- Elementos do `SpringTest.client.luau`, enquanto existir, podem aparecer na tela durante os testes.
- O dano em estruturas, terreno e blocos fica para o item "Sistema de destruição de blocos".
- Os botões Fire e Reload desceram para perto do canto inferior direito (`WeaponHud.luau`), para não ficarem sob o killfeed no celular; a posição precisa ser conferida no Studio.
