# Referencia — Legionario Caído

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Legionario Caído (enemigo básico del Bioma I, `docs/art/m2_combate_de_oleadas.md` §3.2). A partir de ellas se rehace el sprite de $64 \times 64$ en `assets/enemies/bioma_1/legionario_caido.aseprite` (la versión actual es de $48 \times 48$ y se hizo sin referencia). Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** esqueleto con restos de la armadura de la legión del Guerrero. Silueta humanoide erguida con lanza.
* **Equipo:** casco de acero y **una sola hombrera** de acero, escudo redondo de madera **roto** en el brazo cercano y una lanza.
* **Hueso:** cálido, amarillento y viejo (no blanco).
* **Cara:** calavera en tres cuartos con las **cuencas vacías** y oscuras, sin brillo.
* **Ataque:** estocada con la lanza.
* **Muerte:** se desarma y cae en un montón de huesos.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz desde arriba a la izquierda.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son hueso `#694f62` / `#966c6c` / `#ab947a`, acero `#484a77` / `#7f708a` / `#9babb2`, madera `#4c3e24` / `#9e4539`, astil `#9e4539` y contorno `#2e222f`.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of an undead legionary:
a full human skeleton of old, warm, yellowed bone wearing the remains of a fallen legion's
gear, shown in strict side profile, full body, facing LEFT.
Gear: a dented steel helmet, a single steel pauldron on the near shoulder, scraps of rotten
leather straps, a round wooden shield with a steel rim that is broken (a large piece missing)
held on the near arm, and a long spear held in both hands, levelled forward at chest height
in a guard stance, the spear tip pointing left.
Skull seen slightly in three-quarter view under the helmet, empty dark eye sockets, no glow,
jaw slightly open. Ribcage, spine and pelvis clearly visible between the gear; thin bony
limbs with correct human proportions; knees slightly bent, feet planted apart on the ground.
Lighting: single warm light from the upper left, rim of light along the top edges, core
shadows to the lower right. Mood: dark fantasy, an old battlefield at dusk.
Composition: the whole figure and the whole spear inside the frame with margin, nothing
cropped, clean readable silhouette, plain flat neutral mid-grey background, no ground
texture, no scenery, no cast shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el esqueleto sea el mismo.

```text
Character sheet, same undead legionary skeleton as the attached image, identical design,
gear, colours, scale and lighting (light from the upper left), high-definition realistic
drawing, strict side profile facing LEFT, plain flat neutral mid-grey background, no cast
shadows, no text. Six poses in a single row, evenly spaced with wide gaps, the same scale,
all feet on one shared ground line:
1) attack anticipation: spear drawn far back, weight on the back foot, torso twisted away;
2) attack thrust start: front foot stepping forward, spear moving forward at chest height;
3) attack full extension: lunging deep, front knee bent, spear arms fully extended, spear
   tip as far left as possible;
4) attack follow-through: spear still extended, body leaning, about to pull back;
5) attack recovery: halfway back to the guard stance;
6) hit flinch: skull snapped back, torso bent backwards, spear tip lifted, one foot
   stepping back, a few bone chips flying.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same undead legionary skeleton as the attached image, identical design,
gear, colours, scale and lighting, strict side profile facing LEFT, plain flat neutral
mid-grey background, no cast shadows, no text. Five poses in a single row, evenly spaced
with wide gaps, the same scale, on one shared ground line:
1) struck: skull thrown back, spear slipping from the hands;
2) knees buckling, spear falling, the shield arm dropping;
3) the skeleton coming apart in mid-collapse: skull and helmet tipping off, ribcage
   sinking onto the pelvis, bones separating;
4) a loose heap of bones hitting the ground, helmet rolling;
5) final rest: a flat pile of bones on the ground with the helmet, the broken shield and
   the spear lying beside it.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (una cola, un arma, una pata), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $64 \times 64$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* La figura mide unos $46$ px de alto (un poco menos que el Guerrero, de $\sim 48$), con los pies en la fila 59. Se deja margen a la izquierda para que la punta de la lanza no se corte en la estocada.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/img/legionario_caido/` (créala si no existe) con estos nombres:
   * Pose base: `legionario_caido_base.png`.
   * Hoja de `attack` + `hit`: `legionario_caido_poses_attack.png`.
   * Hoja de `death`: `legionario_caido_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `legionario_caido_base_a.png`, `legionario_caido_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del legionario lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
