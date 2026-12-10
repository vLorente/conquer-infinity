# Referencia — Portador de Esporas

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Portador de Esporas (enemigo básico del Bioma II, `docs/art/m3_jefes_y_defensa.md` §1.2). A partir de ellas se hace el sprite de $64 \times 64$ en `assets/enemies/bioma_2/portador_de_esporas.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** cadáver colonizado por un hongo. Es un peregrino del bosque cuyo cuerpo ha tomado el hongo. Silueta **alta y redondeada**.
* **Cómo se distingue del Ahogado:** el Ahogado es ancho, encorvado y sin hongos. El Portador es **alto y erguido**. La cabeza queda tapada por un **gran sombrero de seta**, que es el rasgo de lectura, y hongos en repisa le cubren los hombros y la espalda.
* **Cuerpo:** delgado, envuelto en una túnica larga de peregrino podrida, de color pardo. Asoman brazos huesudos y grises con raicillas blancas (micelio) que salen de las mangas.
* **Sombrero:** ancho y abombado, pardo violáceo por arriba, con **láminas turquesa luminosas** por debajo. Debajo, en la sombra, solo se ven dos puntos de luz turquesa donde estaban los ojos.
* **Ataque:** sacude el sombrero hacia delante y suelta una nube de esporas turquesa.
* **Muerte:** el sombrero se marchita y se dobla, y el cuerpo se derrumba en un montón de túnica y hongos que se apagan.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz fría desde arriba a la izquierda.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Túnica | `#4c3e24` / `#694f62` / `#313638` |
  | Piel y micelio | `#7f708a` / `#c7dcd0` |
  | Sombrero (encima) | `#45293f` / `#6b3e75` / `#905ea9` |
  | Láminas y esporas | `#0eaf9b` / `#30e1b9` / `#8ff8e2` |
  | Contorno | `#2e222f` |

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a spore bearer: the
tall corpse of a forest pilgrim taken over by a giant fungus, shown in strict side profile,
full body, facing LEFT.
Body: tall, thin and upright, wrapped in a long rotten brown pilgrim's robe that reaches
the ground. Bony grey arms with white thread-like mycelium roots growing out of the
sleeves and fingers. Bracket fungi growing like shelves on the shoulders and down the
back, making the silhouette rounded.
Head: completely covered by one huge dome-shaped mushroom cap, wider than the shoulders,
dull violet-brown on top, with glowing turquoise gills underneath (#30e1b9). In the shadow
under the cap, only two small turquoise points of light where the eyes were. A faint haze
of glowing spores drifting from the gills.
Lighting: single cold, pale blue-grey light from the upper left, rim of light along the
top of the cap, core shadows to the lower right; the turquoise gills light the shoulders
from above. Mood: dark fantasy, a drowned forest at night.
Composition: the whole figure inside the frame with margin, nothing cropped, clean
readable silhouette, plain flat neutral mid-grey background, no ground texture, no
scenery, no cast shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el Portador sea el mismo.

```text
Character sheet, same spore bearer as the attached image, identical design, colours,
scale and lighting (cold light from the upper left), high-definition realistic drawing,
strict side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows,
no text. Six poses in a single row, evenly spaced with wide gaps, the same scale, feet on
one shared ground line:
1) attack anticipation: leaning back, the mushroom cap tilted back, arms raised, gills
   glowing brighter;
2) attack shake: lurching forward, the cap swung down and forward;
3) attack release: bent forward, a small round cloud of glowing turquoise spores bursting
   in front of the cap (the cloud no wider than the cap);
4) attack follow-through: straightening up, a thin trail of spores falling;
5) attack recovery: back in the upright base pose;
6) hit flinch: knocked back, the cap tilted and wobbling, spores shaken loose, arms flung
   out.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including caps, arms, roots and spore
clouds; if a pose is long, make the whole row wider instead of squeezing or overlapping
the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same spore bearer as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Five poses in a single row, evenly spaced with wide
gaps, the same scale:
1) struck: body jerked upright, the cap cracking, a burst of spores;
2) the cap wilting and folding down over the body, knees giving way;
3) crumpling to the ground, the robe collapsing, the cap drooping to one side;
4) a heap of robe and shrivelled fungus on the ground, the gills dimming;
5) final rest: a flat heap of robe, mycelium and a withered dark cap, all glow gone.
All poses rest on one shared ground line.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere; if a pose is long, make the whole row wider
instead of squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (un sombrero, una nube de esporas), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $64 \times 64$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* Es el enemigo más alto del bioma: unos $52$ px con el sombrero, que mide unos $26$ px de ancho. Tiene los pies en la fila 59.
* La nube de esporas puede ir en el sprite o salir como VFX aparte. Si en la reducción queda como una mancha, se separa a una capa propia para que Godot la pueda sustituir por partículas.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_2/img/portador_de_esporas/` (créala si no existe) con estos nombres:
   * Pose base: `portador_de_esporas_base.png`.
   * Hoja de `attack` + `hit`: `portador_de_esporas_poses_attack.png`.
   * Hoja de `death`: `portador_de_esporas_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `portador_de_esporas_base_a.png`, `portador_de_esporas_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del portador lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
