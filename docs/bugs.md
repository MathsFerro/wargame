# Bugs e ajustes

Registro dos problemas relatados em jogo. Um item só vai para **Corrigido** depois que o usuário confirmar a validação.

Status: **Aberto**, **Aguardando teste** (corrigido no código) ou **Corrigido**.

## Mobile

### 001 - Corrida liga com o analógico pouco empurrado
- **Status:** Aguardando teste
- **Causa:** o analógico do Roblox chega a 100% do curso quando o dedo anda só 20 px no celular (40 no tablet), então o limite de 95% era um toque leve.
- **Correção:** a corrida passa a medir a distância do dedo: liga com 70 px e desliga abaixo de 55 px (o dobro em tela grande). Valores em `src/shared/TouchButtonConfig.luau`.
- **Testar:** empurrar pouco só anda; esticar bem corre.

### 002 - Menu aberto leva os ícones para o canto superior
- **Status:** Aguardando teste
- **Correção:** com um menu aberto, os três ícones somem e aparece um `X` no canto superior direito. O `X` do header do Settings fica escondido no toque.
- **Atenção:** morto ou antes do primeiro spawn, a tela de loadout não tem `X` (só o `Deploy` fecha) e não dá para abrir Settings nem Scoreboard por ela.
- **Testar:** abrir e fechar Settings, Scoreboard e loadout (vivo e morto); conferir se o `X` não cobre nada importante em 667x375.

### 003 - Ícones do menu lateral muito espaçados
- **Status:** Aguardando teste
- **Correção:** áreas de toque encostadas (continuam com 44 px) e desenhos 8 px mais próximos do centro. Valores em `src/shared/UiConfig.luau`.

### 004 - Aim assist fraco
- **Status:** Aguardando teste
- **Correção:** folga de 4 para 10 graus, giro mais lento, mais acompanhamento do alvo e um puxão suave para o corpo, também ao andar, mirar ou atirar. Valores em `src/shared/AimAssistConfig.luau`.
- **Testar:** com bots e bonecos, parados e andando. Ajustar a força se ficar grudento.

## Servidor publicado

### 005 - Tiros que às vezes não pegam
- **Status:** Aguardando teste (a causa veio da leitura do código, ainda não medida no jogo publicado)
- **Causa principal: não há compensação de atraso.** Quem atira vê o inimigo onde ele estava há um instante (ping mais interpolação, cerca de 0,2 s com 130 ms de ping), e o server testa o tiro contra onde ele está quando o pedido chega. A 16 a 22 studs/s são 3 a 5 studs, mais que a largura do corpo (2). O client já desenha o rastro e o impacto parando no inimigo (`ShotPrediction`), sem dano.
- **Causas menores, em `src/server/Weapon/WeaponService.luau`:**
  - `Shooting too fast`: com a rede oscilando, dois pedidos chegam juntos e o segundo passa da folga de 0,1 s (`FireRateTolerance`) e é descartado.
  - `Invalid shot origin`: a origem do tiro não pode estar a mais de 6 studs da cabeça que o server vê (`MaxOriginDistance`). Correndo, pulando ou caindo com ping alto, passa disso.
- **Não é bug:** inimigo com proteção ao nascer não toma dano.
- **Correção:** o server testa o tiro contra onde os alvos estavam na tela de quem atirou (ping mais 0,1 s, até 0,4 s), a origem tolera o que o atirador andou nesse tempo e a folga de cadência subiu de 0,1 para 0,25 s. Valores em `src/shared/WeaponConfig.luau`.
- **Testar:** no jogo publicado, com outra pessoa e com bots correndo de lado.
- **Efeito colateral:** quem levou o tiro pode ser atingido logo depois de se esconder atrás de uma parede.
