# Referencia — Fondos del Bioma II

> **Uso:** prompts para generar con Gemini las imágenes de referencia de las tres capas de fondo del Bioma II, *El Bosque Ahogado* (`docs/art/m3_jefes_y_defensa.md` §1.1). A partir de ellas se hacen las capas en `assets/backgrounds/bioma_2/` (`far.aseprite`, `mid.aseprite` y `ground.aseprite`), con el mismo encuadre que el Bioma I. Los prompts van en inglés porque los modelos de imagen lo siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`. Sus reglas de salida (figura sola sobre gris y formato 1:1) son para criaturas: cada prompt de este documento dice qué reglas cambian.

## Decisiones de diseño ya tomadas

* **Escena:** un bosque anegado tras una crecida antigua. Hay troncos podridos, agua negra, niebla baja y hongos luminiscentes.
* **Vista:** lateral, como el combate, con el horizonte recto y sin perspectiva fuerte. Es de noche, sin luna. La luz fría viene de la niebla del fondo y el único brillo es el de los hongos.
* **Contraste:** escenario frío, desaturado y de bajo contraste, como pide la dirección de arte. La capa media y la de suelo van **oscuras**, casi siluetas azul verdosas, para que el Guerrero y los enemigos destaquen delante.
* **Acento bioluminiscente:** turquesa `#30e1b9` / `#8ff8e2` en hongos, ojos y luciérnagas. Es el mismo tono que la XP; aquí va en manchas pequeñas y dispersas para que no se confunda con los orbes.
* **Hito de la capa media:** un árbol gigante hueco, medio sumergido, con hongos luminosos en las grietas. Anticipa al Druida Podrido y al Rey Ahogado.
* **Suelo:** cieno firme con charcos de agua negra. Los pies de los personajes se ven siempre; el agua no los tapa.
* **Croma:** fondo **magenta** (`#ff00ff`) en lugar del verde del Bioma I, porque este bioma tiene musgo y verdes que el recorte verde se comería.
* **Encuadre del `SubViewport` de $480 \times 270$** (igual que el Bioma I):

  | Franja (filas) | Qué hay |
  |---|---|
  | $0$–$150$ | Cielo y copas lejanas. Es donde vuela el Moscardón del Pantano. |
  | $150$–$215$ | Troncos anegados, hongos y el árbol hueco (capa media). |
  | $210$–$270$ | Suelo ($480 \times 60$). Los pies de los personajes pisan la fila $228$. |

* **Capas:**

  | Capa | Tamaño | Contenido | Movimiento |
  |---|---|---|---|
  | Lejana | $480 \times 270$ | Degradado de noche azul a niebla gris azulada en el horizonte, con copas muertas en silueta | Quieta |
  | Media | $960 \times 270$, encadenable | Troncos podridos y torcidos que salen del agua, raíces, niebla baja, racimos de hongos luminosos y el árbol hueco | *Parallax* lento |
  | Suelo | $480 \times 60$, encadenable | Cieno oscuro, charcos negros con reflejos turquesa, raíces, setas pequeñas y huesos verdosos | Velocidad del paso del Guerrero |

* **Paleta del sprite:** Resurrect 64.
  * Cielo: `#2e222f` / `#323353` / `#484a77`, con niebla en `#4d65b4` muy apagado y `#7f708a` en el horizonte.
  * Copas lejanas: `#313638` / `#374e4a`.
  * Capa media: `#2e222f` / `#313638` / `#374e4a` / `#3e3546` / `#547e64`.
  * Suelo: `#2e222f` / `#313638` / `#4c3e24` / `#374e4a`. Charcos en `#323353`, huesos en `#92a984` apagado.
  * Acento (hongos, luciérnagas, reflejos): `#0eaf9b` / `#30e1b9` / `#8ff8e2`.
* **Encadenado:** Gemini no garantiza que los bordes izquierdo y derecho casen. Al pasar a pixel art se igualan a mano las columnas de los bordes, así que basta con que la línea del agua y la del suelo lleguen a la misma altura por los dos lados.

## Prompt de la capa lejana (`far`)

```text
For this image the output rules change: it is scenery, not a creature, so no grey
background and no single figure. Wide landscape, aspect ratio 16:9.
High-definition realistic matte painting of a night sky over a distant drowned forest,
seen from the side, for the farthest background layer of a 2D side-scrolling game.
Sky: a smooth gradient from very dark violet-blue (#2e222f) at the top, through deep
night blue (#323353, #484a77), to a pale, cold grey-blue mist (#7f708a) just above the
horizon. No moon, no stars, no sun. A few thin, flat bands of mist.
Trees: along the bottom quarter of the image, the skyline of a distant dead forest: bare,
crooked tree crowns and broken trunks as a dark blue-green silhouette (#313638, #374e4a),
softened by mist, no detail, no leaves. The horizon line is straight and level.
Composition: nothing in the foreground, no ground, no water surface, no figures, no
text, no watermark. Cold, quiet and wide, leaving the upper two thirds of the sky open.
```

## Prompt de la capa media (`mid`), mitad izquierda

```text
For this image the output rules change: it is scenery, not a creature. Wide landscape,
aspect ratio 16:9. Plain flat bright magenta background (#ff00ff, chroma key) everywhere
behind the scenery instead of a sky, so the layer can be cut out cleanly.
High-definition realistic matte painting, side view, of the middle background layer of a
2D side-scrolling game: a flooded, drowned forest at night. Only the bottom 45% of the
image has scenery; the upper 55% is plain magenta.
Scenery: rotten, crooked tree trunks and stumps rising out of still black water; tangled
roots; low mist lying on the water; small clusters of glowing turquoise mushrooms
(#30e1b9, #8ff8e2) on the trunks and roots, and a few tiny glowing fireflies. On the
right third, a giant hollow tree, half sunken, much wider than the others, with a dark
opening in its trunk and glowing mushrooms growing in its cracks.
Colours: dark, cold and desaturated, almost silhouettes in dark blue-green and grey
(#2e222f, #313638, #374e4a, #3e3546, #547e64). The only bright colour is the small
turquoise glow of the mushrooms and fireflies.
The waterline must reach the left and right edges of the image at the same height, so
that two copies can be placed side by side. No figures, no text, no watermark.
```

## Prompt de la capa media (`mid`), mitad derecha

Se adjunta la mitad izquierda aprobada para que sea la misma escena.

```text
Same scene, style, colours, lighting, scale and plain flat bright magenta background
(#ff00ff) as the attached image. Aspect ratio 16:9. This is the continuation to the
RIGHT of the attached image: its left edge must continue the attached image's right edge
(same waterline, same tree scale), and its right edge must match the attached image's
left edge, so that the two images form one loop.
Scenery: more rotten trunks and stumps in black water, tangled roots, low mist, a fallen
log lying across the water, a few clusters of glowing turquoise mushrooms and fireflies.
No giant hollow tree in this half. The upper 55% stays plain magenta. No figures, no
text, no watermark.
```

## Prompt de la capa de suelo (`ground`)

```text
For this image the output rules change: it is scenery, not a creature. Wide landscape,
aspect ratio 21:9. Plain flat bright magenta background (#ff00ff, chroma key) above the
ground.
High-definition realistic matte painting, strict side view, of the foreground ground strip
of a 2D side-scrolling game: a band of firm, dark wet mud along the bottom quarter of the
image, with a flat, level top edge where characters walk.
Details along that band: shallow black puddles with faint turquoise reflections, thick
roots crossing the mud, small pale mushrooms, a few greenish old bones and a half-buried
skull, small glowing turquoise mushrooms (#30e1b9). Keep the props sparse and evenly
spread, small next to a human figure, none taller than about one third of a person. The
puddles lie flat in the mud and never rise above its top edge.
Colours: dark, cold and desaturated (#2e222f, #313638, #4c3e24, #374e4a); the only bright
colour is the small turquoise glow. Light from the left, faint and cold.
The ground band must have the same height and look at the left and right edges, so that
copies can be tiled side by side. Above the band, only plain magenta. No figures, no
text, no watermark.
```

## Notas para pasar a pixel art

* Mismo proceso que el Bioma I (`tools/art/ref_to_background.py`): recorte del croma, reducción al tamaño de la capa y ajuste a Resurrect 64, con retoques mínimos. El script recorta el magenta en lugar del verde para este bioma.
* **Capa lejana:** la imagen 16:9 se reduce entera a $480 \times 270$. El degradado se cuantiza en bandas horizontales limpias, con tramado solo en las transiciones.
* **Capa media:** cada mitad se reduce a $480 \times 270$ y se juntan en $960 \times 270$. La línea del agua se coloca hacia la fila $215$, así que queda tapada por el suelo. Se igualan los bordes para que el encadenado no tenga costura.
* **Capa de suelo:** se recorta la franja de cieno y se reduce a $480 \times 60$, con el borde superior en la fila $18$ del lienzo (fila $228$ de la pantalla). Lo que sobresale por encima (raíces y setas) ocupa las filas $0$–$18$.
* **Hongos:** el turquesa se conserva en manchas de $1$–$3$ px. Si la reducción lo apaga, se recupera el píxel más brillante de cada racimo.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/backgrounds/bioma_2/img/bioma_2_fondos/` (créala si no existe) con estos nombres:
   * Capa lejana: `bioma_2_fondos_far.png`.
   * Capa media: `bioma_2_fondos_mid_a.png` (mitad izquierda) y `bioma_2_fondos_mid_b.png` (mitad derecha).
   * Capa de suelo: `bioma_2_fondos_ground.png`.
   * Si hay variantes para elegir, añade un número: `bioma_2_fondos_far_1.png`, `bioma_2_fondos_far_2.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de fondos del bioma II lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso cada capa a pixel art y te enseño el combate montado (las tres capas, el Guerrero y un enemigo) para aprobarlo.
