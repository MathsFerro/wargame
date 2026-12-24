# 001 - Câmera em terceira pessoa

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> Câmera em terceira pessoa

Linha do backlog:

> **Câmera em terceira pessoa:** ativada e desfeita por um botão de alternar, sem zoom por scroll ou pinça; o personagem gira e inclina o corpo acompanhando a mira, visível também para os outros jogadores, e o tiro continua indo para o centro da mira; com balanço suave da câmera, o mesmo da 1ª pessoa. _(Dificuldade: Média · Custo: M)_

### Objetivo

Deixar o jogador alternar entre a 1ª pessoa (padrão) e a 3ª, vendo o próprio personagem sem perder a mira, e fazer os outros jogadores verem para onde ele aponta.

### Escopo

- Botão que alterna entre 1ª e 3ª pessoa, com a tecla `V` no PC.
- Câmera em 3ª pessoa sobre o ombro direito, a uma distância fixa.
- Personagem girando com a câmera e inclinando cabeça e braços com a mira, visível para os outros jogadores.
- Pistola provisória de blocos na mão do personagem, visível para todos.
- Tiro e pá indo para o centro da mira nos dois modos.
- Balanço suave da câmera, o mesmo da 1ª pessoa.

### Fora de escopo

- ViewModel final, braços e animações da 1ª pessoa (item "Câmera em primeira pessoa" do backlog).
- Modelo final da pistola e animações de atirar e recarregar no personagem.
- Recuo visível no personagem.
- Botão de trocar de ombro.
- Loadout e HUD definitiva.
- Pistola na mão dos bonecos de teste.

### Regras e decisões

**Confirmadas com o usuário**

- Em 3ª pessoa, o personagem segura uma pistola provisória.
- A câmera fica sobre o ombro direito.
- Inclinam a cabeça e os braços; tronco e pernas ficam retos.

**Aprovadas junto com o plano**

- A partida começa em 1ª pessoa, e o modo escolhido se mantém após o respawn.
- Sem zoom por scroll ou pinça, e sem Shift Lock.
- Os outros veem a inclinação mesmo de quem está em 1ª pessoa.
- O botão fica embaixo, à esquerda do Reload. Fica oculto com o jogador morto e antes do primeiro spawn, e visível com a pá na mão.
- O visual do botão é provisório: `docs/refs/ui-guide.md` não existe e não há referência para ele.
- A pistola do personagem é escondida com a pá equipada.

**Definições técnicas**

- O client envia só a intenção. O server continua decidindo dano, cadência, munição e alcance, e as validações atuais do tiro e da pá não mudam.
- Em 3ª pessoa, o client acha o ponto sob o centro da tela com um raio da câmera e envia a origem na cabeça, com a direção da cabeça até esse ponto. Enviar a posição da câmera, como hoje, faria o server recusar o tiro (`MaxOriginDistance`, 6 studs).
- Sem nada sob a mira, o ponto é o fim do alcance da arma ao longo do raio da câmera.
- O raio da mira ignora o próprio personagem, os acessórios e o que estiver entre a câmera e o personagem, tanto no tiro quanto na pá.
- Obstáculo entre a cabeça e o ponto mirado segura o tiro, mesmo que a câmera enxergue por cima dele.
- Em 1ª pessoa, o tiro continua como hoje.
- A pistola do personagem não colide, não pesa e não intercepta raios. O próprio jogador não a vê em 1ª pessoa, onde continua valendo o ViewModel.
- O `UpdateAim` leva apenas o ângulo de inclinação. O server confere o tipo, recusa `NaN` e infinito, limita o ângulo à faixa da config, aplica limite de frequência, exige o jogador vivo e publica o valor no personagem. Cada client anima as juntas.
- O próprio jogador aplica a inclinação no personagem sem esperar o server.
- Como o envio não tem entrega garantida, o client repete o valor atual periodicamente, para a pose não ficar presa em um ângulo antigo.
- A câmera de morte funciona como hoje nos dois modos, partindo da posição em que a câmera estava na morte.
- Distância, deslocamento do ombro, limites de inclinação e frequência de envio ficam em config. Valores iniciais sugeridos, ajustáveis no teste: 10 studs de distância, 2 studs para a direita, inclinação de até 60 graus para cima e para baixo e 10 envios por segundo.

## Plano de execução

Os passos 1 a 5 já podem ser testados sozinhos, antes dos passos 6 a 8.

1. Criar a config da 3ª pessoa: distância, ombro, limites de inclinação e frequência de envio (`src/shared/CameraConfig.luau`).
2. Criar o controle do modo de câmera (`src/client/Camera/`): modo atual com aviso de mudança, zoom travado (distância mínima igual à máxima), mouse preso no centro no PC, botão e tecla `V`. O botão fica em um `ScreenGui` próprio, porque o `WeaponControls` é desligado com a pá na mão. Desativar o Shift Lock (`EnableMouseLockOption` do `StarterPlayer`, em `default.project.json`).
3. Somar o deslocamento do ombro ao balanço, já que hoje o `CameraSway` sobrescreve `Humanoid.CameraOffset` em `update` e `Destroy` (`src/client/Camera/CameraSway.luau`), e girar o personagem com a câmera na 3ª pessoa, devolvendo o giro normal ao sair dela ou morrer.
4. Ajustar a arma (`src/client/Weapon/WeaponServiceClientController.client.luau`): remover o `LockFirstPerson` fixo, esconder o ViewModel em 3ª pessoa (inclusive em `refreshStowed`, que hoje o reequipa) e, em `tryFire`, calcular origem e direção pela mira.
5. Ajustar a pá para `findTargetBlock` ignorar blocos entre a câmera e o personagem (`src/client/Shovel/ShovelServiceClientController.client.luau`), e conferir a volta ao modo escolhido depois da câmera de morte (`src/client/DeathCam/DeathCamServiceClientController.client.luau`).
6. Criar a pistola provisória no server, presa à mão direita de cada jogador a cada spawn e escondida com a pá equipada, reaproveitando as peças de `ViewModelConfig.Gun` (pasta de feature própria em `src/server/`, iniciada em `src/server/init.server.luau` antes do `TeamService`).
7. Declarar o `UnreliableRemoteEvent` `UpdateAim` (`default.project.json`) e criar no server a entrada e a regra que validam e publicam a inclinação (pasta de feature própria em `src/server/`).
8. Criar no client o envio da própria inclinação e a aplicação nas juntas do R6 (`Neck`, `Right Shoulder`, `Left Shoulder`) de todos os personagens, suavizada com `src/shared/Modules/SpringModule.luau` (pasta de feature própria em `src/client/`). A pose precisa prevalecer sobre as animações padrão, e as molas e conexões são liberadas quando o personagem sai.
9. Registrar as decisões confirmadas da 3ª pessoa (`docs/game-design.md`).

Não há dados persistidos.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

Preparação no Studio (usuário): reiniciar o `rojo serve` e reconectar, por causa do `default.project.json`; manter o Avatar Type em `R6`; usar Test > Start Server com 2 jogadores, o emulador de dispositivo e, por fim, um celular real.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Alternar | Entrar e alternar várias vezes pelo botão e pela tecla `V` | Começa em 1ª; troca de modo sem sobrar ViewModel nem deslocamento |
| 2 | Zoom travado | Usar scroll, pinça e Shift nos dois modos | Distância e enquadramento não mudam |
| 3 | Tiro na mira | Em 3ª pessoa, atirar em alvos perto, longe e na cabeça | O acerto é no centro da mira |
| 4 | Cobertura | Atirar por cima de uma cobertura que esconda a cabeça, mas não a câmera | O tiro para na cobertura, sem erro |
| 5 | Parede atrás | Encostar as costas e o ombro direito em uma parede e girar | A câmera se aproxima e não atravessa a parede |
| 6 | Pá | Em 3ª pessoa, cavar, inclusive com um bloco entre a câmera e o personagem | Quebra o bloco sob a mira, dentro do alcance |
| 7 | Visão do outro jogador | O segundo jogador observa o primeiro girar, mirar para cima e para baixo, nos dois modos de câmera | Vê giro, inclinação de cabeça e braços e a pistola na mão |
| 8 | Pá e pistola na mão | Equipar e guardar a pá | A pistola some com a pá e volta depois, nos dois modos |
| 9 | Balanço | Andar, pular e aterrissar em 3ª pessoa | A câmera balança como na 1ª e volta ao repouso |
| 10 | Respawn | Morrer e renascer em cada modo, com e sem eliminador | Câmera de morte normal; volta ao modo escolhido; botão oculto enquanto morto; corpo e pistola somem |
| 11 | Pedido inválido vindo do client | Na Command Bar do client, enviar ao `UpdateAim` tipo errado, `NaN`, infinito, ângulo enorme e muitos pedidos seguidos | Sem erro no server e sem pose absurda nos outros |
| 12 | Celular | Arrastar para mirar, atirar e alternar ao mesmo tempo, em tela pequena e em tablet | Funcionam juntos; o botão não cobre o pulo, o Reload nem a barra de itens |

## Critérios de aceite

- [ ] O botão alterna entre 1ª e 3ª pessoa no celular e no PC, e o jogo começa em 1ª.
- [ ] Não há zoom por scroll nem pinça, nem Shift Lock.
- [ ] A câmera em 3ª pessoa fica sobre o ombro direito e não atravessa paredes.
- [ ] Tiro e pá acertam o que está no centro da mira, salvo obstáculo entre a cabeça e o alvo.
- [ ] Os outros jogadores veem o personagem girar e inclinar cabeça e braços com a mira.
- [ ] A pistola aparece na mão, visível para todos em 3ª pessoa, e some com a pá equipada.
- [ ] Em 1ª pessoa, o jogador vê só o ViewModel, sem uma segunda arma.
- [ ] A câmera balança como na 1ª pessoa.
- [ ] O modo se mantém após o respawn.
- [ ] O server valida o tiro como hoje e descarta valores de inclinação inválidos.

## Checklist

### Implementação

- [x] `CameraConfig.luau`
- [x] Modo de câmera, zoom travado, botão, tecla e Shift Lock desativado
- [x] Ombro somado ao balanço e personagem girando com a câmera
- [x] Tiro pela mira e ViewModel escondido em 3ª pessoa
- [x] Pá pela mira e volta ao modo após a câmera de morte
- [x] Pistola provisória no personagem
- [x] Remote `UpdateAim` e validação no server
- [x] Envio e aplicação da inclinação nos clients
- [x] Decisões registradas no `docs/game-design.md`

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-24, só análise de código: incompleto. Nenhum bug encontrado; `stylua`, `selene` e `rojo build` passaram. Nada foi executado no Studio.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- A feature se apoia em `sistema-de-tiro/001`, `sistema-de-times/001` e `killfeed/001`, ainda em Test Pending (studio).
- [camera-em-primeira-pessoa/001](../camera-em-primeira-pessoa/001-viewmodel-em-primeira-pessoa.md) foi concluída (commit `b943a46`) e mudou o código citado nos passos 4, 5 e 6: o ViewModel agora é a feature `src/client/ViewModel/`, que também precisa ficar escondida em 3ª pessoa (pistola e pá, com os braços, sem esconder do dono a `Tool` real), e há tempo de saque na arma e na pá. Onde o plano divergir do código atual, vale o código.
- Code review: a pose dos braços e da cabeça existe só nos clients, e o server calcula o acerto pela pose da animação. Um tiro no braço erguido, visto de lado, pode não causar dano. Testar no Studio e decidir se aceita.
- Code review: no PC o mouse fica preso no centro, então só a tecla `V` alterna (o botão não é clicável). Confirmar se basta.
- Posição do botão: em celular estreito, à esquerda do Reload ele pode chegar à barra de itens do Roblox. Conferir no cenário 12.
- A pose dos braços com a pá na mão precisa ser conferida no Studio, porque o golpe e a animação de ferramenta usam os mesmos braços.
- QA (suspeita): a cabeça inclina só no client, e a pá usa a posição dela para alcance e visão. No limite do alcance ou em quinas, o bloco pode ganhar contorno e o golpe ser recusado.
- QA (suspeita): girar colado em uma parede pode causar tremor ou empurrão no personagem.
- QA (suspeita): o ombro usa um único raio para a direita; conferir quinas e bordas de bloco.
