# Trailer do jogo

Documentação de produção do trailer de `Dig Wars: Build & Shoot` (nome provisório). O item está no [backlog](backlog.md).

## Formato

- Duração: cerca de 20 s, com o momento mais forte nos primeiros 3 s.
- Mistura tomadas em 1ª pessoa, como o jogador jogando, com tomadas de câmera externa.
- Sem HUD nas tomadas de jogo: fica só o mundo e, na 1ª pessoa, os braços e o item na mão.
- Limites do envio no Roblox (informados pelo usuário): `.mp4` ou `.mov`, até 100 MB por arquivo, até 60 s, proporção 16:9, resolução de 640x360 a 1920x1080 e taxa recomendada de 15 Mbps.
- Arquivo final: MP4 (H.264 e AAC), 1920x1080, 30 quadros/s, cerca de 15 Mbps. A 15 Mbps, 25 s dão perto de 47 MB.
- Destino: Creator Dashboard → jogo → Configurations → Places → place → **Videos**.

## Regras do Roblox

Fonte: [Thumbnails](https://create.roblox.com/docs/production/publishing/thumbnails), consultada em 01/01/2027.

- São 3 envios de vídeo por mês, e um vídeo rejeitado também conta.
- Todo vídeo passa por revisão.
- **Permitido:** ângulos de câmera cinematográficos (inclusive a câmera livre do Studio), pequenos ajustes de brilho e contraste, logo do jogo, montagem de melhores momentos, textos da própria UI e músicas do catálogo do Roblox.
- **Proibido:** mecânica ou tela que não exista no jogo, gráficos melhorados artificialmente, imagens de fora do jogo, narração, voz ou música com letra e texto de propaganda ou de opinião.
- Xbox, PlayStation e VR não mostram vídeo.

## Roteiro

Os tempos são aproximados e se ajustam na montagem.

| # | Tempo | Cena | Câmera | O que aparece |
| - | ----- | ---- | ------ | ------------- |
| 1 | 0–3 s | Granada | 1ª pessoa | Arremesso no meio do tiroteio e explosão quebrando blocos |
| 2 | 3–6 s | Vista aérea | Alta, avançando de uma base em direção ao centro | Os dois times avançando pelo mapa |
| 3 | 6–10 s | Tiroteio | 1ª pessoa | Correndo, mirando e atirando nos inimigos, com marcador de acerto, número de dano e eliminação (caveira e `+50`) |
| 4 | 10–14 s | Construção | 1ª pessoa | Martelo levantando parede, barricada e rampa sob fogo |
| 5 | 14–18 s | Bandeira | 1ª pessoa na pegada, externa na corrida | Pegada na base inimiga e fuga com o time atirando |
| 6 | 18–20 s | Encerramento | Aérea parada | Nome do jogo |

Escavação e fumaça ficaram fora para caber em 20 s; entram se alguma cena acima não render.

### Versões

São 3 vídeos, de 20 a 25 s cada, para o usuário escolher, gravados só depois de a mudança dos mapas (sem os muros laterais) terminar. Não há versão com os muros antigos. Usam o mesmo material gravado, com abertura, ordem e ritmo diferentes. Todas têm eliminações em 1ª pessoa, com o marcador de acerto, as caveiras e o `+50`:

| Versão | Abertura | Ritmo |
| ------ | -------- | ----- |
| A | Granada explodindo | Roteiro acima, na ordem |
| B | Tiroteio em 1ª pessoa, já atirando no primeiro quadro, até a eliminação (marcador de acerto, caveira e `+50`) | Mais 1ª pessoa, cortes rápidos |
| C | Roubo da bandeira | Mais câmera externa, com a guerra e as construções vistas de fora |

### O que foi montado (01/01/2027)

Um só vídeo: `assets/videos/trailer/dig-wars-trailer-15s.mp4`, com 15,2 s e 27,6 MB, em MP4 (H.264 e AAC), 1920x1080, 30 quadros/s e cerca de 15 Mbps, só com os sons do jogo. Substitui as três versões de 24 s (A, B e C), apagadas a pedido do usuário por parecerem robóticas.

São 12 cortes de cerca de 1 s: corrida para o campo → tiroteio com eliminação → soldado azul por cima do ombro → tiroteio → granada → explosão com eliminações e caveiras → parede construída com o martelo → tiroteio com rastros → batalha vista de lado → roubo da bandeira → fuga correndo → subida aérea com o nome.

- O tiroteio (4 cortes) foi regravado no mapa Trenches, com o jogador correndo e andando de lado enquanto atira, aliados avançando junto e a mira por mola com leve oscilação. Os demais cortes vêm das gravações anteriores, no Forest.
- Nos cortes regravados, a mira e as caveiras de eliminação não apareceram na tela (só o número de dano, vermelho na eliminação). A causa não foi investigada. As caveiras aparecem na cena da granada e na da bandeira.
- O encerramento mostra `DIG WARS` e `BUILD & SHOOT` em texto (fonte Impact), sobre a subida aérea. Não há logo.
- A imagem foi gravada em 1376x768 e ampliada para 1920x1080 na montagem.
- Escavação, fumaça, rampa e barricada não entraram.

## Captura

- **Opção 1:** captura de vídeo do Studio, em playtest. Teste de 01/01/2027 (10 s): MP4 H.264 com faixa de áudio, cerca de 30 quadros/s e 13,5 Mbps, em 1376x768 (o tamanho da janela do jogo naquele momento). Cerca de 1 em cada 6 intervalos entre quadros passou de 50 ms. No primeiro teste a faixa de áudio saiu muda (sem som perto da câmera); no segundo, com um tiro tocado no client, o som foi gravado. Esconder as `ScreenGui` do `PlayerGui` e o CoreGui deixa a imagem limpa. Duração máxima: a conferir.
- O mapa do playtest é sorteado (as cenas foram gravadas no Forest e, as do tiroteio, no Trenches); para gravar em outro é preciso repetir o playtest até ele sair.
- **Encenação usada nas tomadas:** o jogador foi levado por script até o ponto de cada cena e ficou com a vida travada no máximo, para a tomada não acabar na câmera de morte; nas cenas da granada e da batalha de lado, alguns bots foram reposicionados por script logo antes. A mira foi guiada por script e os tiros, a granada, o martelo e o roubo da bandeira foram dados com teclado e mouse de verdade: dano, eliminações, obra e bandeira são os do jogo.
- Com o jogador vivo, a arma da 1ª pessoa acompanha a câmera externa e o personagem dele fica invisível: as tomadas externas foram feitas com o jogador morto e a tela de loadout aberta (`T`), que segura o respawn.
- Para o martelo bater na obra sozinho, o jogador precisa estar a até 6 studs dela; posicionar alcança 10, então é preciso dar um passo à frente.
- Escolher o slot do item que já está na mão o guarda: depois da granada, a primária volta sozinha, sem apertar `1`.
- A HUD e a tela `Choose a Team` aparecem na gravação e precisam ser escondidas nas câmeras externas.
- O menu do Roblox (botão do canto superior esquerdo e demais ícones da barra do topo) não pode aparecer: a barra é desligada com `StarterGui:SetCore("TopbarEnabled", false)` e cada gravação é conferida quadro a quadro.
- **Opção 2:** OBS, já instalado no PC, caso a captura do Studio não sirva.
- Câmeras por script no client, só durante o playtest. Nada é salvo nem publicado no place.
- A HUD fica escondida em todas as tomadas de jogo. Nas de 1ª pessoa ficam só a mira (`Crosshair`), o marcador de acerto e o feedback de eliminação (caveiras, `+50` e anel, na tela `WeaponAim`) e o número de dano sobre o inimigo. As demais `ScreenGui` do `PlayerGui` e o CoreGui são desligados. Armas de luneta (AWM e VSS) ficam fora, porque a luneta é uma tela.
- As tomadas em 1ª pessoa são jogadas de verdade no playtest: pelo Claude, com as ferramentas de teclado e mouse, ou pelo usuário, se o movimento ficar artificial.

## Montagem

- Corte e junção com o ffmpeg 9.1, instalado pelo `winget` (`Gyan.FFmpeg`).
- A versão final fica no projeto, em `assets/videos/trailer/`, e uma cópia vai para a pasta do Google Drive do usuário. As gravações brutas ficam fora do repositório.
- Envio ao Drive (pasta `Videos`, ID `1cgyuJga8BirAIimvU2ylZMque42uXemd`): **não foi feito**. As 2 tentativas de 01/01/2027, por uma sessão nova do Claude (`claude -p`) com o conector do Google Drive, falharam: os vídeos de 45 MB passam do limite de 10 MB do conector, e as cópias de 8 MB foram recusadas com o erro 413 (pedido grande demais). O usuário envia pelo navegador.

## A definir

- Música (do catálogo do Roblox). As 3 versões estão só com os sons do jogo.
- Desenho do logo do encerramento (hoje é texto).
- Qual das 3 versões vai para o Roblox.

## Andamento

- [x] Teste de gravação (imagem e som)
- [x] Câmeras das cenas
- [x] Gravação das cenas
- [x] Montagem das 3 versões
- [ ] Cópia no Google Drive (usuário, pelo navegador)
- [ ] Validação do usuário
- [ ] Envio no Creator Dashboard (usuário)
