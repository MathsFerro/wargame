# 001 - Itens na mão vistos pelos outros jogadores

- **Status:** Done
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> **Itens na mão vistos pelos outros jogadores:** corrigir como o personagem dos outros aparece segurando as armas (rifle, AK47 e pistola), a pá e o bloco: cada item encaixado na mão, sem ficar girado, deslocado ou atravessando o corpo, e os braços em uma posição natural que segure o item, inclusive ao inclinar a mira. A ViewModel de 1ª pessoa do próprio jogador não muda, e animações novas para quem assiste (golpe da pá, recarga, recuo do tiro) ficam fora. _(Dificuldade: Média · Custo: M)_

### Objetivo

Quem olha outro jogador deve reconhecer o item que ele segura e ver o personagem segurando-o de forma natural.

Causa provável do problema atual, calculada pela geometria do R6 e pelo código, ainda não confirmada no Studio:

- **Armas:** o `Grip` põe o cabo no centro da ponta do braço, e a traseira da arma entra nele. A mão esquerda para cerca de 1,8 stud ao lado da arma.
- **Pá:** não tem pose própria e fica em pé, com a lâmina acima da cabeça.
- **Bloco:** metade dele entra no braço.
- **Inclinação:** os dois braços inclinam com qualquer item, inclusive o braço livre.

### Escopo

- Encaixe (`Grip`) do rifle, da AK47, da pistola, da pá e do bloco no personagem.
- Pose dos braços para cada item: parado, andando, pulando e com a inclinação da mira de até 60 graus.
- Troca de item, saque e respawn sem pose presa.

### Fora de escopo

- ViewModel de 1ª pessoa.
- Animações para quem assiste: golpe da pá, recarga e recuo do tiro.
- Pose de mira pela arma (botão direito ou `Aim`) vista pelos outros.
- Modelos novos e personagens R15.
- Reativar a 3ª pessoa.
- Acerto de tiro nos braços na posição da pose.

### Regras e decisões

Decisões confirmadas com o usuário:

- **Mãos, como na 1ª pessoa:** rifle, AK47, pistola e pá são segurados com as duas mãos (a pá deitada, com a lâmina à frente). O bloco é segurado só com a mão direita.
- **Pose natural:** como o braço do R6 não tem cotovelo, a arma vem mais para a frente do corpo e a mão esquerda chega perto do guarda-mão (ou do cabo). Uma leve sobreposição entre braço e coronha é aceita.
- **Corpo clássico do R6 (decidido no teste):** os `CharacterMesh` do avatar são removidos de todos quando o personagem nasce; cor de pele, roupas e acessórios ficam.
- **Só visual:** a pose roda nos clients e o cálculo de acerto no server não muda.

Regras que já valem (`docs/game-design.md`) e casos de borda:

- Cabeça e braços inclinam com a mira, até 60 graus; tronco e pernas ficam retos.
- Braço que não segura item (o esquerdo com o bloco, os dois de mãos vazias) segue a animação normal e não inclina com a mira. A cabeça continua inclinando.
- Com o estoque de blocos zerado, o bloco some da mão: nenhum braço deve ficar na pose de segurar um item invisível.
- A pose vale também para quem já estava com o item na mão quando outro jogador entrou no servidor.

### Tasks relacionadas

- [001 - Câmera em terceira pessoa](../camera-em-terceira-pessoa/001-camera-em-terceira-pessoa.md): criou a pose de mira (`AimPose`) e a publicação da inclinação, reaproveitadas aqui. Registrou como pendências a pose dos braços com a pá e o acerto no braço erguido.
- [001 - Mirar com a arma (1ª pessoa)](../mirar-com-a-arma/001-mirar-com-a-arma.md): deixou fora a pose de mira vista pelos outros, que continua fora. As peças das armas, inclusive as alças, formam também a Tool.
- [002 - Rifle e troca de armas](../sistema-de-tiro/002-rifle-e-troca-de-armas.md): criou as Tools das armas a partir das peças do `ViewModelConfig`.

## Plano de execução

Nenhum Remote, dado persistente ou validação nova no server.

1. Criar a config das poses, com os ângulos dos braços de cada item e quais braços cada um usa. Ela absorve o `SupportArmYaw` de `CameraConfig.AimPitch` (`src/shared/HeldPoseConfig.luau`, `src/shared/CameraConfig.luau`).
2. Posar os braços conforme o item na mão, inclusive pá e bloco, a partir da config. Só o braço que segura item recebe a pose e a inclinação da mira; o braço solto volta para a animação (`src/client/Aim/AimPose.luau`; se a consulta do item na mão precisar mudar, `src/shared/Modules/HeldItemModule.luau`, sem alterar o comportamento de `findWeapon`, usado pelo server).
3. Ajustar o encaixe das três armas, para o cabo ficar na mão e a arma apontar para a frente, vindo mais à frente do corpo (`src/server/Weapon/WeaponToolFactory.luau`, valores na config em `src/shared/`).
4. Ajustar o encaixe da pá, deitada e com a lâmina à frente, e do bloco, apoiado na mão direita sem entrar no braço (`src/shared/ShovelConfig.luau`, `src/shared/BlockPlacementConfig.luau`).
5. Não mudar os `Offset` e tamanhos que a ViewModel usa: peças em `src/shared/ViewModelConfig.luau`, `ShovelConfig.Handle`, `ShovelConfig.Blade` e `BlockPlacementConfig.Held`.
6. Registrar no GDD, na seção Câmera, como cada item é segurado no personagem e que a pose é só visual (`docs/game-design.md`).

## Plano de testes

A 3ª pessoa está desativada: os cenários em jogo usam **Test > Start Server** com dois players, um observando o outro de frente, de lado e de costas.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Um player equipa rifle, AK47 (escolhida no loadout), pistola, pá e bloco, parado | Cada item encaixado na mão; armas e pá com as duas mãos, bloco só com a direita |
| 2 | Movimento | Andar e pular com cada item | Item e braços continuam juntos; pernas e braço livre animam normalmente |
| 3 | Inclinação da mira | Olhar totalmente para cima e para baixo com cada item | Braços que seguram o item acompanham sem soltá-lo; braço livre não inclina |
| 4 | Troca de item | Alternar rápido entre os itens e guardar tudo | Nenhuma pose presa; de mãos vazias os braços voltam à animação |
| 5 | Morte e respawn | Morrer com cada tipo de item e renascer | Pose correta já no novo personagem |
| 6 | Sem blocos | Colocar todos os blocos com o item na mão e repor com a pá | Sem pose de segurar com o bloco sumido; ela volta junto com o bloco |
| 7 | Entrada tardia | O segundo player entra depois de o primeiro já estar com um item | Vê a pose correta |
| 8 | Ações | Atirar, recarregar, cavar e colocar bloco sendo observado | Nada se solta nem fica girado; sem animações novas |
| 9 | Regressão da 1ª pessoa | O próprio jogador usa os cinco itens, inclusive mirando com as armas | ViewModel igual à de antes e nenhuma peça da Tool visível na própria tela |
| 10 | Regressão do combate | Atirar no tronco e na cabeça do outro player | Dano e marcador de acerto como antes |

## Critérios de aceite

- [x] Rifle, AK47, pistola, pá e bloco aparecem na mão, sem ficar girados, deslocados ou enterrados no corpo (salvo a leve sobreposição aceita).
- [x] Nas armas e na pá, a mão esquerda fica junto do item; com o bloco, o braço esquerdo fica livre.
- [x] A pose acompanha a inclinação da mira sem soltar o item.
- [x] Nenhuma pose fica presa após troca de item ou respawn.
- [x] A ViewModel de 1ª pessoa e o acerto dos tiros não mudam.

## Checklist

### Implementação
- [x] Config das poses, absorvendo `SupportArmYaw`
- [x] Pose dos braços por item, com o braço livre na animação
- [x] Encaixe do rifle, da AK47 e da pistola
- [x] Encaixe da pá e do bloco
- [x] ViewModel inalterada
- [x] GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build -o wargame.rbxl` sem erros
- [x] Code review do `code-reviewer` aprovado
- [x] Remoção dos `CharacterMesh` no nascimento
- [x] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-24, só pelo código (sem Studio): resultado incompleto. Nenhum bug na análise estática e geométrica; aparência em jogo, Mobile e desempenho não testados.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- O server calcula o acerto sem a pose dos braços, então um tiro no braço erguido pode não causar dano. Aceito nesta task; anotar o que aparecer no teste.
- Os ângulos e encaixes são valores iniciais e só podem ser aprovados visualmente no Studio.
- Nada precisa ser montado, importado ou enviado no Studio.
- Conferir no Studio: a ponta da pá passa do nível do chão ao olhar para baixo (cerca de 0,8 stud a -60 graus, calculado), e a coronha chega a tocar a cabeça ao olhar para cima.
- A confirmar com o usuário: sem blocos, o braço direito fica abaixado e não balança ao andar (evita a animação `toolnone`).
- 2026-12-24: o usuário validou no Studio ("Funcionou"), sem detalhar cenário a cenário.
