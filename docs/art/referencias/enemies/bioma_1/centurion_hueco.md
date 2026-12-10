# Referencia — Centurión Hueco

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Centurión Hueco (minijefe del Bioma I, zonas $10$ y $60$, `docs/art/m2_combate_de_oleadas.md` §3.3). A partir de ellas se hace el sprite de $96 \times 96$ en `assets/enemies/bioma_1/centurion_hueco.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** la armadura vacía de un oficial de la legión caída, que sigue en pie sin nadie dentro. Por las juntas, el cuello y la rendija del yelmo asoma un resplandor de brasa. Se distingue del Legionario Caído, que es un esqueleto.
* **Silueta:** ancha y pesada, tapada casi entera por un **escudo torre** rectangular y curvo. Por encima del escudo asoman el yelmo con **cresta transversal** de crin y la mano con la maza.
* **Armadura:** coraza segmentada de acero oscuro, hombreras grandes, faldón de tiras de cuero, grebas. Todo abollado y quemado.
* **Escudo torre:** madera con refuerzos y umbo de hierro, con la pintura carmesí de la legión casi borrada.
* **Arma:** maza de pestañas de hierro, de una mano.
* **Ataque:** empujón con el escudo por delante y, después, golpe de maza de arriba abajo por encima del borde del escudo.
* **Muerte:** el resplandor se apaga y la armadura se desmonta: cae en piezas vacías al suelo, con el escudo encima.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz desde arriba a la izquierda.
* **Tamaño:** lienzo de $96 \times 96$, con los pies en la fila $90$. El cuerpo mide unos $66$ px de los pies a la cresta, bastante más que el Guerrero ($\sim 48$ px).
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Acero | `#3e3546` / `#625565` / `#7f708a` / `#9babb2` |
  | Escudo, madera | `#4c3e24` / `#694f62` |
  | Escudo, pintura carmesí | `#6e2727` / `#7a3045` |
  | Cresta | `#6e2727` / `#ae2334` |
  | Cuero | `#45293f` / `#694f62` |
  | Resplandor | `#fb6b1d` / `#f9c22b` |
  | Contorno | `#2e222f` |

* **Variante de la zona $60$ (cambio de paleta):** el resplandor pasa de naranja brasa a fuego vivo, amarillo casi blanco (`#fb6b1d` → `#f9c22b`, `#f9c22b` → `#fbff86`). El acero baja un tono (`#9babb2` → `#7f708a`, `#7f708a` → `#625565`). El carmesí de la cresta y el escudo pasa a púrpura oscuro (`#ae2334` → `#6b3e75`, `#7a3045` y `#6e2727` → `#45293f`, `#9e4539` → `#fb6b1d`), para que la segunda aparición se distinga a simple vista. Se guarda aparte en `centurion_hueco_variante.aseprite` (mismos 18 frames y tags). No hace falta referencia de Gemini: se hace con el cambio de paleta.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a hollow centurion:
the empty armour of a fallen legion's officer, still standing with nobody inside, shown in
strict side profile, full body, facing LEFT.
Armour: dark, dented and fire-scorched steel segmented cuirass, large shoulder plates,
a skirt of leather strips, greaves; a steel helmet with cheek guards and a tall, transverse
crest of ragged crimson horsehair running from ear to ear. There is no body inside: through
the gaps at the neck, the joints and the eye slit of the helmet you see only darkness and a
glowing ember-orange light, like coals inside a furnace.
Shield: a huge curved rectangular tower shield, almost as tall as the figure, held in front
of the body by the near arm, covering it from the knees to the chin; wooden planks with
iron edging and a central iron boss, the legion's crimson paint almost worn away.
Weapon: an iron flanged mace held in the far hand, raised at shoulder height above the top
edge of the shield.
Pose: heavy, planted, slightly crouched behind the shield, advancing step, menacing.
Lighting: single warm light from the upper left, rim of light along the top of the helmet,
crest, shoulders and shield edge; core shadows to the lower right; the ember glow lights the
inner edges of the armour gaps. Mood: dark fantasy, an old battlefield at dusk.
Composition: the whole figure inside the frame with margin, crest and mace not cropped,
clean readable silhouette, plain flat neutral mid-grey background, no ground texture, no
scenery, no cast shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el centurión sea el mismo.

```text
Character sheet, same hollow centurion as the attached image, identical design, colours,
scale and lighting (light from the upper left), high-definition realistic drawing, strict
side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows, no text.
Seven poses in a single row, evenly spaced with wide gaps, the same scale, all standing on
one shared ground line:
1) attack anticipation: crouched low behind the tower shield, shoulder set against it,
   mace pulled back behind the head;
2) attack shield bash: lunging forward, the tower shield shoved forward and tilted,
   front leg far forward, mace still held back;
3) attack wind-up: shield lowered a little, the mace raised high overhead above the shield;
4) attack strike: the mace slammed down and forward over the top edge of the shield, the
   whole armour leaning into the blow;
5) attack follow-through: the mace low in front of the shield, the armour bent forward;
6) attack recovery: pulling back up into the guarded base pose behind the shield;
7) hit flinch: knocked back, shield pushed aside, helmet thrown back, sparks of ember
   bursting out of the neck gap, the mace swinging loose.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same hollow centurion as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Six poses in a single row, evenly spaced with wide
gaps, the same scale, on one shared ground line:
1) struck: staggering back, the ember glow flaring out of every gap, the mace dropping;
2) the glow dying, the helmet tilting, the armour sagging at the knees;
3) the armour coming apart: the helmet falling off, the cuirass slipping down, the shield
   tipping forward;
4) the empty pieces collapsing to the ground, the shield falling flat;
5) a heap of empty armour pieces on the ground with the shield on top, a last faint glow;
6) final rest: the same heap, cold and dark, no glow at all, the crest of the helmet on top.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (el escudo o la maza), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $96 \times 96$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* El resplandor de brasa es pequeño en las juntas: se refuerza antes de reducir, como el ojo del Necrófago, para que no se pierda.
* Las animaciones son `idle` (4, respiración sobre la base), `attack` (6), `hit` (2: la pose 7 y la base) y `death` (6).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_1/img/centurion_hueco/` (créala si no existe) con estos nombres:
   * Pose base: `centurion_hueco_base.png`.
   * Hoja de `attack` + `hit`: `centurion_hueco_poses_attack.png`.
   * Hoja de `death`: `centurion_hueco_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `centurion_hueco_base_a.png`, `centurion_hueco_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del centurión lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
