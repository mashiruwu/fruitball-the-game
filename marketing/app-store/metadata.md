# App Store text, version 3.0

Paste each block into App Store Connect for its language. Limits: name and subtitle 30 characters,
keywords 100 (comma separated, no spaces after commas, no words already in the name),
promotional text 170, What's New and description 4,000. `check-metadata.py` checks these limits.

No real player, club or league names appear here on purpose: the in-game parody players are a
review risk under guideline 5.2.1, and putting their real names in metadata would make it worse.

## English (U.S.)

**Name:** Juggling Fruits

**Subtitle:** Keepie uppie with fruit

**Keywords:** keepy uppy,keepie uppie,soccer,football,kick,ball,arcade,casual,tap,skill,freestyle,one tap

**Promotional Text**

```
Version 3.0 is here: a brand-new look, real kick physics, sound effects and 12 funny players to unlock. How many kicks can you do?
```

**What's New**

```
A whole new Juggling Fruits!
• Brand-new art, drawn from scratch
• Real kick physics: every fruit bounces its own way
• PERFECT kicks in a row score up to five times as much
• Three daily missions that pay coins
• 12 funny players to unlock with your coins
• Sound effects, with a mute button
• Now in Portuguese and Spanish
```

**Description**

```
Keep the fruit in the air! Tap to kick and don't let it hit the grass.

Juggling Fruits is a one-tap keepie uppie game. Time each kick as the fruit drops, keep the streak alive and beat your best score.

EVERY FRUIT FEELS DIFFERENT
Oranges bounce, lemons skid, watermelons are heavy and pineapples tumble off their crown. A new fruit comes in every 10 points, and the game speeds up as you go.

PERFECT KICKS
Strike the fruit square and fast for a PERFECT. Land several in a row and each one scores up to five times as much.

DAILY MISSIONS
Three small goals every day, each one paying extra coins.

UNLOCK PLAYERS
Every kick earns a coin. Spend them on 12 funny players, each with their own kit and hairstyle.

CHALLENGE YOUR FRIENDS
Climb the Game Center ranking and show who has the best touch.

• One-tap controls, easy to learn, hard to master
• Short runs, perfect for a quick break
• Sound effects that respect the silent switch
• Free to play, with ads

The players are parodies made for fun and are not affiliated with any real player, club or league.
```

## Portuguese (Brazil)

**Name:** Juggling Fruits

**Subtitle:** Embaixadinhas com frutas

**Keywords:** embaixadinha,futebol,bola,chute,fruta,arcade,casual,toque,habilidade,freestyle,craque

**Promotional Text**

```
Chegou a versão 3.0: visual novo, física de chute de verdade, efeitos sonoros e 12 jogadores divertidos para liberar. Quantas embaixadinhas você faz?
```

**What's New**

```
Um Juggling Fruits todo novo!
• Arte nova, desenhada do zero
• Física de chute de verdade: cada fruta quica do seu jeito
• Chutes PERFEITOS em sequência valem até cinco vezes mais
• Três missões por dia que dão moedas
• 12 jogadores divertidos para liberar com suas moedas
• Efeitos sonoros, com botão de mudo
• Agora em português e espanhol
```

**Description**

```
Não deixe a fruta cair! Toque para chutar e não deixe ela tocar a grama.

Juggling Fruits é um jogo de embaixadinhas com um toque só. Acerte o tempo de cada chute enquanto a fruta cai, mantenha a sequência e bata seu recorde.

CADA FRUTA É DIFERENTE
A laranja quica, o limão escorrega, a melancia é pesada e o abacaxi tomba pela coroa. Uma fruta nova chega a cada 10 pontos, e o jogo acelera conforme você avança.

CHUTES PERFEITOS
Acerte a fruta em cheio e com força para um PERFEITO. Faça vários seguidos e cada um vale até cinco vezes mais.

MISSÕES DO DIA
Três metas curtas por dia, cada uma com moedas extras.

LIBERE JOGADORES
Cada embaixadinha vale uma moeda. Troque por 12 jogadores divertidos, cada um com seu uniforme e cabelo.

DESAFIE SEUS AMIGOS
Suba no ranking do Game Center e mostre quem tem o melhor toque de bola.

• Controle com um toque, fácil de aprender e difícil de dominar
• Partidas curtas, perfeitas para uma pausa rápida
• Efeitos sonoros que respeitam o modo silencioso
• Grátis, com anúncios

Os jogadores são paródias feitas por diversão e não têm vínculo com nenhum jogador, clube ou liga reais.
```

## Spanish (Spain and Mexico)

**Name:** Juggling Fruits

**Subtitle:** Toques con frutas

**Keywords:** toques,dominadas,fútbol,balón,pelota,patear,fruta,arcade,casual,habilidad,freestyle,crack

**Promotional Text**

```
Llega la versión 3.0: nuevo diseño, física de patada real, efectos de sonido y 12 jugadores divertidos para desbloquear. ¿Cuántos toques puedes dar?
```

**What's New**

```
¡Un Juggling Fruits totalmente nuevo!
• Arte nuevo, dibujado desde cero
• Física de patada real: cada fruta rebota a su manera
• Los toques PERFECTOS seguidos valen hasta cinco veces más
• Tres misiones al día que dan monedas
• 12 jugadores divertidos para desbloquear con tus monedas
• Efectos de sonido, con botón para silenciar
• Ahora en portugués y español
```

**Description**

```
¡Que la fruta no toque el suelo! Toca la pantalla para patear y mantenla en el aire.

Juggling Fruits es un juego de toques con un solo dedo. Calcula cada patada mientras la fruta cae, mantén la racha y supera tu récord.

CADA FRUTA ES DISTINTA
La naranja rebota, el limón resbala, la sandía pesa y la piña se tambalea sobre su corona. Cada 10 puntos llega una fruta nueva, y el juego se acelera a medida que avanzas.

TOQUES PERFECTOS
Golpea la fruta de lleno y con fuerza para lograr un PERFECTO. Encadena varios y cada uno vale hasta cinco veces más.

MISIONES DIARIAS
Tres metas cortas cada día, cada una con monedas extra.

DESBLOQUEA JUGADORES
Cada toque te da una moneda. Gástalas en 12 jugadores divertidos, cada uno con su equipación y peinado.

RETA A TUS AMIGOS
Sube en la clasificación de Game Center y demuestra quién tiene el mejor toque.

• Controles de un solo toque, fáciles de aprender y difíciles de dominar
• Partidas cortas, ideales para un descanso
• Efectos de sonido que respetan el modo silencio
• Gratis, con anuncios

Los jugadores son parodias hechas por diversión y no tienen relación con ningún jugador, club o liga reales.
```

## Screenshots

`screenshots/<language>/1-start.png` to `5-gameover.png`, 1320 x 2868 (iPhone 6.9"). App Store Connect
scales them down for smaller iPhones. To redo them:

1. Build Debug for the simulator.
2. `./capture.sh <simulator-udid> <path/to/jugglingfruits.app> <screens-dir>` on an iPhone 17 Pro Max simulator.
3. `./compose.sh <screens-dir> screenshots`
