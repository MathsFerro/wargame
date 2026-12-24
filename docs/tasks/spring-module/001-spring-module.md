# 001 - Spring Module

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> Vamos implementar o Spring Module;
>
> Ele vai ser utilizado para algumas animações futuras;
>
> Deixe-o de forma genêrica, escalável e configurável para aplicarmos ele sempre que quisermos em algum coisa;
>
> Adicione ele na documentação do projeto também;

### Objetivo

Ter um módulo único de mola (um valor que persegue um alvo com inércia e, se configurado, ultrapassa e volta) para as animações futuras, sem que cada feature reescreva a matemática. Para o jogador, o ganho virá nas features que usarem o módulo, com animações mais fluidas.

### Escopo

- `src/shared/Modules/SpringModule.luau`: mola genérica e configurável, para `number`, `Vector2`, `Vector3`, `UDim2` e `Color3`.
- `src/shared/SpringConfig.luau`: preset padrão e limites de repouso.
- Atualização automática, com opção de avanço manual por `Step(deltaTime)`.
- Seção "Spring" em `docs/architecture.md`, com quando usar, a API e um exemplo.

### Fora de escopo

- Animações que vão usar o módulo (blocos, recuo, câmera, ViewModel, UI).
- `CFrame` e outros tipos além dos cinco listados.
- Remotes, lógica no server e replicação.
- `ObjectPoolModule`.
- Framework de testes.

### Regras e decisões

**Confirmadas com o usuário**

- Módulo próprio, sem dependência externa. `wally.toml` não muda.
- Atualização automática, com `Step(deltaTime)` manual disponível.
- Tipos da primeira versão: `number`, `Vector2`, `Vector3`, `UDim2` e `Color3`.

**Recomendação aprovada com o plano (não houve pergunta específica)**

- A configuração usa `Frequency` (rapidez, em Hz) e `DampingRatio` (menor que 1 balança; 1 ou mais não ultrapassa), com um preset padrão.

**Definições técnicas**

- O módulo usa `--!strict`, fica em `Shared/` e não depende de código do server nem do client. O uso previsto é visual, no client; o estado do jogo nunca depende da mola.
- Configuração: `{ Frequency: number?, DampingRatio: number?, Manual: boolean? }`. Campo omitido usa o preset padrão; `Manual` é `false` por padrão.
- O tipo do valor inicial define o tipo da mola. `SetTarget`, `Impulse` e `SetPosition` exigem o mesmo tipo.
- Geram erro com mensagem clara: tipo não suportado ou diferente do inicial; `Frequency` menor ou igual a zero; `DampingRatio` negativo; `NaN` ou `math.huge` em qualquer número ou componente; `deltaTime` negativo; `Step` em mola automática.
- `Step(0)` não altera nada.
- Ao ser criada, a mola está em repouso, com o alvo igual ao valor inicial e velocidade zero.
- `SetTarget` mantém a posição e a velocidade atuais.
- `Impulse` soma à velocidade atual e acorda a mola, sem mudar o alvo.
- `SetPosition` muda a posição e zera a velocidade, sem mudar o alvo. Se o valor for diferente do alvo, a mola volta a persegui-lo.
- `Configure` aceita `Frequency` e `DampingRatio`, mantém posição e velocidade e pode ser chamado durante o movimento. O modo (`Manual`) é definido só na criação.
- `Bind` guarda um único callback (um novo `Bind` substitui o anterior), chamado com a posição a cada vez que ela muda, nos modos automático e manual. Um erro no callback aparece no Output e não interrompe as outras molas.
- Todas as molas automáticas compartilham uma única conexão em `RunService.Heartbeat`, criada quando a primeira acorda e desconectada quando não há nenhuma em movimento.
- A mola entra em repouso quando a distância ao alvo e a velocidade de todos os componentes ficam abaixo dos limites do `SpringConfig`. Nesse momento, a posição fica exatamente no alvo, a velocidade zera e o callback recebe o valor final.
- `UDim2` anima os quatro componentes (escala e offset de X e Y). Em `Color3`, o valor entregue é limitado à faixa de 0 a 1.
- `Destroy` retira a mola da atualização e libera o callback. Pode ser chamado mais de uma vez; os demais métodos, depois dele, geram erro.
- Valores iniciais do preset (ajustáveis no `SpringConfig`): `Frequency = 4`, `DampingRatio = 0.5`, limites de repouso de `0.001` para posição e velocidade.

**API**

```lua
local spring = SpringModule.new(part.Size, { Frequency = 4, DampingRatio = 0.5 })

spring:Bind(function(value) part.Size = value end)
spring:SetTarget(goal)        -- persegue o alvo mantendo a velocidade
spring:Impulse(velocity)      -- empurrão (golpe, recuo)
spring:SetPosition(value)     -- salta para o valor e zera a velocidade
spring:Configure(config)
spring:GetPosition()
spring:IsAtRest()
spring:Step(deltaTime)        -- só com Manual = true
spring:Destroy()
```

## Plano de execução

1. Criar o preset padrão e os limites de repouso (`src/shared/SpringConfig.luau`).
2. Criar o núcleo com `number`: construtor, validação, solução analítica da mola amortecida (casos `DampingRatio` menor, igual e maior que 1), `SetTarget`, `Impulse`, `SetPosition`, `Configure`, `GetPosition`, `IsAtRest` e `Step` (`src/shared/Modules/SpringModule.luau`).
3. Adicionar `Vector2`, `Vector3`, `UDim2` e `Color3` por uma tabela de conversão entre o tipo e uma lista de componentes, para que um tipo novo seja só mais uma entrada (`src/shared/Modules/SpringModule.luau`).
4. Adicionar a atualização compartilhada, o repouso, `Bind` e `Destroy` (`src/shared/Modules/SpringModule.luau`). Se o módulo passar muito de 200 linhas, separar a matemática em outro módulo em `src/shared/Modules/`, terminado em `Module`.
5. Documentar em uma seção "Spring" (`docs/architecture.md`): quando usar, configuração, API, um exemplo e a obrigação de chamar `Destroy`.

Não há Remotes, dados persistidos nem validações no server. `default.project.json` não muda, porque `src/shared` é mapeada inteira.

## Plano de testes

Usar um LocalScript temporário (`src/client/SpringTest.client.luau`), que cria Parts e elementos de UI de teste por código e é removido antes do commit. Rodar também `rojo build -o wargame.rbxl`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Em Play, mover uma Part com uma mola `Vector3` e `DampingRatio = 0.5` | Ultrapassa o alvo, oscila e para exatamente nele |
| 2 | Sem ultrapassagem | Repetir com `DampingRatio` 1 e 2 | Chega ao alvo sem ultrapassar |
| 3 | Troca de alvo | Chamar `SetTarget` no meio do movimento | Muda de direção sem salto |
| 4 | Impulso e posição | Chamar `Impulse` e depois `SetPosition` em uma mola parada | A mola acorda, reage e volta ao alvo |
| 5 | Tipos | Animar `number`, `Vector2`, `Vector3`, `UDim2` e `Color3` (com cores nos extremos) | Todos animam; a cor não sai da faixa |
| 6 | Reconfiguração | Chamar `Configure` durante o movimento | O comportamento muda sem salto |
| 7 | `dt` grande | Em modo manual, chamar `Step(1)` e `Step(10)` | Valor finito, sem `NaN` e sem explodir |
| 8 | Passos diferentes | Avançar duas molas iguais por 1 segundo, uma com 30 e outra com 60 passos | Mesma posição final, salvo erro de ponto flutuante |
| 9 | Configuração inválida | Passar `Frequency = 0`, amortecimento negativo, `NaN`, tipo trocado e `Step` em mola automática | Erro com mensagem clara em cada caso |
| 10 | Erro no callback | Fazer o callback de uma mola lançar erro com outra em movimento | O erro aparece no Output e a outra continua |
| 11 | Repouso e limpeza | Deixar várias molas pararem e destruir outras em movimento, com um `print` temporário na conexão e desconexão | A conexão compartilhada é desligada; molas destruídas não chamam callback |

## Critérios de aceite

- [ ] Os cinco tipos funcionam sem ajuste por feature.
- [ ] `Frequency` e `DampingRatio` mudam o comportamento, inclusive durante a animação.
- [ ] Uma mola pode ser atualizada automaticamente ou por `Step(deltaTime)`.
- [ ] Molas em repouso ou destruídas não consomem atualização.
- [ ] O resultado é equivalente em 30 e 60 FPS.
- [ ] Entradas inválidas geram erro claro.
- [ ] `docs/architecture.md` explica o uso com exemplo.

## Checklist

### Implementação
- [x] `SpringConfig.luau` com preset padrão e limites de repouso
- [x] Núcleo do `SpringModule` com `number` e validação
- [x] Suporte a `Vector2`, `Vector3`, `UDim2` e `Color3`
- [x] Atualização compartilhada, repouso, `Bind` e `Destroy`
- [x] Seção "Spring" em `docs/architecture.md`

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Os valores do preset padrão são iniciais e devem ser ajustados no primeiro uso real.
- O LocalScript de teste não faz parte da entrega e foi apagado em 2026-12-24, a pedido do usuário.
- A animação de blocos com Spring, citada no backlog, é uma ideia ainda não refinada e não faz parte desta task.

## QA

- **Data:** 2026-12-24
- **Resultado:** incompleto (somente análise de código; sem execução em Luau nem no Studio).
- **Bugs:** nenhum encontrado.
- **Observações, fora do que a task exige:** valores finitos absurdos (perto de `1e308`) geram `NaN`; `Configure(nil)` dá o erro genérico do Luau; amortecimento muito alto mantém a mola ativa por muito tempo.
