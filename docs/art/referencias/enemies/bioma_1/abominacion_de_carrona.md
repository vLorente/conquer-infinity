# Referencia — Abominación de Carroña

> **Uso:** prompts para generar con Gemini las imágenes de referencia de la Abominación de Carroña (minijefe del Bioma I, zonas $30$ y $80$, `docs/art/m2_combate_de_oleadas.md` §3.3). A partir de ellas se hace el sprite de $96 \times 96$ en `assets/enemies/bioma_1/abominacion_de_carrona.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** una masa de cadáveres del campo de batalla cosidos entre sí con cuerda gruesa y grapas de hierro. Forman un torso inmenso que camina sobre patas hechas de piernas humanas, como una araña de carne. Las costuras rezuman **bilis verde enfermiza**, el acento que la separa de las brasas de los otros minijefes.
* **Silueta:** torso grande y abultado en alto, sostenido por **cuatro patas** de piernas humanas dobladas, más bien separadas. Del frente salen **dos brazos enormes**, cada uno hecho de varios brazos cosidos, que acaban en puños como mazas. Una cabeza pequeña, hundida entre los hombros, mira hacia delante. No se parece al Necrófago, que es bajo y humanoide, ni a la Matriarca, que es horizontal.
* **Ojos:** pequeños y de un verde bilis apagado.
* **Ataque:** alza los dos puños por encima del torso y los descarga contra el suelo delante de ella (golpe aplastante).
* **Muerte:** se le rompen las costuras, la bilis se derrama y la masa se desmorona en un montón de cuerpos sueltos.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). La luz viene de arriba a la izquierda.
* **Tamaño:** lienzo de $96 \times 96$, con las patas en la fila $90$. Mide unos $70$ px de alto y unos $84$ px de ancho.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Carne muerta | `#694f62` / `#966c6c` / `#ab947a` / `#7f708a` |
  | Sombras y heridas | `#2e222f` / `#3e3546` / `#45293f` / `#6e2727` |
  | Cuerdas y grapas | `#4c3e24` / `#625565` / `#9babb2` |
  | Bilis | `#676633` / `#a2a947` / `#d5e04b` |
  | Contorno | `#2e222f` |

* **Variante de la zona $80$ (cambio de paleta):** sigue el criterio del Centurión Hueco. La bilis brilla más (`#676633` → `#a2a947`, `#a2a947` → `#d5e04b`, `#d5e04b` → `#fbff86`) y la carne se vuelve verde enfermizo (`#ab947a` → `#b2ba90`, `#966c6c` → `#92a984`). Se guarda aparte en `abominacion_de_carrona_variante.aseprite` (mismos 18 frames y tags). No hace falta referencia de Gemini: se hace con el cambio de paleta.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a carrion
abomination: a huge creature made of battlefield corpses stitched together with thick rope
and iron staples, shown in strict side profile, full body, facing LEFT.
Body: a massive, bulging torso of fused pale-grey and mauve dead bodies held high on FOUR
legs made of bent human legs, spread apart like a spider; from the front grow TWO huge arms,
each made of several stitched arms, ending in big fists like maces that hang down near the
ground; a small head sunk between the shoulders, looking forward, with two small dull bile-
green eyes. Sickly bile-green fluid seeps from the stitches and wounds, in a few clear spots.
Pose: standing still, heavy and menacing, fists resting near the ground in front.
Lighting: single warm light from the upper left, rim of light along the top of the torso.
No flies, no dripping puddles, no loose limbs. Mood: dark fantasy, an old battlefield at
dusk.
Composition: the whole figure inside the frame with margin, legs and fists not cropped,
clean readable silhouette with visible gaps between the legs, plain flat neutral mid-grey
background, no ground texture, no scenery, no cast shadow, no text, no watermark. Aspect
ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que la abominación sea la misma.

```text
Character sheet, same carrion abomination as the attached image, identical design, colours,
scale and lighting (light from the upper left), high-definition realistic drawing, strict
side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows, no flies,
no text. Seven poses in a single row, evenly spaced with wide gaps, the same scale, all
standing on one shared ground line:
1) attack wind-up start: torso rearing back, both fists rising;
2) attack wind-up: both fists raised high above the torso, front legs lifted slightly;
3) attack slam: both fists smashing down onto the ground in front, torso lunging forward
   and low;
4) attack impact: fists pressed into the ground, a small burst of bile from the stitches;
5) attack recovery start: fists lifting off the ground, torso rising;
6) attack recovery: back into the base pose;
7) hit flinch: torso jerked back and up, arms flung out, bile spurting from one stitch.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same carrion abomination as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no flies, no text. Six poses in a single row, evenly spaced
with wide gaps, the same scale, on one shared ground line:
1) struck: torso thrown back, the stitches tearing open and spilling bile;
2) collapsing: the legs buckling, the torso sagging, arms coming loose;
3) falling apart: the torso splitting along the seams, bodies sliding off, all still
   touching;
4) a heap of loose corpses and torn rope on the ground, bile pooled in the middle;
5) the same heap settling lower;
6) final rest: a low, still mound of bodies, the bile dull and dark.
Keep every pose a single connected shape: limbs and bodies stay in one pile, nothing
flying.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (un puño o una pata), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* **Huecos entre las patas.** A $96$ px las cuatro patas tienen que leerse separadas; si en la referencia se pegan, se pide otra versión con las patas más abiertas.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $96 \times 96$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* La bilis no debe confundirse con la carne: si la reducción la apaga, se refuerza como las brasas del Centurión.
* Las animaciones son `idle` (4, respiración sobre la base), `attack` (6), `hit` (2: la pose 7 y la base) y `death` (6).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_1/img/abominacion_de_carrona/` (créala si no existe) con estos nombres:
   * Pose base: `abominacion_de_carrona_base.png`.
   * Hoja de `attack` + `hit`: `abominacion_de_carrona_poses_attack.png`.
   * Hoja de `death`: `abominacion_de_carrona_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `abominacion_de_carrona_base_a.png`, `abominacion_de_carrona_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de la abominación lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
