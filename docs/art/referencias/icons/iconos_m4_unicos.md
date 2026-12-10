# Referencia — Iconos de los Únicos del M4

> **Uso:** prompt para generar con Gemini la imagen de referencia de los $10$ Únicos de la *slice* (`docs/gdd/05_loot_y_equipamiento.md` §8.7, issue #32). Con ella se dibujan los iconos de $32 \times 32$ en `assets/icons/unicos/`. El prompt va en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Estilo:** el de los iconos del equipo (`iconos_m4.md`): **un objeto** grande y centrado, pocas formas, silueta clara, luz desde arriba a la izquierda, fondo gris neutro liso.
* **Diseño propio por Único:** cada uno tiene una silueta propia que cuenta su efecto, sin partir de la base del tramo. Tiene que distinguirse del equipo normal de su ranura de un vistazo.
* **Acento temático por pieza:** cada Único lleva **un color propio**, sin aura ni brillo difuso. Sirve para contar el efecto y para distinguir unos Únicos de otros. La rareza la sigue marcando el marco naranja de la celda (`ui_m4.md`).

| Único | Ranura | Diseño | Acento |
| :--- | :--- | :--- | :--- |
| Filo del Martillo Compulsivo | Arma (espada) | Espada ancha y pesada con la guarda en forma de cabeza de martillo de guerra y muescas de golpes a lo largo del filo | Ascua `#fb6b1d` en las muescas |
| Quebrantacráneos del Titán | Arma (maza) | Maza enorme a dos manos, cabeza de piedra oscura con bandas de hierro y calaveras rotas incrustadas | Hueso `#c7dcd0` / `#ab947a` |
| Égida de Espinas Negras | Mano secundaria (escudo) | Escudo redondo de hierro negro erizado de espinas largas y curvas | Violeta oscuro `#6b3e75` / `#905ea9` en las espinas |
| Yelmo de la Furia Ciega | Casco | Yelmo cerrado **sin rendija** para los ojos, con dos cuernos curvos y grietas que se abren en la frente | Carmesí `#ae2334` / `#e83b3b` en las grietas |
| Manto del Asceta | Pechera | Peto liso cubierto por una tela cruzada de monje, con una cuerda de cuentas de madera; ninguna joya | Azafrán `#e6904e` / `#cd683d` en la tela |
| Garras de Sangre Seca | Guantes | Guantelete con garras largas en lugar de dedos, manchado de sangre seca | Carmesí oscuro `#6e2727` / `#ae2334` |
| Guanteletes del Clic Frenético | Guantes | Guantelete de placas pesado con el puño cerrado y chispas saltando entre los nudillos | Turquesa `#30e1b9` / `#8ff8e2` en las chispas |
| Grebas de la Carga Implacable | Botas | Botas de placas con rodilleras en forma de cabeza de carnero y aletas barridas hacia atrás | Azul acero `#4d9be6` / `#8fd3ff` |
| Talismán del Verdugo | Amuleto | Colgante con forma de hacha de verdugo de hoja ancha, colgado de una cadena | Oro `#f79617` / `#f9c22b` |
| Sello del Bucle Eterno | Anillo | Anillo formado por una serpiente que se muerde la cola (uróboros) | Esmeralda `#239063` / `#1ebc73` |

* **Paleta del sprite:** Resurrect 64, con los materiales de `iconos_m4.md` (hierro, acero, bronce, cuero, madera, hueso, contorno `#2e222f`) más el acento de cada pieza de la tabla.

## Prompt: los 10 Únicos

```text
Sheet of ten unique legendary equipment icons for a dark-fantasy RPG inventory, the same
style as the attached icon sheets, high-definition painted illustration, each a single bold
object centred in its own square cell, designed to stay readable when shrunk to 32x32
pixels: few big shapes, chunky proportions, strong clear silhouette, no fine detail. Each
item has its own distinctive shape and ONE accent colour painted on the object itself (no
glow, no aura, no light rays, no particles around it). Materials otherwise dark iron, steel,
bronze, leather and bone.
Layout: a grid of 5 columns and 2 rows, all icons the same size.
1) SWORD: a broad heavy sword, point up, its cross guard shaped like a war-hammer head, a row
   of hammered notches along the edge filled with ember orange (#fb6b1d).
2) MACE: a huge two-handed maul, the head a dark stone block bound with iron bands, broken
   bone-white skulls (#c7dcd0) set into it.
3) SHIELD: a round black iron shield bristling with long curved thorns, the thorns dark
   violet (#6b3e75, #905ea9).
4) HELMET: a closed horned helm with NO eye slit, two curved horns, cracks across the
   forehead showing crimson (#ae2334, #e83b3b).
5) CHEST: a plain breastplate wrapped in a crossed saffron monk's cloth (#e6904e, #cd683d)
   with a string of wooden prayer beads, no jewels.
6) GLOVES: a gauntlet with long claws instead of fingers, stained with dried dark crimson
   blood (#6e2727, #ae2334).
7) GAUNTLETS: a heavy plate gauntlet with a clenched fist, small hard-edged turquoise sparks
   (#30e1b9, #8ff8e2) jumping between the knuckles.
8) BOOTS: plate boots with ram-head knee guards and fins swept back, steel-blue trim
   (#4d9be6, #8fd3ff).
9) AMULET: a pendant shaped like a broad executioner's axe hanging from a chain, gold
   (#f79617, #f9c22b).
10) RING: a ring made of a serpent biting its own tail, emerald scales (#239063, #1ebc73).
Lighting: single light from the upper left, highlight on the upper-left edges, shadow on the
lower right. Plain flat neutral mid-grey background, no frames, no borders, no text, no
watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring icons; they
may not touch or overlap anywhere.
```

Se adjuntan las hojas de equipo del M4 (`docs/art/referencias/icons/img/iconos_m4/iconos_m4_equipo_t1.jpeg` y `iconos_m4_equipo_t2.jpeg`) para que el estilo, el grosor y la luz sean los mismos.

## Prompt 2: escudo, garras y grebas (rehecho)

La primera hoja no basta para tres piezas a $32 \times 32$. El escudo, de tres cuartos y rodeado de espinas, se lee como una bola con pinchos. En las garras y las grebas el acento se pierde en el gris. Esta hoja los pide **de frente, con formas planas y el acento grande**.

```text
Sheet of three unique legendary equipment icons for a dark-fantasy RPG inventory, the same
style as the attached sheet, high-definition painted illustration, each a single bold object
centred in its own square cell, designed to stay readable when shrunk to 32x32 pixels: very
few big shapes, flat colour areas, thick dark outline, no fine detail, no texture noise.
The accent colour must cover a large part of each object (a quarter of it or more), painted
on the object itself, with no glow and no aura.
Layout: 3 columns, 1 row, all icons the same size.
1) SHIELD: a round shield seen straight from the front, flat face, a thick light iron rim, a
   big domed central boss, the face black iron; six short thick thorns pointing outwards
   from the rim at even spacing, the thorns bright violet (#905ea9, #6b3e75). Clearly a
   shield, not a ball.
2) CLAW GAUNTLET: an open plate gauntlet seen from the back of the hand, light steel, four
   long curved claws spread apart, the claws and knuckles soaked in dark red dried blood
   (#ae2334, #6e2727).
3) BOOTS: ONE plate boot in side view, light steel, a big ram's head with a curled horn on
   the knee guard, wide steel-blue bands (#4d9be6, #4d65b4) on the cuff, the ankle and the
   toe.
Lighting: single light from the upper left. Plain flat neutral mid-grey background, no
frames, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring icons; they
may not touch or overlap anywhere.
```

Se adjunta la primera hoja de Únicos (`iconos_m4_unicos.jpeg`) para que el estilo siga siendo el mismo. Guarda el resultado como `docs/art/referencias/icons/img/iconos_m4/iconos_m4_unicos_2.png`.

## Prompt 3: yelmo y grebas (anchos y claros)

Tras nueve rondas del crítico, el yelmo y la greba se quedan en 5–6 de 10. Las dos son **siluetas estrechas y de acero oscuro** que se funden con el fondo rojo oscuro de la celda de Único. Aclarar el acero en el pixel art no basta: la forma tiene que venir ancha y clara desde la referencia.

```text
Sheet of two unique legendary armour icons for a dark-fantasy RPG inventory, the same style
as the attached sheet, high-definition painted illustration, each a single bold object
centred in its own square cell, designed to stay readable when shrunk to 32x32 pixels: very
few big shapes, flat colour areas, thick dark outline, no fine detail, no texture noise.
Both objects are made of LIGHT, bright polished steel (pale silver-grey, never dark iron),
so they stand out on a dark red background. Each object is WIDE and fills its cell edge to
edge: no thin or narrow silhouettes.
Layout: 2 columns, 1 row, both icons the same size.
1) HELM: a closed great helm seen straight from the front, wide and squat, as wide as it is
   tall, two thick curved horns spreading out to the sides, a dark eye slit, and one big
   jagged crack running down the face, glowing bright red (#e83b3b, #ae2334) inside, the
   crack two or three times thicker than a line.
2) GREAVE: ONE plate boot seen from the front-three-quarter view, a broad shin plate as wide
   as the boot is long, a big curled ram's horn in bright blue (#4d9be6, #8fd3ff) covering
   the whole knee guard, wide blue bands at the ankle and toe, a pointed steel toe cap.
Lighting: single light from the upper left. Plain flat neutral mid-grey background, no
frames, no text, no watermark.
Spacing rule: leave a wide empty gap of plain background between the two icons; they may
not touch or overlap anywhere.
```

Se adjunta la primera hoja de Únicos (`iconos_m4_unicos.jpeg`) para que el estilo siga siendo el mismo. Guarda el resultado como `docs/art/referencias/icons/img/iconos_m4/iconos_m4_unicos_3.png` (o `.jpeg`).

## Prompt 4: grebas rediseñadas para 32 px

Después de trece rondas la greba sigue en 5–6. A $32 \times 32$, la rodilla tiene unos 8 px, y en ese espacio no cabe una cabeza de carnero con cara y dos cuernos: se convierte en una mancha o en ruido. Por eso el rediseño parte de lo que cabe en el icono. Lleva un **único cuerno de carnero azul, grueso y enorme**, que nace en la rodillera y se enrosca hacia delante y hacia abajo, sin cara. La bota se ve de perfil, es ancha y de acero claro.

Presupuesto a 32 px: la bota ocupa unos 22 px de alto y 20 de ancho, y el cuerno unos 10 × 10 px con un trazo de 3 px. Cada forma tiene que medir al menos 3 px de grosor.

```text
Single unique legendary armour icon for a dark-fantasy RPG inventory, the same style as the
attached sheet, high-definition painted illustration, one bold object centred in a square
cell, designed to stay readable when shrunk to 32x32 pixels: very few big shapes, flat
colour areas, thick dark outline, no fine detail, no texture noise, no small ornaments.
GREAVE: ONE plate boot in pure side view, toe pointing right, made of LIGHT bright polished
steel (pale silver-grey, never dark iron), WIDE and chunky: the shin plate is as wide as
the foot is long, with a big rounded steel toe cap. From the knee guard grows ONE single
huge ram's horn in bright blue (#4d9be6, light #8fd3ff, shade #4d65b4): a thick ribbed
horn that curls forward and down in one full spiral in front of the knee, as big as the
whole upper half of the boot, its thickness a third of the shin's width. No ram face, no
head, no eyes: only the horn. One wide blue band at the ankle. Nothing else.
Lighting: single light from the upper left. Plain flat neutral mid-grey background, no
frame, no text, no watermark.
```

Se adjunta la hoja anterior (`iconos_m4_unicos_3.jpeg`) para que el acero y la luz sigan siendo los mismos. Guarda el resultado como `docs/art/referencias/icons/img/iconos_m4/iconos_m4_unicos_4.png` (o `.jpeg`).

## Cómo añadir la imagen al proyecto

1. **Exporta** desde Gemini la versión refinada en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no la pixelices.
2. **Guárdala** en la carpeta `docs/art/referencias/icons/img/iconos_m4/` como `iconos_m4_unicos.png`. Si hay variantes para elegir, añade un sufijo: `iconos_m4_unicos_a.png`, `iconos_m4_unicos_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta de referencias (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de los Únicos lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, la paso por el crítico y te enseño los iconos para aprobar.
