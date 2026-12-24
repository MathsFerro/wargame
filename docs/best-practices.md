# Boas práticas de código

Complementa o [architecture.md](architecture.md): lá fica **onde** cada coisa vai, aqui fica **como** escrever.

Quando dois princípios entrarem em conflito, a prioridade é:

1. Segurança
2. Correção
3. Legibilidade e manutenção
4. Otimização (sobe de prioridade em caminhos comprovadamente críticos)

## Código simples e legível

- Escreva a solução mais simples que resolve o problema atual. Não crie abstrações para necessidades hipotéticas.
- O código deve ser entendido sem precisar de explicação. Se precisa de um comentário para dizer **o que** faz, melhore os nomes ou extraia uma função.
- Comentários explicam o **porquê**: decisões, limitações e contornos.
- Use `--!strict` e anote os tipos de parâmetros, retornos e tabelas compartilhadas.
- Formate com StyLua e não deixe avisos do Selene.

## Clean Code

- Nomes revelam a intenção: `remainingAmmo` em vez de `ra`, `isAlive` em vez de `flag`.
- Booleanos começam com `is`, `has` ou `can`. Funções começam com verbo (`applyDamage`, `findSpawn`).
- Funções pequenas, com uma única tarefa e poucos parâmetros. A partir de 4, passe uma tabela tipada.
- Sem números ou strings mágicas: use constantes e enums em `Shared/`.
- Não duplique regra de negócio (DRY). Trechos apenas parecidos não precisam virar abstração.
- Não deixe código morto ou comentado.
- Não esconda erros: todo `pcall` deve tratar ou registrar a falha.

## Early Return

Trate os casos inválidos primeiro e saia. O caminho principal fica sem aninhamento.

```lua
-- Evite
local function heal(player: Player, amount: number)
	local character = player.Character
	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			if humanoid.Health > 0 then
				humanoid.Health += amount
			end
		end
	end
end

-- Prefira
local function heal(player: Player, amount: number)
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end

	humanoid.Health += amount
end
```

## SOLID

| Princípio | Na prática |
| --- | --- |
| **S**: responsabilidade única | Cada módulo tem um motivo para mudar. `ShopService` vende; quem persiste é o `DataService`. |
| **O**: aberto/fechado | Uma nova arma ou item entra como configuração ou novo módulo, sem uma cadeia crescente de `if`/`elseif`. |
| **L**: substituição de Liskov | Toda implementação de um mesmo contrato funciona onde o contrato é esperado, sem checagens especiais por tipo. |
| **I**: segregação de interfaces | Exponha só o que o consumidor usa. Prefira tipos pequenos a um módulo que faz tudo. |
| **D**: inversão de dependência | A regra de negócio recebe suas dependências (parâmetro ou construtor) quando isso permitir trocá-las ou testá-las. |

## Clean Architecture

As dependências apontam para dentro, na direção das regras do jogo.

| Camada | No projeto | Responsabilidade |
| --- | --- | --- |
| Entrada | `Controller` | Recebe eventos, valida e delega. Sem regra de negócio. |
| Regra de negócio | `Service` e classes da feature | Decide o que acontece no jogo. Não conhece UI nem Remotes. |
| Infraestrutura | `DataService`, APIs do Roblox | DataStore, Marketplace e outros serviços externos. |

- Uma feature usa a outra pela API pública do service, nunca mexendo no estado interno.
- Evite dependências circulares. Se surgirem, a responsabilidade está no módulo errado.
- `Shared/` não depende de código do server nem do client.

## Object Calisthenics

São exercícios de design, adaptados ao Luau. Trate como guia: quebre uma regra quando seguir deixaria o código pior.

1. **Um nível de indentação por função.** Extraia funções.
2. **Evite `else`.** Use early return ou tabelas de consulta.
3. **Dê tipo aos primitivos com significado** (`type ItemId = string`), e crie um objeto quando houver regra associada.
4. **Coleções com comportamento têm módulo próprio** (`Inventory`, em vez de uma tabela manipulada em vários lugares).
5. **Evite cadeias longas de acesso** (`a.b.c.d`). Peça ao objeto que faça a ação. Caminhos de instâncias ficam em uma variável local.
6. **Não abrevie nomes.**
7. **Mantenha funções e módulos pequenos.** Como referência, até ~30 linhas por função e ~200 por módulo.
8. **Poucos campos por classe.** Muitos campos indicam mais de uma responsabilidade.
9. **Diga, não pergunte.** Prefira `wallet:spend(price)` a ler o saldo, calcular e gravar de fora.

## Nunca confiar no client

O client pode ser modificado por um exploiter. Tudo que chega dele é apenas um **pedido**.

- O client envia a **intenção** ("quero comprar o item X"), nunca o resultado (preço, dano, saldo, recompensa).
- O server é a fonte da verdade e calcula tudo a partir dos próprios dados.
- Valide tipo, range e valores especiais (`NaN`, `math.huge`, fracionários onde se espera inteiro).
- Em argumentos `Instance`, confira a classe e se está onde deveria (`IsA`, `IsDescendantOf`).
- Verifique o contexto: o player está vivo, perto o suficiente, é dono do item, o cooldown terminou?
- Aplique rate limit em ações repetíveis.
- Atenção a yields: entre checar o saldo e debitar não pode haver chamada que pause a thread, senão dois pedidos passam pela mesma checagem.
- Segredos e regras sensíveis ficam no server, nunca em `ReplicatedStorage`.
- Não use `RemoteFunction:InvokeClient`: o client pode nunca responder.

```lua
-- Evite: o client decide o preço
buyItemRemote.OnServerEvent:Connect(function(player, itemId, price)
	ShopService.buy(player, itemId, price)
end)

-- Prefira: o client só pede, o server valida e decide
buyItemRemote.OnServerEvent:Connect(function(player: Player, itemId: unknown)
	if typeof(itemId) ~= "string" then
		return
	end

	if not rateLimiter:allow(player) then
		return
	end

	-- O service confere se o item existe, busca o preço e valida o saldo
	ShopService.buy(player, itemId)
end)
```

## Otimização

- Meça antes de otimizar (MicroProfiler, Developer Console) e meça de novo depois.
- Prefira eventos a loops de polling. Evite trabalho pesado em `Heartbeat` e `RenderStepped`.
- Use a biblioteca `task` (`task.wait`, `task.spawn`, `task.delay`), não `wait`, `spawn` e `delay`.
- Desconecte conexões e libere referências quando o objeto ou o player sair, para não vazar memória.
- Use Object Pool para objetos criados e destruídos com frequência (ver [architecture.md](architecture.md#object-pool)).
- Guarde em variável local o que for usado repetidamente, como services e referências a instâncias.
- Pela rede, envie só o necessário e na menor frequência possível. Para dados contínuos e descartáveis, considere `UnreliableRemoteEvent`.
- Efeitos visuais rodam no client; o server cuida apenas do estado.

## Checklist antes de concluir

- [ ] O server valida tudo que vem do client?
- [ ] Alguém que nunca viu o código entende o que ele faz?
- [ ] Cada módulo tem uma única responsabilidade e está na camada certa?
- [ ] Os casos inválidos saem cedo?
- [ ] Conexões e instâncias são liberadas?
- [ ] Sem números mágicos, código morto ou duplicação de regra?
