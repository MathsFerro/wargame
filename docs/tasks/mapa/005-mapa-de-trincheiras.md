# 005 - Mapa de trincheiras

- **Status:** Done
- **Criada em:** 2026-12-29
- **Release:** 1.0.0

## Descrição

### Demanda original
"Vamos alterar o mapa atual que temos; vamos implementar sua ideia de mapa de trincheiras, escrita no ideias-mapa.md."

Substitui o morro com túnel da [004](004-morro-central-com-tunel.md).

### Regras e decisões (confirmadas pelo usuário)
- Monte central todo cavável, sem túnel pronto. Começou com 15 studs; a pedido do usuário passou a 33 e depois a 48, com cerca de 246 x 156, para dar mais espaço de escavação.
- Trincheiras de terra cavável, erguidas acima do chão.
- Altura mista: paredes de 6 studs com vãos de 3 para atirar.
- Montar direto no mapa atual; o mapa podia ser todo removido, mantendo as medidas.

### Escolhas iniciais, ajustáveis
- Três linhas por lado, a 84, 171 e 252 studs do centro; parede de trás com 3 studs.
- Passagens de 12 studs, desencontradas.
- Sacos de areia, ruínas e uma torre por lado como cobertura fixa.
- Árvores, tufos e flores anteriores mantidos onde não ficariam dentro da terra.
- Os `FlagMarker` das duas bases foram montados (não existiam no place).

### Ajustes pedidos depois
- Sem as áreas na cor do time; spawn mais ao fundo, numa faixa de terra não cavável de 300 x 20 (começou com 8).
- Construção liberada bem perto da bandeira: só a célula dela é protegida.
- Bandeira sobre um pedestal pequeno e mais elementos na cor do time no cenário.

- Pequenas imperfeições no terreno (morrinhos e declives) e caminhos com textura de terra. Os morrinhos ficam em `Workspace.Map.Bumps` (esferas com a tag `GroundBump`, tratadas pelo `SlopeModule`) e os caminhos em `Workspace.Map.Decoration.Paths`; o mapa anterior está em `ServerStorage.MapBackupBeforeBumps`. Sem buracos abaixo de `Y = 0`.

## Implementação
- [x] Terra e `Workspace.Map.Cover` montados no place; o mapa anterior está em `ServerStorage.MapBackupHill`
- [x] `BlockConfig.Mound.BlockCount` cobre a área jogável inteira
- [x] `DirtMoundService` ignora faixas fora de `Workspace.DirtMound` (cópias guardadas)
- [x] `docs/game-design.md` atualizado
- [x] `stylua`, `selene` e `rojo build`
- [x] Faixa de spawn, pedestais e `Workspace.Map.TeamDecor` montados no place; a versão anterior está em `ServerStorage.MapBackupTrenches`
- [ ] Place salvo e publicado pelo usuário

## Plano de testes
| # | Cenário | Resultado esperado |
| --- | --- | --- |
| 1 | Ir de uma base à outra por cima, por fora e pelas passagens | Nenhum ponto trava; o monte sobe pulando |
| 2 | Atirar pelos vãos das trincheiras em pé e agachado | Em pé atira; agachado fica coberto |
| 3 | Cavar e explodir trincheiras e o monte | Quebra em blocos de 3 studs e dá terra na pá |
| 4 | Pegar e capturar a bandeira | Funciona nas duas bases |
| 5 | Reiniciar a partida | A terra volta inteira |
| 6 | Jogar no emulador Mobile | Sem travamento |

## Critérios de aceite
- [ ] O mapa está como o usuário quer.
- [x] Os cenários do plano de testes passam.

## QA

- 2026-12-31, Studio (1 client, emulador 667x375): **passou**. De base a base a pé pelas passagens e por cima do monte, com o botão de pulo, sem travar; em pé atira pelo vão da trincheira, deitado fica coberto; pá dá 1 de terra por bloco na trincheira, granada abre a trincheira e o monte e não quebra a cobertura fixa; no fim da partida a terra voltou às 446 faixas; 49 quadros por segundo no emulador, com o Studio limitado a 2 núcleos. A captura da bandeira foi testada com 3 jogadores em `captura-a-bandeira/001` e `003`. Não medido em celular real.

## Bugs encontrados
- Nenhum.

## Pendências e observações
- Conferido no Studio: visual, subida do servidor sem avisos do mapa, bandeiras criadas e bonecos livres. Não testado: jogar com personagem.
- O mapa vive só no place, fora do git.
- `SlopeModule` e a tag `HillSlope` ficaram sem uso; remover quando o mapa for aprovado.
- `ImpactDirt` e `ImpactHard` não existem em `ReplicatedStorage.Sounds.Impacts` (anterior a esta task).
