# Referencia — Iconos del M2 (recursos, Nodos Menores y marcos)

> **Uso:** prompts para generar con Gemini las imágenes de referencia de los iconos del M2 (`docs/art/m2_combate_de_oleadas.md` §5). A partir de ellas se dibujan los iconos de $32 \times 32$ (recursos y Nodos Menores) y los marcos de $40 \times 40$ en `assets/icons/`. Los prompts van en inglés porque los modelos de imagen los siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Estilo:** cada icono es **un objeto simbólico** grande y centrado, con pocas formas y silueta clara. Nada de texto, números ni el símbolo `%`: el porcentaje lo pone la interfaz.
* **Fondo transparente** en el sprite final. En la referencia, fondo gris neutro liso para poder recortarlo.
* **Luz:** desde arriba a la izquierda, con un brillo en el borde superior izquierdo y la sombra abajo a la derecha.
* **Oro:** monedas antiguas de oro apiladas (`#f9c22b`, `#fbb954`, `#f79617`, sombra `#9e4539`).
* **Experiencia (XP):** orbe de alma **turquesa** con un núcleo casi blanco y un halo suave (`#0b8a8f`, `#0eaf9b`, `#30e1b9`, `#8ff8e2`). Se separa del oro y de las brasas del Bioma I.
* **Nodos Menores** (un objeto por estadística):

| Nodo | Objeto |
| :--- | :--- |
| Fuerza | Puño cerrado con guantelete |
| `%` Daño físico | Espada recta, punta hacia arriba |
| `%` Velocidad de ataque | Espada en diagonal con estela de movimiento |
| `%` DPS al clic | Mano con guantelete golpeando, con un destello de impacto |
| `%` Precisión | Diana con una flecha clavada en el centro |
| `%` Armadura | Coraza (peto) de acero |
| `%` Bloqueo | Escudo redondo de madera con borde de acero (el del Guerrero) |
| `%` Vida máxima | Corazón rojo |
| `%` Regeneración | Corazón rojo con una gota verde que lo cura |
| `%` Límite de Robo de Vida | Colmillo con una gota de sangre |
| *Embestida* | Bota acorazada en zancada con líneas de velocidad hacia delante |

* **Marcos de nodo** (el icono va dentro, el centro queda vacío): se distinguen por silueta y no solo por color.

| Marco | Forma |
| :--- | :--- |
| Menor | Aro de hierro sencillo y fino |
| Notable | Aro más grueso con remaches de oro |
| *Keystone* | Hexágono de piedra con grietas de brasa |
| Maestría | Rombo de bronce con hojas de laurel |

* **Paleta del sprite:** Resurrect 64. Acero `#7f708a` / `#9babb2` / `#c7dcd0`, madera `#4c3e24` / `#9e4539` / `#cd683d`, carmesí `#6e2727` / `#ae2334` / `#e83b3b`, verde curación `#1ebc73` / `#91db69`, contorno `#2e222f`.

## Prompt 1: recursos (oro y XP)

```text
Two game icons for a dark-fantasy RPG, high-definition painted illustration, each a single
bold object centred in its own square cell, designed to stay readable when shrunk to
32x32 pixels: few big shapes, chunky proportions, strong clear silhouette, no fine detail.
1) GOLD: a small stack of three or four thick, worn ancient gold coins with a simple stamped
   rim, slightly fanned, warm gold (#f9c22b, #fbb954, #f79617) with dark rust-brown shadows
   (#9e4539).
2) EXPERIENCE: a glowing soul orb, a sphere of turquoise light (#0b8a8f, #0eaf9b, #30e1b9)
   with an almost white core (#8ff8e2) and a soft glow, a few wisps curling around it.
Lighting: single light from the upper left, highlight on the upper-left edge, shadow on the
lower right. Both icons the same size, side by side in one row, plain flat neutral mid-grey
background, no frame, no border, no text, no numbers, no watermark.
Spacing rule: leave a wide empty gap of plain background between the two icons; they may
not touch or overlap anywhere, glow included.
```

## Prompt 2: Nodos Menores (11 iconos)

```text
Sheet of eleven game icons for the passive skill tree of a dark-fantasy RPG, high-definition
painted illustration in one consistent style, each a single bold object centred in its own
square cell, designed to stay readable when shrunk to 32x32 pixels: few big shapes, chunky
proportions, strong clear silhouette, no fine detail. Battle-worn materials: dark steel,
old wood, leather, dull crimson. Saturated colour only for glow, blood and healing.
Layout: a grid of 4 columns and 3 rows, the last cell empty, all icons the same size.
1) STRENGTH: a clenched fist in a steel gauntlet, knuckles forward.
2) PHYSICAL DAMAGE: a straight steel sword, point up, crimson-wrapped grip.
3) ATTACK SPEED: the same sword swung diagonally, with a bold curved motion trail behind it.
4) CLICK DAMAGE: a steel gauntlet punching forward with a bright star-shaped impact flash at
   the knuckles.
5) ACCURACY: a round archery target with an arrow stuck in the bullseye.
6) ARMOUR: a steel breastplate (cuirass) seen from the front.
7) BLOCK: a round wooden shield with a steel rim and a steel boss in the centre.
8) MAXIMUM LIFE: a full red heart (#ae2334, #e83b3b, shadow #6e2727).
9) LIFE REGENERATION: the same red heart with a bright green healing droplet (#1ebc73,
   #91db69) on its upper right.
10) LIFE LEECH LIMIT: a long white fang with a drop of dark red blood falling from its tip.
11) CHARGE: an armoured boot in mid-stride, kicking forward, with three bold speed lines
    trailing behind it.
Lighting: single light from the upper left, highlight on the upper-left edges, shadow on the
lower right. Plain flat neutral mid-grey background, no frames, no borders, no text, no
numbers, no percent signs, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring icons. No two
icons may touch or overlap anywhere, including trails, glows, drops and sparks; if needed,
make the whole sheet larger instead of squeezing them.
```

## Prompt 3: marcos de nodo

```text
Sheet of four empty frames for the nodes of a passive skill tree in a dark-fantasy RPG,
high-definition painted illustration in one consistent style, seen straight from the front,
each frame centred in its own square cell with an EMPTY centre (plain background inside),
designed to stay readable when shrunk to 40x40 pixels: thick, simple shapes, no fine detail.
1) MINOR: a plain thin ring of dark forged iron (#3e3546, #625565, #7f708a).
2) NOTABLE: a thicker ring of dark iron studded with four gold rivets at the top, bottom,
   left and right (#f9c22b, #f79617).
3) KEYSTONE: a heavy hexagonal frame of dark stone with glowing ember-orange cracks
   (#fb6b1d, #f9c22b) running through it.
4) MASTERY: a diamond-shaped (rhombus) frame of old bronze (#9e4539, #cd683d, #fbb954)
   wrapped with small laurel leaves on its sides.
The four frames the same overall size, the minor ring the thinnest. Lighting: single light
from the upper left, highlight on the upper-left edges, shadow on the lower right.
Layout: one row of four. Plain flat neutral mid-grey background, no icons inside, no text,
no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring frames; they
may not touch or overlap anywhere.
```

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/icons/img/iconos_m2/` (créala si no existe) con estos nombres:
   * Recursos: `iconos_m2_recursos.png`.
   * Nodos Menores: `iconos_m2_nodos.png`.
   * Marcos: `iconos_m2_marcos.png`.
   * Si hay variantes para elegir, añade un sufijo: `iconos_m2_nodos_a.png`, `iconos_m2_nodos_b.png`...
   * Si rehaces un icono suelto, guárdalo con su nombre: `iconos_m2_nodo_embestida.png`.
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de los iconos lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso las referencias a pixel art y te enseño los iconos para aprobar.
