# Features desabilitadas

Features que já estão no código, mas desligadas por uma flag. Para reativar, mude a flag para `true`, teste no Studio e remova a linha daqui e a nota "por enquanto" do [game-design.md](game-design.md). Ao desabilitar uma feature, registre-a aqui.

| Feature | Flag | O que some do jogo | Antes de reativar |
| --- | --- | --- | --- |
| Agachar | `IsEnabled` em `src/shared/CrouchConfig.luau` | Tecla `Ctrl` esquerdo e botão `Crouch`; o server recusa os pedidos. | Falta o teste no Studio: aparência das pernas, botão no celular e 2 jogadores. Ver a [task](tasks/agachar/001-agachar.md). |
| Câmera em 3ª pessoa | `ThirdPerson.IsEnabled` em `src/shared/CameraConfig.luau` | Botão `View` e tecla `V`; o jogo fica só em 1ª pessoa. | Testar junto o que entrou depois de desativada (mira pela arma, corrida e agachar). |
| Botão `Switch Team` | `IsSwitchButtonVisible` em `src/shared/TeamConfig.luau` | Só o botão. A flag não altera o server, que continua validando a troca. | Definir o layout e a confirmação (a definir no GDD). |
| Desvio do tiro e crosshair dinâmico | `Spread.IsEnabled` em `src/shared/WeaponConfig.luau` | O tiro não desvia ao andar, pular ou em rajada; os tracinhos ficam fixos, sem coice. | Testar no Studio a dispersão e a abertura. Ver a [task](tasks/sistema-de-tiro/003-crosshair-dinamico-e-precisao.md). |
