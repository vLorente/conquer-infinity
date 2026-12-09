# Referencia — Fondos del Bioma I

> **Uso:** prompts para generar con Gemini las imágenes de referencia de las tres capas de fondo del Bioma I, *Las Marcas de Ceniza* (`docs/art/m2_combate_de_oleadas.md` §3.1). A partir de ellas se rehacen las capas en `assets/backgrounds/bioma_1/` (`far.aseprite`, `mid.aseprite` y `ground.aseprite`). Las versiones actuales están a $320 \times 180$ y se dibujaron sin referencia. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`. Sus reglas de salida (figura sola sobre gris y formato 1:1) son para criaturas: cada prompt de este documento dice qué reglas cambian.

## Decisiones de diseño ya tomadas

* **Escena:** el antiguo campo de batalla donde cayó la legión del Guerrero. Colinas quemadas, empalizadas rotas y estandartes hechos jirones bajo un cielo crepuscular.
* **Vista:** lateral, como el combate, con el horizonte recto y sin perspectiva fuerte. La luz es el propio crepúsculo, baja y desde la izquierda.
* **Contraste:** el cielo es cálido (excepción del Bioma I). La capa media y la de suelo van **oscuras y desaturadas**, casi siluetas violáceas, para que el Guerrero y los enemigos destaquen delante.
* **Encuadre del `SubViewport` de $480 \times 270$:**

  | Franja (filas) | Qué hay |
  |---|---|
  | $0$–$150$ | Cielo libre. Es donde vuela el Cuervo de Batalla. |
  | $150$–$215$ | Colinas, empalizadas y la torre (capa media). |
  | $210$–$270$ | Suelo ($480 \times 60$). Los pies de los personajes pisan la fila $228$. |

* **Capas:**

  | Capa | Tamaño | Contenido | Movimiento |
  |---|---|---|---|
  | Lejana | $480 \times 270$ | Degradado de `#2e222f` arriba a `#e6904e` en el horizonte y montañas en silueta oscura | Quieta |
  | Media | $960 \times 270$, encadenable | Colinas bajas, tramos de empalizada rota, 2–3 estandartes raídos y un hito: una torre de vigía en ruinas | *Parallax* lento |
  | Suelo | $480 \times 60$, encadenable | Tierra quemada, espadas y lanzas clavadas, huesos y cráneos, y rescoldos naranjas en las grietas | Velocidad del paso del Guerrero |

* **Paleta del sprite:** Resurrect 64.
  * Cielo: `#2e222f` / `#45293f` / `#6e2727` / `#9e4539` / `#cd683d` / `#e6904e`.
  * Montañas: `#3e3546` / `#45293f`.
  * Capa media: `#2e222f` / `#3e3546` / `#45293f` / `#625565`.
  * Estandartes: `#6e2727` / `#7a3045`.
  * Suelo: `#2e222f` / `#3e3546` / `#4c3e24` / `#694f62`. Huesos en `#ab947a` apagado y rescoldos en `#fb6b1d` / `#f9c22b`.
* **Encadenado:** Gemini no garantiza que los bordes izquierdo y derecho casen. Al pasar a pixel art se igualan a mano las columnas de los bordes, así que basta con que la línea de las colinas y la del suelo lleguen a la misma altura por los dos lados.

## Prompt de la capa lejana (`far`)

```text
For this image the output rules change: it is scenery, not a creature, so no grey
background and no single figure. Wide landscape, aspect ratio 16:9.
High-definition realistic matte painting of a twilight sky over distant mountains, seen
from the side, for the farthest background layer of a 2D side-scrolling game.
Sky: a smooth gradient from deep dark violet (#2e222f) at the top, through dull crimson,
to a glowing ember orange (#e6904e) just above the horizon. A few thin, flat streaks of
cloud lit orange from below, no sun disc visible.
Mountains: a low, jagged range of distant mountains along the bottom fifth of the image,
as a dark violet silhouette (#3e3546) with only faint atmospheric haze, no detail, no
trees, no buildings. The horizon line is straight and level.
Composition: nothing in the foreground, no ground, no figures, no text, no watermark.
Calm, empty and wide, leaving the upper two thirds of the sky open.
```

## Prompt de la capa media (`mid`), mitad izquierda

```text
For this image the output rules change: it is scenery, not a creature. Wide landscape,
aspect ratio 16:9. Plain flat bright green background (#00ff00, chroma key) everywhere
behind the scenery instead of a sky, so the layer can be cut out cleanly.
High-definition realistic matte painting, side view, of the middle background layer of a
2D side-scrolling game: an old battlefield at dusk. Only the bottom 45% of the image has
scenery; the upper 55% is plain green.
Scenery: low, rolling scorched hills whose skyline is gentle and continuous; a stretch of
broken wooden stockade with leaning, splintered stakes; two tattered crimson banners on
tall leaning poles, torn into ragged strips; scattered dead stumps. On the right third,
a ruined stone watchtower, half collapsed, rising above the hills.
Colours: dark and desaturated, almost silhouettes in dark violet and grey (#2e222f,
#3e3546, #45293f, #625565), with only a faint warm rim of orange dusk light along the
top edges. The banners are a dull dark crimson.
The skyline must reach the left and right edges of the image at the same height, so that
two copies can be placed side by side. No figures, no text, no watermark.
```

## Prompt de la capa media (`mid`), mitad derecha

Se adjunta la mitad izquierda aprobada para que sea la misma escena.

```text
Same scene, style, colours, lighting, scale and plain flat bright green background
(#00ff00) as the attached image. Aspect ratio 16:9. This is the continuation to the
RIGHT of the attached image: its left edge must continue the attached image's right edge
(same skyline height, same ground level), and its right edge must match the attached
image's left edge, so that the two images form one loop.
Scenery: more low scorched hills, another stretch of broken stockade, one tattered
crimson banner, a pile of broken shields and spears, dead stumps. No watchtower in this
half. The upper 55% stays plain green. No figures, no text, no watermark.
```

## Prompt de la capa de suelo (`ground`)

```text
For this image the output rules change: it is scenery, not a creature. Wide landscape,
aspect ratio 21:9. Plain flat bright green background (#00ff00, chroma key) above the
ground.
High-definition realistic matte painting, strict side view, of the foreground ground strip
of a 2D side-scrolling game: a band of scorched, cracked dark earth along the bottom
quarter of the image, with a flat, level top edge where characters walk.
Details along that band: broken swords and spears stuck in the ground at different
angles, a few skulls and scattered bones, a dented helmet, small cracks glowing with
orange embers (#fb6b1d, #f9c22b). Keep the props sparse and evenly spread, small next to
a human figure, none taller than about one third of a person.
Colours: dark and desaturated earth (#2e222f, #3e3546, #4c3e24, #694f62); the only bright
colour is the ember glow in the cracks. Light from the left, faint.
The ground band must have the same height and look at the left and right edges, so that
copies can be tiled side by side. Above the band, only plain green. No figures, no text,
no watermark.
```

## Notas para pasar a pixel art

* La base de cada capa sale de la referencia: recorte del verde (en las capas media y de suelo), reducción al tamaño de la capa y ajuste a Resurrect 64. Después solo se retoca lo justo.
* **Capa lejana:** la imagen 16:9 se reduce entera a $480 \times 270$. El degradado se cuantiza en bandas horizontales limpias, con tramado solo en las transiciones.
* **Capa media:** cada mitad se reduce a $480 \times 270$ y se juntan en $960 \times 270$. La base de las colinas se coloca hacia la fila $215$, así que queda tapada por el suelo. Se igualan a mano las columnas de los bordes para que el encadenado no tenga costura.
* **Capa de suelo:** se recorta la franja de tierra y se reduce a $480 \times 60$, con el borde superior en la fila $18$ del lienzo (fila $228$ de la pantalla), que es donde pisan los personajes. Lo que sobresale por encima (armas y cráneos) ocupa las filas $0$–$18$.
* Después se pasa el `SubViewport` de combate a $480 \times 270$ en `src/ui/combat/combat_view.tscn` y se recolocan el héroe y el ancla de los enemigos. El combate ocupa toda la pantalla y la interfaz se superpone encima del cielo.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/backgrounds/bioma_1/img/bioma_1_fondos/` (créala si no existe) con estos nombres:
   * Capa lejana: `bioma_1_fondos_far.png`.
   * Capa media: `bioma_1_fondos_mid_a.png` (mitad izquierda) y `bioma_1_fondos_mid_b.png` (mitad derecha).
   * Capa de suelo: `bioma_1_fondos_ground.png`.
   * Si hay variantes para elegir, añade un número: `bioma_1_fondos_far_1.png`, `bioma_1_fondos_far_2.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de fondos lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso cada capa a pixel art y te enseño el combate montado (las tres capas, el Guerrero y un enemigo) para aprobarlo.
