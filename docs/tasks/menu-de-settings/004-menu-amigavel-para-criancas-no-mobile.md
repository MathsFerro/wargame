# 004 - Menu amigável para crianças no mobile

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original
"Nas settings, deixe o mais amigável possível com foco no público infantil e público mobile."

Depende da [001](001-menu-salvamento-e-volumes.md) e mexe nos mesmos arquivos da [002](002-sensibilidade-no-mouse-e-no-toque.md) e da [003](003-graficos-low-high.md).

### Objetivo
Uma criança no celular entende e ajusta as settings sem precisar de precisão no dedo nem de ler muito.

### Escopo
- Controles maiores: bolinha e trilho maiores e botões `−` e `+` ao lado de cada controle deslizante.
- Textos simples e um ícone em cada ajuste e categoria (ex.: `Look Speed` e `Aim Speed` no lugar de "Sensitivity").
- Menu, letras e botão de fechar maiores.
- Botão `Reset`, que volta todos os ajustes ao padrão com um toque.

### Fora de escopo
- Mudar cores ou o estilo da tela: continua o da referência `docs/refs/ui/Loadout/`.
- Ajustes novos e mudança nas faixas. Nos padrões, só a sensibilidade de mira mudou, para 70% (decisão do usuário).
- Outras telas.

### Regras e decisões
- Textos em inglês.
- Passo dos botões `−` e `+` (valores iniciais, em config): 10 nos volumes e 5 na sensibilidade. Arrastar continua com o passo de hoje.
- Alvos de toque com pelo menos 44 px.
- O menu precisa caber em 667x375 e não cobrir os botões de ação, o pulo nem o círculo do analógico de movimento; o que não couber rola. Ele pode cobrir a barra de itens, já que a troca de item fica bloqueada com o menu aberto.
- Ícones sem precisar subir imagens: desenhados por código ou com símbolos da fonte.
- `Reset` passa pela mesma validação e pelo mesmo salvamento dos outros ajustes.
- Padrões da sensibilidade: 100% sem mirar e 70% mirando, sem redução automática pelo campo de visão.

## Plano de execução

1. Medidas, passos e rótulos em `src/shared/SettingsConfig.luau`.
2. Controle deslizante com `−` e `+` e alvos maiores, em `src/client/Settings/`.
3. Rótulos, ícones e tamanho do painel.
4. Botão `Reset`, respeitando o rate limit do server.
5. Atualizar a seção "Menu de Settings" do `docs/game-design.md`.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Celular | Abrir o menu no emulador em 667x375 | Cabe inteiro, sem cobrir os botões de ação e o pulo |
| 2 | `−` e `+` | Tocar até os limites | O valor muda pelo passo e para no mínimo e no máximo |
| 3 | Arrastar | Arrastar cada controle | Funciona sem rolar a lista junto |
| 4 | `Reset` | Mudar tudo, tocar em `Reset`, sair e voltar | Tudo volta ao padrão e continua assim |
| 5 | Tela de loadout | Abrir o menu sobre ela | O menu fica legível e fecha normalmente |
| 6 | PC | Repetir 2 a 4 com o mouse | Mesmo resultado |

## Critérios de aceite

- [ ] Todo ajuste pode ser feito só tocando em botões.
- [ ] Cada ajuste e categoria tem ícone e rótulo simples.
- [ ] O menu cabe no celular com os alvos maiores.
- [ ] `Reset` restaura e salva os padrões.

## Checklist

### Implementação
- [x] Medidas, passos e rótulos no config
- [x] Controles maiores com `−` e `+`
- [x] Ícones e textos simples
- [x] Menu, letras e botão de fechar maiores
- [x] Botão `Reset`
- [x] `docs/game-design.md` atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **erro**. Passou: cabe em 667x375 sem cobrir os botões de ação, `−` e `+`, arrastar, deslizar na vertical sem mudar o valor, `Reset` salvo, tiro bloqueado com o menu aberto. Falta: tocar até os limites.
- 2026-12-30, Studio (até 4 clients locais e emulador de celular): resultado **passou**. Em 667x375, `RESET` fica inteiro e tocável (BUG-1 retestado); `−` e `+` andam 10 e param em 0% e 100%.

## Bugs encontrados

- [x] BUG-1 (baixa): em 667x375, com o botão de chat do Roblox visível, os botões do topo cobrem metade do `RESET`. `src/client/Settings/`.

## Pendências e observações

- A implementação começa depois do QA da task 002, para não mudar o menu durante o teste.
