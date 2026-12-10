# Referencia — Portaestandarte Maldito

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Portaestandarte Maldito (minijefe del Bioma I, zonas $40$ y $90$, `docs/art/m2_combate_de_oleadas.md` §3.3). A partir de ellas se hace el sprite de $96 \times 96$ en `assets/enemies/bioma_1/portaestandarte_maldito.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** un **sacerdote de guerra** muerto. Es un esqueleto alto envuelto en una **túnica larga con capucha**, rasgada y deshilachada en el bajo, con **cadenas** cruzadas sobre el pecho y **amuletos** de hueso y metal colgando. No lleva armadura pesada. Porta como una reliquia el **vexillum maldito**: un asta con travesaño de la que cuelga un paño cuadrado, rasgado y ardiendo por los bordes con **fuego púrpura**. Ese fuego violeta lo separa de las brasas naranjas del resto del bioma.
* **Silueta:** alta y estrecha. La túnica se abre hasta el suelo y le da forma triangular, con la capucha puntiaguda arriba. El asta del estandarte, más alta que él, marca una vertical clara, y el paño queda por encima de la cabeza. Así no se confunde con el Centurión (armadura y escudo torre) ni con el Legionario Caído (esqueleto con lanza y casco).
* **Ojos:** dos puntos de fuego púrpura en las cuencas de la calavera, en la sombra de la capucha.
* **Ataque:** alza el estandarte con las dos manos y lo descarga como un mazo contra el suelo delante de él (golpe con el asta).
* **Muerte:** los huesos ceden y la túnica se desploma vacía en un montón con las cadenas y los huesos. El estandarte cae al suelo y su fuego se apaga.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe), con el asta en la mano adelantada. La luz viene de arriba a la izquierda, y además está el resplandor violeta del paño.
* **Tamaño:** lienzo de $96 \times 96$, con el bajo de la túnica en la fila $90$. El sacerdote mide unos $60$ px de alto; con el estandarte llega cerca del borde superior.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Túnica | `#2e222f` / `#3e3546` / `#45293f` / `#625565` |
  | Hueso | `#c7dcd0` / `#ab947a` / `#966c6c` |
  | Cadenas y amuletos | `#7f708a` / `#9babb2` |
  | Paño del estandarte | `#6e2727` / `#7a3045` |
  | Asta (madera) | `#4c3e24` / `#694f62` |
  | Fuego maldito | `#6b3e75` / `#905ea9` / `#a884f3` / `#eaaded` |
  | Contorno | `#2e222f` |

* **Variante de la zona $90$ (cambio de paleta):** sigue el criterio del Centurión Hueco. El fuego pasa a casi blanco (`#6b3e75` → `#905ea9`, `#905ea9` → `#a884f3`, `#a884f3` → `#eaaded`) y la túnica baja un tono (`#625565` → `#3e3546`, `#45293f` → `#2e222f`). El paño carmesí del estandarte pasa a negro violeta (`#6e2727` → `#45293f`, `#7a3045` → `#6b3e75`). Se guarda aparte en `portaestandarte_maldito_variante.aseprite` (mismos 18 frames y tags). No hace falta referencia de Gemini: se hace con el cambio de paleta.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a cursed standard-
bearer: an undead war priest, a tall skeleton wrapped in a long dark hooded robe, torn and
frayed at the hem, which flares out down to the ground; iron chains crossed over the chest
and amulets of bone and metal hanging from them; no armour. The skull shows under the
pointed hood, with two small violet fire eyes in the sockets; bony hands. Shown in strict
side profile, full body, facing LEFT.
He holds upright a cursed vexillum in his front hand like a holy relic: a tall wooden pole,
taller than him, with a crossbar at the top from which hangs a square dark-crimson cloth
banner, torn and burning along its edges with VIOLET-PURPLE fire.
Pose: standing tall and still, the pole held vertical beside him with its foot on the
ground, the banner above his head.
Lighting: single warm light from the upper left, plus a violet glow from the burning banner
on the hood and shoulders. The fire stays on the banner edges: no smoke, no flying sparks,
no loose flames. Mood: dark fantasy, an old battlefield at dusk.
Composition: the whole figure and the whole banner inside the frame with margin, nothing
cropped, clean readable silhouette, plain flat neutral mid-grey background, no ground
texture, no scenery, no cast shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el sacerdote sea el mismo.

```text
Character sheet, same cursed standard-bearer war priest as the attached image, identical
design, colours, scale and lighting (light from the upper left), high-definition realistic
drawing, strict side profile facing LEFT, plain flat neutral mid-grey background, no cast
shadows, no smoke, no loose sparks, no text. Seven poses in a single row, evenly spaced with
wide gaps, the same scale, all standing on one shared ground line:
1) attack wind-up start: both hands gripping the pole, lifting it off the ground;
2) attack wind-up: the banner raised high overhead and tilted back, body leaning back;
3) attack swing: the pole swinging down forward in an arc, the burning banner trailing;
4) attack impact: the pole head slammed into the ground in front of him, body bent forward,
   the violet fire flaring on the banner;
5) attack recovery start: pulling the pole back up;
6) attack recovery: back to the base pose, the banner upright;
7) hit flinch: hood and shoulders knocked back, one arm flung out, the robe swaying, the
   banner tilting backwards.
Every pose keeps the whole pole and banner inside its own space.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same cursed standard-bearer war priest as the attached image, identical
design, colours, scale and lighting, strict side profile facing LEFT, plain flat neutral
mid-grey background, no cast shadows, no smoke, no text. Six poses in a single row, evenly
spaced with wide gaps, the same scale, on one shared ground line:
1) struck: thrown back, the hood falling off the skull, the banner fire flaring violet;
2) buckling: knees giving way, leaning on the pole, the banner sagging;
3) collapsing: falling to the knees inside the robe, the pole tipping over;
4) the empty robe collapsed in a heap with chains and bones, the pole lying across it, the
   banner fire small and dim;
5) the same heap settling lower, the banner fire almost out;
6) final rest: the heap of robe, chains, bones and the fallen banner, cold, no fire.
Keep every pose a single connected shape: the pole and the banner touch the heap, nothing
flying.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (el asta o el paño), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* **Altura del estandarte.** En la pose de carga el estandarte va muy alto: si no cabe en $96$ px, esa hoja se reduce un poco más que la base o se recorta el extremo del asta.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $96 \times 96$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* El fuego púrpura no debe confundirse con la túnica oscura ni con el paño carmesí. Si la reducción lo apaga, se refuerza como las brasas del Centurión, con núcleo claro y borde violeta.
* Las animaciones son `idle` (4, respiración sobre la base, con el fuego parpadeando), `attack` (6), `hit` (2: la pose 7 y la base) y `death` (6).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_1/img/portaestandarte_maldito/` (créala si no existe) con estos nombres:
   * Pose base: `portaestandarte_maldito_base.png`.
   * Hoja de `attack` + `hit`: `portaestandarte_maldito_poses_attack.png`.
   * Hoja de `death`: `portaestandarte_maldito_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `portaestandarte_maldito_base_a.png`, `portaestandarte_maldito_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del portaestandarte lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
