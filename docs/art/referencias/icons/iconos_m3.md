# Referencia — Iconos del M3 (estados, Notables y *Keystone*)

> **Uso:** prompts para generar con Gemini las imágenes de referencia de los iconos del M3 (`docs/art/m3_jefes_y_defensa.md` §4). A partir de ellas se dibujan los iconos de estado de $16 \times 16$ y los de nodo de $32 \times 32$ en `assets/icons/`. Los prompts van en inglés porque los modelos de imagen los siguen mejor. Antes, en la misma sesión, se pega el contexto de `00_contexto_gemini.md`.

## Decisiones de diseño ya tomadas

* **Estilo:** el de los iconos del M2 (`iconos_m2.md`): **un objeto simbólico** grande y centrado, pocas formas, silueta clara, luz desde arriba a la izquierda. Nada de texto ni números: los **contadores** de Sangrado y Exposición los pone la interfaz encima del icono.
* **Fondo transparente** en el sprite final. En la referencia, fondo gris neutro liso para poder recortarlo.
* **Estados** ($16 \times 16$, se leen sobre la barra del enemigo o del héroe): a ese tamaño solo cabe una forma y uno o dos colores.

| Estado | Objeto | Colores |
| :--- | :--- | :--- |
| Sangrado | Gota de sangre gruesa | `#6e2727` / `#ae2334` / `#e83b3b` |
| Frenesí | Llama roja dentada | `#ae2334` / `#e83b3b` / `#f68181` |
| Exposición | **Ojo abierto dentro de una mira** | Ámbar `#f79617` / `#f9c22b`, ojo `#c7dcd0` |
| Aturdido | Espiral con dos estrellas pequeñas | `#f9c22b` / `#fbff86` |

* **Notables y *Keystone*** ($32 \times 32$, van dentro de los marcos del M2: Notable con remaches de oro, *Keystone* hexagonal de piedra). El árbol reducido del Guerrero solo define estos tres (`docs/gdd/03_arbol_de_habilidades_pasivas.md` §3.2–§3.3):

| Nodo | Efecto | Objeto |
| :--- | :--- | :--- |
| *Impacto Sísmico* | Los clics en jefes pueden aplicar Sangrado y dar Ira | Escudo redondo golpeando el suelo, con una grieta que se abre y una gota de sangre que salta |
| *Piel de Hierro* | El Bloqueo también reduce el Golpe Devastador | Antebrazo con placas de hierro remachadas que para un golpe, con chispas en el punto de impacto |
| *Técnica Resuelta* | Nunca falla y $+60\%$ de daño, sin críticos | Espada recta clavada justo en el centro de una diana, con líneas rectas de precisión, sin destello de crítico |

* **Paleta del sprite:** Resurrect 64. Acero `#7f708a` / `#9babb2` / `#c7dcd0`, madera `#4c3e24` / `#9e4539` / `#cd683d`, carmesí `#6e2727` / `#ae2334` / `#e83b3b`, ámbar `#f79617` / `#f9c22b`, contorno `#2e222f`.

## Prompt 1: estados (4 iconos)

```text
Sheet of four tiny status-effect icons for a dark-fantasy RPG, high-definition painted
illustration in one consistent style, each a single bold symbol centred in its own square
cell, designed to stay readable when shrunk to 16x16 pixels: ONE big simple shape per icon,
very chunky, thick outline, at most two or three colours, no fine detail.
1) BLEED: a fat drop of dark blood (#6e2727, #ae2334, highlight #e83b3b).
2) FRENZY: a jagged blood-red flame (#ae2334, #e83b3b, tips #f68181).
3) EXPOSED: an open eye (white #c7dcd0, dark pupil) inside a round amber targeting
   crosshair (#f79617, #f9c22b).
4) STUNNED: a bold golden spiral with two small four-pointed stars beside it (#f9c22b,
   #fbff86).
Lighting from the upper left. Layout: one row of four, all icons the same size. Plain flat
neutral mid-grey background, no frames, no borders, no text, no numbers, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring icons; they
may not touch or overlap anywhere.
```

## Prompt 2: Notables y *Keystone* (3 iconos)

```text
Sheet of three game icons for the passive skill tree of a dark-fantasy RPG, the same style
as the attached icon sheet, high-definition painted illustration, each a single bold scene
centred in its own square cell, designed to stay readable when shrunk to 32x32 pixels: few
big shapes, chunky proportions, strong clear silhouette, no fine detail. Battle-worn
materials: dark steel, old wood, leather, dull crimson.
1) SEISMIC IMPACT: a round wooden shield with a steel rim slamming down onto the ground, a
   bold crack opening in the ground under it and a drop of blood leaping up.
2) IRON SKIN: a forearm covered in riveted iron plates raised to block, a heavy blow
   striking it, a burst of orange sparks (#fb6b1d, #f9c22b) at the point of impact.
3) RESOLUTE TECHNIQUE: a straight steel sword driven exactly into the centre of a round
   target, with thin straight lines converging on the point, calm and precise, no star
   flash.
Lighting: single light from the upper left, highlight on the upper-left edges, shadow on the
lower right. Layout: one row of three, all icons the same size. Plain flat neutral mid-grey
background, no frames, no borders, no text, no numbers, no watermark.
Spacing rule: leave a wide empty gap of plain background between neighbouring icons; they
may not touch or overlap anywhere, sparks and drops included.
```

Al pedir la hoja de Notables, se adjunta la de Nodos Menores del M2 (`docs/art/referencias/icons/img/iconos_m2/iconos_m2_nodos.jpeg`) para que el estilo sea el mismo.

## Cómo añadir las imágenes al proyecto

1. **Exporta** desde Gemini las versiones refinadas en **PNG** (o JPEG sin recomprimir). Mantén la resolución original y no las pixelices.
2. **Guárdalas** en la carpeta `docs/art/referencias/icons/img/iconos_m3/` (créala si no existe) con estos nombres:
   * Estados: `iconos_m3_estados.png`.
   * Notables y *Keystone*: `iconos_m3_nodos.png`.
   * Si hay variantes para elegir, añade un sufijo: `iconos_m3_estados_a.png`, `iconos_m3_estados_b.png`...
3. **No hace falta tocar Git ni Godot.** Las imágenes van por Git LFS y Godot ignora la carpeta (`.gdignore`).
4. **Avísame** en Claude Code con "referencia de los iconos del M3 lista". Si hay algo que quieras conservar o cambiar respecto a la imagen, dilo en el mismo mensaje.
5. A partir de ahí paso las referencias a pixel art y te enseño los iconos para aprobar.
