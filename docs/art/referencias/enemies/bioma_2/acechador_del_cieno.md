# Referencia — Acechador del Cieno

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Acechador del Cieno (enemigo básico del Bioma II, `docs/art/m3_jefes_y_defensa.md` §1.2). A partir de ellas se hace el sprite de $64 \times 64$ en `assets/enemies/bioma_2/acechador_del_cieno.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** reptil anfibio, mezcla de cocodrilo y salamandra. Silueta **baja y horizontal**, pegada al suelo.
* **Cabeza:** hocico largo y plano lleno de dientes torcidos. Las mandíbulas son la mitad de su largo de cabeza y son su rasgo de lectura.
* **Piel:** húmeda y lisa como la de una salamandra, verde oscuro con manchas más claras, escamas gruesas solo en el lomo y la cola. Vientre pálido.
* **Ojos:** saltones en lo alto de la cabeza, brillan en turquesa.
* **Ataque:** se lanza hacia delante con un mordisco y cierra las mandíbulas de golpe.
* **Muerte:** se retuerce, se da la vuelta y queda panza arriba.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz fría desde arriba a la izquierda.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Piel | `#374e4a` / `#547e64` / `#92a984` |
  | Manchas y lomo | `#313638` / `#676633` |
  | Vientre | `#b2ba90` |
  | Dientes | `#c7dcd0` |
  | Boca | `#7a3045` |
  | Ojos | `#30e1b9` / `#8ff8e2` |
  | Contorno | `#2e222f` |

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a swamp lurker: a
large amphibious reptile, a cross between a crocodile and a giant salamander, shown in
strict side profile, full body, facing LEFT.
Body: long, low and flat, close to the ground on four short, splayed, webbed legs, a thick
tail as long as the body. A long, flat snout full of crooked uneven teeth, jaws slightly
open. Smooth wet salamander skin, dark green with lighter blotches, thick ridged scales
only along the back and tail, a pale belly. Bulging eyes on top of the head glowing
turquoise. Slime and mud dripping from the jaw and belly.
Pose: stalking, body low, head raised slightly, ready to lunge.
Lighting: single cold, pale blue-grey light from the upper left, rim of light along the
back, core shadows to the lower right, a faint turquoise glow from below. Mood: dark
fantasy, a drowned forest at night.
Composition: the whole creature including the tail tip inside the frame with margin,
nothing cropped, clean readable silhouette, plain flat neutral mid-grey background, no
ground texture, no water, no scenery, no cast shadow, no text, no watermark. Aspect ratio
1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el Acechador sea el mismo.

```text
Character sheet, same swamp lurker as the attached image, identical design, colours,
scale and lighting (cold light from the upper left), high-definition realistic drawing,
strict side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows,
no text. Six poses in a single row, evenly spaced with wide gaps, the same scale, feet on
one shared ground line:
1) attack anticipation: crouched lower, body coiled back, head drawn back, tail curved;
2) attack lunge: body stretched forward, front legs reaching, jaws opened very wide;
3) attack bite: jaws snapped shut at full reach, head thrust forward, tail swung up;
4) attack recovery: drawing back, jaws slightly open, front legs planting;
5) back in the stalking base pose;
6) hit flinch: head jerked up and back, jaws open in a hiss, body twisted, tail lashing.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including snouts, legs and tails; if a pose
is long, make the whole row wider instead of squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same swamp lurker as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Five poses in a single row, evenly spaced with wide
gaps, the same scale:
1) struck: body arched, head and tail thrown up, jaws gaping;
2) writhing: rolling onto its side, legs kicking in the air;
3) on its back: belly up, legs bent in the air, tail curled;
4) belly up and slack, legs limp, jaws hanging open;
5) final rest: lying still belly up, the eye glow gone.
All poses rest on one shared ground line.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including snouts, legs and tails; if a pose
is long, make the whole row wider instead of squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (un hocico, una cola), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $64 \times 64$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* El Acechador ocupa unos $58 \times 22$ px, con las patas en la fila 59. Es el enemigo más largo del bioma: la cola puede llegar al borde derecho, pero se deja margen a la izquierda para la embestida.
* Los dientes se conservan como una fila de píxeles claros sueltos; si la reducción los funde, se marcan $3$–$4$ dientes a mano.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_2/img/acechador_del_cieno/` (créala si no existe) con estos nombres:
   * Pose base: `acechador_del_cieno_base.png`.
   * Hoja de `attack` + `hit`: `acechador_del_cieno_poses_attack.png`.
   * Hoja de `death`: `acechador_del_cieno_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `acechador_del_cieno_base_a.png`, `acechador_del_cieno_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del acechador lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
