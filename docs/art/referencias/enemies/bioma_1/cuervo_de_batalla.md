# Referencia — Cuervo de Batalla

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Cuervo de Batalla (enemigo básico del Bioma I, `docs/art/m2_combate_de_oleadas.md` §3.2). A partir de ellas se hace el sprite de $64 \times 64$ en `assets/enemies/bioma_1/cuervo_de_batalla.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** cuervo carroñero gigante, siempre en vuelo. Silueta flotante que rompe la línea del suelo.
* **Plumaje:** negro azulado y raído, con plumas rotas y calvas de piel gris rosada en el cuello y el pecho.
* **Pico y patas:** pico grueso, gris oscuro y mellado. Patas escamosas con garras largas y curvas.
* **Ojos:** un ojo visible que brilla en naranja brasa, igual que el del Necrófago.
* **Ataque:** recoge las alas, baja en picado, araña con las garras y vuelve a remontar.
* **Muerte:** se le pliegan las alas, cae dando vueltas y queda tendido en el suelo soltando plumas.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz desde arriba a la izquierda.
* **Altura de vuelo:** media altura. El cuerpo flota unos $12$–$20$ px por encima del suelo, a la altura del pecho del héroe. No lleva sombra dibujada.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Plumaje | `#2e222f` / `#3e3546` / `#484a77` |
  | Brillo del plumaje | `#625565` |
  | Piel desnuda | `#966c6c` / `#694f62` |
  | Pico | `#313638` / `#625565` |
  | Garras | `#9babb2` |
  | Ojo | `#fb6b1d` / `#f9c22b` |
  | Contorno | `#2e222f` |

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a giant battlefield
raven in flight, shown in strict side profile, full body, facing LEFT.
Body: a huge, gaunt carrion raven with ragged blue-black plumage, broken and missing
feathers, bald patches of greyish pink skin on the neck and chest, a thick, chipped
dark-grey beak, scaly legs hanging below the body with long curved talons, one eye glowing
ember orange. A ragged, fan-shaped tail.
Pose: hovering in mid-air, wings spread on the downstroke with the long primary feathers
splayed like fingers, body level, head forward, talons slightly open.
Lighting: single warm light from the upper left, rim of light along the top of the wings
and the back, core shadows to the lower right. Mood: dark fantasy, an old battlefield at
dusk.
Composition: the whole bird inside the frame with margin, wing tips not cropped, clean
readable silhouette, plain flat neutral mid-grey background, no ground, no scenery, no cast
shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `idle` (aleteo)

Se adjunta la imagen base aprobada para que el cuervo sea el mismo.

```text
Character sheet, same raven as the attached image, identical design, colours, scale and
lighting (light from the upper left), high-definition realistic drawing, strict side profile
facing LEFT, plain flat neutral mid-grey background, no cast shadows, no text. Four poses in
a single row, evenly spaced with wide gaps, the same scale, the body at the same height in
every pose, showing one hovering wing-beat cycle:
1) wings fully raised above the back, feather tips pointing up;
2) wings halfway down, spread level with the body;
3) wings fully down below the body, tips curled under;
4) wings rising again, half folded, feathers trailing.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `attack` + `hit`

```text
Character sheet, same raven as the attached image, identical design, colours, scale and
lighting (light from the upper left), high-definition realistic drawing, strict side profile
facing LEFT, plain flat neutral mid-grey background, no cast shadows, no text. Six poses in
a single row, evenly spaced with wide gaps, the same scale:
1) attack anticipation: rising slightly, wings raised high, head pulled back, talons tucked;
2) attack dive: wings swept back and half folded, body tilted steeply down and forward,
   head and beak pointing down;
3) attack strike: at the bottom of the dive, legs thrust forward with the talons spread wide
   and raking, wings flared open to brake;
4) attack pull-up: wings beating hard downward, body tilting back up, talons trailing;
5) attack recovery: back in the hovering base pose, wings level;
6) hit flinch: body knocked back and tilted, head jerked back, beak open in a caw, wings
   thrown up in disarray, a few loose feathers in the air.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same raven as the attached image, identical design, colours, scale and
lighting, strict side profile facing LEFT, plain flat neutral mid-grey background, no cast
shadows, no text. Five poses in a single row, evenly spaced with wide gaps, the same scale:
1) struck in mid-air: body twisted, wings bent at wrong angles, head thrown back;
2) falling: wings folding, body tumbling head-down, loose feathers around it;
3) hitting the ground: body on its side on the ground line, one wing still half raised;
4) lying on its side on the ground, wings spread limp on the ground;
5) final rest: lying still, the eye glow fading to dull red, a few feathers on the ground.
Poses 3 to 5 rest on one shared ground line.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (sobre todo las puntas de las alas), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $64 \times 64$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* Con las alas abiertas, el cuervo mide unos $44$ px de envergadura. Las poses en vuelo se anclan por el centro (`mid`) y no por los pies. El cuerpo queda entre las filas $30$ y $45$, a unos $12$–$20$ px por encima del suelo (fila 59).
* El picado baja hasta unos $6$ px del suelo. Las poses de la muerte en el suelo se apoyan en la fila 59.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_1/img/cuervo_de_batalla/` (créala si no existe) con estos nombres:
   * Pose base: `cuervo_de_batalla_base.png`.
   * Hoja de `idle`: `cuervo_de_batalla_poses_idle.png`.
   * Hoja de `attack` + `hit`: `cuervo_de_batalla_poses_attack.png`.
   * Hoja de `death`: `cuervo_de_batalla_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `cuervo_de_batalla_base_a.png`, `cuervo_de_batalla_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del cuervo lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
