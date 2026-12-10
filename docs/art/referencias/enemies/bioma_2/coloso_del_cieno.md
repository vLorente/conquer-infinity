# Referencia — Coloso del Cieno

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Coloso del Cieno (minijefe del Bioma II, zonas $120$ y $170$, `docs/art/m3_jefes_y_defensa.md` §1.3). A partir de ellas se hace el sprite de $96 \times 96$ en `assets/enemies/bioma_2/coloso_del_cieno.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md` con el bloque de región del Bioma II.

## Decisiones de diseño ya tomadas

* **Concepto:** gólem de barro y raíces que se levantó del fondo del pantano. Es una masa pesada con forma de gorila.
* **Silueta:** **ancha, encorvada y de nudillos al suelo**. Los brazos son enormes y más largos que las piernas, la cabeza es pequeña y está hundida entre los hombros. En la espalda lleva un **tocón podrido** con hongos luminosos. El tocón le da la joroba y es su rasgo de lectura.
* **Cuerpo:** barro oscuro y húmedo, con **raíces gruesas enroscadas como músculos** por brazos y piernas. Tiene piedras incrustadas y gotea cieno.
* **Cara:** dos ojos turquesa hundidos en el barro y una grieta por boca.
* **Ataque:** se alza sobre las piernas, junta los dos puños por encima de la cabeza y los descarga contra el suelo, levantando cieno.
* **Muerte:** se derrumba y se deshace en un montón de barro y raíces. El tocón queda encima con los hongos apagándose.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz fría desde arriba a la izquierda.
* **Tamaño:** lienzo de $96 \times 96$, con los pies y los nudillos en la fila $90$. Mide unos $60$ px hasta lo alto del tocón y unos $76$ px de ancho. Es el más ancho de los minijefes del bioma.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Barro | `#2e222f` / `#4c3e24` / `#694f62` |
  | Raíces | `#45293f` / `#966c6c` |
  | Musgo | `#374e4a` / `#547e64` |
  | Piedras | `#625565` / `#7f708a` |
  | Tocón | `#4c3e24` / `#ab947a` |
  | Hongos y ojos | `#0eaf9b` / `#30e1b9` / `#8ff8e2` |
  | Contorno | `#2e222f` |

* **Variante de la zona $170$ (cambio de paleta):** los hongos y los ojos pasan de turquesa a **violeta** (`#0eaf9b` → `#6b3e75`, `#30e1b9` → `#905ea9`, `#8ff8e2` → `#a884f3`). El barro se enfría hacia el gris azulado (`#4c3e24` → `#313638`, `#694f62` → `#374e4a`) y el musgo pasa a negro verdoso (`#547e64` → `#374e4a`). Se guarda aparte en `coloso_del_cieno_variante.aseprite` con los mismos frames y tags. No hace falta referencia de Gemini.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a mire colossus: a
huge golem of dark swamp mud and roots risen from the bottom of a drowned forest, shaped
like a hulking gorilla, shown in strict side profile, full body, facing LEFT.
Body: a heavy, hunched mass of wet dark mud, walking on its knuckles; enormous arms much
longer than its legs, short thick legs, a small head sunk low between the shoulders. Thick
twisted roots wrap around the arms and legs like muscles; stones and pebbles embedded in
the mud; strands of moss hanging off it; mud dripping from the arms. On its back, a
rotten tree stump grows out of the mud, forming a hump, with clusters of glowing turquoise
mushrooms (#30e1b9) on it. Two turquoise eyes deep in the mud of the face and a crack for a
mouth.
Pose: hunched, knuckles on the ground, heavy and menacing, leaning forward.
Lighting: single cold, pale blue-grey light from the upper left, rim of light along the
stump, the shoulders and the top of the arms, core shadows to the lower right; the
mushrooms cast a faint turquoise glow on the back. Mood: dark fantasy, a drowned forest at
night.
Composition: the whole figure including the stump inside the frame with margin, nothing
cropped, clean readable silhouette, plain flat neutral mid-grey background, no ground
texture, no water, no scenery, no cast shadow, no text, no watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el coloso sea el mismo.

```text
Character sheet, same mire colossus as the attached image, identical design, colours,
scale and lighting (cold light from the upper left), high-definition realistic drawing,
strict side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows,
no text. Seven poses in a single row, evenly spaced with wide gaps, the same scale, all on
one shared ground line:
1) attack anticipation: rearing up on its legs, chest out, both arms swinging back;
2) attack wind-up: standing tall, both fists joined high above the head;
3) attack slam: both fists smashed down onto the ground in front of it, body bent
   forward, a short splash of mud flying up from the impact (small, close to the fists);
4) attack follow-through: fists still on the ground, shoulders hunched, mud settling;
5) attack recovery: pushing back up off the knuckles;
6) back in the hunched base pose;
7) hit flinch: knocked back, head jerked up, arms flung out, chunks of mud flying off
   the body.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including arms, fists and mud splashes; if
a pose is long, make the whole row wider instead of squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same mire colossus as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Six poses in a single row, evenly spaced with wide
gaps, the same scale, on one shared ground line:
1) struck: staggering back, cracks opening across the mud, the eyes flaring;
2) slumping, the arms sagging, chunks of mud sliding off;
3) collapsing onto its knees and hands, the body starting to melt;
4) melting down into a wide mound of mud and roots, the stump tilting;
5) a low heap of mud and roots with the stump on top, the mushrooms dimming;
6) final rest: the same heap, the mushrooms and the eyes dark, no glow at all.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere; if a pose is long, make the whole row wider
instead of squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (los brazos o el cieno), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $96 \times 96$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* La masa de barro es oscura y puede quedar plana: las raíces claras (`#966c6c`) y el borde de luz de arriba son los que le dan volumen. Si la reducción los apaga, se recuperan antes que nada.
* Las animaciones son `idle` (4, respiración pesada sobre la base), `attack` (6), `hit` (2: la pose 7 y la base) y `death` (6).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_2/img/coloso_del_cieno/` (créala si no existe) con estos nombres:
   * Pose base: `coloso_del_cieno_base.png`.
   * Hoja de `attack` + `hit`: `coloso_del_cieno_poses_attack.png`.
   * Hoja de `death`: `coloso_del_cieno_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `coloso_del_cieno_base_a.png`, `coloso_del_cieno_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del coloso lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
