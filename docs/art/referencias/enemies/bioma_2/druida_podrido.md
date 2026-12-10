# Referencia — Druida Podrido

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Druida Podrido (minijefe del Bioma II, zonas $140$ y $190$, `docs/art/m3_jefes_y_defensa.md` §1.3). A partir de ellas se hace el sprite de $96 \times 96$ en `assets/enemies/bioma_2/druida_podrido.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md` con el bloque de región del Bioma II.

## Decisiones de diseño ya tomadas

* **Concepto:** el chamán que guardaba el bosque antes de la crecida, podrido y cubierto de hongos, que ahora sirve al pantano.
* **Silueta:** alta y vertical. La coronan las **astas de un cráneo de ciervo**, que lleva como máscara, con hongos luminosos creciendo en ellas. Las astas son su rasgo de lectura. Sujeta un **bastón de rama retorcida** más alto que él.
* **Cómo se distingue del Portador de Esporas:** el Portador lleva un sombrero de seta redondo y ancho. El Druida lleva astas ramificadas y un bastón, y su silueta es puntiaguda.
* **Cuerpo:** delgado y encorvado. Lleva un manto de musgo, hojas podridas y pieles. Los brazos son de corteza gris con dedos como raíces. Por los huecos del cráneo de ciervo brillan dos ojos turquesa.
* **Ataque:** clava el bastón en el suelo. Delante de él brotan **raíces con espinas** que salen del suelo hacia el héroe.
* **Muerte:** se encoge, el cráneo se le cae y el cuerpo se deshace en musgo y hojas. Queda el bastón en pie, apagándose.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz fría desde arriba a la izquierda.
* **Tamaño:** lienzo de $96 \times 96$, con los pies en la fila $90$. Mide unos $64$ px hasta lo alto de las astas. El bastón llega a unos $72$ px.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Manto de musgo | `#313638` / `#374e4a` / `#547e64` |
  | Pieles y hojas | `#4c3e24` / `#676633` |
  | Corteza (brazos y bastón) | `#45293f` / `#694f62` / `#966c6c` |
  | Cráneo y astas | `#ab947a` / `#c7dcd0` |
  | Raíces con espinas | `#4c3e24` / `#694f62` |
  | Hongos y ojos | `#0eaf9b` / `#30e1b9` / `#8ff8e2` |
  | Contorno | `#2e222f` |

* **Variante de la zona $190$ (cambio de paleta):** los hongos y los ojos pasan de turquesa a **violeta** (`#0eaf9b` → `#6b3e75`, `#30e1b9` → `#905ea9`, `#8ff8e2` → `#a884f3`). El manto pasa de verde a gris violáceo (`#374e4a` → `#3e3546`, `#547e64` → `#625565`) y el cráneo se oscurece (`#c7dcd0` → `#9babb2`, `#ab947a` → `#7f708a`). Se guarda aparte en `druida_podrido_variante.aseprite` con los mismos frames y tags. No hace falta referencia de Gemini.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a rotten druid: an
old forest shaman, decayed and overgrown with fungus, now serving the drowned swamp,
shown in strict side profile, full body, facing LEFT.
Body: tall, thin and stooped, wrapped in a ragged mantle of moss, rotten leaves and old
furs reaching the ground. Arms of grey bark with long root-like fingers.
Head: wearing the skull of a great stag as a mask, with wide branching antlers; small
glowing turquoise mushrooms (#30e1b9) grow along the antlers; two turquoise eyes glow
through the eye sockets of the stag skull.
Staff: a twisted, gnarled branch staff, taller than him, held upright in the near hand,
with a cluster of glowing mushrooms at its top.
Pose: upright but hunched, the staff planted forward, the far hand raised slightly.
Lighting: single cold, pale blue-grey light from the upper left, rim of light along the
antlers, the skull and the shoulders, core shadows to the lower right; the mushrooms cast
small turquoise glows on the antlers and the staff. Mood: dark fantasy, a drowned forest
at night.
Composition: the whole figure, the antlers and the whole staff inside the frame with
margin, nothing cropped, clean readable silhouette, plain flat neutral mid-grey
background, no ground texture, no scenery, no cast shadow, no text, no watermark. Aspect
ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el druida sea el mismo.

```text
Character sheet, same rotten druid as the attached image, identical design, colours,
scale and lighting (cold light from the upper left), high-definition realistic drawing,
strict side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows,
no text. Seven poses in a single row, evenly spaced with wide gaps, the same scale, all
standing on one shared ground line:
1) attack anticipation: rearing back, the staff raised high in both hands, the mushrooms
   on the antlers glowing brighter;
2) attack plunge: the staff driven down into the ground in front of him, body bent over
   it;
3) attack roots: still bent over the planted staff, a row of thorny roots bursting out of
   the ground in front of him, rising forward and up like spikes (the roots no taller than
   his waist and no farther than one body length);
4) attack peak: the roots at their tallest, the druid leaning on the staff;
5) attack recovery: pulling the staff out of the ground, the roots gone;
6) back in the upright base pose;
7) hit flinch: knocked back, the stag skull tilted, the antlers thrown back, moss and
   leaves flying off the mantle.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including staffs, antlers and roots; if a
pose is long, make the whole row wider instead of squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same rotten druid as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Six poses in a single row, evenly spaced with wide
gaps, the same scale, on one shared ground line:
1) struck: staggering back, clutching the staff, the eyes flaring;
2) sinking to the knees, leaning on the staff, the antlers drooping;
3) the stag skull falling off the head, the body shrinking into the mantle;
4) the mantle collapsing into a heap of moss and leaves, the staff still standing upright
   in the ground;
5) a low heap of moss, leaves and the stag skull beside the standing staff, the mushrooms
   dimming;
6) final rest: the same heap and staff, all glow gone.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including staffs, antlers and roots; if a
pose is long, make the whole row wider instead of squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (las astas, el bastón o las raíces), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $96 \times 96$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* Las astas se conservan con $2$–$3$ puntas por lado bien separadas. Si la reducción las funde en una mancha, se simplifican a mano.
* Las raíces del ataque pueden ir en el sprite o salir como VFX aparte. Si en la reducción tapan al druida, se separan a una capa propia.
* Las animaciones son `idle` (4, respiración y hongos que laten sobre la base), `attack` (6), `hit` (2: la pose 7 y la base) y `death` (6).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_2/img/druida_podrido/` (créala si no existe) con estos nombres:
   * Pose base: `druida_podrido_base.png`.
   * Hoja de `attack` + `hit`: `druida_podrido_poses_attack.png`.
   * Hoja de `death`: `druida_podrido_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `druida_podrido_base_a.png`, `druida_podrido_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del druida lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
