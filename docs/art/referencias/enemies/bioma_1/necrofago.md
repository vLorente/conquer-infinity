# Referencia — Necrófago

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Necrófago (enemigo básico del Bioma I, `docs/art/m2_combate_de_oleadas.md` §3.2). A partir de ellas se rehace el sprite de $64 \times 64$ en `assets/enemies/bioma_1/necrofago.aseprite` (la versión actual es de $48 \times 48$ y se hizo sin referencia). Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** carroñero humanoide encorvado. Silueta baja y a cuatro patas.
* **Piel:** gris cadavérica, violácea y tirante sobre los huesos. Costillas y una columna con vértebras marcadas, pelo fino y oscuro y garras largas.
* **Ojos:** dos ojos que brillan en naranja brasa.
* **Ataque:** salto corto con zarpazo.
* **Muerte:** cae de bruces y queda tendido.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz desde arriba a la izquierda.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son piel `#625565` / `#7f708a` / `#9babb2`, sombra `#3e3546`, pelo `#45293f`, ojos `#fb6b1d`, dientes `#c7dcd0` y contorno `#2e222f`.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a ghoul: a gaunt,
hunched humanoid carrion eater crouching on all fours, shown in strict side profile, full
body, facing LEFT.
Body: emaciated human frame with corpse-grey, violet-tinged skin stretched tight over the
bones, a sharply ridged spine with bumps of vertebrae along the back, ribs showing, bony
shoulders held high, long thin arms planted on the ground like front legs, hands ending in
long dark claws, bent hind legs with sharp knees. A large head hanging low and forward from
the shoulders, a few strands of thin dark hair, sunken face, a wide mouth half open with
jagged teeth, two eyes glowing ember orange. Ragged scraps of a loincloth at most.
Pose: crouched and alert, weight on all four limbs, head low, about to scuttle forward.
Lighting: single warm light from the upper left, rim of light along the spine, core shadows
to the lower right. Mood: dark fantasy, an old battlefield at dusk.
Composition: the whole figure inside the frame with margin, nothing cropped, clean readable
silhouette, plain flat neutral mid-grey background, no ground texture, no scenery, no cast
shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el necrófago sea el mismo.

```text
Character sheet, same ghoul as the attached image, identical design, colours, scale and
lighting (light from the upper left), high-definition realistic drawing, strict side profile
facing LEFT, plain flat neutral mid-grey background, no cast shadows, no text. Six poses in
a single row, evenly spaced with wide gaps, the same scale, grounded limbs on one shared
ground line:
1) attack anticipation: crouched even lower, coiled like a spring, head down, claws dug in;
2) attack leap: airborne in a short forward leap, body stretched, both clawed arms reaching
   forward, mouth wide open;
3) attack swipe: still in the air at the end of the leap, one arm slashing down and across
   with the claws, the other arm pulled back;
4) attack landing: landed forward on all fours, knees deeply bent, absorbing the impact;
5) attack recovery: rising back into the crouched base pose;
6) hit flinch: head and shoulders jerked back and up, mouth open in a shriek, one arm lifted
   off the ground, hind legs planted.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same ghoul as the attached image, identical design, colours, scale and
lighting, strict side profile facing LEFT, plain flat neutral mid-grey background, no cast
shadows, no text. Five poses in a single row, evenly spaced with wide gaps, the same scale,
on one shared ground line:
1) struck: rearing up on the hind legs, arms flailing, head thrown back;
2) toppling forward, arms giving way;
3) chest and face hitting the ground, hind legs still bent;
4) lying flat on its belly, limbs splayed;
5) final rest: lying still, the eye glow fading to dull red.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (una cola, un arma, una pata), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $64 \times 64$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* La figura mide unos $30$ px de alto y unos $48$ px de largo, con las manos y los pies en la fila 59. Se deja margen a la izquierda para el salto.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_1/img/necrofago/` (créala si no existe) con estos nombres:
   * Pose base: `necrofago_base.png`.
   * Hoja de `attack` + `hit`: `necrofago_poses_attack.png`.
   * Hoja de `death`: `necrofago_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `necrofago_base_a.png`, `necrofago_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del necrófago lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
