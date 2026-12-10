# Referencia — Barquero Ahogado

> **Uso:** prompts para generar con Gemini las imágenes de referencia del Barquero Ahogado (minijefe del Bioma II, zonas $110$ y $160$, `docs/art/m3_jefes_y_defensa.md` §1.3). A partir de ellas se hace el sprite de $96 \times 96$ en `assets/enemies/bioma_2/barquero_ahogado.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md` con el bloque de región del Bioma II.

## Decisiones de diseño ya tomadas

* **Concepto:** el remero que cruzaba a la gente por el bosque anegado, ahogado con su barca y alzado como no-muerto. Alto, delgado y encapuchado.
* **Silueta:** vertical y estrecha. La llevan dos elementos: una **pértiga de remero** larga, apoyada en el suelo como un bastón con la mano de atrás, y un **farol** alzado con la mano de delante, a la altura de la cabeza.
* **Cuerpo:** esqueleto con jirones de piel gris verdosa, envuelto en una capa con capucha empapada que gotea. Bajo la capucha solo se ve la mandíbula y dos ojos de luz fría.
* **Farol:** de hierro oxidado con cristales rotos. Dentro arde una **llama fría azul pálida** (`#8fd3ff` con núcleo `#c7dcd0`). Es el foco de luz del sprite y se distingue del turquesa de las esporas.
* **Ataque:** alza el farol y suelta una **llamarada fría** hacia delante, una lengua de fuego azul pálido. La pértiga se queda clavada en el suelo.
* **Muerte:** la llama se apaga, la capa se desinfla como si no hubiera nadie dentro y cae al suelo. El farol rueda y se apaga.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz fría desde arriba a la izquierda.
* **Tamaño:** lienzo de $96 \times 96$, con los pies en la fila $90$. Mide unos $68$ px hasta la capucha. La pértiga sobresale por encima, hasta unos $78$ px.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Capa | `#2e222f` / `#313638` / `#374e4a` |
  | Piel y hueso | `#547e64` / `#92a984` / `#b2ba90` |
  | Pértiga | `#4c3e24` / `#694f62` |
  | Farol (hierro) | `#3e3546` / `#625565` / `#9e4539` |
  | Llama fría y ojos | `#4d9be6` / `#8fd3ff` / `#c7dcd0` |
  | Agua que gotea | `#323353` |
  | Contorno | `#2e222f` |

* **Variante de la zona $160$ (cambio de paleta):** la llama pasa de azul pálido a **violeta espectral** (`#4d9be6` → `#905ea9`, `#8fd3ff` → `#a884f3`, `#c7dcd0` → `#eaaded`). La capa se oscurece (`#374e4a` → `#3e3546`) y la piel se vuelve más gris (`#547e64` → `#625565`, `#92a984` → `#7f708a`). Se guarda aparte en `barquero_ahogado_variante.aseprite` con los mismos frames y tags. No hace falta referencia de Gemini.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a drowned
ferryman: an undead boatman who drowned with his boat in a flooded forest, shown in
strict side profile, full body, facing LEFT.
Body: tall and thin, a skeleton with rags of grey-green skin, wrapped in a long soaked
hooded cloak that drips water from its hem. Under the hood only the jaw and two small eyes
of cold pale-blue light are visible.
Gear: a long wooden ferryman's pole, much taller than him, planted on the ground and held
upright like a staff in his far hand; in his near hand, raised forward at head height, an
old rusty iron lantern with cracked glass, burning inside with a cold, pale blue flame
(#8fd3ff, white-blue core). The lantern is the brightest point of the image.
Pose: upright, slightly stooped, solemn, one foot forward.
Lighting: single cold, pale blue-grey light from the upper left, rim of light along the
hood and shoulders, core shadows to the lower right; the lantern lights the hood, the
hand and the front of the cloak with a pale blue glow. Mood: dark fantasy, a drowned
forest at night.
Composition: the whole figure, the whole pole and the lantern inside the frame with
margin, nothing cropped, clean readable silhouette, plain flat neutral mid-grey
background, no ground texture, no water, no boat, no scenery, no cast shadow, no text, no
watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que el barquero sea el mismo.

```text
Character sheet, same drowned ferryman as the attached image, identical design, colours,
scale and lighting (cold light from the upper left), high-definition realistic drawing,
strict side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows,
no text. Seven poses in a single row, evenly spaced with wide gaps, the same scale, all
standing on one shared ground line; the pole stays planted in the far hand in every pose:
1) attack anticipation: leaning back, the lantern pulled back to the chest, the flame
   swelling bright;
2) attack raise: the lantern lifted high above the head, the flame flaring up;
3) attack release: the lantern thrust forward at arm's length, a short tongue of cold
   pale-blue fire bursting forward from it (the flame no longer than his arm);
4) attack peak: leaning forward into the blast, the cloak blown back;
5) attack follow-through: the flame dying down, the lantern lowered;
6) attack recovery: back in the upright base pose;
7) hit flinch: knocked back, the hood thrown back, the lantern swinging wildly, the
   flame flickering, water splashing off the cloak.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including poles, lanterns and flames; if a
pose is long, make the whole row wider instead of squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same drowned ferryman as the attached image, identical design, colours,
scale and lighting, strict side profile facing LEFT, plain flat neutral mid-grey
background, no cast shadows, no text. Six poses in a single row, evenly spaced with wide
gaps, the same scale, on one shared ground line:
1) struck: staggering back, the lantern flame flaring wildly, the pole tilting;
2) the flame shrinking, the pole falling away, the body sagging at the knees;
3) the cloak deflating as if nothing were inside it, sinking down;
4) the empty cloak collapsing to the ground, the lantern dropping beside it;
5) a heap of soaked cloak on the ground, the pole lying across it, the lantern on its
   side with a last tiny flame;
6) final rest: the same heap, the lantern dark, no glow at all.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including poles, lanterns and flames; if a
pose is long, make the whole row wider instead of squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (la pértiga o la llamarada), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $96 \times 96$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* La pértiga es fina: se conserva como una línea de $1$–$2$ px continua. Los ojos y la llama se refuerzan antes de reducir para que no se pierdan.
* La llamarada puede ir en el sprite o salir como VFX aparte. Si en la reducción queda como una mancha, se separa a una capa propia.
* Las animaciones son `idle` (4, respiración y llama que parpadea sobre la base), `attack` (6), `hit` (2: la pose 7 y la base) y `death` (6).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_2/img/barquero_ahogado/` (créala si no existe) con estos nombres:
   * Pose base: `barquero_ahogado_base.png`.
   * Hoja de `attack` + `hit`: `barquero_ahogado_poses_attack.png`.
   * Hoja de `death`: `barquero_ahogado_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `barquero_ahogado_base_a.png`, `barquero_ahogado_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia del barquero lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
