# Ideias para o mapa

Ideias em aberto para refinar. **Nada aqui está decidido:** o que valer entra no [game-design.md](game-design.md).

> A ideia 2 (Trincheiras) foi a escolhida e implementada: ver a seção Mapa do GDD.

## Problema a resolver

O mapa atual é pouco variado: cerca de 285 studs de grama lisa entre cada base e um monte em formato de caixa, com 108 studs de altura e paredes retas.

A escavação continua em blocos nas três ideias. O Tunnel War serve de inspiração para o clima de guerra de túneis.

## 1. Colina em degraus (recomendada)

O monte vira um morro irregular, mais baixo, com picos e um vale no meio. Há três rotas: por cima, pelos túneis e por uma passagem lateral.

- **A favor:** dá variedade sem mudar o sistema de blocos.

Vista de cima:

```
            BASE VERMELHA
      ▪ sacos      ruína      ▪ rocha
   ════════ trincheira ═════   ════
   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓
   ▓▓ pico ▓▓▓▓  vale  ▓▓▓▓ pico ▓   passagem
   ▓▓ túnel ▓▓▓▓▓▓▓▓▓▓▓▓▓ túnel ▓    lateral
   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓
   ════   ═════ trincheira ════════
      ▪ rocha      ruína      ▪ sacos
             BASE AZUL
```

## 2. Trincheiras

O monte fica menor, e cada lado ganha valas, sacos de areia e ruínas.

- **A favor:** mais combate a céu aberto.
- **Contra:** menos escavação.
- **Atenção:** o chão hoje não é cavável, então as valas teriam de ser formadas acima dele.

## 3. Duas cristas com terra de ninguém

Cada time tem o próprio morro, com um campo aberto no meio.

- **A favor:** bom para atiradores e para o roubo de bandeira.
- **Contra:** o campo do meio é perigoso de atravessar.

## Layouts com a escavação no centro

Vistas de cima, sem escala. `▓` é terra cavável, `▪` é cobertura fixa, `░` é túnel já aberto e `⚑` é a bandeira. Cada bloco atingido vira uma peça nova, então os layouts com muita terra pedem teste no celular.

### 4. Formigueiro

Um morro mais alto (30 studs) no meio, com 2 andares de túneis já abertos e alguns sem saída. Os times terminam os caminhos cavando.

```
            BASE VERMELHA
                 ⚑
        ▪                   ▪
      ▓▓▓░▓▓▓▓▓▓▓▓▓▓▓▓▓░▓▓▓
      ▓▓▓░░░░░▓▓▓▓▓▓▓▓▓░▓▓▓
      ▓▓▓▓▓▓▓░▓▓░░░░░░░░▓▓▓
      ▓▓▓░░░░░░░░░▓▓░▓▓▓▓▓▓▓
      ▓▓▓░▓▓▓▓▓▓▓▓▓░░░░░▓▓▓
      ▓▓▓░▓▓▓▓▓▓▓▓▓▓▓▓▓░▓▓▓
        ▪                   ▪
                 ⚑
             BASE AZUL
```

### 5. Desfiladeiro

Duas encostas altas de terra nas laterais e um campo aberto no centro. O caminho rápido é pelo meio, exposto, e o seguro é cavar por dentro das encostas até sair atrás do inimigo.

```
            BASE VERMELHA
                 ⚑
      ▓▓▓▓▓               ▓▓▓▓▓
      ▓▓▓▓▓    ▪     ▪    ▓▓▓▓▓
      ▓▓▓▓▓     campo     ▓▓▓▓▓
      ▓▓▓▓▓    ▪     ▪    ▓▓▓▓▓
      ▓▓▓▓▓               ▓▓▓▓▓
                 ⚑
             BASE AZUL
```

### 6. Bunker da bandeira

Cada bandeira fica dentro de um morrinho com uma entrada só. Quem ataca entra pela porta ou cava por trás, e quem defende precisa vigiar as paredes.

```
            BASE VERMELHA
              ▓▓▓▓▓▓▓
              ▓▓ ⚑ ▓▓
              ▓▓▓░▓▓▓
                        
        ▪       ▪       ▪
            ▪       ▪
        ▪       ▪       ▪
                        
              ▓▓▓░▓▓▓
              ▓▓ ⚑ ▓▓
              ▓▓▓▓▓▓▓
             BASE AZUL
```

### 7. Três morros

Três montes lado a lado, com corredores estreitos entre eles. O do meio é baixo e rápido de atravessar, e os laterais são maciços, bons para túneis de surpresa.

```
            BASE VERMELHA
                 ⚑
        ▪                   ▪
     ▓▓▓▓▓▓▓             ▓▓▓▓▓▓▓
     ▓▓▓▓▓▓▓    ▓▓▓▓▓    ▓▓▓▓▓▓▓
     ▓alto▓▓    baixo    ▓▓alto▓
     ▓▓▓▓▓▓▓    ▓▓▓▓▓    ▓▓▓▓▓▓▓
     ▓▓▓▓▓▓▓             ▓▓▓▓▓▓▓
        ▪                   ▪
                 ⚑
             BASE AZUL
```

### 8. Muralha

Uma parede de terra de um muro ao outro, grossa e com 24 studs de altura. No começo não há passagem, e cada partida cria os próprios buracos.

- **Risco:** o começo da partida pode travar.

```
            BASE VERMELHA
                 ⚑
        ▪       ▪       ▪
            ▪       ▪
   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓
   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓
   ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓
            ▪       ▪
        ▪       ▪       ▪
                 ⚑
             BASE AZUL
```

**Sugestão:** testar primeiro o Desfiladeiro, em que cavar vira uma rota de flanco sem obrigar ninguém a cavar para jogar.

## Contra a cara de caixa (vale para qualquer ideia)

- **Altura:** entre 30 e 60 studs, em degraus de 1 bloco, que dá para subir pulando.
- **Camadas de cor:** grama no topo, terra no meio e pedra embaixo.
- **Cobertura no caminho:** algo a cada 30 ou 40 studs entre a base e o morro.
- **Pontos de referência:** uma torre ou árvore grande de cada lado, para o jogador se localizar.

## Custo

O monte foi montado como uma caixa de faixas. Um relevo novo pede remontar essas faixas e rever a posição dos túneis.

## Próximo passo

Escolher uma ideia e montar um protótipo simples em blocos no Studio, separado do mapa atual, para andar nele antes de decidir.
