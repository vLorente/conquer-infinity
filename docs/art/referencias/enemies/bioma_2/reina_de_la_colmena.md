# Referencia — Reina de la Colmena

> **Uso:** prompts para generar con Gemini las imágenes de referencia de la Reina de la Colmena (minijefe del Bioma II, zonas $130$ y $180$, `docs/art/m3_jefes_y_defensa.md` §1.3). A partir de ellas se hace el sprite de $96 \times 96$ en `assets/enemies/bioma_2/reina_de_la_colmena.aseprite`. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md` con el bloque de región del Bioma II.

## Decisiones de diseño ya tomadas

* **Concepto:** la reina de los moscardones del pantano. Es demasiado pesada para volar y va **a pie**, así que se distingue a simple vista del Moscardón, que vuela.
* **Silueta:** baja por detrás y alta por delante. Detrás arrastra un **abdomen enorme e hinchado**, como el de una reina de termitas. Delante tiene un tórax erguido con la cabeza alta. De la punta del abdomen sale un **aguijón curvado que se arquea por encima de la espalda**, como el de un escorpión. El aguijón es su rasgo de lectura.
* **Cuerpo:** caparazón quitinoso verde oscuro con brillo aceitoso. El abdomen es pálido y translúcido, con **huevos turquesa luminosos** que se ven dentro. Tiene seis patas largas y articuladas, alas atrofiadas y rotas pegadas a la espalda, y ojos compuestos de color bronce.
* **Ataque:** retrae el aguijón por encima de la cabeza y lo descarga hacia delante con una estocada.
* **Muerte:** las patas se doblan, el aguijón cae lacio y el abdomen se desinfla. Queda tendida de lado.
* **Vista:** perfil lateral, mirando a la **izquierda** (hacia el héroe). Luz fría desde arriba a la izquierda.
* **Tamaño:** lienzo de $96 \times 96$, con las patas en la fila $90$. Mide unos $80$ px de largo y unos $64$ px hasta lo alto del arco del aguijón.
* **Paleta del sprite:** Resurrect 64. Los colores de referencia son:

  | Parte | Colores |
  |---|---|
  | Caparazón | `#2e222f` / `#313638` / `#374e4a` / `#547e64` |
  | Abdomen | `#92a984` / `#b2ba90` |
  | Huevos y brillo | `#0eaf9b` / `#30e1b9` / `#8ff8e2` |
  | Ojos | `#676633` / `#a2a947` |
  | Aguijón | `#45293f` / `#7f708a` / `#c7dcd0` |
  | Alas | `#7f708a` / `#9babb2` |
  | Contorno | `#2e222f` |

* **Variante de la zona $180$ (cambio de paleta):** los huevos y el brillo pasan de turquesa a **violeta** (`#0eaf9b` → `#6b3e75`, `#30e1b9` → `#905ea9`, `#8ff8e2` → `#a884f3`). El caparazón pasa de verde a púrpura oscuro (`#374e4a` → `#45293f`, `#547e64` → `#6b3e75`) y el abdomen se vuelve rosado (`#92a984` → `#a24b6f`, `#b2ba90` → `#cf657f`). Se guarda aparte en `reina_de_la_colmena_variante.aseprite` con los mismos frames y tags. No hace falta referencia de Gemini.

## Prompt principal (pose base)

```text
High-definition realistic illustration, detailed concept-art drawing of a hive queen: a
giant swamp insect queen, too heavy to fly, walking on the ground, shown in strict side
profile, full body, facing LEFT.
Body: an upright, armoured front half and a huge, bloated, pale abdomen dragged behind,
like a termite queen's. Dark green chitin with an oily sheen on the head, thorax and legs.
The abdomen is pale, swollen and translucent, with clusters of glowing turquoise eggs
visible inside (#30e1b9). From the tip of the abdomen, a long segmented tail with a curved
stinger arches up and forward over the back, like a scorpion's, the stinger pointing
forward above the head. Six long jointed legs; small torn, atrophied wings flat on the
back; large bronze compound eyes; short mandibles.
Pose: front half raised, head high, stinger cocked above the back, menacing.
Lighting: single cold, pale blue-grey light from the upper left, rim of light along the
stinger arch and the back, core shadows to the lower right; the eggs make the abdomen
glow faintly from inside. Mood: dark fantasy, a drowned forest at night.
Composition: the whole creature including the stinger and the end of the abdomen inside
the frame with margin, nothing cropped, clean readable silhouette, plain flat neutral
mid-grey background, no ground texture, no hive, no scenery, no cast shadow, no text, no
watermark. Aspect ratio 1:1.
```

## Prompt de la hoja de poses: `attack` + `hit`

Se adjunta la imagen base aprobada para que la reina sea la misma.

```text
Character sheet, same hive queen as the attached image, identical design, colours, scale
and lighting (cold light from the upper left), high-definition realistic drawing, strict
side profile facing LEFT, plain flat neutral mid-grey background, no cast shadows, no
text. Seven poses in a single row, evenly spaced with wide gaps, the same scale, all on one
shared ground line:
1) attack anticipation: front half rearing up, front legs raised, the stinger drawn far
   back over the abdomen;
2) attack cock: the stinger arched high above the head, trembling, the eggs glowing
   brighter;
3) attack strike: the stinger lashed forward and down past the head, stabbing ahead at
   full reach, front legs braced;
4) attack hold: the stinger buried forward, body leaning into it;
5) attack recovery: the stinger pulling back up over the back;
6) back in the base pose;
7) hit flinch: knocked back, front legs flailing, mandibles open, the stinger swinging
   loose to one side.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including stingers, legs and abdomens; if a
pose is long, make the whole row wider instead of squeezing or overlapping the figures.
```

## Prompt de la hoja de poses: `death`

```text
Character sheet, same hive queen as the attached image, identical design, colours, scale
and lighting, strict side profile facing LEFT, plain flat neutral mid-grey background, no
cast shadows, no text. Six poses in a single row, evenly spaced with wide gaps, the same
scale, on one shared ground line:
1) struck: rearing back, legs splayed, the stinger thrashing;
2) the legs buckling, the front half sinking, the stinger drooping;
3) tipping over onto its side, legs curling;
4) lying on its side, the abdomen deflating, the stinger limp on the ground;
5) legs curled up, the abdomen flat and wrinkled, the eggs dimming;
6) final rest: lying still, all glow gone.
Spacing rule: leave a wide empty gap of plain background between neighbouring poses.
No two figures may touch or overlap anywhere, including stingers, legs and abdomens; if a
pose is long, make the whole row wider instead of squeezing or overlapping the figures.
```

## Notas para pasar a pixel art

* **Las poses de una hoja no pueden tocarse ni superponerse.** `tools/art/ref_to_sprite.py` separa cada pose por su silueta: si dos figuras se tocan (el aguijón o el abdomen), las toma como una sola y la hoja no sirve. Si Gemini las junta, se le pide que repita la hoja más ancha.
* La base de cada frame sale de la referencia con `tools/art/ref_to_sprite.py` (recorte, reducción a $96 \times 96$ y ajuste a Resurrect 64) y después solo se retoca lo justo.
* Es larga: el abdomen puede llegar al borde derecho, pero se deja margen a la izquierda para la estocada. El arco del aguijón tiene que quedar separado de la espalda por un hueco de fondo para que se lea.
* Las patas son finas: se conservan como líneas de $1$ px y se repintan continuas si la reducción las corta.
* Las animaciones son `idle` (4, el abdomen respira y el aguijón se balancea sobre la base), `attack` (6), `hit` (2: la pose 7 y la base) y `death` (6).

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/enemies/bioma_2/img/reina_de_la_colmena/` (créala si no existe) con estos nombres:
   * Pose base: `reina_de_la_colmena_base.png`.
   * Hoja de `attack` + `hit`: `reina_de_la_colmena_poses_attack.png`.
   * Hoja de `death`: `reina_de_la_colmena_poses_death.png`.
   * Si hay variantes para elegir, añade un sufijo: `reina_de_la_colmena_base_a.png`, `reina_de_la_colmena_base_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de la reina lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso la referencia a pixel art, te enseño el idle para aprobar y luego hago las animaciones.
