# Referencia — Moscardón del Pantano

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Moscardón del Pantano (enemigo básico del Bioma II, `docs/art/m3_jefes_y_defensa.md` §1.2). A partir de ellas se hace el sprite de $64 \times 64$ en `assets/enemies/bioma_2/moscardon_del_pantano.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** tábano gigante del pantano, siempre en vuelo. Silueta **flotante**, como el Cuervo de Batalla del Bioma I.
* **Cuerpo:** tórax peludo y oscuro y un **abdomen hinchado y segmentado** con un brillo turquesa por dentro, que se ve entre los segmentos. Tiene seis patas finas y peludas que cuelgan bajo el cuerpo.
* **Cabeza:** ojos compuestos enormes, de color verde bronce con reflejos, y una **trompa larga y rígida** como un estilete, apuntando hacia delante y abajo. La trompa es su rasgo de lectura.
* **Alas:** dos alas membranosas sucias, grisáceas y medio transparentes, con nervios oscuros. En pixel art van opacas, en gris claro con los nervios marcados.
* **Ataque:** embiste hacia delante y clava la trompa.
* **Muerte:** las alas dejan de batir, cae en espiral y queda patas arriba en el suelo.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz fría desde arriba a la izquierda.
* **Altura de vuelo:** media altura, igual que el Cuervo. El cuerpo flota unos $12$–$20$ px por encima del suelo. No lleva sombra dibujada.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Tórax y patas | `#2e222f` / `#313638` / `#3e3546` |
  | Abdomen | `#374e4a` / `#0b5e65` |
  | Brillo del abdomen | `#0eaf9b` / `#30e1b9` |
  | Ojos | `#676633` / `#a2a947` |
  | Trompa | `#45293f` / `#7f708a` |
  | Alas | `#9babb2` / `#c7dcd0` con nervios `#625565` |
  | Contorno | `#2e222f` |

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a giant swamp
horsefly in flight, shown in strict side profile, full body, facing LEFT.
Body: a hairy dark thorax and a bloated, segmented abdomen with a turquoise glow showing
from inside between the segments (#30e1b9). Six thin, hairy legs hanging below the body.
Huge bronze-green compound eyes with an oily sheen, and a long, rigid, needle-like
proboscis pointing forward and slightly down, as long as the head and thorax together.
Two dirty, greyish, translucent membranous wings with dark veins, held above the back.
Pose: hovering in mid-air, body level, wings raised, proboscis pointing forward.
Lighting: single cold, pale blue-grey light from the upper left, rim of light along the
top of the wings and the back, core shadows to the lower right. Mood: dark fantasy, a
drowned forest at night.
Composition: the whole insect inside the frame with margin, wing tips and legs not
cropped, clean readable silhouette, plain flat neutral mid-grey background, no ground, no
scenery, no cast shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `idle` (aleteo)

Se adjunta la imagen base aprobada para que el moscardón sea el mismo.

```text
Character sheet, same horsefly as the attached image, identical design, colours, scale
and lighting (cold light from the upper left), high-definition realistic drawing, strict
side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows, no
text. Four poses in a single row, evenly spaced with wide gaps, the same scale, the body
at the same height in every pose, showing one hovering wing-beat cycle:
1) wings fully raised above the back;
2) wings halfway down, level with the body;
3) wings fully down, below the level of the body;
4) wings rising again, halfway up.
The body, legs and proboscis stay the same in all four poses; only the wings move.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including wings, legs and the proboscis;
if a pose is long, make the whole row wider instead of squeezing or overlapping the
figures.
```

## Prompt de la hoja de poses: `attack` + `hit`

```text
Character sheet, same horsefly as the attached image, identical design, colours, scale
and lighting (cold light from the upper left), high-definition realistic drawing, strict
side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows, no
text. Six poses in a single row, evenly spaced with wide gaps, the same scale:
1) attack anticipation: pulling back and up, body tilted tail-down, proboscis raised,
   abdomen glowing brighter;
2) attack charge: darting forward, body level and stretched, wings swept back, legs
   tucked, proboscis aimed straight forward;
3) attack stab: at full reach, the proboscis thrust forward and down, legs reaching
   forward;
4) attack pull-back: drawing back, wings beating, proboscis raised;
5) attack recovery: back in the hovering base pose;
6) hit flinch: knocked back and tilted, wings thrown up in disarray, legs curled,
   proboscis pointing up.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including wings, legs and the proboscis;
if a pose is long, make the whole row wider instead of squeezing or overlapping the
figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same horsefly as the attached image, identical design, colours, scale
and lighting, strict side profile facing LEFT, plain flat neutral mid-grey background, no
cast shadows, no text. Five poses in a single row, evenly spaced with wide gaps, the same
scale:
1) struck in mid-air: body twisted, one wing bent, legs splayed;
2) falling: spiralling down head-first, wings crumpled;
3) hitting the ground: on its side on the ground line, one wing still raised;
4) on its back on the ground, legs curled up in the air;
5) final rest: lying still on its back, the abdomen glow gone, wings flat on the ground.
Poses 3 to 5 rest on one shared ground line.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including wings, legs and the proboscis;
if a pose is long, make the whole row wider instead of squeezing or overlapping the
figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (sobre todo las alas o la trompa), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $64 \times 64$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* El moscardón mide unos $40$ px de largo con la trompa. Las poses en vuelo se anclan por el centro (`mid`) y no por los pies. El cuerpo queda entre las filas $30$ y $45$, a unos $12$–$20$ px por encima del suelo (fila 59).
* La trompa se conserva como una línea de $1$ px; si la reducción la corta, se repinta continua.
* Las alas van opacas: en pixel art no hay transparencia parcial.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_2/img/moscardon_del_pantano/` (créala si no existe) con estos nombres:
   * Pose base: `moscardon_del_pantano_base.png`.
   * Hoja de `idle`: `moscardon_del_pantano_poses_idle.png`.
   * Hoja de `attack` + `hit`: `moscardon_del_pantano_poses_attack.png`.
   * Hoja de `death`: `moscardon_del_pantano_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `moscardon_del_pantano_base_a.png`, `moscardon_del_pantano_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del moscardón lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
