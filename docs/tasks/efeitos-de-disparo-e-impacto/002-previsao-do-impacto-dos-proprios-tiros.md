# 002 - Previsão do impacto dos próprios tiros

- **Status:** Done
- **Criada em:** 2026-12-26
- **Release:** 1.0.0

## Descrição

### Demanda original

Item da Release 1.0.0 do `docs/backlog.md`:

> **Previsão do impacto dos próprios tiros:** para o tiro não parecer atrasado com o ping (130 ms medidos no servidor publicado), o client de quem atira calcula o ponto atingido e mostra na hora o rastro, a poeira ou faísca, o som do impacto e o quique do bloco, sem repetir esses efeitos quando a resposta do server chegar. O server continua decidindo o tiro e o dano: vida do bloco, vermelho, quebra (pop), marcador de acerto e número de dano seguem esperando por ele. Se o server recusar o tiro, o efeito já mostrado fica, sem dano. Os outros jogadores continuam vendo o ponto calculado pelo server. Muda a regra do GDD de que o rastro e o impacto usam o ponto do server também para quem atira. Prever a quebra pela pá fica fora. Como tratar a diferença entre o ponto previsto e o do server quando o desvio de precisão for religado: a definir. _(Dificuldade: Média · Custo: P)_

O ponto "a definir" foi respondido pelo usuário: decidir quando o desvio for religado (ver Regras e decisões).

Continua a task [001 - Efeitos de disparo e impacto](001-efeitos-de-disparo-e-impacto.md) e substitui a decisão dela de que rastro e impacto usam o ponto do server também para quem atira.

### Objetivo

No servidor publicado, o usuário atirou na terra e percebeu o atraso: rastro, poeira, som do impacto e quique só aparecem depois da resposta do server. Quem atira passa a ver e ouvir o impacto no momento do tiro, sem que o server deixe de decidir o tiro e o dano.

### Escopo

- Rastro, poeira ou faísca e som do impacto previstos no client de quem atira.
- Quique do bloco atingido previsto no client de quem atira, sem quicar de novo quando a vida replicada cair.
- Fim do envio do efeito do próprio tiro pelo server enquanto a previsão estiver ativa.

### Fora de escopo

- Vida do bloco, vermelho, quebra (pop), marcador de acerto, número de dano e sons de acerto: continuam esperando o server.
- Previsão da pá, inclusive da quebra.
- Compensação de lag no acerto em personagens.
- O que os outros jogadores veem e ouvem.
- Mudança em dano, cadência, alcance, munição, visual ou som dos efeitos.
- Como prever o tiro com o desvio de precisão ligado.

### Regras e decisões

**Do item do backlog**

- O client de quem atira calcula o ponto atingido. O server continua decidindo o tiro e o dano.
- Tiro recusado pelo server: o efeito já mostrado fica, sem dano. Vale para cadência, saque, origem inválida, morte ainda não replicada e pente vazio ainda não atualizado no client.
- Os outros jogadores veem o ponto calculado pelo server.

**Decidida pelo usuário**

- **Desvio de precisão:** decidir quando for religado. Até lá, com `Spread.IsEnabled` ligado a previsão se desliga sozinha: quem atira volta a receber e ver o efeito no ponto do server, como hoje, inclusive o quique pela replicação.

**Comportamento e casos de borda**

- Nenhum efeito do próprio tiro se repete quando a resposta do server chega.
- Em jogador ou boneco (inimigo, aliado ou com `ForceField`), o rastro para no corpo, sem poeira nem som, como hoje. O client não precisa consultar time nem proteção.
- Tiro para o céu: o rastro vai até o alcance da arma, sem impacto. Peça invisível: sem poeira nem som.
- Alvo mais perto que a boca da arma: sem rastro, como hoje.
- Tiro que quebra o bloco: poeira e som na hora, sem quique. O pop espera o server.
- O client considera que o tiro quebra o bloco quando a vida replicada, menos o dano já previsto e não confirmado, é menor ou igual ao `BlockDamage` da arma.
- Entre o último tiro e a chegada do pop, o bloco ainda está visível no client, mas já não existe no server. Um tiro nesse intervalo mostra poeira nele, sem quique. Se o server acertar um bloco atrás, o quique desse chega pela replicação. Isso é aceito.
- Vermelho: aplicado somente quando a vida replicada muda.
- Quique dos outros: o client guarda, por bloco, o dano previsto e ainda não confirmado. Quando a vida cai, abate primeiro desse saldo e só quica se sobrar dano (outro jogador ou pá). O saldo conta dano, e não eventos, porque duas quedas podem chegar em uma só mudança.
- O saldo expira (valor inicial sugerido: 1 s, em config), para um tiro recusado não engolir o quique de outro jogador.
- Se a queda causada por outro jogador chegar antes da própria, ela consome o saldo e a própria quica depois. O total de quiques se mantém.
- O gráfico `Low` continua valendo como hoje para os efeitos previstos.
- A 3ª pessoa está desativada. A previsão usa a mesma origem e direção enviadas ao server, sem tratamento à parte.

## Plano de execução

Nenhum Remote novo e nenhum dado persistente. O client não envia nada além do que já envia em `FireWeapon`, e as validações do server não mudam.

1. **GDD.** Em "Efeitos de disparo e impacto", atualizar "Ponto atingido": quem atira vê o ponto previsto pelo próprio client e os outros veem o do server; com o desvio de precisão ligado, todos veem o do server. (`docs/game-design.md`)
2. **Raio compartilhado.** Criar um módulo com o raio do tiro (atravessa acessórios e a raiz de quem está deitado) e a classificação da superfície (nenhuma, personagem, terra ou dura). Usá-lo no server e na mira de 3ª pessoa no lugar do código repetido, sem mudar o comportamento. A classificação não pode depender de código do server: a checagem de bloco usa a tag e a vida replicada, e a de personagem usa o `Humanoid` no modelo. (`src/shared/Modules/ShotRayModule.luau`, `src/server/Weapon/ShotResolver.luau`, `src/client/Weapon/WeaponAim.luau`)
3. **Previsão dos efeitos.** No tiro que o client dispara, calcular o ponto, a normal e a superfície com a mesma origem e direção enviadas ao server e o alcance da arma, e mostrar rastro, impacto e som. O clarão continua imediato. Com `Spread.IsEnabled` ligado, só o clarão é mostrado. (`src/client/ShotEffects/`, `src/client/Weapon/WeaponServiceClientController.client.luau`)
4. **Fim do efeito duplicado.** Com o desvio desligado, o server deixa de enviar `ShotEffect` a quem atirou, como já faz com o som do tiro. Com o desvio ligado, continua enviando. (`src/server/Weapon/WeaponController.server.luau`)
5. **Quique previsto.** Extrair do controller dos blocos um módulo que guarda as reações e o saldo de dano previsto por bloco, chamado pela previsão e pela mudança de vida. Liberar o saldo quando o bloco sair. Colocar o prazo do saldo em config. (`src/client/DestructibleBlock/`, `src/shared/BlockConfig.luau`)
6. **Verificação do código.** `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

## Plano de testes

Fazer com atraso de rede simulado no Studio (Test > Start Server com 2 jogadores) e, no fim, no servidor publicado.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Atirar na terra, em uma parede e no céu com as três armas | Rastro, impacto e som imediatos, uma única vez |
| 2 | Bloco até quebrar | Dar três tiros no mesmo bloco | Dois quiques imediatos; no terceiro, poeira e depois o pop, sem quique |
| 3 | Rajada no monte | Segurar o disparo atravessando vários blocos | Nenhum quique duplicado, inclusive nos blocos de trás |
| 4 | Dois atiradores | Dois jogadores atiram no mesmo bloco | Cada um vê os quiques do outro; o vermelho segue o server |
| 5 | Personagens | Atirar em inimigo, aliado, jogador protegido e boneco | O rastro para no corpo, sem poeira; o marcador só aparece com a confirmação |
| 6 | Tiro recusado | Forçar temporariamente a recusa no server, atirar em um bloco, esperar o prazo do saldo e deixar outro jogador atirar | O efeito fica, a vida não muda e o quique do outro aparece; remover a alteração depois |
| 7 | Observador | Com 2 clients, um atira e o outro observa | O observador vê o mesmo de hoje |
| 8 | Precisão do ponto | Atirar agachado, mirando e nas bordas dos blocos, inclusive durante o quique | O ponto previsto coincide com o bloco que perde vida |
| 9 | Desvio ligado | Ligar `Spread.IsEnabled` temporariamente e atirar andando | Sem previsão: rastro e impacto no ponto do server, uma única vez; voltar o valor depois |
| 10 | Pedido inválido vindo do client | Enviar `FireWeapon` com argumentos inválidos, origem distante e acima da cadência | Nenhum dano, nenhum efeito para os outros e nenhum erro no server |

## Critérios de aceite

- [x] Rastro, impacto, som do impacto e quique do próprio tiro saem sem esperar o server.
- [x] Nenhum desses efeitos se repete quando a resposta chega.
- [x] Vida do bloco, vermelho, pop, marcador de acerto e número de dano vêm só do server.
- [x] Os tiros e golpes dos outros jogadores mostram rastro, impacto e quique como hoje.
- [x] Um tiro recusado não causa dano e não engole o quique de outro jogador depois do prazo do saldo.
- [x] O client não envia nada novo ao server, e dano, cadência, alcance e munição não mudam.
- [x] Com `Spread.IsEnabled` ligado, o comportamento é o de hoje.
- [x] O GDD registra a mudança da regra do ponto atingido.
- [x] O usuário confirma no servidor publicado que o atraso deixou de ser percebido.

## Checklist

### Implementação

- [x] GDD atualizado
- [x] `ShotRayModule.luau` usado por `ShotResolver.luau` e `WeaponAim.luau`
- [x] Previsão de rastro, impacto e som no client
- [x] `ShotEffect` não enviado a quem atirou com o desvio desligado
- [x] Quique previsto, com saldo de dano por bloco e prazo em config
- [x] Build do Rojo sem erros

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **Pendência (desvio de precisão):** quando `Spread.IsEnabled` for religado, decidir com o usuário como tratar a diferença entre o ponto previsto e o do server. Até lá a previsão fica desligada nesse caso, e o atraso volta a ser percebido.
- O quique muda o tamanho do bloco no client. Um tiro seguinte perto da borda pode passar no client e acertar no server. Conferir no teste 8.
- Os personagens dos outros estão atrasados no client em relação ao server: o rastro pode parar em um corpo sem marcador de acerto, ou passar por ele e o marcador aparecer.
- O rastro passa a sair no mesmo frame do tiro e, na 1ª pessoa, a boca da arma pode estar na posição do frame anterior. Conferir no Studio.
- **Ação do usuário:** publicar o jogo para o teste final de atraso.
- **Code review (sugestão):** conferir se o `StreamingEnabled` está ligado no lugar; se estiver, o tiro longo previsto pode atravessar geometria ainda não carregada no aparelho. O dano não muda.
