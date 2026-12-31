# Features desabilitadas

Features que já estão no código, mas desligadas por uma flag. Para reativar, mude a flag para `true`, teste no Studio e remova a linha daqui e a nota "por enquanto" do [game-design.md](game-design.md). Ao desabilitar uma feature, registre-a aqui.

| Feature | Flag | O que some do jogo | Antes de reativar |
| --- | --- | --- | --- |
| Câmera em 3ª pessoa | `ThirdPerson.IsEnabled` em `src/shared/CameraConfig.luau` | Botão `View` e tecla `V`; o jogo fica só em 1ª pessoa. | Testar junto o que entrou depois de desativada (mira pela arma, corrida e agachar). |
| Botão `Switch Team` | `IsSwitchButtonVisible` em `src/shared/TeamConfig.luau` | Só o botão. A flag não altera o server, que continua validando a troca. | Definir o layout e a confirmação (a definir no GDD). |
| Desvio do tiro e crosshair dinâmico | `Spread.IsEnabled` em `src/shared/WeaponConfig.luau` | O tiro não desvia ao andar, pular ou em rajada; os tracinhos ficam fixos, sem coice. | Testar no Studio a dispersão e a abertura. Ver a [task](tasks/sistema-de-tiro/003-crosshair-dinamico-e-precisao.md). |
| Bots no jogo publicado | `IsStudioOnly` em `src/shared/BotConfig.luau` (aqui, mude para `false`) | Fora do Studio, as vagas sem jogador ficam vazias. | Concluir e validar as tasks de navegação e de combate dos bots. |
