# Referencia — Matriarca de la Manada

> **Uso:** prompts para generar con Gemini las imágenes de referencia de la Matriarca de la Manada (minijefe del Bioma I, zonas $20$ y $70$, `docs/art/m2_combate_de_oleadas.md` §3.3). A partir de ellas se hace el sprite de $96 \times 96$ en `assets/enemies/bioma_1/matriarca_de_la_manada.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Concepto:** la loba que guía a la manada de lobos cenicientos, mucho más grande y maciza que ellos. Su pelaje oscuro está **agrietado como carbón**, con fuego vivo en las grietas del lomo, la melena y las patas. El Lobo Ceniciento es ceniza y hueso; ella es brasa viva.
* **Silueta:** horizontal y pesada, con los hombros y la melena altos y la cabeza grande. Es claramente un lobo, pero del doble de masa que el básico.
* **Ojos:** amarillo fuego.
* **Ataque:** echa la cabeza atrás y aúlla, con las brasas del cuerpo encendiéndose; después embiste hacia delante con un mordisco.
* **Muerte:** se derrumba y el cuerpo se deshace en ceniza y ascuas que quedan esparcidas por el suelo.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz desde arriba a la izquierda, a la que se suma el brillo de sus propias brasas.
* **Tamaño:** lienzo de $96 \times 96$, con las patas en la fila $90$. Mide unos $48$ px a la cruz y unos $84$ px de largo.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Pelaje carbonizado | `#2e222f` / `#3e3546` / `#45293f` / `#625565` |
  | Grietas y brasas | `#9e4539` / `#cd683d` / `#fb6b1d` / `#f9c22b` |
  | Ojos | `#f9c22b` |
  | Colmillos | `#c7dcd0` |
  | Contorno | `#2e222f` |

* **Variante de la zona $70$ (cambio de paleta):** sigue el criterio del Centurión Hueco. Cada paso de brasa sube uno: casi blanco en el núcleo y amarillo en el borde de las grietas (`#6e2727` → `#9e4539`, `#9e4539` → `#cd683d`, `#cd683d` → `#fb6b1d`, `#fb6b1d` → `#f9c22b`, `#f9c22b` → `#fbff86`), y el pelaje baja un tono (`#625565` → `#3e3546`). Se guarda aparte en `matriarca_de_la_manada_variante.aseprite` (mismos 18 frames y tags). No hace falta referencia de Gemini: se hace con el cambio de paleta.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of the pack matriarch:
a huge she-wolf made of living embers, twice as massive as a normal wolf, shown in strict
side profile, full body, facing LEFT.
Body: powerful, heavy build with high shoulders, a thick mane around the neck and a large
head; her dark fur is charred and cracked like burning charcoal, and through the cracks
along the back, the mane, the shoulders and the legs glows a living fire in orange and
yellow; two fierce fire-yellow eyes, lips pulled back over long pale fangs. A long, heavy
tail with glowing ember tips.
Pose: standing her ground, legs planted wide, head low and forward at shoulder height,
growling, ready to strike.
Lighting: single warm light from the upper left, rim of light along the back and the mane;
the glowing cracks also light the fur around them from inside. No smoke, no flames rising
above the body, no loose sparks around her. Mood: dark fantasy, an old battlefield at dusk.
Composition: the whole figure inside the frame with margin, tail and paws not cropped,
clean readable silhouette, plain flat neutral mid-grey background, no ground texture, no
scenery, no cast shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que la loba sea la misma.

```text
Character sheet, same ember she-wolf as the attached image, identical design, colours,
scale and lighting (light from the upper left), high-definition realistic drawing, strict
side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows, no
smoke, no loose sparks, no text. Seven poses in a single row, evenly spaced with wide gaps,
the same scale, all standing on one shared ground line:
1) attack howl start: chest raised, head lifting, the glowing cracks brightening;
2) attack howl: head thrown back, muzzle pointing at the sky, mouth wide open, the cracks
   blazing bright yellow;
3) attack crouch: head down again, body low and coiled on bent legs, ready to lunge;
4) attack lunge: launching forward, body stretched long, front paws off the ground, jaws
   wide open;
5) attack bite: jaws snapping shut far forward, head low, front paws landing;
6) attack recovery: pulling back into the planted base pose;
7) hit flinch: head and shoulders jerked back and up, mouth open in a yelp, one front paw
   lifted, the cracks flickering.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same ember she-wolf as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no smoke, no text. Six poses in a single row, evenly spaced
with wide gaps, the same scale, on one shared ground line:
1) struck: rearing back on the hind legs, head thrown up, the cracks flaring;
2) collapsing: front legs buckling, chest falling to the ground;
3) lying on her side, the body starting to crumble into grey ash at the back and the tail;
4) half of the body gone to ash, only the head, the shoulders and a front leg still whole;
5) a low mound of grey ash in the shape of the wolf, with glowing embers scattered in it;
6) final rest: the same mound of ash, cold, only one or two dull embers left.
Keep every pose a single connected shape: the ash stays in one pile, no flying flakes.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including weapons, shields, tails, paws,
claws, wings and loose bones; if a pose is long, make the whole row wider instead of
squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (la cola o el hocico), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $96 \times 96$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* Las brasas usan el refuerzo de resplandor del Centurión Hueco (núcleo amarillo y borde naranja), para que las grietas se lean a $96$ px.
* Las animaciones son `idle` (4, respiración sobre la base, con las brasas parpadeando), `attack` (6), `hit` (2: la pose 7 y la base) y `death` (6).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_1/img/matriarca_de_la_manada/` (créala si no existe) con estos nombres:
   * Pose base: `matriarca_de_la_manada_base.png`.
   * Hoja de `attack` + `hit`: `matriarca_de_la_manada_poses_attack.png`.
   * Hoja de `death`: `matriarca_de_la_manada_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `matriarca_de_la_manada_base_a.png`, `matriarca_de_la_manada_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de la matriarca lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
