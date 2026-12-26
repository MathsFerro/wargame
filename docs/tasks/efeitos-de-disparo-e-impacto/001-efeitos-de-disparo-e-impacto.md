# 001 - Efeitos de disparo e impacto

- **Status:** Done
- **Criada em:** 2026-12-26
- **Release:** 1.0.0

## Descrição

### Demanda original

Item da Release 1.0.0 do `docs/backlog.md`:

> **Efeitos de disparo e impacto:** clarão na boca da arma a cada tiro e rastro da bala até o ponto atingido, vistos por todos, e faísca ou poeira com som onde a bala bate (chão, bloco ou parede). Os efeitos rodam no client, reaproveitados por Object Pool, sem criar objetos a cada tiro, e leves o bastante para 30 jogadores no Mobile. Visual, sons por superfície e distância em que aparecem: a definir. _(Dificuldade: Alta · Custo: M)_

Os pontos "a definir" foram decididos com o usuário (ver Regras e decisões).

Relacionada às tasks [001 - Sistema de tiro](../sistema-de-tiro/001-sistema-de-tiro.md), que deixou clarão e traçante fora do escopo, e [003 - Crosshair dinâmico e precisão das armas](../sistema-de-tiro/003-crosshair-dinamico-e-precisao.md), que muda a direção final do tiro no server.

### Objetivo

Hoje o tiro tem som, mas não mostra de onde veio nem onde bateu. Os efeitos dão essa leitura a quem atira e a quem está por perto, sem pesar no celular.

### Escopo

- Clarão na boca do rifle, da AK47 e da pistola, a cada tiro aceito.
- Rastro curto que viaja da boca da arma até o ponto atingido.
- Poeira ou faísca, com som, onde a bala bate em chão, bloco ou parede.
- Tudo visto por todos que estão no alcance, desenhado no client e reaproveitado por pool com teto.

### Fora de escopo

- Reação em quem é atingido, marcador de acerto e sons de dano (item "Feedback de acerto e dano").
- Marcas de bala, cápsulas, luz dinâmica e tremor de tela.
- Efeitos da pá.
- Mudança em dano, cadência, alcance, munição ou sons das armas, inclusive o som de tiro da pistola, que hoje não está configurado.
- Imagens ou texturas novas.

### Regras e decisões

**Decididas pelo usuário**

- **Visual:** desenho discreto, feito por código.
- **Cor do rastro:** a do time de quem atira.
- **Sons de impacto:** dois, em `ReplicatedStorage.Sounds.Impacts`: `ImpactDirt` (terra e blocos) e `ImpactHard` (o resto). O usuário fornece os áudios. Sem o arquivo, o impacto fica mudo e sai um aviso no Output.

**Aprovadas no resumo da task (ajustáveis)**

- Rastro e impacto usam o ponto calculado pelo server, inclusive para quem atira: chegam com o atraso do ping, mas não divergem do tiro.
- O clarão de quem atira sai na hora, sem esperar o server.
- Bala em jogador ou boneco (aliado, inimigo ou com `ForceField`): o rastro para no corpo, sem poeira nem som.
- A regra "não instanciar objetos" do `architecture.md` passa a valer para o cálculo do tiro. Os efeitos usam um conjunto de objetos com teto, reaproveitado.

**Distâncias iniciais, em config**

| Efeito | Studs | Medida |
| --- | --- | --- |
| Clarão | 150 | da câmera até a boca da arma |
| Rastro | 300 | da câmera até o ponto mais próximo do trajeto |
| Impacto | 150 | da câmera até o ponto atingido |
| Som do impacto | 60 | alcance do som no ponto atingido |

**Comportamento e casos de borda**

- Tiro recusado pelo server não mostra rastro nem impacto e não aparece para os outros. O clarão local segue a mesma condição que hoje toca o som do próprio tiro.
- Tiro que não atinge nada (céu): o rastro vai até o alcance da arma, sem impacto.
- Bloco quebrado pelo tiro: mostra o impacto de terra, e o pop continua como está.
- Peça invisível: sem poeira nem som.
- Alvo mais perto que a boca da arma (atirador encostado na parede): sem rastro, para ele não sair para trás.
- Mirando pela arma, o clarão é menor e não cobre a alça, a massa nem o centro da tela.
- Jogador sem time: rastro em cor neutra.
- Morrer ou trocar de arma não deixa efeito preso na tela.
- Se a arma de quem atirou não estiver disponível no client, o clarão é omitido e o rastro sai da origem do tiro.
- Ao atingir o teto, o efeito mais antigo é reciclado. Nada é criado além do teto.

## Plano de execução

A primeira entrega jogável vai até o passo 5 (clarão e rastro). O impacto e o som completam a task.

1. **Docs.** Registrar no GDD as decisões de visual, cor, sons e distâncias. No `architecture.md`, em "Sistema de tiro", deixar claro que a regra vale para o cálculo do tiro e que os efeitos usam pool com teto. (`docs/game-design.md`, `docs/architecture.md`)
2. **Config.** Criar cores, durações, tamanhos, distâncias, tetos e nomes dos sons, sem números soltos na lógica. (`src/shared/ShotEffectConfig.luau`)
3. **Dados do tiro no server.** `ShotResolver.resolve` passa a devolver também ponto final, normal e tipo de superfície (nenhuma, personagem, terra ou dura). Classificar antes de aplicar o dano, porque o bloco pode ser destruído e o eliminado some. `WeaponService.fire` repassa esses dados na resposta. (`src/server/Weapon/ShotResolver.luau`, `src/server/Weapon/WeaponService.luau`)
4. **Rede.** Declarar `ShotEffect` como `UnreliableRemoteEvent` e enviá-lo só para tiros aceitos, com o mínimo de dados (atirador, arma, origem, ponto final, normal e superfície), a quem está no alcance do clarão, do trajeto ou do impacto, inclusive o atirador. O client não envia nada novo. (`default.project.json`, `src/server/Weapon/WeaponController.server.luau`)
5. **Clarão e rastro no client.** Criar a feature com pool com teto (`ObjectPoolModule`), aquecido em lotes, e uma única conexão de atualização enquanto houver efeito ativo, no modelo de `src/client/BlockPlacement/PlaceSmoke.luau`. Peças ancoradas, sem colisão, toque, consulta de raio nem sombra. Definir o ponto de boca por arma, inclusive na pistola, que não tem a peça `Muzzle`, e usá-lo na 1ª pessoa (ViewModel) e na Tool dos outros. O clarão local parte de `tryFire`; o dos outros, do Remote. Os objetos dos efeitos não podem ficar dentro do ViewModel, que é destruído a cada troca. (`src/client/ShotEffects/`, `src/shared/ViewModelConfig.luau`, `src/client/Weapon/WeaponServiceClientController.client.luau`, `src/client/ViewModel/`)
6. **Impacto.** Poeira (terra) ou faísca (dura) feita com poucas peças do pool, orientada pela normal. (`src/client/ShotEffects/`)
7. **Som do impacto.** Tocar no ponto atingido, com um número fixo de vozes reaproveitadas e aviso único quando o template faltar, no padrão de `src/client/WeaponSound/WeaponSounds.luau`. (`src/client/ShotEffects/`)
8. **Verificação do código.** `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

Dados persistentes: nenhum.

**Valores iniciais sugeridos para a config** (sugestão técnica, ajustar no teste): clarão de 0,05 s; rastro de 8 studs a 600 studs/s; impacto de 0,3 s com 4 peças; tetos ativos de 30 clarões, 40 rastros, 30 impactos e 12 vozes de som. "Terra" são os blocos destrutíveis e as superfícies de material `Ground` ou `Mud`.

## Plano de testes

Preparação no Studio (usuário):

- Reiniciar o `rojo serve` e reconectar, por causa do Remote novo no `default.project.json`.
- Criar a pasta `ReplicatedStorage.Sounds.Impacts` com os Sounds `ImpactDirt` e `ImpactHard`.
- Usar Test > Start Server com 2 jogadores, o emulador de dispositivo e, por fim, um celular real.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Atirar com as três armas, parado, andando e mirando | Clarão na boca da arma, rastro até o alvo e mira livre |
| 2 | Outro jogador | Com 2 clients, um atira e o outro observa, dos dois times | O observador vê clarão, rastro e impacto saindo da arma certa, na cor do time |
| 3 | Superfícies | Atirar no chão, em uma parede e em um bloco, inclusive o tiro que quebra | Poeira ou faísca e som corretos; o pop continua normal |
| 4 | Sem impacto | Atirar em um boneco, em um jogador com `ForceField`, em um aliado e para o céu | O rastro para no corpo ou segue até o alcance, sem poeira nem som |
| 5 | Bordas | Atirar encostado em uma parede e através da área de uma peça invisível | Sem rastro invertido nem poeira no ar |
| 6 | Teto do pool | Segurar o disparo por 1 minuto, contando os objetos na pasta de efeitos | O número estabiliza no teto |
| 7 | Carga | Simular temporariamente 210 tiros por segundo em um celular real e remover a simulação depois | Sem queda perceptível de FPS |
| 8 | Distância | Atirar e observar além das distâncias configuradas, e com um rastro cruzando perto da câmera | Efeitos fora do alcance não aparecem; o rastro que passa perto aparece |
| 9 | Sem áudio | Remover `ImpactHard` e atirar na parede | Impacto visual sem som e um único aviso no Output |
| 10 | Morte e troca | Morrer e trocar de arma durante a rajada | Nenhum efeito preso na tela |
| 11 | Pedido inválido vindo do client | Enviar `FireWeapon` com argumentos inválidos, origem distante e acima da cadência; disparar `ShotEffect` pelo client | Nenhum efeito para os outros e nenhum erro no server |
| 12 | Latência | Simular atraso de rede no Studio | O clarão continua imediato; rastro e impacto chegam depois, no ponto certo |

## Critérios de aceite

- [x] Todo tiro aceito mostra clarão e rastro até o ponto calculado pelo server, para quem está no alcance.
- [x] O rastro tem a cor do time de quem atirou.
- [x] Chão, parede e bloco mostram partículas e som no ponto atingido.
- [x] Jogador, boneco e céu não mostram poeira nem som de impacto.
- [x] Depois do aquecimento, atirar não cria objetos, e o teto é respeitado.
- [x] O client não envia nada novo, e `FireWeapon` continua com os mesmos argumentos.
- [x] Dano, cadência, alcance, munição e sons das armas não mudam.
- [x] Os efeitos não colidem, não interceptam raios e não cobrem a mira.
- [x] O GDD e o `architecture.md` registram as decisões.
- [x] O desempenho no celular é aprovado pelo usuário.

## Checklist

### Implementação

- [x] GDD e `architecture.md` atualizados
- [x] `ShotEffectConfig.luau`
- [x] Ponto, normal e superfície no `ShotResolver` e no `WeaponService`
- [x] Remote `ShotEffect` declarado e enviado pelo `WeaponController`
- [x] Clarão e rastro em `src/client/ShotEffects/`, com pool com teto e ponto de boca por arma
- [x] Impacto por superfície
- [x] Som do impacto
- [x] Build do Rojo sem erros

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **Ação do usuário no Studio:** fornecer os áudios `ImpactDirt` e `ImpactHard` em `ReplicatedStorage.Sounds.Impacts`.
- Há mudanças não commitadas nos arquivos de arma e a task Agachar está em Dev Doing: recomenda-se concluir e commitar antes de implementar.
- No pior caso (30 jogadores com rifle) são 210 tiros por segundo e cerca de 6.000 envios por segundo saindo do server. Por isso o evento é não confiável, compacto e filtrado por distância; perder um efeito é aceitável.
- O `ObjectPoolModule` cria sob demanda quando esvazia: o teto precisa ser controlado pela própria feature.
- Na 1ª pessoa, o ViewModel é posicionado depois do tiro no mesmo frame, então o clarão pode sair um frame atrasado. Conferir no Studio.
- Se a task 003 for implementada depois ou antes, o rastro não muda: ele usa o ponto calculado pelo server, já com o desvio.
- O rastro denuncia a posição do atirador; o usuário sabe disso e escolheu a cor do time.
- **Mudanças pedidas pelo usuário após a primeira entrega:**
  - nenhuma bala é instanciada, e tudo o que os efeitos criam (clarão, rastro, impacto e vozes de som) passa pelo `ObjectPoolModule`;
  - rastro menor e mais fino: comprimento de 8 para 4 studs e espessura de 0,08 para 0,04 (substitui o valor sugerido no plano);
  - clarão sem forma arredondada: a esfera virou duas pontas retas em X, de frente para a câmera (0,45 x 0,1 x 0,1);
  - clarão um pouco menor: cada ponta passou de 0,45 x 0,1 para 0,35 x 0,08 studs;
  - rotação do clarão sorteada a cada tiro, em volta do eixo de visão, e mantida enquanto ele dura. Com isso ele pode aparecer em "+" em alguns tiros, e não só em X;
  - clarão menos chamativo: transparência de 0,2 para 0,4 e cor de (255, 214, 120) para (235, 200, 140);
  - rastro mais fino: espessura de 0,04 para 0,025. O mínimo visual de um Part é 0,001 stud (0,05 vale só para colisão e raios, desligados no rastro).
- **Ajustes do code review:** arma e superfície vão como números no `ShotEffect`, sem a normal quando não há impacto; as peças paradas ficam no `workspace`, invisíveis; há um intervalo mínimo de 0,05 s entre sons de impacto (`ImpactSound.MinInterval`); e o aviso de áudio faltando sai quando o client carrega, não mais no primeiro impacto.
- **Teste 6:** a pasta `workspace.ShotEffects` agora já começa no total (220 peças: 60 de clarão, 40 de rastro e 120 de impacto) e não deve passar disso.
